-- The booking owner presents the ticket stored on their phone.
-- This does not let a driver authorize another person's vehicle.

create or replace function public.present_own_ticket(p_token text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_hash text;
  v_ticket public.parking_tickets%rowtype;
  v_booking public.bookings%rowtype;
  v_session_id uuid;
begin
  if auth.uid() is null or not app_private.is_active(auth.uid()) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  if p_token is null or length(p_token) < 16 then
    raise exception 'INVALID_TICKET' using errcode = 'P0001';
  end if;

  v_hash := encode(extensions.digest(p_token, 'sha256'), 'hex');
  select * into v_ticket from public.parking_tickets where token_hash = v_hash for update;
  if not found then
    raise exception 'INVALID_TICKET' using errcode = 'P0001';
  end if;
  select * into v_booking from public.bookings where id = v_ticket.booking_id for update;
  if v_booking.user_id <> auth.uid() then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;

  if v_ticket.entry_used_at is not null then
    select id into v_session_id
    from public.parking_sessions
    where booking_id = v_booking.id
      and phase <> 'completed'
    order by started_at desc
    limit 1;
    if v_session_id is null then
      raise exception 'DUPLICATE_USE' using errcode = 'P0001';
    end if;
    return jsonb_build_object('authorized', true, 'sessionId', v_session_id, 'slotId', v_booking.slot_id, 'idempotent', true);
  end if;

  if v_booking.status <> 'confirmed' or now() > v_booking.hold_deadline then
    raise exception 'TICKET_EXPIRED' using errcode = 'P0001';
  end if;

  update public.parking_tickets set entry_used_at = now() where id = v_ticket.id;
  update public.bookings set status = 'checked_in' where id = v_booking.id;
  insert into public.parking_sessions (booking_id, facility_id, slot_id, user_id, phase)
  values (v_booking.id, v_booking.facility_id, v_booking.slot_id, v_booking.user_id, 'arriving')
  returning id into v_session_id;
  insert into public.gate_events (facility_id, booking_id, session_id, direction, outcome)
  values (v_booking.facility_id, v_booking.id, v_session_id, 'entry', 'authorized');
  insert into public.notifications (user_id, kind, title, body, related_id)
  values (v_booking.user_id, 'entry_authorized', 'Entry authorized', 'Your vehicle may enter and go to the assigned bay.', v_booking.id);

  return jsonb_build_object('authorized', true, 'sessionId', v_session_id, 'slotId', v_booking.slot_id, 'idempotent', false);
end;
$$;

revoke all on function public.present_own_ticket(text) from public;
grant execute on function public.present_own_ticket(text) to authenticated;

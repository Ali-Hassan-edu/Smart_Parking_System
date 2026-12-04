-- The operator at the facility gate authorizes a confirmed booking.
-- The driver ticket path is unchanged. This does not authorize another facility.

create or replace function public.staff_open_entry(p_booking_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_booking public.bookings%rowtype;
  v_session_id uuid;
begin
  if auth.uid() is null or not app_private.is_active(auth.uid()) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;

  select * into v_booking from public.bookings where id = p_booking_id for update;
  if not found then
    raise exception 'BOOKING_NOT_FOUND' using errcode = 'P0002';
  end if;
  if not app_private.can_operate(auth.uid(), v_booking.facility_id) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;

  select id into v_session_id
  from public.parking_sessions
  where booking_id = v_booking.id
    and phase <> 'completed'
  order by started_at desc
  limit 1;
  if v_session_id is not null then
    return jsonb_build_object(
      'authorized', true,
      'sessionId', v_session_id,
      'slotId', v_booking.slot_id,
      'idempotent', true
    );
  end if;

  if v_booking.status <> 'confirmed' or now() > v_booking.hold_deadline then
    raise exception 'TICKET_EXPIRED' using errcode = 'P0001';
  end if;

  update public.parking_tickets
  set entry_used_at = now()
  where booking_id = v_booking.id
    and entry_used_at is null;

  update public.bookings set status = 'checked_in' where id = v_booking.id;
  insert into public.parking_sessions (booking_id, facility_id, slot_id, user_id, phase)
  values (v_booking.id, v_booking.facility_id, v_booking.slot_id, v_booking.user_id, 'arriving')
  returning id into v_session_id;
  insert into public.gate_events (facility_id, booking_id, session_id, direction, outcome)
  values (v_booking.facility_id, v_booking.id, v_session_id, 'entry', 'authorized');
  insert into public.notifications (user_id, kind, title, body, related_id)
  values (
    v_booking.user_id,
    'entry_authorized',
    'Entry authorized',
    'The gate operator authorized entry. Go to the assigned bay.',
    v_booking.id
  );

  return jsonb_build_object(
    'authorized', true,
    'sessionId', v_session_id,
    'slotId', v_booking.slot_id,
    'idempotent', false
  );
end;
$$;

revoke all on function public.staff_open_entry(uuid) from public;
grant execute on function public.staff_open_entry(uuid) to authenticated;

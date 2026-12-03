-- Availability without exposing another driver's booking, and a one-time
-- ticket reissue for the owner because only the token hash is stored.

create or replace function public.slot_window_available(
  p_slot_id uuid,
  p_arrival timestamptz,
  p_departure timestamptz
)
returns boolean
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_slot public.parking_slots%rowtype;
begin
  if auth.uid() is null or not app_private.is_active(auth.uid()) then
    raise exception 'UNAUTHENTICATED' using errcode = '42501';
  end if;
  if p_departure <= p_arrival or p_arrival < now() - interval '60 seconds' then
    return false;
  end if;
  select * into v_slot from public.parking_slots where id = p_slot_id;
  if not found or v_slot.operational_availability <> 'available' then
    return false;
  end if;
  if exists (
    select 1 from public.bookings b
    where b.slot_id = p_slot_id
      and b.status in ('confirmed', 'checked_in')
      and tstzrange(
        b.scheduled_arrival_at,
        case
          when b.status = 'checked_in' then greatest(b.blocked_until, now())
          else b.blocked_until
        end,
        '[)'
      ) && tstzrange(p_arrival, p_departure, '[)')
  ) then
    return false;
  end if;
  return true;
end;
$$;

create or replace function public.reissue_ticket(p_booking_id uuid)
returns text
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user uuid := auth.uid();
  v_token text;
  v_status text;
  v_used timestamptz;
begin
  if v_user is null or not app_private.is_active(v_user) then
    raise exception 'UNAUTHENTICATED' using errcode = '42501';
  end if;
  select b.status, t.entry_used_at
  into v_status, v_used
  from public.bookings b
  join public.parking_tickets t on t.booking_id = b.id
  where b.id = p_booking_id and b.user_id = v_user
  for update of t;
  if not found then
    raise exception 'TICKET_NOT_FOUND' using errcode = 'P0002';
  end if;
  if v_used is not null or v_status <> 'confirmed' then
    raise exception 'TICKET_NOT_REISSUABLE' using errcode = 'P0001';
  end if;
  v_token := encode(extensions.gen_random_bytes(32), 'hex');
  update public.parking_tickets
  set token_hash = encode(extensions.digest(v_token, 'sha256'), 'hex')
  where booking_id = p_booking_id;
  return v_token;
end;
$$;

revoke all on function public.slot_window_available(uuid, timestamptz, timestamptz) from public;
revoke all on function public.reissue_ticket(uuid) from public;
grant execute on function public.slot_window_available(uuid, timestamptz, timestamptz) to authenticated;
grant execute on function public.reissue_ticket(uuid) to authenticated;

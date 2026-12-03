-- Automatic bay assignment and a day schedule that hides other drivers.
-- Entry rejection is recorded after the failed authorization rolls back.

create or replace function public.allocate_booking(
  p_facility_id uuid,
  p_vehicle_id uuid,
  p_arrival timestamptz,
  p_departure timestamptz
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user uuid := auth.uid();
  v_vehicle public.vehicles%rowtype;
  v_slot_id uuid;
begin
  if v_user is null or not app_private.is_active(v_user) then
    raise exception 'UNAUTHENTICATED' using errcode = '42501';
  end if;
  select * into v_vehicle
  from public.vehicles
  where id = p_vehicle_id and user_id = v_user and archived_at is null;
  if not found then
    raise exception 'VEHICLE_NOT_FOUND' using errcode = 'P0002';
  end if;
  for v_slot_id in
    select s.id
    from public.parking_slots s
    where s.facility_id = p_facility_id
      and s.operational_availability = 'available'
      and (
        (s.slot_type = 'motorcycle' and v_vehicle.vehicle_type = 'motorcycle')
        or (s.slot_type = 'ev' and v_vehicle.vehicle_type = 'ev')
        or (s.slot_type = 'car' and v_vehicle.vehicle_type in ('car', 'ev'))
      )
    order by s.code
    for update
  loop
    if public.slot_window_available(v_slot_id, p_arrival, p_departure) then
      return public.create_booking(v_slot_id, p_vehicle_id, p_arrival, p_departure);
    end if;
  end loop;
  raise exception 'SLOT_UNAVAILABLE' using errcode = 'P0001';
end;
$$;

revoke all on function public.allocate_booking(uuid, uuid, timestamptz, timestamptz) from public;
grant execute on function public.allocate_booking(uuid, uuid, timestamptz, timestamptz) to authenticated;

create or replace function public.bay_day_windows(
  p_slot_id uuid,
  p_day date
)
returns table (
  starts_at timestamptz,
  ends_at timestamptz,
  kind text
)
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_zone text;
  v_start timestamptz;
  v_end timestamptz;
begin
  if auth.uid() is null or not app_private.is_active(auth.uid()) then
    raise exception 'UNAUTHENTICATED' using errcode = '42501';
  end if;
  select f.timezone into v_zone
  from public.parking_slots s
  join public.facilities f on f.id = s.facility_id
  where s.id = p_slot_id;
  if v_zone is null then
    raise exception 'SLOT_NOT_FOUND' using errcode = 'P0002';
  end if;
  v_start := (p_day::timestamp) at time zone v_zone;
  v_end := ((p_day + 1)::timestamp) at time zone v_zone;
  return query
  select b.scheduled_arrival_at, b.scheduled_departure_at, 'reserved'::text
  from public.bookings b
  where b.slot_id = p_slot_id
    and b.status in ('confirmed', 'checked_in')
    and b.scheduled_arrival_at < v_end
    and b.scheduled_departure_at > v_start
  order by b.scheduled_arrival_at;
end;
$$;

revoke all on function public.bay_day_windows(uuid, date) from public;
grant execute on function public.bay_day_windows(uuid, date) to authenticated;

create or replace function public.decide_entry(p_token text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_hash text;
  v_facility uuid;
  v_booking uuid;
begin
  if auth.uid() is null then
    raise exception 'UNAUTHENTICATED' using errcode = '42501';
  end if;
  if p_token is not null and length(p_token) >= 16 then
    v_hash := encode(extensions.digest(p_token, 'sha256'), 'hex');
    select b.facility_id, b.id
    into v_facility, v_booking
    from public.parking_tickets t
    join public.bookings b on b.id = t.booking_id
    where t.token_hash = v_hash;
  end if;
  if v_facility is not null and not app_private.can_operate(auth.uid(), v_facility) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  begin
    return public.authorize_entry(p_token);
  exception
    when others then
      if v_facility is not null then
        insert into public.gate_events (facility_id, booking_id, direction, outcome)
        values (v_facility, v_booking, 'entry', 'rejected:' || sqlerrm);
      end if;
      return jsonb_build_object('authorized', false, 'reason', sqlerrm);
  end;
end;
$$;

revoke all on function public.decide_entry(text) from public;
grant execute on function public.decide_entry(text) to authenticated;

-- Rollback-only contract test, using a seeded driver and facility.
begin;
do $$
declare
  v_driver uuid;
  v_other uuid;
  v_operator uuid;
  v_facility uuid;
  v_preferred uuid;
  v_car uuid := gen_random_uuid();
  v_bike uuid := gen_random_uuid();
  v_tag text := substr(replace(gen_random_uuid()::text, '-', ''), 1, 8);
  v_from timestamptz := now() + interval '12 days';
  v_to timestamptz := v_from + interval '1 hour';
  v_rows jsonb;
  v_first uuid;
  v_second uuid;
begin
  if has_function_privilege('anon', 'public.reserve_multiple_bays(uuid,uuid[],timestamptz,timestamptz,uuid)', 'EXECUTE') then
    raise exception 'Anonymous callers must not execute the reservation RPC';
  end if;
  select id into strict v_driver from public.profiles
  where role = 'driver' and status = 'active' order by id limit 1;
  select id into strict v_other from public.profiles
  where id <> v_driver and status = 'active' order by id limit 1;
  select a.facility_id, a.user_id into strict v_facility, v_operator
  from public.user_facility_access a where app_private.can_operate(a.user_id, a.facility_id) limit 1;
  select id into strict v_preferred from public.parking_slots
  where facility_id = v_facility and slot_type = 'car' and operational_availability = 'available'
  order by code limit 1;

  insert into public.vehicles (id, user_id, registration_number, vehicle_type)
    values (v_car, v_driver, 'T' || v_tag, 'car'),
           (v_bike, v_driver, 'B' || v_tag, 'motorcycle');
  perform set_config('request.jwt.claim.sub', v_driver::text, true);

  begin
    perform public.reserve_multiple_bays(v_facility, array[v_car, v_car], v_from, v_to, v_preferred);
    raise exception 'Expected SELECT_DISTINCT_VEHICLES';
  exception when sqlstate '22023' then
    if sqlerrm <> 'SELECT_DISTINCT_VEHICLES' then raise; end if;
  end;
  perform set_config('request.jwt.claim.sub', v_other::text, true);
  begin
    perform public.reserve_multiple_bays(v_facility, array[v_car, v_bike], v_from, v_to, v_preferred);
    raise exception 'Expected RESERVATION_VEHICLE_NOT_FOUND';
  exception when sqlstate 'P0002' then
    if sqlerrm <> 'RESERVATION_VEHICLE_NOT_FOUND' then raise; end if;
  end;
  perform set_config('request.jwt.claim.sub', v_driver::text, true);

  v_rows := public.reserve_multiple_bays(v_facility, array[v_car, v_bike], v_from, v_to, v_preferred);
  v_first := (v_rows -> 0 ->> 'bookingId')::uuid;
  v_second := (v_rows -> 1 ->> 'bookingId')::uuid;
  if jsonb_array_length(v_rows) <> 2 or v_first is null or v_second is null
      or (select count(distinct slot_id) from public.bookings where id in (v_first, v_second)
          and user_id = v_driver and status = 'confirmed') <> 2
      or not exists (select 1 from public.bookings where id = v_first and slot_id = v_preferred and vehicle_id = v_car)
      or not exists (
        select 1 from public.bookings b join public.parking_slots s on s.id = b.slot_id
        where b.id = v_second and b.vehicle_id = v_bike and s.slot_type = 'motorcycle'
      )
      or (select count(*) from public.parking_tickets where booking_id in (v_first, v_second)) <> 2
      or (select count(*) from public.notifications where related_id in (v_first, v_second) and kind = 'booking_confirmed') <> 2 then
    raise exception 'A batch must persist two distinct compatible reservations, passes, and notifications';
  end if;

  perform public.cancel_booking(v_first);
  begin
    -- The car is allocated first, then the bike conflicts with its existing visit.
    perform public.reserve_multiple_bays(v_facility, array[v_car, v_bike], v_from, v_to, v_preferred);
    raise exception 'Expected VEHICLE_RESERVATION_CONFLICT';
  exception when sqlstate 'P0001' then
    if sqlerrm <> 'VEHICLE_RESERVATION_CONFLICT' then raise; end if;
  end;
  if exists (select 1 from public.bookings where vehicle_id = v_car and status = 'confirmed') then
    raise exception 'A failed batch must not leave the first vehicle reserved';
  end if;

  perform set_config('request.jwt.claim.sub', v_operator::text, true);
  if (select count(*) from public.staff_booking_feed(v_facility, false) where id in (v_first, v_second)) <> 2 then
    raise exception 'The same staff booking feed must expose both canonical reservations';
  end if;
end;
$$;
rollback;

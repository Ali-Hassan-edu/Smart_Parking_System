-- Run as the database owner against a migrated, seeded test project.
-- Requires an assigned operator, an active driver with a car, and a free bay.
-- Every write is rolled back; any mismatch raises an exception.
begin;

do $$
declare
  v_facility uuid;
  v_operator uuid;
  v_driver uuid;
  v_other uuid;
  v_vehicle uuid;
  v_bay uuid;
  v_device text;
  v_booking jsonb;
  v_booking_id uuid;
  v_session_id uuid;
  v_park jsonb;
  v_exit jsonb;
  v_replay jsonb;
  v_key text := gen_random_uuid()::text;
  v_arrival timestamptz := now() + interval '2 minutes';
begin
  if has_function_privilege('anon', 'public.staff_booking_feed(uuid,boolean)', 'EXECUTE')
     or has_function_privilege('anon', 'public.staff_commit_yard_transition(uuid,text)', 'EXECUTE') then
    raise exception 'Anonymous users must not execute staff RPCs';
  end if;

  select a.facility_id, p.id, s.id, vs.device_id
  into v_facility, v_operator, v_bay, v_device
  from public.user_facility_access a
  join public.profiles p on p.id = a.user_id and p.role = 'operator' and p.status = 'active'
  join public.parking_slots s on s.facility_id = a.facility_id and s.slot_type = 'car'
  join public.virtual_sensors vs on vs.slot_id = s.id and vs.health_status = 'healthy'
  join public.facilities f on f.id = a.facility_id and f.status = 'active'
  where s.operational_availability = 'available' and s.physical_occupancy = 'empty'
    and not exists (select 1 from public.bookings b where b.slot_id = s.id and b.status in ('confirmed', 'checked_in'))
  order by a.facility_id, s.code limit 1;
  select v.user_id, v.id into v_driver, v_vehicle
  from public.vehicles v join public.profiles p on p.id = v.user_id
  where v.vehicle_type = 'car' and v.archived_at is null and p.role = 'driver' and p.status = 'active'
  order by v.id limit 1;
  if v_bay is null or v_driver is null then
    raise exception 'Seed an assigned operator, a free sensor-equipped car bay, and a driver with a car';
  end if;

  perform set_config('request.jwt.claim.sub', v_driver::text, true);
  v_booking := public.create_booking(v_bay, v_vehicle, v_arrival, v_arrival + interval '1 hour');
  v_booking_id := (v_booking ->> 'bookingId')::uuid;
  if not exists (
    select 1 from public.slot_board where id = v_bay and currently_reserved and physical_occupancy = 'empty'
  ) then
    raise exception 'Arrive-now reservation must be visible without changing physical occupancy';
  end if;
  if exists (select 1 from public.entry_requests where booking_id = v_booking_id) then
    raise exception 'Reservation must not imply gate authorization';
  end if;
  if exists (select 1 from public.staff_booking_feed(v_facility, false) where id = v_booking_id) then
    raise exception 'A driver must not receive the staff feed';
  end if;
  begin
    perform public.create_booking(v_bay, v_vehicle, v_arrival, v_arrival + interval '1 hour');
    raise exception 'Expected BOOKING_CONFLICT';
  exception when sqlstate 'P0001' then
    if sqlerrm <> 'BOOKING_CONFLICT' then raise; end if;
  end;
  perform public.present_own_ticket(v_booking ->> 'ticketToken');
  perform public.add_demo_funds(100000, 'yard-test-topup-' || v_key);

  select p.id into v_other from public.profiles p
  where p.role = 'operator' and not app_private.can_operate(p.id, v_facility)
  limit 1;
  if v_other is not null then
    perform set_config('request.jwt.claim.sub', v_other::text, true);
    if exists (select 1 from public.staff_booking_feed(v_facility, false) where id = v_booking_id) then
      raise exception 'Unassigned operators must not read the booking';
    end if;
  end if;

  perform set_config('request.jwt.claim.sub', v_operator::text, true);
  if not exists (
    select 1 from public.staff_booking_feed(v_facility, true)
    where id = v_booking_id and slot_id = v_bay and status = 'confirmed'
      and driver_name is not null and plate is not null and created_at is not null
  ) then raise exception 'Assigned operator must see canonical booking details'; end if;
  begin
    perform public.process_sensor_event(v_key, 'reading', 'integration-test', v_facility,
      v_device, now(), 1, 1, '{"occupancy":"occupied"}'::jsonb);
    raise exception 'Expected BOOKED_BAY_PROTECTED';
  exception when sqlstate 'P0001' then
    if sqlerrm <> 'BOOKED_BAY_PROTECTED' then raise; end if;
  end;

  v_session_id := (public.staff_open_entry(v_booking_id) ->> 'sessionId')::uuid;
  begin
    perform public.confirm_vehicle_parked(v_session_id);
    raise exception 'Expected SENSOR_CONFIRMS_PARKING';
  exception when sqlstate 'P0001' then
    if sqlerrm <> 'SENSOR_CONFIRMS_PARKING' then raise; end if;
  end;
  update public.virtual_sensors set health_status = 'fault' where slot_id = v_bay;
  begin
    perform public.staff_commit_yard_transition(v_session_id, 'park');
    raise exception 'Expected YARD_SENSOR_UNAVAILABLE';
  exception when sqlstate 'P0001' then
    if sqlerrm <> 'YARD_SENSOR_UNAVAILABLE' then raise; end if;
  end;
  if not exists (select 1 from public.parking_sessions where id = v_session_id and phase = 'arriving')
     or not exists (select 1 from public.parking_slots where id = v_bay and physical_occupancy = 'empty') then
    raise exception 'Failed park must not partially commit';
  end if;
  update public.virtual_sensors set health_status = 'healthy' where slot_id = v_bay;

  v_park := public.staff_commit_yard_transition(v_session_id, 'park');
  v_replay := public.staff_commit_yard_transition(v_session_id, 'park');
  if (v_park ->> 'phase') is distinct from 'parked'
     or (v_replay ->> 'idempotent') is distinct from 'true'
     or (select count(*) from public.sensor_events where payload ->> 'sessionId' = v_session_id::text) <> 3
     or not exists (select 1 from public.parking_slots where id = v_bay and physical_occupancy = 'occupied') then
    raise exception 'Park must atomically record three readings and be retry-safe';
  end if;

  perform set_config('request.jwt.claim.sub', v_driver::text, true);
  perform public.quote_checkout(v_session_id);
  perform public.pay_parking_session(v_session_id, 'yard-test-payment-' || v_key);
  perform public.depart_after_payment(v_session_id);
  perform set_config('request.jwt.claim.sub', v_operator::text, true);
  v_exit := public.staff_commit_yard_transition(v_session_id, 'exit');
  v_replay := public.staff_commit_yard_transition(v_session_id, 'exit');
  if v_exit ->> 'receiptId' is null
     or (v_replay ->> 'receiptId') is distinct from (v_exit ->> 'receiptId')
     or not exists (select 1 from public.staff_booking_feed(v_facility, false) where id = v_booking_id and status = 'completed')
     or not exists (select 1 from public.parking_slots where id = v_bay and physical_occupancy = 'empty')
     or (select count(*) from public.sensor_events where payload ->> 'sessionId' = v_session_id::text) <> 6 then
    raise exception 'Exit must finish the booking, release the bay, and issue one receipt';
  end if;
end;
$$;

rollback;

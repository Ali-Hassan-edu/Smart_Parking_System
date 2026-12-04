-- Removing test vehicles also removes the slot history they produced, so analytics never see test traffic.

create or replace function app_private.forget_test_slot_history(p_facility uuid)
returns void
language plpgsql
security definer
set search_path to 'public'
as $$
declare
  v_slots uuid[];
begin
  select coalesce(array_agg(distinct slot_id), '{}') into v_slots
  from public.slot_state_history
  where facility_id = p_facility and is_test;

  delete from public.slot_state_history
  where facility_id = p_facility and is_test;

  -- Reopen the last real row when the bay is back in that state; otherwise start a new row from now.
  update public.slot_state_history as h
  set valid_to = null
  from public.parking_slots as s
  where h.slot_id = s.id
    and s.id = any (v_slots)
    and h.physical_occupancy = s.physical_occupancy
    and h.operational_availability = s.operational_availability
    and h.valid_to = (select max(x.valid_to) from public.slot_state_history as x where x.slot_id = s.id)
    and not exists (select 1 from public.slot_state_history as o where o.slot_id = s.id and o.valid_to is null);

  insert into public.slot_state_history (slot_id, facility_id, physical_occupancy, operational_availability, session_id, is_test)
  select s.id, s.facility_id, s.physical_occupancy, s.operational_availability, null, false
  from public.parking_slots as s
  where s.id = any (v_slots)
    and not exists (select 1 from public.slot_state_history as o where o.slot_id = s.id and o.valid_to is null);
end;
$$;

revoke all on function app_private.forget_test_slot_history(uuid) from public, anon, authenticated;

create or replace function public.staff_clear_gate_fixture()
returns void
language plpgsql
security definer
set search_path to 'public'
as $function$
declare
  v_facility uuid;
  v_holder uuid;
  v_ids uuid[];
begin
  if auth.uid() is null or not app_private.is_active(auth.uid()) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  select id into v_facility from public.facilities where name = 'SmartPark Central' limit 1;
  if v_facility is null or not app_private.can_operate(auth.uid(), v_facility) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  select id into v_holder
  from public.profiles
  where lower(email) = 'smartpark.walkin.fyp@gmail.com'
  limit 1;
  select coalesce(array_agg(id), '{}') into v_ids
  from public.bookings
  where facility_id = v_facility
    and reference_code like 'FIX-%';

  update public.parking_slots as slot
  set physical_occupancy = 'empty'
  where slot.id in (
    select session.slot_id
    from public.parking_sessions as session
    where session.booking_id = any (v_ids)
  )
  and not exists (
    select 1
    from public.parking_sessions as other
    where other.slot_id = slot.id
      and other.phase <> 'completed'
      and not (other.booking_id = any (v_ids))
  );
  update public.virtual_sensors as sensor
  set confirmed_occupancy = 'empty', pending_occupancy = null, pending_count = 0
  where sensor.slot_id in (
    select session.slot_id from public.parking_sessions as session where session.booking_id = any (v_ids)
  );

  delete from public.receipts where payment_id in (select id from public.payments where booking_id = any (v_ids));
  delete from public.payments where booking_id = any (v_ids);
  delete from public.wallet_transactions where booking_id = any (v_ids);
  delete from public.notifications where related_id = any (v_ids);
  delete from public.gate_events where booking_id = any (v_ids);
  delete from public.parking_sessions where booking_id = any (v_ids);
  delete from public.parking_tickets where booking_id = any (v_ids);
  delete from public.bookings where id = any (v_ids);
  delete from public.simulation_events where event_kind = 'gate_fixture' and facility_id = v_facility;
  perform app_private.forget_test_slot_history(v_facility);
  if v_holder is not null then
    delete from public.vehicles as vehicle
    where vehicle.user_id = v_holder
      and vehicle.registration_number ~ '^FIX-[0-9]{2}$'
      and not exists (
        select 1 from public.bookings as booking where booking.vehicle_id = vehicle.id
      );
  end if;
  insert into public.audit_logs (actor_id, action, entity, entity_id)
  values (auth.uid(), 'gate_fixture_cleared', 'facilities', v_facility);
end;
$function$;

-- Test rows left by earlier runs.
select app_private.forget_test_slot_history(f.id) from public.facilities as f;

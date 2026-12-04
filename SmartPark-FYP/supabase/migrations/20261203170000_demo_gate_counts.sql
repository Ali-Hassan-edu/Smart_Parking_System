-- Five or ten gate-test vehicles, and fixture cleanup that includes payments.

create or replace function public.staff_clear_gate_fixture()
returns void
language plpgsql
security definer
set search_path = public
as $$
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
$$;

create or replace function public.staff_prepare_gate_fixture(p_count integer)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_facility uuid;
  v_holder uuid;
  v_arrival timestamptz := now();
  v_departure timestamptz := now() + interval '1 hour';
  v_past timestamptz := now() - interval '20 minutes';
  v_index integer;
  v_plate text;
  v_type text;
  v_slot record;
  v_vehicle public.vehicles%rowtype;
  v_booking_id uuid;
  v_amount integer;
  v_rule uuid;
  v_rows jsonb := '[]'::jsonb;
  v_kind text;
begin
  if auth.uid() is null or not app_private.is_active(auth.uid()) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  select id into v_facility from public.facilities where name = 'SmartPark Central' limit 1;
  if v_facility is null or not app_private.can_operate(auth.uid(), v_facility) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  if p_count is null or p_count not in (5, 10) then
    raise exception 'INVALID_INPUT' using errcode = '22023';
  end if;
  perform public.staff_clear_gate_fixture();
  select id into v_holder
  from public.profiles
  where lower(email) = 'smartpark.walkin.fyp@gmail.com'
    and status = 'active'
  limit 1;
  if v_holder is null then
    raise exception 'WALK_IN_HOLDER_MISSING' using errcode = 'P0001';
  end if;

  for v_index in 1..p_count loop
    v_plate := 'FIX-' || lpad(v_index::text, 2, '0');
    v_type := case when p_count = 10 and v_index in (7, 8) then 'motorcycle' else 'car' end;
    v_kind := case
      when p_count = 10 and v_index <= 8 then 'valid'
      when p_count = 10 and v_index = 9 then 'expired'
      when p_count = 10 then 'reused'
      when v_index <= 4 then 'valid'
      else 'expired'
    end;
    select * into v_slot
    from public.parking_slots as slot
    where slot.facility_id = v_facility
      and slot.operational_availability = 'available'
      and slot.physical_occupancy <> 'occupied'
      and slot.slot_type = v_type
      and not exists (
        select 1
        from public.bookings as booking
        where booking.slot_id = slot.id
          and booking.status in ('confirmed', 'checked_in')
          and tstzrange(booking.scheduled_arrival_at, booking.blocked_until, '[)')
              && tstzrange(
                case when v_kind = 'expired' then v_past else v_arrival end,
                v_departure,
                '[)'
              )
      )
    order by slot.code
    limit 1;
    if v_slot.id is null then
      raise exception 'FIXTURE_CAPACITY' using errcode = 'P0001';
    end if;

    select * into v_vehicle
    from public.vehicles
    where user_id = v_holder and registration_number = v_plate and archived_at is null;
    if not found then
      insert into public.vehicles (user_id, registration_number, vehicle_type, nickname, is_default)
      values (v_holder, v_plate, v_type, 'Gate test', false)
      returning * into v_vehicle;
    end if;

    v_booking_id := gen_random_uuid();
    v_amount := app_private.quote_minor(
      v_facility,
      v_type,
      case when v_kind = 'expired' then v_past else v_arrival end,
      v_departure
    );
    select id into v_rule
    from public.pricing_rules
    where facility_id = v_facility
      and vehicle_class = v_type
      and enabled
    order by effective_from desc
    limit 1;
    insert into public.bookings (
      id, user_id, facility_id, slot_id, vehicle_id, status,
      scheduled_arrival_at, scheduled_departure_at, blocked_until, hold_deadline,
      reference_code, pricing_rule_id, estimated_amount_minor
    ) values (
      v_booking_id,
      v_holder,
      v_facility,
      v_slot.id,
      v_vehicle.id,
      'confirmed',
      case when v_kind = 'expired' then v_past else v_arrival end,
      v_departure,
      v_departure,
      case when v_kind = 'expired' then v_past else v_arrival end + interval '15 minutes',
      v_plate,
      v_rule,
      v_amount
    );
    insert into public.parking_tickets (booking_id, token_hash, entry_used_at)
    values (
      v_booking_id,
      encode(extensions.digest(extensions.gen_random_bytes(32), 'sha256'), 'hex'),
      case when v_kind = 'reused' then now() else null end
    );
    v_rows := v_rows || jsonb_build_array(jsonb_build_object(
      'plate', v_plate,
      'bookingId', v_booking_id,
      'slotId', v_slot.id,
      'slotCode', v_slot.code,
      'vehicleType', v_type,
      'kind', v_kind
    ));
  end loop;

  insert into public.simulation_events (facility_id, event_kind, payload)
  values (v_facility, 'gate_fixture', jsonb_build_object('vehicles', v_rows));
  insert into public.audit_logs (actor_id, action, entity, entity_id)
  values (auth.uid(), 'gate_fixture_prepared', 'facilities', v_facility);
  return jsonb_build_object('vehicles', v_rows);
exception
  when exclusion_violation then
    raise exception 'BOOKING_CONFLICT' using errcode = 'P0001';
end;
$$;
create or replace function public.staff_prepare_gate_fixture()
returns jsonb
language sql
security definer
set search_path = public
as $$
  select public.staff_prepare_gate_fixture(10);
$$;

revoke all on function public.staff_prepare_gate_fixture(integer) from public;
revoke all on function public.staff_prepare_gate_fixture() from public;
grant execute on function public.staff_prepare_gate_fixture(integer) to authenticated;
grant execute on function public.staff_prepare_gate_fixture() to authenticated;

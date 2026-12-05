-- Reserved bays and authorized vehicle movements share the existing canonical tables.
-- No profile/vehicle RLS widening: staff get only the details needed for a visit.
create function public.staff_booking_feed(p_facility_id uuid default null, p_confirmed_only boolean default false)
returns table (
  id uuid, reference_code text, facility_id uuid, facility_name text,
  slot_id uuid, slot_code text, driver_name text, plate text, status text,
  is_test boolean, created_at timestamptz, updated_at timestamptz, scheduled_arrival_at timestamptz
)
language sql stable security definer set search_path = ''
as $$
  select b.id, b.reference_code, b.facility_id, f.name, b.slot_id, s.code,
         p.full_name, v.registration_number, b.status, b.is_test,
         b.created_at, b.updated_at, b.scheduled_arrival_at
  from public.bookings b
  join public.facilities f on f.id = b.facility_id
  join public.parking_slots s on s.id = b.slot_id
  join public.profiles p on p.id = b.user_id
  join public.vehicles v on v.id = b.vehicle_id
  where app_private.can_operate((select auth.uid()), b.facility_id)
    and (p_facility_id is null or b.facility_id = p_facility_id)
    and (not p_confirmed_only or b.status = 'confirmed')
  order by case when p_confirmed_only then b.scheduled_arrival_at end,
           b.created_at desc, b.id
  limit 100;
$$;
revoke all on function public.staff_booking_feed(uuid, boolean) from public, anon, authenticated;
grant execute on function public.staff_booking_feed(uuid, boolean) to authenticated;

-- Match the existing early-entry window; future reservations still block their
-- booked intervals through bookings_no_overlap, not by changing physical state.
create or replace function app_private.slot_is_reserved(p_slot uuid)
returns boolean
language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1 from public.bookings b
    where b.slot_id = p_slot and (
      b.status = 'checked_in' or
      (b.status = 'confirmed' and b.scheduled_arrival_at <= now() + interval '15 minutes'
        and b.hold_deadline > now() and b.blocked_until > now())
    )
  );
$$;

-- A bay can have a future reservation while a visit is parked, but two
-- overlapping physical visits are never admitted.
create unique index parking_sessions_one_active_bay
  on public.parking_sessions(slot_id) where phase <> 'completed';

create function app_private.guard_yard_admission()
returns trigger
language plpgsql set search_path = ''
as $$
declare
  v_slot public.parking_slots%rowtype;
begin
  select * into v_slot from public.parking_slots where id = new.slot_id for update;
  if v_slot.operational_availability is distinct from 'available' then
    raise exception 'SLOT_UNAVAILABLE' using errcode = 'P0001';
  end if;
  if v_slot.physical_occupancy = 'occupied' or exists (
    select 1 from public.parking_sessions s where s.slot_id = new.slot_id and s.phase <> 'completed'
  ) then
    raise exception 'SLOT_OCCUPIED' using errcode = 'P0001';
  end if;
  return new;
end;
$$;
create trigger parking_sessions_available_bay
  before insert on public.parking_sessions
  for each row when (new.phase <> 'completed')
  execute function app_private.guard_yard_admission();
revoke all on function app_private.guard_yard_admission() from public, anon, authenticated;

-- Protect “Arrive now” on the write path as well as in the visual bay board.
create function app_private.guard_immediate_booking()
returns trigger
language plpgsql set search_path = ''
as $$
declare
  v_occupancy text;
begin
  select physical_occupancy into v_occupancy from public.parking_slots where id = new.slot_id for update;
  if v_occupancy = 'occupied' or exists (
    select 1 from public.parking_sessions s where s.slot_id = new.slot_id and s.phase <> 'completed'
  ) then
    raise exception 'SLOT_OCCUPIED' using errcode = 'P0001';
  end if;
  return new;
end;
$$;
create trigger bookings_available_bay_now
  before insert on public.bookings
  for each row when (
    new.status = 'confirmed' and new.reference_code not like 'FIX-%' and
    new.scheduled_arrival_at <= now() + interval '15 minutes'
  )
  execute function app_private.guard_immediate_booking();
revoke all on function app_private.guard_immediate_booking() from public, anon, authenticated;

-- A near-term booking changes the shared slot_board projection. Publish a
-- slot refresh on commit without exposing the booking to other drivers or
-- treating a reservation as a physical sensor reading.
create function app_private.announce_reserved_bay()
returns trigger
language plpgsql set search_path = ''
as $$
begin
  update public.parking_slots set updated_at = now() where id = new.slot_id;
  return new;
end;
$$;
create trigger bookings_announce_reserved_bay
  after insert on public.bookings
  for each row when (
    new.status = 'confirmed' and not new.is_test and
    new.scheduled_arrival_at <= now() + interval '15 minutes'
  )
  execute function app_private.announce_reserved_bay();
revoke all on function app_private.announce_reserved_bay() from public, anon, authenticated;

create or replace function public.slot_window_available(
  p_slot_id uuid, p_arrival timestamptz, p_departure timestamptz
)
returns boolean
language plpgsql stable security definer set search_path = ''
as $$
declare
  v_slot public.parking_slots%rowtype;
begin
  if auth.uid() is null or not app_private.is_active(auth.uid()) then
    raise exception 'UNAUTHENTICATED' using errcode = '42501';
  end if;
  if p_arrival is null or p_departure is null or p_departure <= p_arrival
    or p_arrival < now() - interval '60 seconds' then return false; end if;
  select * into v_slot from public.parking_slots where id = p_slot_id;
  if not found or v_slot.operational_availability <> 'available' then return false; end if;
  if p_arrival <= now() + interval '15 minutes' and (
    v_slot.physical_occupancy = 'occupied' or exists (
      select 1 from public.parking_sessions s where s.slot_id = p_slot_id and s.phase <> 'completed'
    )
  ) then return false; end if;
  return not exists (
    select 1 from public.bookings b
    where b.slot_id = p_slot_id and b.status in ('confirmed', 'checked_in')
      and tstzrange(b.scheduled_arrival_at,
        case when b.status = 'checked_in' then greatest(b.blocked_until, now()) else b.blocked_until end,
        '[)') && tstzrange(p_arrival, p_departure, '[)')
  );
end;
$$;

-- Preserve the raw sensor API shape for diagnostics and offline events, but do
-- not let an unassociated reading change a bay with a live reservation.
alter function public.process_sensor_event(text, text, text, uuid, text, timestamptz, bigint, integer, jsonb)
  set schema app_private;
revoke all on function app_private.process_sensor_event(text, text, text, uuid, text, timestamptz, bigint, integer, jsonb)
  from public, anon, authenticated;

create function public.process_sensor_event(
  p_event_id text, p_event_type text, p_source text, p_facility_id uuid,
  p_device_id text, p_timestamp timestamptz, p_sequence bigint,
  p_schema_version integer, p_payload jsonb
)
returns jsonb
language plpgsql security definer set search_path = ''
as $$
declare
  v_slot_id uuid;
begin
  if auth.uid() is null or not app_private.can_operate(auth.uid(), p_facility_id) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  select s.id into v_slot_id
  from public.parking_slots s join public.virtual_sensors vs on vs.slot_id = s.id
  where vs.device_id = p_device_id and vs.facility_id = p_facility_id
    and s.facility_id = p_facility_id
  for update of s;
  if not found then
    raise exception 'UNKNOWN_SENSOR' using errcode = 'P0002';
  end if;
  if p_event_type is distinct from 'heartbeat' and exists (
    select 1 from public.bookings b where b.slot_id = v_slot_id
      and (b.status = 'checked_in' or (b.status = 'confirmed' and b.hold_deadline > now()))
  ) then
    raise exception 'BOOKED_BAY_PROTECTED' using errcode = 'P0001';
  end if;
  return app_private.process_sensor_event(p_event_id, p_event_type, p_source,
    p_facility_id, p_device_id, p_timestamp, p_sequence, p_schema_version, p_payload);
end;
$$;
revoke all on function public.process_sensor_event(text, text, text, uuid, text, timestamptz, bigint, integer, jsonb)
  from public, anon, authenticated;
grant execute on function public.process_sensor_event(text, text, text, uuid, text, timestamptz, bigint, integer, jsonb)
  to authenticated;

create or replace function public.confirm_vehicle_parked(p_session_id uuid)
returns jsonb
language plpgsql security definer set search_path = ''
as $$
declare
  v_session public.parking_sessions%rowtype;
  v_occupancy text;
begin
  select * into v_session from public.parking_sessions where id = p_session_id for update;
  if not found then raise exception 'SESSION_NOT_FOUND' using errcode = 'P0002'; end if;
  if auth.uid() is null or not app_private.can_operate(auth.uid(), v_session.facility_id) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  if v_session.phase = 'parked' then
    return jsonb_build_object('sessionId', v_session.id, 'phase', 'parked', 'idempotent', true);
  end if;
  if v_session.phase <> 'arriving' then raise exception 'INVALID_PHASE' using errcode = 'P0001'; end if;
  select physical_occupancy into v_occupancy from public.parking_slots where id = v_session.slot_id for update;
  if v_occupancy is distinct from 'occupied' then
    raise exception 'SENSOR_CONFIRMS_PARKING' using errcode = 'P0001';
  end if;
  update public.parking_sessions set phase = 'parked', parked_at = now() where id = v_session.id;
  return jsonb_build_object('sessionId', v_session.id, 'phase', 'parked', 'idempotent', false);
end;
$$;

-- Serialize repeated/multi-client requests on the session and slot. The
-- readings, occupancy, visit phase, and any receipt commit or roll back together.
create function public.staff_commit_yard_transition(p_session_id uuid, p_transition text)
returns jsonb
language plpgsql security definer set search_path = ''
as $$
declare
  v_session public.parking_sessions%rowtype;
  v_sensor public.virtual_sensors%rowtype;
  v_occupancy text;
  v_reading text;
  v_result jsonb;
  v_base bigint;
  v_time timestamptz := clock_timestamp();
begin
  if p_transition is null or p_transition not in ('park', 'exit') then
    raise exception 'INVALID_INPUT' using errcode = '22023';
  end if;
  select * into v_session from public.parking_sessions where id = p_session_id for update;
  if not found then raise exception 'SESSION_NOT_FOUND' using errcode = 'P0002'; end if;
  if auth.uid() is null or not app_private.can_operate(auth.uid(), v_session.facility_id) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  if p_transition = 'park' and v_session.parked_at is not null then
    return jsonb_build_object('sessionId', v_session.id, 'phase', v_session.phase, 'idempotent', true);
  elsif p_transition = 'exit' and v_session.phase = 'completed' then
    return public.complete_parking_session(v_session.id);
  end if;
  if (p_transition = 'park' and v_session.phase <> 'arriving') or
     (p_transition = 'exit' and v_session.phase <> 'exiting') or not exists (
    select 1 from public.bookings b where b.id = v_session.booking_id and b.status = 'checked_in'
      and b.slot_id = v_session.slot_id and b.facility_id = v_session.facility_id
  ) then
    raise exception 'INVALID_PHASE' using errcode = 'P0001';
  end if;
  select physical_occupancy into v_occupancy
  from public.parking_slots where id = v_session.slot_id for update;
  select * into v_sensor from public.virtual_sensors
  where slot_id = v_session.slot_id and facility_id = v_session.facility_id for update;
  if not found then raise exception 'UNKNOWN_SENSOR' using errcode = 'P0002'; end if;
  if v_sensor.health_status in ('fault', 'offline') then
    raise exception 'YARD_SENSOR_UNAVAILABLE' using errcode = 'P0001';
  end if;
  v_reading := case p_transition when 'park' then 'occupied' else 'empty' end;
  v_base := greatest(v_sensor.last_sequence, floor(extract(epoch from v_time) * 1000000)::bigint);
  -- Use the canonical bay as baseline if older non-atomic writes left the
  -- sensor and slot disagreeing. The next three reads reconcile both.
  update public.virtual_sensors
  set confirmed_occupancy = v_occupancy, pending_occupancy = null, pending_count = 0
  where id = v_sensor.id;
  for i in 1..3 loop
    v_result := app_private.process_sensor_event(gen_random_uuid()::text, 'reading',
      'operator-yard', v_session.facility_id, v_sensor.device_id, v_time, v_base + i, 1,
      jsonb_build_object('occupancy', v_reading, 'sessionId', v_session.id));
  end loop;
  if (v_result ->> 'confirmedOccupancy') is distinct from v_reading then
    raise exception 'YARD_SENSOR_UNAVAILABLE' using errcode = 'P0001';
  end if;
  if p_transition = 'park' then return public.confirm_vehicle_parked(v_session.id); end if;
  return public.complete_parking_session(v_session.id);
end;
$$;
revoke all on function public.staff_commit_yard_transition(uuid, text) from public, anon, authenticated;
grant execute on function public.staff_commit_yard_transition(uuid, text) to authenticated;

-- Existing fixture preparation calls this before creating the next batch.
-- Clear only active fixture bays; a completed fixture's former bay may now
-- belong to a customer or have newer diagnostic readings.
create or replace function public.staff_clear_gate_fixture()
returns void
language plpgsql security definer set search_path = ''
as $$
declare
  v_facility uuid;
  v_holder uuid;
  v_ids uuid[];
  v_bays uuid[];
begin
  select id into v_facility from public.facilities where name = 'SmartPark Central' limit 1;
  if auth.uid() is null or v_facility is null or not app_private.can_operate(auth.uid(), v_facility) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  perform pg_advisory_xact_lock(hashtextextended('smartpark:gate-fixture:' || v_facility::text, 0));
  select id into v_holder from public.profiles
  where lower(email) = 'smartpark.walkin.fyp@gmail.com' limit 1;
  select coalesce(array_agg(id), '{}') into v_ids
  from public.bookings where facility_id = v_facility and is_test;

  perform 1 from public.parking_sessions
  where booking_id = any (v_ids) order by id for update;
  select coalesce(array_agg(slot_id), '{}') into v_bays
  from public.parking_sessions where booking_id = any(v_ids) and phase <> 'completed';

  update public.parking_slots set physical_occupancy = 'empty'
  where id = any(v_bays) and physical_occupancy <> 'empty';
  update public.virtual_sensors
  set confirmed_occupancy = 'empty', pending_occupancy = null, pending_count = 0
  where slot_id = any(v_bays);

  delete from public.receipts where payment_id in (select id from public.payments where booking_id = any(v_ids));
  delete from public.payments where booking_id = any(v_ids);
  delete from public.wallet_transactions where booking_id = any(v_ids);
  delete from public.notifications where related_id = any(v_ids);
  delete from public.gate_events where booking_id = any(v_ids);
  delete from public.parking_sessions where booking_id = any(v_ids);
  delete from public.parking_tickets where booking_id = any(v_ids);
  delete from public.bookings where id = any(v_ids);
  delete from public.simulation_events where event_kind = 'gate_fixture' and facility_id = v_facility;
  perform app_private.forget_test_slot_history(v_facility);
  if v_holder is not null then
    delete from public.vehicles v where v.user_id = v_holder
      and v.registration_number ~ '^FIX-[0-9]{2}$'
      and not exists (select 1 from public.bookings b where b.vehicle_id = v.id);
  end if;
  insert into public.audit_logs (actor_id, action, entity, entity_id)
  values (auth.uid(), 'gate_fixture_cleared', 'facilities', v_facility);
end;
$$;

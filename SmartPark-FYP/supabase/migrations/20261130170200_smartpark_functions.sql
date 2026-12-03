create or replace function app_private.quote_minor(
  p_facility uuid,
  p_vehicle_type text,
  p_arrival timestamptz,
  p_departure timestamptz
)
returns integer
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  rule public.pricing_rules%rowtype;
  hours integer;
  amount integer;
  local_arrival time;
begin
  select * into rule
  from public.pricing_rules
  where facility_id = p_facility
    and vehicle_class = case when p_vehicle_type = 'ev' then 'car' else p_vehicle_type end
    and effective_from <= p_arrival
  order by effective_from desc
  limit 1;
  if not found then
    raise exception 'PRICING_UNAVAILABLE' using errcode = 'P0001';
  end if;
  hours := greatest(1, ceil(extract(epoch from (p_departure - p_arrival)) / 3600.0)::integer);
  amount := rule.first_hour_minor + greatest(hours - 1, 0) * rule.next_hour_minor;
  local_arrival := (p_arrival at time zone 'Asia/Karachi')::time;
  if rule.peak_start is not null and rule.peak_end is not null
     and local_arrival >= rule.peak_start and local_arrival < rule.peak_end then
    amount := (amount * rule.peak_multiplier_bps) / 10000;
  end if;
  return greatest(amount, rule.minimum_fee_minor);
end;
$$;

revoke all on function app_private.quote_minor(uuid, text, timestamptz, timestamptz) from public;

create or replace function public.quote_booking(
  p_slot_id uuid,
  p_vehicle_id uuid,
  p_arrival timestamptz,
  p_departure timestamptz
)
returns integer
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_type text;
  v_facility uuid;
begin
  if auth.uid() is null then
    raise exception 'UNAUTHENTICATED' using errcode = '42501';
  end if;
  select vehicle_type into v_type
  from public.vehicles
  where id = p_vehicle_id and user_id = auth.uid() and archived_at is null;
  if not found then
    raise exception 'VEHICLE_NOT_FOUND' using errcode = 'P0002';
  end if;
  select facility_id into v_facility from public.parking_slots where id = p_slot_id;
  if not found then
    raise exception 'SLOT_NOT_FOUND' using errcode = 'P0002';
  end if;
  return app_private.quote_minor(v_facility, v_type, p_arrival, p_departure);
end;
$$;

create or replace function public.create_booking(
  p_slot_id uuid,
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
  v_slot public.parking_slots%rowtype;
  v_booking_id uuid := gen_random_uuid();
  v_token text := encode(extensions.gen_random_bytes(32), 'hex');
  v_amount integer;
  v_rule uuid;
begin
  if v_user is null or not app_private.is_active(v_user) then
    raise exception 'UNAUTHENTICATED' using errcode = '42501';
  end if;
  if p_departure <= p_arrival or p_arrival < now() - interval '60 seconds' then
    raise exception 'INVALID_WINDOW' using errcode = '22023';
  end if;
  select * into v_vehicle
  from public.vehicles
  where id = p_vehicle_id and user_id = v_user and archived_at is null;
  if not found then
    raise exception 'VEHICLE_NOT_FOUND' using errcode = 'P0002';
  end if;
  select * into v_slot from public.parking_slots where id = p_slot_id for update;
  if not found then
    raise exception 'SLOT_NOT_FOUND' using errcode = 'P0002';
  end if;
  if v_slot.operational_availability <> 'available' then
    raise exception 'SLOT_UNAVAILABLE' using errcode = 'P0001';
  end if;
  if (v_slot.slot_type = 'motorcycle' and v_vehicle.vehicle_type <> 'motorcycle')
     or (v_slot.slot_type = 'ev' and v_vehicle.vehicle_type <> 'ev')
     or (v_slot.slot_type = 'car' and v_vehicle.vehicle_type not in ('car', 'ev')) then
    raise exception 'INCOMPATIBLE_VEHICLE' using errcode = 'P0001';
  end if;
  if exists (
    select 1 from public.bookings b
    where b.slot_id = p_slot_id
      and b.status = 'checked_in'
      and tstzrange(b.scheduled_arrival_at, greatest(b.blocked_until, now()), '[)')
          && tstzrange(p_arrival, p_departure, '[)')
  ) then
    raise exception 'SLOT_OCCUPIED' using errcode = 'P0001';
  end if;
  v_amount := app_private.quote_minor(v_slot.facility_id, v_vehicle.vehicle_type, p_arrival, p_departure);
  select id into v_rule
  from public.pricing_rules
  where facility_id = v_slot.facility_id
    and vehicle_class = case when v_vehicle.vehicle_type = 'ev' then 'car' else v_vehicle.vehicle_type end
  order by effective_from desc
  limit 1;
  insert into public.bookings (
    id, user_id, facility_id, slot_id, vehicle_id, status,
    scheduled_arrival_at, scheduled_departure_at, blocked_until, hold_deadline,
    reference_code, pricing_rule_id, estimated_amount_minor
  ) values (
    v_booking_id, v_user, v_slot.facility_id, p_slot_id, p_vehicle_id, 'confirmed',
    p_arrival, p_departure, p_departure, p_arrival + interval '15 minutes',
    'SP-' || upper(substr(replace(v_booking_id::text, '-', ''), 1, 8)),
    v_rule, v_amount
  );
  insert into public.parking_tickets (booking_id, token_hash)
  values (v_booking_id, encode(extensions.digest(v_token, 'sha256'), 'hex'));
  insert into public.notifications (user_id, kind, title, body, related_id)
  values (v_user, 'booking_confirmed', 'Reservation confirmed', 'Your parking reservation is confirmed.', v_booking_id);
  return jsonb_build_object(
    'bookingId', v_booking_id,
    'referenceCode', (select reference_code from public.bookings where id = v_booking_id),
    'ticketToken', v_token,
    'estimatedAmountMinor', v_amount,
    'holdDeadline', p_arrival + interval '15 minutes'
  );
exception
  when exclusion_violation then
    raise exception 'BOOKING_CONFLICT' using errcode = 'P0001';
end;
$$;

create or replace function public.cancel_booking(p_booking_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_row public.bookings%rowtype;
begin
  if auth.uid() is null then
    raise exception 'UNAUTHENTICATED' using errcode = '42501';
  end if;
  select * into v_row from public.bookings where id = p_booking_id and user_id = auth.uid() for update;
  if not found then
    raise exception 'BOOKING_NOT_FOUND' using errcode = 'P0002';
  end if;
  if v_row.status <> 'confirmed' then
    raise exception 'BOOKING_NOT_CANCELLABLE' using errcode = 'P0001';
  end if;
  update public.bookings set status = 'cancelled' where id = p_booking_id;
  return jsonb_build_object('bookingId', p_booking_id, 'status', 'cancelled');
end;
$$;

create or replace function public.expire_no_shows()
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  v_count integer;
begin
  update public.bookings
  set status = 'expired'
  where status = 'confirmed' and hold_deadline <= now();
  get diagnostics v_count = row_count;
  return v_count;
end;
$$;

create or replace function public.process_sensor_event(
  p_event_id text,
  p_event_type text,
  p_source text,
  p_facility_id uuid,
  p_device_id text,
  p_timestamp timestamptz,
  p_sequence bigint,
  p_schema_version integer,
  p_payload jsonb
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_sensor public.virtual_sensors%rowtype;
  v_reading text;
  v_count integer;
  v_changed boolean := false;
  v_confirmed text;
begin
  if auth.uid() is null or not app_private.can_operate(auth.uid(), p_facility_id) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  if p_event_id is null or length(p_event_id) = 0 or p_event_type is null or p_source is null
     or p_facility_id is null or p_device_id is null or p_timestamp is null
     or p_sequence is null or p_schema_version is null or p_payload is null
     or jsonb_typeof(p_payload) <> 'object' then
    raise exception 'INVALID_ENVELOPE' using errcode = '22023';
  end if;
  if exists (select 1 from public.sensor_events where event_id = p_event_id) then
    raise exception 'DUPLICATE_EVENT' using errcode = '23505';
  end if;
  select * into v_sensor from public.virtual_sensors where device_id = p_device_id for update;
  if not found or v_sensor.facility_id <> p_facility_id then
    raise exception 'UNKNOWN_SENSOR' using errcode = '42501';
  end if;
  insert into public.sensor_events (
    event_id, event_type, source, facility_id, device_id, occurred_at, sequence, schema_version, payload
  ) values (
    p_event_id, p_event_type, p_source, p_facility_id, p_device_id, p_timestamp, p_sequence, p_schema_version, p_payload
  );
  if p_sequence <= v_sensor.last_sequence then
    delete from public.sensor_events where event_id = p_event_id;
    raise exception 'OUT_OF_ORDER' using errcode = '40001';
  end if;
  if p_event_type = 'heartbeat' then
    update public.virtual_sensors
    set health_status = 'healthy', last_heartbeat_at = p_timestamp, last_sequence = p_sequence
    where id = v_sensor.id;
    return jsonb_build_object(
      'confirmedOccupancy', v_sensor.confirmed_occupancy,
      'pendingCount', v_sensor.pending_count,
      'changed', false
    );
  end if;
  v_reading := p_payload ->> 'occupancy';
  if v_reading not in ('empty', 'occupied') then
    delete from public.sensor_events where event_id = p_event_id;
    raise exception 'INVALID_READING' using errcode = '22023';
  end if;
  if v_sensor.health_status in ('fault', 'offline') and v_reading = 'empty' then
    update public.virtual_sensors
    set last_raw_reading = v_reading, last_reading_at = p_timestamp, last_sequence = p_sequence,
        pending_occupancy = null, pending_count = 0
    where id = v_sensor.id;
    return jsonb_build_object('confirmedOccupancy', v_sensor.confirmed_occupancy, 'pendingCount', 0, 'changed', false);
  end if;
  if v_reading = v_sensor.confirmed_occupancy then
    update public.virtual_sensors
    set last_raw_reading = v_reading, last_reading_at = p_timestamp, last_sequence = p_sequence,
        pending_occupancy = null, pending_count = 0
    where id = v_sensor.id;
    return jsonb_build_object('confirmedOccupancy', v_sensor.confirmed_occupancy, 'pendingCount', 0, 'changed', false);
  end if;
  if v_sensor.pending_occupancy is not distinct from v_reading then
    v_count := v_sensor.pending_count + 1;
  else
    v_count := 1;
  end if;
  v_confirmed := v_sensor.confirmed_occupancy;
  if v_count >= 3 then
    v_confirmed := v_reading;
    v_count := 0;
    v_changed := true;
    update public.parking_slots set physical_occupancy = v_reading where id = v_sensor.slot_id;
    update public.virtual_sensors
    set confirmed_occupancy = v_reading, pending_occupancy = null, pending_count = 0,
        last_raw_reading = v_reading, last_reading_at = p_timestamp, last_sequence = p_sequence
    where id = v_sensor.id;
  else
    update public.virtual_sensors
    set pending_occupancy = v_reading, pending_count = v_count,
        last_raw_reading = v_reading, last_reading_at = p_timestamp, last_sequence = p_sequence
    where id = v_sensor.id;
  end if;
  return jsonb_build_object('confirmedOccupancy', v_confirmed, 'pendingCount', v_count, 'changed', v_changed);
end;
$$;

create or replace function public.add_demo_funds(p_amount_minor integer, p_idempotency_key text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user uuid := auth.uid();
  v_existing uuid;
begin
  if v_user is null or not app_private.is_active(v_user) then
    raise exception 'UNAUTHENTICATED' using errcode = '42501';
  end if;
  if p_amount_minor is null or p_amount_minor <= 0 or p_amount_minor > 10000000 or p_idempotency_key is null then
    raise exception 'INVALID_AMOUNT' using errcode = '22023';
  end if;
  select id into v_existing from public.wallet_transactions where idempotency_key = p_idempotency_key;
  if found then
    return jsonb_build_object('idempotent', true, 'transactionId', v_existing);
  end if;
  insert into public.wallet_transactions (wallet_user_id, amount_minor, direction, kind, idempotency_key)
  values (v_user, p_amount_minor, 'credit', 'demo_topup', p_idempotency_key);
  update public.wallets set balance_minor = balance_minor + p_amount_minor where user_id = v_user;
  return jsonb_build_object(
    'idempotent', false,
    'balanceMinor', (select balance_minor from public.wallets where user_id = v_user)
  );
end;
$$;

create or replace function public.authorize_entry(p_token text)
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
  if p_token is null or length(p_token) < 16 then
    raise exception 'INVALID_TICKET' using errcode = 'P0001';
  end if;
  v_hash := encode(extensions.digest(p_token, 'sha256'), 'hex');
  select * into v_ticket from public.parking_tickets where token_hash = v_hash for update;
  if not found then
    raise exception 'INVALID_TICKET' using errcode = 'P0001';
  end if;
  select * into v_booking from public.bookings where id = v_ticket.booking_id for update;
  if auth.uid() is null or not app_private.can_operate(auth.uid(), v_booking.facility_id) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  if v_ticket.entry_used_at is not null then
    raise exception 'DUPLICATE_USE' using errcode = 'P0001';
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
  return jsonb_build_object('authorized', true, 'sessionId', v_session_id, 'slotId', v_booking.slot_id);
end;
$$;

revoke all on function public.quote_booking(uuid, uuid, timestamptz, timestamptz) from public;
revoke all on function public.create_booking(uuid, uuid, timestamptz, timestamptz) from public;
revoke all on function public.cancel_booking(uuid) from public;
revoke all on function public.expire_no_shows() from public;
revoke all on function public.process_sensor_event(text, text, text, uuid, text, timestamptz, bigint, integer, jsonb) from public;
revoke all on function public.add_demo_funds(integer, text) from public;
revoke all on function public.authorize_entry(text) from public;

grant execute on function public.quote_booking(uuid, uuid, timestamptz, timestamptz) to authenticated;
grant execute on function public.create_booking(uuid, uuid, timestamptz, timestamptz) to authenticated;
grant execute on function public.cancel_booking(uuid) to authenticated;
grant execute on function public.add_demo_funds(integer, text) to authenticated;
grant execute on function public.process_sensor_event(text, text, text, uuid, text, timestamptz, bigint, integer, jsonb) to authenticated;
grant execute on function public.authorize_entry(text) to authenticated;

create or replace function app_private.prevent_active_vehicle_delete()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if exists (
    select 1 from public.bookings
    where vehicle_id = old.id and status in ('confirmed', 'checked_in')
  ) then
    raise exception 'VEHICLE_IN_USE' using errcode = 'P0001';
  end if;
  return old;
end;
$$;

create trigger vehicles_block_active_delete
  before delete on public.vehicles
  for each row execute function app_private.prevent_active_vehicle_delete();

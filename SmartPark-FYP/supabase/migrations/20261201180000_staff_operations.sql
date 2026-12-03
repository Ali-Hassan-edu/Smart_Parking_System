-- Staff management operations. Additive only.
-- Active bookings and sessions keep their bay, facility, and frozen price.

alter table public.facilities
  add column if not exists status text not null default 'active'
  check (status in ('active', 'disabled'));

alter table public.pricing_rules
  add column if not exists enabled boolean not null default true;

alter table public.alerts
  add column if not exists severity text not null default 'info'
  check (severity in ('info', 'warning', 'critical'));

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
    and enabled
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

create or replace function app_private.price_breakdown(
  p_facility uuid,
  p_vehicle_type text,
  p_arrival timestamptz,
  p_departure timestamptz
)
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  rule public.pricing_rules%rowtype;
  hours integer;
  base integer;
  total integer;
  local_arrival time;
  peak boolean := false;
begin
  select * into rule
  from public.pricing_rules
  where facility_id = p_facility
    and vehicle_class = case when p_vehicle_type = 'ev' then 'car' else p_vehicle_type end
    and effective_from <= p_arrival
    and enabled
  order by effective_from desc
  limit 1;
  if not found then
    raise exception 'PRICING_UNAVAILABLE' using errcode = 'P0001';
  end if;
  hours := greatest(1, ceil(extract(epoch from (p_departure - p_arrival)) / 3600.0)::integer);
  base := rule.first_hour_minor + greatest(hours - 1, 0) * rule.next_hour_minor;
  total := base;
  local_arrival := (p_arrival at time zone 'Asia/Karachi')::time;
  if rule.peak_start is not null and rule.peak_end is not null
     and local_arrival >= rule.peak_start and local_arrival < rule.peak_end then
    peak := true;
    total := (base * rule.peak_multiplier_bps) / 10000;
  end if;
  total := greatest(total, rule.minimum_fee_minor);
  return jsonb_build_object(
    'hours', hours,
    'baseMinor', least(base, total),
    'surchargeMinor', greatest(total - base, 0),
    'totalMinor', total,
    'firstHourMinor', rule.first_hour_minor,
    'nextHourMinor', rule.next_hour_minor,
    'peakApplied', peak,
    'currency', rule.currency
  );
end;
$$;

revoke all on function app_private.price_breakdown(uuid, text, timestamptz, timestamptz) from public;

create or replace function app_private.reject_disabled_facility()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if (select status from public.facilities where id = new.facility_id) = 'disabled' then
    raise exception 'FACILITY_DISABLED' using errcode = 'P0001';
  end if;
  return new;
end;
$$;

drop trigger if exists bookings_reject_disabled_facility on public.bookings;
create trigger bookings_reject_disabled_facility
  before insert on public.bookings
  for each row execute function app_private.reject_disabled_facility();

create or replace function app_private.guard_slot_change()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if exists (
    select 1 from public.bookings b
    where b.slot_id = old.id and b.status in ('confirmed', 'checked_in')
  ) or exists (
    select 1 from public.parking_sessions s
    where s.slot_id = old.id and s.phase in ('arriving', 'parked', 'exiting')
  ) then
    if new.facility_id is distinct from old.facility_id
       or new.floor_id is distinct from old.floor_id
       or new.zone_id is distinct from old.zone_id
       or new.code is distinct from old.code
       or new.slot_type is distinct from old.slot_type
       or new.operational_availability is distinct from old.operational_availability then
      raise exception 'SLOT_IN_USE' using errcode = 'P0001';
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists parking_slots_guard_active on public.parking_slots;
create trigger parking_slots_guard_active
  before update on public.parking_slots
  for each row execute function app_private.guard_slot_change();

create or replace function app_private.guard_pricing_change()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if exists (
    select 1 from public.bookings b
    where b.pricing_rule_id = old.id and b.status in ('confirmed', 'checked_in')
  ) then
    if new.first_hour_minor is distinct from old.first_hour_minor
       or new.next_hour_minor is distinct from old.next_hour_minor
       or new.minimum_fee_minor is distinct from old.minimum_fee_minor
       or new.peak_multiplier_bps is distinct from old.peak_multiplier_bps
       or new.peak_start is distinct from old.peak_start
       or new.peak_end is distinct from old.peak_end
       or new.vehicle_class is distinct from old.vehicle_class
       or new.facility_id is distinct from old.facility_id then
      raise exception 'RULE_IN_USE' using errcode = 'P0001';
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists pricing_rules_guard_active on public.pricing_rules;
create trigger pricing_rules_guard_active
  before update on public.pricing_rules
  for each row execute function app_private.guard_pricing_change();

revoke all on function app_private.reject_disabled_facility() from public;
revoke all on function app_private.guard_slot_change() from public;
revoke all on function app_private.guard_pricing_change() from public;

create or replace function public.admin_save_facility(
  p_id uuid,
  p_name text,
  p_address text,
  p_timezone text,
  p_opens_at time,
  p_closes_at time,
  p_status text
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_id uuid := coalesce(p_id, gen_random_uuid());
begin
  if auth.uid() is null or not app_private.is_admin(auth.uid()) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  if p_name is null or length(trim(p_name)) = 0 or p_closes_at <= p_opens_at
     or p_status not in ('active', 'disabled') or p_timezone is null or length(trim(p_timezone)) = 0 then
    raise exception 'INVALID_INPUT' using errcode = '22023';
  end if;
  if p_status = 'disabled' and exists (
    select 1 from public.bookings
    where facility_id = v_id and status in ('confirmed', 'checked_in')
  ) then
    raise exception 'FACILITY_IN_USE' using errcode = 'P0001';
  end if;
  insert into public.facilities (id, name, address, timezone, opens_at, closes_at, status)
  values (v_id, trim(p_name), coalesce(p_address, ''), trim(p_timezone), p_opens_at, p_closes_at, p_status)
  on conflict (id) do update set
    name = excluded.name,
    address = excluded.address,
    timezone = excluded.timezone,
    opens_at = excluded.opens_at,
    closes_at = excluded.closes_at,
    status = excluded.status;
  insert into public.audit_logs (actor_id, action, entity, entity_id)
  values (auth.uid(), 'save_facility', 'facilities', v_id);
  return v_id;
end;
$$;

create or replace function public.admin_save_floor(
  p_id uuid,
  p_facility_id uuid,
  p_name text,
  p_level_index integer
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_id uuid := coalesce(p_id, gen_random_uuid());
begin
  if auth.uid() is null or not app_private.is_admin(auth.uid()) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  if p_facility_id is null or p_name is null or length(trim(p_name)) = 0 or p_level_index is null then
    raise exception 'INVALID_INPUT' using errcode = '22023';
  end if;
  insert into public.parking_floors (id, facility_id, name, level_index)
  values (v_id, p_facility_id, trim(p_name), p_level_index)
  on conflict (id) do update set
    facility_id = excluded.facility_id,
    name = excluded.name,
    level_index = excluded.level_index;
  insert into public.audit_logs (actor_id, action, entity, entity_id)
  values (auth.uid(), 'save_floor', 'parking_floors', v_id);
  return v_id;
end;
$$;

create or replace function public.admin_save_zone(
  p_id uuid,
  p_facility_id uuid,
  p_floor_id uuid,
  p_code text,
  p_name text,
  p_vehicle_class text
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_id uuid := coalesce(p_id, gen_random_uuid());
  v_floor_facility uuid;
begin
  if auth.uid() is null or not app_private.is_admin(auth.uid()) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  if p_vehicle_class not in ('car', 'motorcycle', 'ev')
     or p_code is null or length(trim(p_code)) = 0
     or p_name is null or length(trim(p_name)) = 0 then
    raise exception 'INVALID_INPUT' using errcode = '22023';
  end if;
  select facility_id into v_floor_facility from public.parking_floors where id = p_floor_id;
  if v_floor_facility is null or v_floor_facility <> p_facility_id then
    raise exception 'INVALID_INPUT' using errcode = '22023';
  end if;
  insert into public.parking_zones (id, facility_id, floor_id, code, name, vehicle_class)
  values (v_id, p_facility_id, p_floor_id, upper(trim(p_code)), trim(p_name), p_vehicle_class)
  on conflict (id) do update set
    facility_id = excluded.facility_id,
    floor_id = excluded.floor_id,
    code = excluded.code,
    name = excluded.name,
    vehicle_class = excluded.vehicle_class;
  insert into public.audit_logs (actor_id, action, entity, entity_id)
  values (auth.uid(), 'save_zone', 'parking_zones', v_id);
  return v_id;
end;
$$;

create or replace function public.admin_save_slot(
  p_id uuid,
  p_facility_id uuid,
  p_floor_id uuid,
  p_zone_id uuid,
  p_code text,
  p_slot_type text,
  p_operational_availability text,
  p_width_cm integer,
  p_length_cm integer,
  p_geometry jsonb
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_id uuid := coalesce(p_id, gen_random_uuid());
  v_zone_floor uuid;
  v_zone_facility uuid;
begin
  if auth.uid() is null or not app_private.is_admin(auth.uid()) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  if p_slot_type not in ('car', 'motorcycle', 'ev')
     or p_operational_availability not in ('available', 'out_of_service')
     or p_code is null or length(trim(p_code)) = 0
     or p_width_cm is null or p_width_cm <= 0
     or p_length_cm is null or p_length_cm <= 0
     or p_geometry is null or jsonb_typeof(p_geometry) <> 'object' then
    raise exception 'INVALID_INPUT' using errcode = '22023';
  end if;
  select floor_id, facility_id into v_zone_floor, v_zone_facility
  from public.parking_zones where id = p_zone_id;
  if v_zone_facility is null or v_zone_facility <> p_facility_id or v_zone_floor <> p_floor_id then
    raise exception 'INVALID_INPUT' using errcode = '22023';
  end if;
  insert into public.parking_slots (
    id, facility_id, floor_id, zone_id, code, slot_type,
    operational_availability, width_cm, length_cm, geometry
  ) values (
    v_id, p_facility_id, p_floor_id, p_zone_id, upper(trim(p_code)), p_slot_type,
    p_operational_availability, p_width_cm, p_length_cm, p_geometry
  )
  on conflict (id) do update set
    facility_id = excluded.facility_id,
    floor_id = excluded.floor_id,
    zone_id = excluded.zone_id,
    code = excluded.code,
    slot_type = excluded.slot_type,
    operational_availability = excluded.operational_availability,
    width_cm = excluded.width_cm,
    length_cm = excluded.length_cm,
    geometry = excluded.geometry;
  insert into public.audit_logs (actor_id, action, entity, entity_id)
  values (auth.uid(), 'save_slot', 'parking_slots', v_id);
  return v_id;
end;
$$;

create or replace function public.admin_save_gate(
  p_id uuid,
  p_facility_id uuid,
  p_code text,
  p_direction text,
  p_geometry jsonb
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_id uuid := coalesce(p_id, gen_random_uuid());
begin
  if auth.uid() is null or not app_private.is_admin(auth.uid()) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  if p_direction not in ('entry', 'exit') or p_code is null or length(trim(p_code)) = 0
     or p_geometry is null or jsonb_typeof(p_geometry) <> 'object' then
    raise exception 'INVALID_INPUT' using errcode = '22023';
  end if;
  insert into public.gates (id, facility_id, code, direction, geometry)
  values (v_id, p_facility_id, upper(trim(p_code)), p_direction, p_geometry)
  on conflict (id) do update set
    code = excluded.code,
    direction = excluded.direction,
    geometry = excluded.geometry;
  insert into public.audit_logs (actor_id, action, entity, entity_id)
  values (auth.uid(), 'save_gate', 'gates', v_id);
  return v_id;
end;
$$;

create or replace function public.admin_assign_sensor(
  p_slot_id uuid,
  p_device_id text
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_slot public.parking_slots%rowtype;
  v_id uuid;
begin
  if auth.uid() is null or not app_private.is_admin(auth.uid()) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  if p_device_id is null or length(trim(p_device_id)) = 0 then
    raise exception 'INVALID_INPUT' using errcode = '22023';
  end if;
  select * into v_slot from public.parking_slots where id = p_slot_id;
  if not found then
    raise exception 'SLOT_NOT_FOUND' using errcode = 'P0002';
  end if;
  if exists (
    select 1 from public.parking_sessions
    where slot_id = p_slot_id and phase in ('arriving', 'parked', 'exiting')
  ) then
    raise exception 'SLOT_IN_USE' using errcode = 'P0001';
  end if;
  insert into public.virtual_sensors (facility_id, slot_id, device_id)
  values (v_slot.facility_id, p_slot_id, trim(p_device_id))
  on conflict (slot_id) do update set device_id = excluded.device_id
  returning id into v_id;
  insert into public.audit_logs (actor_id, action, entity, entity_id)
  values (auth.uid(), 'assign_sensor', 'virtual_sensors', v_id);
  return v_id;
end;
$$;

create or replace function public.admin_save_pricing_rule(
  p_id uuid,
  p_facility_id uuid,
  p_vehicle_class text,
  p_first_hour_minor integer,
  p_next_hour_minor integer,
  p_minimum_fee_minor integer,
  p_peak_start time,
  p_peak_end time,
  p_peak_multiplier_bps integer,
  p_effective_from timestamptz,
  p_enabled boolean
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_id uuid := coalesce(p_id, gen_random_uuid());
begin
  if auth.uid() is null or not app_private.is_admin(auth.uid()) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  if p_vehicle_class not in ('car', 'motorcycle', 'ev')
     or p_first_hour_minor is null or p_first_hour_minor < 0
     or p_next_hour_minor is null or p_next_hour_minor < 0
     or p_minimum_fee_minor is null or p_minimum_fee_minor < 0
     or p_peak_multiplier_bps is null or p_peak_multiplier_bps < 10000
     or p_effective_from is null or p_enabled is null then
    raise exception 'INVALID_INPUT' using errcode = '22023';
  end if;
  insert into public.pricing_rules (
    id, facility_id, vehicle_class, first_hour_minor, next_hour_minor,
    minimum_fee_minor, peak_start, peak_end, peak_multiplier_bps, effective_from, enabled
  ) values (
    v_id, p_facility_id, p_vehicle_class, p_first_hour_minor, p_next_hour_minor,
    p_minimum_fee_minor, p_peak_start, p_peak_end, p_peak_multiplier_bps, p_effective_from, p_enabled
  )
  on conflict (id) do update set
    vehicle_class = excluded.vehicle_class,
    first_hour_minor = excluded.first_hour_minor,
    next_hour_minor = excluded.next_hour_minor,
    minimum_fee_minor = excluded.minimum_fee_minor,
    peak_start = excluded.peak_start,
    peak_end = excluded.peak_end,
    peak_multiplier_bps = excluded.peak_multiplier_bps,
    effective_from = excluded.effective_from,
    enabled = excluded.enabled;
  insert into public.audit_logs (actor_id, action, entity, entity_id)
  values (auth.uid(), 'save_pricing_rule', 'pricing_rules', v_id);
  return v_id;
end;
$$;

create or replace function public.admin_set_profile(
  p_user_id uuid,
  p_role text,
  p_status text
)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if auth.uid() is null or not app_private.is_admin(auth.uid()) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  if p_role not in ('driver', 'operator', 'administrator') or p_status not in ('active', 'blocked') then
    raise exception 'INVALID_ROLE' using errcode = '22023';
  end if;
  if p_user_id = auth.uid() and p_role <> 'administrator' then
    raise exception 'SELF_ROLE' using errcode = 'P0001';
  end if;
  update public.profiles set role = p_role, status = p_status where id = p_user_id;
  if not found then
    raise exception 'BOOKING_NOT_FOUND' using errcode = 'P0002';
  end if;
  insert into public.audit_logs (actor_id, action, entity, entity_id)
  values (auth.uid(), 'set_profile', 'profiles', p_user_id);
end;
$$;

create or replace function public.admin_assign_operator(
  p_user_id uuid,
  p_facility_id uuid,
  p_grant boolean
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_role text;
begin
  if auth.uid() is null or not app_private.is_admin(auth.uid()) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  select role into v_role from public.profiles where id = p_user_id;
  if v_role is null or v_role <> 'operator' then
    raise exception 'INVALID_ROLE' using errcode = '22023';
  end if;
  if p_grant then
    insert into public.user_facility_access (user_id, facility_id)
    values (p_user_id, p_facility_id)
    on conflict do nothing;
  else
    delete from public.user_facility_access
    where user_id = p_user_id and facility_id = p_facility_id;
  end if;
  insert into public.audit_logs (actor_id, action, entity, entity_id)
  values (auth.uid(), case when p_grant then 'grant_facility' else 'revoke_facility' end, 'user_facility_access', p_user_id);
end;
$$;

create or replace function public.staff_cancel_booking(p_booking_id uuid)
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
  select * into v_row from public.bookings where id = p_booking_id for update;
  if not found then
    raise exception 'BOOKING_NOT_FOUND' using errcode = 'P0002';
  end if;
  if not (app_private.is_admin(auth.uid()) or app_private.can_operate(auth.uid(), v_row.facility_id)) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  if v_row.status <> 'confirmed' then
    raise exception 'BOOKING_NOT_CANCELLABLE' using errcode = 'P0001';
  end if;
  update public.bookings set status = 'cancelled' where id = p_booking_id;
  insert into public.audit_logs (actor_id, action, entity, entity_id)
  values (auth.uid(), 'cancel_booking', 'bookings', p_booking_id);
  return jsonb_build_object('bookingId', p_booking_id, 'status', 'cancelled');
end;
$$;

create or replace function public.staff_update_alert(
  p_alert_id uuid,
  p_status text
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_facility uuid;
begin
  if p_status not in ('acknowledged', 'resolved') then
    raise exception 'INVALID_INPUT' using errcode = '22023';
  end if;
  select facility_id into v_facility from public.alerts where id = p_alert_id;
  if v_facility is null then
    raise exception 'BOOKING_NOT_FOUND' using errcode = 'P0002';
  end if;
  if auth.uid() is null or not app_private.can_operate(auth.uid(), v_facility) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  update public.alerts
  set status = p_status,
      resolved_at = case when p_status = 'resolved' then now() else resolved_at end
  where id = p_alert_id;
end;
$$;

create or replace function public.staff_recalibrate_sensor(p_sensor_id uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_sensor public.virtual_sensors%rowtype;
begin
  select * into v_sensor from public.virtual_sensors where id = p_sensor_id for update;
  if not found then
    raise exception 'UNKNOWN_SENSOR' using errcode = 'P0002';
  end if;
  if auth.uid() is null or not app_private.can_operate(auth.uid(), v_sensor.facility_id) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  update public.virtual_sensors
  set pending_occupancy = null,
      pending_count = 0,
      health_status = case when health_status = 'offline' then 'offline' else 'healthy' end
  where id = p_sensor_id;
  insert into public.sensor_health_events (sensor_id, facility_id, health_status, note)
  values (p_sensor_id, v_sensor.facility_id, 'healthy', 'recalibrated');
end;
$$;

create or replace function public.register_walk_in(
  p_slot_id uuid,
  p_plate text,
  p_arrival timestamptz,
  p_departure timestamptz
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_slot public.parking_slots%rowtype;
  v_vehicle public.vehicles%rowtype;
  v_count integer;
  v_booking_id uuid := gen_random_uuid();
  v_token text := encode(extensions.gen_random_bytes(32), 'hex');
  v_amount integer;
  v_rule uuid;
begin
  if p_departure <= p_arrival or p_arrival < now() - interval '60 seconds' then
    raise exception 'INVALID_WINDOW' using errcode = '22023';
  end if;
  if p_plate is null or length(trim(p_plate)) = 0 then
    raise exception 'INVALID_INPUT' using errcode = '22023';
  end if;
  select * into v_slot from public.parking_slots where id = p_slot_id for update;
  if not found then
    raise exception 'SLOT_NOT_FOUND' using errcode = 'P0002';
  end if;
  if auth.uid() is null or not app_private.can_operate(auth.uid(), v_slot.facility_id) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  if (select status from public.facilities where id = v_slot.facility_id) = 'disabled' then
    raise exception 'FACILITY_DISABLED' using errcode = 'P0001';
  end if;
  if v_slot.operational_availability <> 'available' then
    raise exception 'SLOT_UNAVAILABLE' using errcode = 'P0001';
  end if;
  select count(*) into v_count
  from public.vehicles
  where archived_at is null and upper(registration_number) = upper(trim(p_plate));
  if v_count = 0 then
    raise exception 'VEHICLE_NOT_FOUND' using errcode = 'P0002';
  end if;
  if v_count > 1 then
    raise exception 'AMBIGUOUS_PLATE' using errcode = 'P0001';
  end if;
  select * into v_vehicle
  from public.vehicles
  where archived_at is null and upper(registration_number) = upper(trim(p_plate));
  if not app_private.is_active(v_vehicle.user_id) then
    raise exception 'ACCOUNT_BLOCKED' using errcode = 'P0001';
  end if;
  if (v_slot.slot_type = 'motorcycle' and v_vehicle.vehicle_type <> 'motorcycle')
     or (v_slot.slot_type = 'ev' and v_vehicle.vehicle_type <> 'ev')
     or (v_slot.slot_type = 'car' and v_vehicle.vehicle_type not in ('car', 'ev')) then
    raise exception 'INCOMPATIBLE_VEHICLE' using errcode = 'P0001';
  end if;
  v_amount := app_private.quote_minor(v_slot.facility_id, v_vehicle.vehicle_type, p_arrival, p_departure);
  select id into v_rule
  from public.pricing_rules
  where facility_id = v_slot.facility_id
    and vehicle_class = case when v_vehicle.vehicle_type = 'ev' then 'car' else v_vehicle.vehicle_type end
    and enabled
  order by effective_from desc
  limit 1;
  insert into public.bookings (
    id, user_id, facility_id, slot_id, vehicle_id, status,
    scheduled_arrival_at, scheduled_departure_at, blocked_until, hold_deadline,
    reference_code, pricing_rule_id, estimated_amount_minor
  ) values (
    v_booking_id, v_vehicle.user_id, v_slot.facility_id, p_slot_id, v_vehicle.id, 'confirmed',
    p_arrival, p_departure, p_departure, p_arrival + interval '15 minutes',
    'SP-' || upper(substr(replace(v_booking_id::text, '-', ''), 1, 8)),
    v_rule, v_amount
  );
  insert into public.parking_tickets (booking_id, token_hash)
  values (v_booking_id, encode(extensions.digest(v_token, 'sha256'), 'hex'));
  insert into public.notifications (user_id, kind, title, body, related_id)
  values (v_vehicle.user_id, 'booking_confirmed', 'Walk-in reservation', 'An operator registered this vehicle.', v_booking_id);
  insert into public.audit_logs (actor_id, action, entity, entity_id)
  values (auth.uid(), 'walk_in', 'bookings', v_booking_id);
  return jsonb_build_object(
    'bookingId', v_booking_id,
    'referenceCode', (select reference_code from public.bookings where id = v_booking_id),
    'ticketToken', v_token,
    'estimatedAmountMinor', v_amount
  );
exception
  when exclusion_violation then
    raise exception 'BOOKING_CONFLICT' using errcode = 'P0001';
end;
$$;

create or replace function public.admin_save_simulator_settings(
  p_facility_id uuid,
  p_heartbeat_seconds integer,
  p_stuck_hours integer
)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if auth.uid() is null or not app_private.is_admin(auth.uid()) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  if p_heartbeat_seconds is null or p_heartbeat_seconds < 5 or p_heartbeat_seconds > 3600
     or p_stuck_hours is null or p_stuck_hours < 1 or p_stuck_hours > 72 then
    raise exception 'INVALID_INPUT' using errcode = '22023';
  end if;
  insert into public.simulator_settings (facility_id, demo_heartbeat_seconds, stuck_threshold_hours)
  values (p_facility_id, p_heartbeat_seconds, p_stuck_hours)
  on conflict (facility_id) do update set
    demo_heartbeat_seconds = excluded.demo_heartbeat_seconds,
    stuck_threshold_hours = excluded.stuck_threshold_hours;
end;
$$;

create or replace function public.staff_operational_report(
  p_facility_id uuid,
  p_from timestamptz,
  p_to timestamptz
)
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_from timestamptz := coalesce(p_from, '-infinity'::timestamptz);
  v_to timestamptz := coalesce(p_to, 'infinity'::timestamptz);
begin
  if auth.uid() is null or not (
    app_private.is_admin(auth.uid()) or app_private.can_operate(auth.uid(), p_facility_id)
  ) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  return jsonb_build_object(
    'completedSessions', (
      select count(*) from public.parking_sessions
      where facility_id = p_facility_id and phase = 'completed'
        and started_at >= v_from and started_at < v_to
    ),
    'revenueMinor', (
      select coalesce(sum(p.amount_minor), 0)
      from public.payments p
      join public.parking_sessions s on s.id = p.session_id
      where s.facility_id = p_facility_id and p.status = 'paid'
        and p.created_at >= v_from and p.created_at < v_to
    ),
    'bookings', (
      select coalesce(jsonb_object_agg(status, total), '{}'::jsonb)
      from (
        select status, count(*) as total
        from public.bookings
        where facility_id = p_facility_id
          and created_at >= v_from and created_at < v_to
        group by status
      ) counts
    ),
    'averageDurationMinutes', (
      select coalesce(avg(extract(epoch from (ended_at - started_at)) / 60.0), 0)
      from public.parking_sessions
      where facility_id = p_facility_id and phase = 'completed' and ended_at is not null
        and started_at >= v_from and started_at < v_to
    ),
    'occupiedBays', (
      select count(*) from public.parking_slots
      where facility_id = p_facility_id and physical_occupancy = 'occupied'
    ),
    'totalBays', (select count(*) from public.parking_slots where facility_id = p_facility_id),
    'sensorHealth', (
      select coalesce(jsonb_object_agg(health_status, total), '{}'::jsonb)
      from (
        select health_status, count(*) as total
        from public.virtual_sensors
        where facility_id = p_facility_id
        group by health_status
      ) health
    ),
    'demonstrationSnapshots', (
      select count(*) from public.occupancy_snapshots
      where facility_id = p_facility_id and source = 'demonstration'
        and observed_at >= v_from and observed_at < v_to
    ),
    'observedSnapshots', (
      select count(*) from public.occupancy_snapshots
      where facility_id = p_facility_id and source <> 'demonstration'
        and observed_at >= v_from and observed_at < v_to
    )
  );
end;
$$;

revoke all on function public.admin_save_facility(uuid, text, text, text, time, time, text) from public;
revoke all on function public.admin_save_floor(uuid, uuid, text, integer) from public;
revoke all on function public.admin_save_zone(uuid, uuid, uuid, text, text, text) from public;
revoke all on function public.admin_save_slot(uuid, uuid, uuid, uuid, text, text, text, integer, integer, jsonb) from public;
revoke all on function public.admin_save_gate(uuid, uuid, text, text, jsonb) from public;
revoke all on function public.admin_assign_sensor(uuid, text) from public;
revoke all on function public.admin_save_pricing_rule(uuid, uuid, text, integer, integer, integer, time, time, integer, timestamptz, boolean) from public;
revoke all on function public.admin_set_profile(uuid, text, text) from public;
revoke all on function public.admin_assign_operator(uuid, uuid, boolean) from public;
revoke all on function public.staff_cancel_booking(uuid) from public;
revoke all on function public.staff_update_alert(uuid, text) from public;
revoke all on function public.staff_recalibrate_sensor(uuid) from public;
revoke all on function public.register_walk_in(uuid, text, timestamptz, timestamptz) from public;
revoke all on function public.admin_save_simulator_settings(uuid, integer, integer) from public;
revoke all on function public.staff_operational_report(uuid, timestamptz, timestamptz) from public;

grant execute on function public.admin_save_facility(uuid, text, text, text, time, time, text) to authenticated;
grant execute on function public.admin_save_floor(uuid, uuid, text, integer) to authenticated;
grant execute on function public.admin_save_zone(uuid, uuid, uuid, text, text, text) to authenticated;
grant execute on function public.admin_save_slot(uuid, uuid, uuid, uuid, text, text, text, integer, integer, jsonb) to authenticated;
grant execute on function public.admin_save_gate(uuid, uuid, text, text, jsonb) to authenticated;
grant execute on function public.admin_assign_sensor(uuid, text) to authenticated;
grant execute on function public.admin_save_pricing_rule(uuid, uuid, text, integer, integer, integer, time, time, integer, timestamptz, boolean) to authenticated;
grant execute on function public.admin_set_profile(uuid, text, text) to authenticated;
grant execute on function public.admin_assign_operator(uuid, uuid, boolean) to authenticated;
grant execute on function public.staff_cancel_booking(uuid) to authenticated;
grant execute on function public.staff_update_alert(uuid, text) to authenticated;
grant execute on function public.staff_recalibrate_sensor(uuid) to authenticated;
grant execute on function public.register_walk_in(uuid, text, timestamptz, timestamptz) to authenticated;
grant execute on function public.admin_save_simulator_settings(uuid, integer, integer) to authenticated;
grant execute on function public.staff_operational_report(uuid, timestamptz, timestamptz) to authenticated;

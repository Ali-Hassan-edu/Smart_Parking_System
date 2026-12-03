-- SmartPark relational schema. Sensitive writes go through RPC functions.
create extension if not exists btree_gist;
create extension if not exists pgcrypto;

create schema if not exists app_private;
revoke all on schema app_private from public;

create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

revoke all on function public.set_updated_at() from public;

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  email text not null,
  full_name text not null default '',
  role text not null default 'driver' check (role in ('driver', 'operator', 'administrator')),
  status text not null default 'active' check (status in ('active', 'blocked')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.user_facility_access (
  user_id uuid not null references public.profiles (id) on delete cascade,
  facility_id uuid not null,
  created_at timestamptz not null default now(),
  primary key (user_id, facility_id)
);

create table public.facilities (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  address text not null default '',
  timezone text not null default 'Asia/Karachi',
  opens_at time not null default '00:00',
  closes_at time not null default '23:59',
  hero_image_path text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.user_facility_access
  add constraint user_facility_access_facility_fkey
  foreign key (facility_id) references public.facilities (id) on delete cascade;

create table public.parking_floors (
  id uuid primary key default gen_random_uuid(),
  facility_id uuid not null references public.facilities (id) on delete cascade,
  name text not null,
  level_index integer not null default 0,
  unique (facility_id, name)
);

create table public.parking_zones (
  id uuid primary key default gen_random_uuid(),
  facility_id uuid not null references public.facilities (id) on delete cascade,
  floor_id uuid not null references public.parking_floors (id) on delete cascade,
  code text not null,
  name text not null,
  vehicle_class text not null check (vehicle_class in ('car', 'motorcycle', 'ev')),
  unique (facility_id, code)
);

create table public.parking_slots (
  id uuid primary key default gen_random_uuid(),
  facility_id uuid not null references public.facilities (id) on delete cascade,
  floor_id uuid not null references public.parking_floors (id) on delete cascade,
  zone_id uuid not null references public.parking_zones (id) on delete cascade,
  code text not null,
  slot_type text not null check (slot_type in ('car', 'motorcycle', 'ev')),
  physical_occupancy text not null default 'empty' check (physical_occupancy in ('empty', 'occupied')),
  operational_availability text not null default 'available' check (operational_availability in ('available', 'out_of_service')),
  geometry jsonb not null default '{}'::jsonb,
  width_cm integer not null default 250,
  length_cm integer not null default 500,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (facility_id, code)
);

create index parking_slots_facility_idx on public.parking_slots (facility_id);

create table public.parking_layouts (
  id uuid primary key default gen_random_uuid(),
  facility_id uuid not null references public.facilities (id) on delete cascade,
  floor_id uuid not null references public.parking_floors (id) on delete cascade,
  name text not null,
  lane jsonb not null default '{}'::jsonb,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table public.gates (
  id uuid primary key default gen_random_uuid(),
  facility_id uuid not null references public.facilities (id) on delete cascade,
  code text not null,
  direction text not null check (direction in ('entry', 'exit')),
  geometry jsonb not null default '{}'::jsonb,
  unique (facility_id, code)
);

create table public.vehicles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  registration_number text not null,
  vehicle_type text not null check (vehicle_type in ('car', 'motorcycle', 'ev')),
  make text not null default '',
  model text not null default '',
  color text not null default '',
  nickname text not null default '',
  is_default boolean not null default false,
  archived_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, registration_number)
);

create unique index vehicles_one_default_idx
  on public.vehicles (user_id)
  where is_default and archived_at is null;

create table public.pricing_rules (
  id uuid primary key default gen_random_uuid(),
  facility_id uuid not null references public.facilities (id) on delete cascade,
  vehicle_class text not null check (vehicle_class in ('car', 'motorcycle', 'ev')),
  first_hour_minor integer not null check (first_hour_minor >= 0),
  next_hour_minor integer not null check (next_hour_minor >= 0),
  minimum_fee_minor integer not null default 0 check (minimum_fee_minor >= 0),
  billing_minutes integer not null default 60 check (billing_minutes > 0),
  peak_start time,
  peak_end time,
  peak_multiplier_bps integer not null default 10000 check (peak_multiplier_bps >= 10000),
  currency text not null default 'PKR',
  effective_from timestamptz not null default now(),
  unique (facility_id, vehicle_class, effective_from)
);

create table public.bookings (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id),
  facility_id uuid not null references public.facilities (id),
  slot_id uuid not null references public.parking_slots (id),
  vehicle_id uuid not null references public.vehicles (id),
  status text not null check (status in ('confirmed', 'checked_in', 'completed', 'cancelled', 'expired')),
  scheduled_arrival_at timestamptz not null,
  scheduled_departure_at timestamptz not null,
  blocked_until timestamptz not null,
  hold_deadline timestamptz not null,
  reference_code text not null unique,
  pricing_rule_id uuid references public.pricing_rules (id),
  estimated_amount_minor integer not null default 0 check (estimated_amount_minor >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (scheduled_departure_at > scheduled_arrival_at),
  check (blocked_until > scheduled_arrival_at),
  check (hold_deadline = scheduled_arrival_at + interval '15 minutes')
);

alter table public.bookings
  add constraint bookings_no_overlap
  exclude using gist (
    slot_id with =,
    tstzrange(scheduled_arrival_at, blocked_until, '[)') with &&
  )
  where (status in ('confirmed', 'checked_in'));

create index bookings_user_status_idx on public.bookings (user_id, status);
create index bookings_hold_idx on public.bookings (status, hold_deadline);

create table public.parking_tickets (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null unique references public.bookings (id) on delete cascade,
  token_hash text not null unique,
  entry_used_at timestamptz,
  exit_used_at timestamptz,
  created_at timestamptz not null default now()
);

create table public.parking_sessions (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null unique references public.bookings (id),
  facility_id uuid not null references public.facilities (id),
  slot_id uuid not null references public.parking_slots (id),
  user_id uuid not null references public.profiles (id),
  phase text not null check (phase in ('arriving', 'parked', 'exiting', 'completed')),
  started_at timestamptz not null default now(),
  parked_at timestamptz,
  billing_cutoff_at timestamptz,
  ended_at timestamptz,
  final_amount_minor integer check (final_amount_minor is null or final_amount_minor >= 0),
  created_at timestamptz not null default now()
);

create table public.gate_events (
  id uuid primary key default gen_random_uuid(),
  facility_id uuid not null references public.facilities (id),
  gate_id uuid references public.gates (id),
  booking_id uuid references public.bookings (id),
  session_id uuid references public.parking_sessions (id),
  direction text not null check (direction in ('entry', 'exit')),
  outcome text not null,
  created_at timestamptz not null default now()
);

create table public.wallets (
  user_id uuid primary key references public.profiles (id) on delete cascade,
  balance_minor integer not null default 0 check (balance_minor >= 0),
  currency text not null default 'PKR',
  updated_at timestamptz not null default now()
);

create table public.wallet_transactions (
  id uuid primary key default gen_random_uuid(),
  wallet_user_id uuid not null references public.wallets (user_id),
  amount_minor integer not null,
  direction text not null check (direction in ('credit', 'debit')),
  kind text not null check (kind in ('demo_topup', 'parking_payment', 'refund')),
  idempotency_key text not null unique,
  booking_id uuid references public.bookings (id),
  created_at timestamptz not null default now()
);

create table public.payments (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null references public.bookings (id),
  session_id uuid references public.parking_sessions (id),
  user_id uuid not null references public.profiles (id),
  amount_minor integer not null check (amount_minor >= 0),
  status text not null check (status in ('pending', 'paid', 'failed', 'refunded')),
  idempotency_key text not null unique,
  wallet_transaction_id uuid references public.wallet_transactions (id),
  created_at timestamptz not null default now()
);

create table public.receipts (
  id uuid primary key default gen_random_uuid(),
  payment_id uuid not null unique references public.payments (id),
  user_id uuid not null references public.profiles (id),
  reference_code text not null unique,
  payload jsonb not null,
  created_at timestamptz not null default now()
);

create table public.virtual_sensors (
  id uuid primary key default gen_random_uuid(),
  facility_id uuid not null references public.facilities (id) on delete cascade,
  slot_id uuid not null unique references public.parking_slots (id) on delete cascade,
  device_id text not null unique,
  health_status text not null default 'healthy' check (health_status in ('healthy', 'degraded', 'fault', 'offline')),
  confirmed_occupancy text not null default 'empty' check (confirmed_occupancy in ('empty', 'occupied')),
  pending_occupancy text check (pending_occupancy in ('empty', 'occupied')),
  pending_count integer not null default 0 check (pending_count >= 0),
  last_sequence bigint not null default 0,
  last_raw_reading text,
  last_reading_at timestamptz,
  last_heartbeat_at timestamptz,
  updated_at timestamptz not null default now()
);

create table public.sensor_events (
  id uuid primary key default gen_random_uuid(),
  event_id text not null unique,
  event_type text not null,
  source text not null,
  facility_id uuid not null references public.facilities (id),
  device_id text not null,
  occurred_at timestamptz not null,
  sequence bigint not null,
  schema_version integer not null,
  payload jsonb not null,
  created_at timestamptz not null default now()
);

create table public.sensor_health_events (
  id uuid primary key default gen_random_uuid(),
  sensor_id uuid not null references public.virtual_sensors (id) on delete cascade,
  facility_id uuid not null references public.facilities (id),
  health_status text not null,
  note text not null default '',
  created_at timestamptz not null default now()
);

create table public.simulation_runs (
  id uuid primary key default gen_random_uuid(),
  facility_id uuid not null references public.facilities (id),
  started_by uuid references public.profiles (id),
  scenario text not null,
  status text not null default 'idle',
  created_at timestamptz not null default now()
);

create table public.simulation_events (
  id uuid primary key default gen_random_uuid(),
  run_id uuid references public.simulation_runs (id) on delete cascade,
  facility_id uuid not null references public.facilities (id),
  event_kind text not null,
  payload jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table public.simulator_settings (
  facility_id uuid primary key references public.facilities (id) on delete cascade,
  demo_heartbeat_seconds integer not null default 30,
  stuck_threshold_hours integer not null default 12,
  created_at timestamptz not null default now()
);

create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  kind text not null,
  title text not null,
  body text not null default '',
  related_id uuid,
  read_at timestamptz,
  created_at timestamptz not null default now()
);

create index notifications_user_idx on public.notifications (user_id, created_at desc);

create table public.alerts (
  id uuid primary key default gen_random_uuid(),
  facility_id uuid not null references public.facilities (id) on delete cascade,
  kind text not null,
  message text not null,
  status text not null default 'open' check (status in ('open', 'acknowledged', 'resolved')),
  created_at timestamptz not null default now(),
  resolved_at timestamptz
);

create table public.occupancy_snapshots (
  id uuid primary key default gen_random_uuid(),
  facility_id uuid not null references public.facilities (id) on delete cascade,
  observed_at timestamptz not null,
  occupied_count integer not null check (occupied_count >= 0),
  available_count integer not null check (available_count >= 0),
  source text not null default 'observed',
  unique (facility_id, observed_at)
);

create table public.parking_predictions (
  id uuid primary key default gen_random_uuid(),
  facility_id uuid not null references public.facilities (id) on delete cascade,
  day_of_week integer not null check (day_of_week between 0 and 6),
  hour_of_day integer not null check (hour_of_day between 0 and 23),
  expected_occupied numeric not null,
  sample_count integer not null,
  generated_at timestamptz not null default now(),
  unique (facility_id, day_of_week, hour_of_day)
);

create table public.report_exports (
  id uuid primary key default gen_random_uuid(),
  facility_id uuid references public.facilities (id),
  requested_by uuid references public.profiles (id),
  report_kind text not null,
  status text not null default 'ready',
  created_at timestamptz not null default now()
);

create table public.audit_logs (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid references public.profiles (id),
  action text not null,
  entity text not null,
  entity_id uuid,
  created_at timestamptz not null default now()
);

create table public.system_settings (
  key text primary key,
  value jsonb not null,
  updated_at timestamptz not null default now()
);

create trigger profiles_updated before update on public.profiles
  for each row execute function public.set_updated_at();
create trigger facilities_updated before update on public.facilities
  for each row execute function public.set_updated_at();
create trigger parking_slots_updated before update on public.parking_slots
  for each row execute function public.set_updated_at();
create trigger vehicles_updated before update on public.vehicles
  for each row execute function public.set_updated_at();
create trigger bookings_updated before update on public.bookings
  for each row execute function public.set_updated_at();
create trigger wallets_updated before update on public.wallets
  for each row execute function public.set_updated_at();
create trigger sensors_updated before update on public.virtual_sensors
  for each row execute function public.set_updated_at();

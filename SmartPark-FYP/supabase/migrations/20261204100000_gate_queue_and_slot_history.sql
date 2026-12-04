-- Entry queue, test-data marker, slot state history, and exit through the yard.
--
-- Journey after this migration:
--   driver presents QR at the entry gate  -> entry_requests row 'waiting' (QR verified, no entry yet)
--   operator approves                     -> session 'arriving' (staff_open_entry / authorize_entry)
--   yard animation + sensor 'occupied'    -> confirm_vehicle_parked -> 'parked'
--   driver pays and departs               -> session 'exiting' (bay still physically occupied)
--   yard animation + sensor 'empty'       -> complete_parking_session -> 'completed', receipt

-- 1. Test data marker. Gate-test fixture bookings use the FIX- reference prefix.

alter table public.bookings add column if not exists is_test boolean not null default false;
update public.bookings set is_test = true where reference_code like 'FIX-%' and not is_test;

create or replace function app_private.mark_test_booking()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  new.is_test := coalesce(new.reference_code like 'FIX-%', false);
  return new;
end;
$$;

drop trigger if exists bookings_mark_test on public.bookings;
create trigger bookings_mark_test
  before insert or update of reference_code, is_test on public.bookings
  for each row execute function app_private.mark_test_booking();

-- 2. Entry requests: a vehicle waiting at the entry gate with a verified QR pass.

create table if not exists public.entry_requests (
  id uuid primary key default gen_random_uuid(),
  facility_id uuid not null references public.facilities (id) on delete cascade,
  booking_id uuid not null references public.bookings (id) on delete cascade,
  status text not null default 'waiting' check (status in ('waiting', 'approved', 'rejected', 'withdrawn')),
  verified_by text not null check (verified_by in ('driver_qr', 'operator_qr', 'test_fixture')),
  reason text,
  is_test boolean not null default false,
  requested_at timestamptz not null default now(),
  decided_at timestamptz,
  decided_by uuid references public.profiles (id)
);

create unique index if not exists entry_requests_one_waiting
  on public.entry_requests (booking_id) where status = 'waiting';
create index if not exists entry_requests_facility_status_idx
  on public.entry_requests (facility_id, status, requested_at);

alter table public.entry_requests enable row level security;

drop policy if exists entry_requests_select on public.entry_requests;
create policy entry_requests_select on public.entry_requests
  for select to authenticated
  using (
    app_private.can_operate(auth.uid(), facility_id)
    or exists (select 1 from public.bookings b where b.id = booking_id and b.user_id = auth.uid())
  );

grant select on public.entry_requests to authenticated;

-- Fixture bookings arrive at the gate with their pass already presented.
create or replace function app_private.queue_test_arrival()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.is_test and new.status = 'confirmed' then
    insert into public.entry_requests (facility_id, booking_id, verified_by, is_test)
    values (new.facility_id, new.id, 'test_fixture', true)
    on conflict do nothing;
  end if;
  return new;
end;
$$;

drop trigger if exists bookings_queue_test_arrival on public.bookings;
create trigger bookings_queue_test_arrival
  after insert on public.bookings
  for each row execute function app_private.queue_test_arrival();

-- A booking that is cancelled, expires or completes is no longer waiting at the gate.
create or replace function app_private.withdraw_entry_requests()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.status in ('cancelled', 'expired', 'completed') and old.status is distinct from new.status then
    update public.entry_requests
    set status = 'withdrawn', decided_at = now(), reason = coalesce(reason, 'BOOKING_' || upper(new.status))
    where booking_id = new.id and status = 'waiting';
  end if;
  return new;
end;
$$;

drop trigger if exists bookings_withdraw_entry_requests on public.bookings;
create trigger bookings_withdraw_entry_requests
  after update of status on public.bookings
  for each row execute function app_private.withdraw_entry_requests();

-- 3. The driver presents the QR pass at the entry gate. This verifies the pass and
--    queues the vehicle. It does not open the gate: an operator decides.

create or replace function public.present_own_ticket(p_token text)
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
  v_request public.entry_requests%rowtype;
begin
  if auth.uid() is null or not app_private.is_active(auth.uid()) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  if p_token is null or length(p_token) < 16 then
    raise exception 'INVALID_TICKET' using errcode = 'P0001';
  end if;

  v_hash := encode(extensions.digest(p_token, 'sha256'), 'hex');
  select * into v_ticket from public.parking_tickets where token_hash = v_hash for update;
  if not found then
    raise exception 'INVALID_TICKET' using errcode = 'P0001';
  end if;
  select * into v_booking from public.bookings where id = v_ticket.booking_id for update;
  if v_booking.user_id <> auth.uid() then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;

  if v_ticket.entry_used_at is not null then
    select id into v_session_id
    from public.parking_sessions
    where booking_id = v_booking.id and phase <> 'completed'
    order by started_at desc
    limit 1;
    if v_session_id is null then
      raise exception 'DUPLICATE_USE' using errcode = 'P0001';
    end if;
    return jsonb_build_object('queued', false, 'authorized', true, 'sessionId', v_session_id, 'idempotent', true);
  end if;

  if v_booking.status <> 'confirmed' or now() > v_booking.hold_deadline then
    raise exception 'TICKET_EXPIRED' using errcode = 'P0001';
  end if;
  if now() < v_booking.scheduled_arrival_at - interval '15 minutes' then
    raise exception 'TOO_EARLY' using errcode = 'P0001';
  end if;

  select * into v_request from public.entry_requests where booking_id = v_booking.id and status = 'waiting';
  if found then
    return jsonb_build_object('queued', true, 'authorized', false, 'requestId', v_request.id, 'idempotent', true);
  end if;

  insert into public.entry_requests (facility_id, booking_id, verified_by, is_test)
  values (v_booking.facility_id, v_booking.id, 'driver_qr', v_booking.is_test)
  returning * into v_request;
  insert into public.gate_events (facility_id, booking_id, direction, outcome)
  values (v_booking.facility_id, v_booking.id, 'entry', 'qr_verified');

  return jsonb_build_object('queued', true, 'authorized', false, 'requestId', v_request.id, 'idempotent', false);
end;
$$;

-- 4. Operator approval of a vehicle at the gate.

create or replace function public.staff_open_entry(p_booking_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_booking public.bookings%rowtype;
  v_session_id uuid;
begin
  if auth.uid() is null or not app_private.is_active(auth.uid()) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;

  select * into v_booking from public.bookings where id = p_booking_id for update;
  if not found then
    raise exception 'BOOKING_NOT_FOUND' using errcode = 'P0002';
  end if;
  if not app_private.can_operate(auth.uid(), v_booking.facility_id) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;

  select id into v_session_id
  from public.parking_sessions
  where booking_id = v_booking.id and phase <> 'completed'
  order by started_at desc
  limit 1;
  if v_session_id is not null then
    return jsonb_build_object('authorized', true, 'sessionId', v_session_id, 'slotId', v_booking.slot_id, 'idempotent', true);
  end if;

  if v_booking.status <> 'confirmed' or now() > v_booking.hold_deadline then
    raise exception 'TICKET_EXPIRED' using errcode = 'P0001';
  end if;
  if not exists (
    select 1 from public.parking_tickets where booking_id = v_booking.id and entry_used_at is null
  ) then
    raise exception 'TICKET_ALREADY_USED' using errcode = 'P0001';
  end if;
  if not exists (
    select 1 from public.entry_requests where booking_id = v_booking.id and status = 'waiting'
  ) then
    raise exception 'NOT_AT_GATE' using errcode = 'P0001';
  end if;

  update public.parking_tickets set entry_used_at = now()
  where booking_id = v_booking.id and entry_used_at is null;
  update public.entry_requests
  set status = 'approved', decided_at = now(), decided_by = auth.uid()
  where booking_id = v_booking.id and status = 'waiting';

  update public.bookings set status = 'checked_in' where id = v_booking.id;
  insert into public.parking_sessions (booking_id, facility_id, slot_id, user_id, phase)
  values (v_booking.id, v_booking.facility_id, v_booking.slot_id, v_booking.user_id, 'arriving')
  returning id into v_session_id;
  insert into public.gate_events (facility_id, booking_id, session_id, direction, outcome)
  values (v_booking.facility_id, v_booking.id, v_session_id, 'entry', 'authorized');
  insert into public.audit_logs (actor_id, action, entity, entity_id)
  values (auth.uid(), 'entry_authorized', 'bookings', v_booking.id);
  insert into public.notifications (user_id, kind, title, body, related_id)
  values (v_booking.user_id, 'entry_authorized', 'Entry authorized',
          'The gate operator authorized entry. Go to the assigned bay.', v_booking.id);

  return jsonb_build_object('authorized', true, 'sessionId', v_session_id, 'slotId', v_booking.slot_id, 'idempotent', false);
end;
$$;

-- The operator scans the QR pass at the gate. This verifies and approves in one step.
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
  if now() < v_booking.scheduled_arrival_at - interval '15 minutes' then
    raise exception 'TOO_EARLY' using errcode = 'P0001';
  end if;
  update public.parking_tickets set entry_used_at = now() where id = v_ticket.id;
  update public.bookings set status = 'checked_in' where id = v_booking.id;
  update public.entry_requests
  set status = 'approved', decided_at = now(), decided_by = auth.uid()
  where booking_id = v_booking.id and status = 'waiting';
  if not found then
    insert into public.entry_requests (facility_id, booking_id, status, verified_by, is_test, decided_at, decided_by)
    values (v_booking.facility_id, v_booking.id, 'approved', 'operator_qr', v_booking.is_test, now(), auth.uid());
  end if;
  insert into public.parking_sessions (booking_id, facility_id, slot_id, user_id, phase)
  values (v_booking.id, v_booking.facility_id, v_booking.slot_id, v_booking.user_id, 'arriving')
  returning id into v_session_id;
  insert into public.gate_events (facility_id, booking_id, session_id, direction, outcome)
  values (v_booking.facility_id, v_booking.id, v_session_id, 'entry', 'authorized');
  insert into public.audit_logs (actor_id, action, entity, entity_id)
  values (auth.uid(), 'entry_authorized_qr', 'bookings', v_booking.id);
  insert into public.notifications (user_id, kind, title, body, related_id)
  values (v_booking.user_id, 'entry_authorized', 'Entry authorized',
          'Your pass was scanned at the gate. Go to the assigned bay.', v_booking.id);
  return jsonb_build_object('authorized', true, 'sessionId', v_session_id, 'slotId', v_booking.slot_id);
end;
$$;

-- Server rejection of a queued vehicle (expired, reused, not found) recorded after the failed approval.
create or replace function public.staff_note_entry_denial(p_booking_id uuid, p_reason text)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_booking public.bookings%rowtype;
begin
  if auth.uid() is null or not app_private.is_active(auth.uid()) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  if p_reason is null or p_reason not in ('TICKET_EXPIRED', 'TICKET_ALREADY_USED', 'BOOKING_NOT_FOUND', 'NOT_AT_GATE') then
    raise exception 'INVALID_INPUT' using errcode = '22023';
  end if;
  select * into v_booking from public.bookings where id = p_booking_id for update;
  if not found then
    return;
  end if;
  if not app_private.can_operate(auth.uid(), v_booking.facility_id) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  update public.entry_requests
  set status = 'rejected', decided_at = now(), decided_by = auth.uid(), reason = p_reason
  where booking_id = v_booking.id and status = 'waiting';
  insert into public.gate_events (facility_id, booking_id, direction, outcome)
  values (v_booking.facility_id, v_booking.id, 'entry', p_reason);
  insert into public.audit_logs (actor_id, action, entity, entity_id)
  values (auth.uid(), 'entry_denied', 'bookings', v_booking.id);
  if v_booking.is_test and v_booking.status = 'confirmed' then
    update public.bookings set status = 'cancelled' where id = v_booking.id;
  end if;
end;
$$;

-- The operator turns a waiting vehicle away.
create or replace function public.staff_reject_entry(p_request_id uuid, p_reason text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_request public.entry_requests%rowtype;
  v_booking public.bookings%rowtype;
  v_reason text := nullif(btrim(coalesce(p_reason, '')), '');
begin
  if auth.uid() is null or not app_private.is_active(auth.uid()) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  if v_reason is null or length(v_reason) > 200 then
    raise exception 'INVALID_INPUT' using errcode = '22023';
  end if;
  select * into v_request from public.entry_requests where id = p_request_id for update;
  if not found then
    raise exception 'REQUEST_NOT_FOUND' using errcode = 'P0002';
  end if;
  if not app_private.can_operate(auth.uid(), v_request.facility_id) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  if v_request.status <> 'waiting' then
    raise exception 'INVALID_STATE' using errcode = 'P0001';
  end if;
  select * into v_booking from public.bookings where id = v_request.booking_id;
  update public.entry_requests
  set status = 'rejected', decided_at = now(), decided_by = auth.uid(), reason = v_reason
  where id = v_request.id;
  insert into public.gate_events (facility_id, booking_id, direction, outcome)
  values (v_request.facility_id, v_request.booking_id, 'entry', 'rejected:' || v_reason);
  insert into public.audit_logs (actor_id, action, entity, entity_id, detail)
  values (auth.uid(), 'entry_rejected', 'bookings', v_request.booking_id, v_reason);
  insert into public.notifications (user_id, kind, title, body, related_id)
  values (v_booking.user_id, 'entry_rejected', 'Entry refused',
          'The gate operator refused entry: ' || v_reason, v_booking.id);
  return jsonb_build_object('rejected', true, 'requestId', v_request.id);
end;
$$;

-- 5. Parking is confirmed by the bay sensor in the yard, not by the driver.
create or replace function public.park_own_vehicle(p_session_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
begin
  raise exception 'SENSOR_CONFIRMS_PARKING' using errcode = 'P0001';
end;
$$;

-- 6. Departure: the paid driver asks to leave. The vehicle still occupies the bay until the
--    yard drives it out and the bay sensor reports empty (complete_parking_session).
create or replace function public.depart_after_payment(p_session_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_session public.parking_sessions%rowtype;
  v_payment public.payments%rowtype;
  v_gate uuid;
  v_receipt_id uuid;
begin
  if auth.uid() is null or not app_private.is_active(auth.uid()) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  select * into v_session from public.parking_sessions where id = p_session_id for update;
  if not found or v_session.user_id <> auth.uid() then
    raise exception 'SESSION_NOT_FOUND' using errcode = 'P0002';
  end if;
  select * into v_payment from public.payments where session_id = v_session.id and status = 'paid';
  if not found then
    raise exception 'PAYMENT_REQUIRED' using errcode = 'P0001';
  end if;
  if v_session.phase = 'completed' then
    select id into v_receipt_id from public.receipts where payment_id = v_payment.id;
    return jsonb_build_object('sessionId', v_session.id, 'phase', 'completed', 'receiptId', v_receipt_id,
                              'bookingId', v_session.booking_id, 'idempotent', true);
  end if;
  if v_session.phase = 'exiting' then
    return jsonb_build_object('sessionId', v_session.id, 'phase', 'exiting', 'receiptId', null,
                              'bookingId', v_session.booking_id, 'idempotent', true);
  end if;
  if v_session.phase <> 'parked' then
    raise exception 'INVALID_PHASE' using errcode = 'P0001';
  end if;
  select id into v_gate from public.gates
  where facility_id = v_session.facility_id and direction = 'exit' limit 1;
  update public.parking_sessions set phase = 'exiting' where id = v_session.id;
  insert into public.gate_events (facility_id, gate_id, booking_id, session_id, direction, outcome)
  values (v_session.facility_id, v_gate, v_session.booking_id, v_session.id, 'exit', 'authorized');
  return jsonb_build_object('sessionId', v_session.id, 'phase', 'exiting', 'receiptId', null,
                            'bookingId', v_session.booking_id, 'idempotent', false);
end;
$$;

-- Completion after the bay sensor reports empty. Adds the driver notification.
create or replace function public.complete_parking_session(p_session_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_session public.parking_sessions%rowtype;
  v_booking public.bookings%rowtype;
  v_vehicle public.vehicles%rowtype;
  v_payment public.payments%rowtype;
  v_slot public.parking_slots%rowtype;
  v_facility_name text;
  v_receipt_id uuid;
  v_payload jsonb;
begin
  if auth.uid() is null or not app_private.is_active(auth.uid()) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  select * into v_session from public.parking_sessions where id = p_session_id for update;
  if not found then
    raise exception 'SESSION_NOT_FOUND' using errcode = 'P0002';
  end if;
  if not app_private.can_operate(auth.uid(), v_session.facility_id) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  select * into v_payment from public.payments where session_id = v_session.id and status = 'paid';
  if v_session.phase = 'completed' then
    select id into v_receipt_id from public.receipts where payment_id = v_payment.id;
    return jsonb_build_object('sessionId', v_session.id, 'receiptId', v_receipt_id, 'idempotent', true);
  end if;
  if v_session.phase <> 'exiting' or v_payment.id is null then
    raise exception 'INVALID_PHASE' using errcode = 'P0001';
  end if;
  select * into v_slot from public.parking_slots where id = v_session.slot_id for update;
  if v_slot.physical_occupancy <> 'empty' then
    raise exception 'SLOT_NOT_EMPTY' using errcode = 'P0001';
  end if;
  select * into v_booking from public.bookings where id = v_session.booking_id for update;
  select * into v_vehicle from public.vehicles where id = v_booking.vehicle_id;
  select name into v_facility_name from public.facilities where id = v_session.facility_id;
  update public.parking_sessions
  set phase = 'completed', ended_at = now(), final_amount_minor = v_payment.amount_minor
  where id = v_session.id;
  update public.bookings set status = 'completed' where id = v_booking.id and status = 'checked_in';
  update public.parking_tickets set exit_used_at = now() where booking_id = v_booking.id and exit_used_at is null;
  v_payload := jsonb_build_object(
    'facilityName', v_facility_name,
    'slotCode', v_slot.code,
    'plate', v_vehicle.registration_number,
    'bookingReference', v_booking.reference_code,
    'entryAt', coalesce(v_session.parked_at, v_session.started_at),
    'billingCutoffAt', v_session.billing_cutoff_at,
    'endedAt', now(),
    'baseMinor', coalesce(v_session.quoted_base_minor, v_payment.amount_minor),
    'surchargeMinor', coalesce(v_session.quoted_surcharge_minor, 0),
    'totalMinor', v_payment.amount_minor,
    'currency', 'PKR',
    'paymentId', v_payment.id,
    'walletTransactionId', v_payment.wallet_transaction_id,
    'paymentLabel', 'SmartPark Demo Wallet'
  );
  insert into public.receipts (payment_id, user_id, reference_code, payload)
  values (v_payment.id, v_session.user_id,
          'RC-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 8)), v_payload)
  returning id into v_receipt_id;
  insert into public.notifications (user_id, kind, title, body, related_id)
  values (v_session.user_id, 'parking_completed', 'Parking completed',
          'Your vehicle left bay ' || v_slot.code || ' and the receipt is ready.', v_booking.id);
  return jsonb_build_object('sessionId', v_session.id, 'receiptId', v_receipt_id, 'bookingId', v_booking.id, 'idempotent', false);
end;
$$;

-- 7. Slot state history. One row per interval in which a bay kept the same physical and
--    operational state. History starts when this migration runs; nothing earlier is invented.

create table if not exists public.slot_state_history (
  id bigint generated always as identity primary key,
  slot_id uuid not null references public.parking_slots (id) on delete cascade,
  facility_id uuid not null references public.facilities (id) on delete cascade,
  physical_occupancy text not null,
  operational_availability text not null,
  session_id uuid references public.parking_sessions (id) on delete set null,
  is_test boolean not null default false,
  valid_from timestamptz not null default now(),
  valid_to timestamptz,
  check (valid_to is null or valid_to >= valid_from)
);

create unique index if not exists slot_state_history_open
  on public.slot_state_history (slot_id) where valid_to is null;
create index if not exists slot_state_history_range_idx
  on public.slot_state_history (facility_id, valid_from, valid_to);

alter table public.slot_state_history enable row level security;
drop policy if exists slot_state_history_select on public.slot_state_history;
create policy slot_state_history_select on public.slot_state_history
  for select to authenticated
  using (app_private.can_operate(auth.uid(), facility_id));
grant select on public.slot_state_history to authenticated;

create or replace function app_private.record_slot_state()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_session uuid;
  v_test boolean := false;
begin
  if tg_op = 'UPDATE'
     and new.physical_occupancy is not distinct from old.physical_occupancy
     and new.operational_availability is not distinct from old.operational_availability then
    return new;
  end if;
  select s.id, b.is_test into v_session, v_test
  from public.parking_sessions s
  join public.bookings b on b.id = s.booking_id
  where s.slot_id = new.id and s.phase <> 'completed'
  order by s.started_at desc
  limit 1;
  update public.slot_state_history set valid_to = now()
  where slot_id = new.id and valid_to is null;
  insert into public.slot_state_history
    (slot_id, facility_id, physical_occupancy, operational_availability, session_id, is_test)
  values (new.id, new.facility_id, new.physical_occupancy, new.operational_availability, v_session, coalesce(v_test, false));
  return new;
end;
$$;

drop trigger if exists parking_slots_record_state on public.parking_slots;
create trigger parking_slots_record_state
  after insert or update of physical_occupancy, operational_availability on public.parking_slots
  for each row execute function app_private.record_slot_state();

insert into public.slot_state_history (slot_id, facility_id, physical_occupancy, operational_availability)
select s.id, s.facility_id, s.physical_occupancy, s.operational_availability
from public.parking_slots s
where not exists (select 1 from public.slot_state_history h where h.slot_id = s.id and h.valid_to is null);

-- 8. Grants and realtime.

revoke all on function public.staff_reject_entry(uuid, text) from public;
grant execute on function public.staff_reject_entry(uuid, text) to authenticated;
revoke all on function app_private.record_slot_state() from public;
revoke all on function app_private.queue_test_arrival() from public;
revoke all on function app_private.withdraw_entry_requests() from public;

do $$
begin
  if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and tablename = 'entry_requests') then
    alter publication supabase_realtime add table public.entry_requests;
  end if;
  if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and tablename = 'gate_events') then
    alter publication supabase_realtime add table public.gate_events;
  end if;
end;
$$;

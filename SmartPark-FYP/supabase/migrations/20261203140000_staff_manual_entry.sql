-- An operator can admit a plate that is not already registered.
-- Unknown plates are held by the yard account. A known plate keeps its owner.
-- The fee for an unknown plate is still a demo-wallet debit, taken by the operator.

create or replace function public.staff_manual_entry(
  p_slot_id uuid,
  p_plate text,
  p_vehicle_type text
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_slot public.parking_slots%rowtype;
  v_vehicle public.vehicles%rowtype;
  v_holder uuid;
  v_count integer;
  v_plate text;
  v_booking_id uuid := gen_random_uuid();
  v_session_id uuid;
  v_token text := encode(extensions.gen_random_bytes(32), 'hex');
  v_amount integer;
  v_rule uuid;
  v_arrival timestamptz := now();
  v_departure timestamptz := now() + interval '1 hour';
begin
  if auth.uid() is null or not app_private.is_active(auth.uid()) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  v_plate := upper(regexp_replace(trim(coalesce(p_plate, '')), '\s+', ' ', 'g'));
  if v_plate !~ '^[A-Z0-9][A-Z0-9 -]{1,15}$' then
    raise exception 'INVALID_INPUT' using errcode = '22023';
  end if;
  if p_vehicle_type is null or p_vehicle_type not in ('car', 'motorcycle') then
    raise exception 'INVALID_INPUT' using errcode = '22023';
  end if;

  select * into v_slot from public.parking_slots where id = p_slot_id for update;
  if not found then
    raise exception 'SLOT_NOT_FOUND' using errcode = 'P0002';
  end if;
  if not app_private.can_operate(auth.uid(), v_slot.facility_id) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  if (select status from public.facilities where id = v_slot.facility_id) = 'disabled' then
    raise exception 'FACILITY_DISABLED' using errcode = 'P0001';
  end if;
  if v_slot.operational_availability <> 'available' or v_slot.physical_occupancy = 'occupied' then
    raise exception 'SLOT_UNAVAILABLE' using errcode = 'P0001';
  end if;

  select count(*) into v_count
  from public.vehicles
  where archived_at is null and upper(registration_number) = v_plate;
  if v_count > 1 then
    raise exception 'AMBIGUOUS_PLATE' using errcode = 'P0001';
  end if;

  if v_count = 1 then
    select * into v_vehicle
    from public.vehicles
    where archived_at is null and upper(registration_number) = v_plate;
  else
    select id into v_holder
    from public.profiles
    where lower(email) = 'smartpark.walkin.fyp@gmail.com'
      and status = 'active'
    limit 1;
    if v_holder is null then
      raise exception 'WALK_IN_HOLDER_MISSING' using errcode = 'P0001';
    end if;
    insert into public.vehicles (
      user_id, registration_number, vehicle_type, nickname, is_default
    ) values (
      v_holder, v_plate, p_vehicle_type, 'Walk-in', false
    )
    returning * into v_vehicle;
  end if;

  if not app_private.is_active(v_vehicle.user_id) then
    raise exception 'ACCOUNT_BLOCKED' using errcode = 'P0001';
  end if;
  if exists (
    select 1
    from public.parking_sessions as session
    join public.bookings as booking on booking.id = session.booking_id
    where booking.vehicle_id = v_vehicle.id
      and session.phase <> 'completed'
  ) then
    raise exception 'VEHICLE_IN_USE' using errcode = 'P0001';
  end if;
  if (v_slot.slot_type = 'motorcycle' and v_vehicle.vehicle_type <> 'motorcycle')
     or (v_slot.slot_type = 'ev' and v_vehicle.vehicle_type <> 'ev')
     or (v_slot.slot_type = 'car' and v_vehicle.vehicle_type not in ('car', 'ev')) then
    raise exception 'INCOMPATIBLE_VEHICLE' using errcode = 'P0001';
  end if;

  v_amount := app_private.quote_minor(v_slot.facility_id, v_vehicle.vehicle_type, v_arrival, v_departure);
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
    v_arrival, v_departure, v_departure, v_arrival + interval '15 minutes',
    'SP-' || upper(substr(replace(v_booking_id::text, '-', ''), 1, 8)),
    v_rule, v_amount
  );
  insert into public.parking_tickets (booking_id, token_hash, entry_used_at)
  values (v_booking_id, encode(extensions.digest(v_token, 'sha256'), 'hex'), now());
  update public.bookings set status = 'checked_in' where id = v_booking_id;
  insert into public.parking_sessions (booking_id, facility_id, slot_id, user_id, phase)
  values (v_booking_id, v_slot.facility_id, p_slot_id, v_vehicle.user_id, 'arriving')
  returning id into v_session_id;
  insert into public.gate_events (facility_id, booking_id, session_id, direction, outcome)
  values (v_slot.facility_id, v_booking_id, v_session_id, 'entry', 'authorized');
  insert into public.notifications (user_id, kind, title, body, related_id)
  values (
    v_vehicle.user_id,
    'entry_authorized',
    'Manual entry',
    'An operator admitted this vehicle at the gate.',
    v_booking_id
  );
  insert into public.audit_logs (actor_id, action, entity, entity_id)
  values (auth.uid(), 'manual_entry', 'bookings', v_booking_id);

  return jsonb_build_object(
    'bookingId', v_booking_id,
    'sessionId', v_session_id,
    'slotId', p_slot_id,
    'referenceCode', (select reference_code from public.bookings where id = v_booking_id),
    'plate', v_vehicle.registration_number,
    'createdVehicle', v_count = 0
  );
exception
  when exclusion_violation then
    raise exception 'BOOKING_CONFLICT' using errcode = 'P0001';
end;
$$;

create or replace function public.staff_collect_demo_fee(p_session_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_session public.parking_sessions%rowtype;
  v_booking public.bookings%rowtype;
  v_vehicle public.vehicles%rowtype;
  v_owner_email text;
  v_wallet public.wallets%rowtype;
  v_payment public.payments%rowtype;
  v_price jsonb;
  v_start timestamptz;
  v_end timestamptz;
  v_amount integer;
  v_tx uuid;
  v_key text;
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
  if v_session.phase <> 'parked' then
    raise exception 'INVALID_PHASE' using errcode = 'P0001';
  end if;
  select * into v_payment
  from public.payments
  where session_id = v_session.id and status = 'paid'
  limit 1;
  if found then
    return jsonb_build_object(
      'idempotent', true,
      'paymentId', v_payment.id,
      'amountMinor', v_payment.amount_minor,
      'status', 'paid'
    );
  end if;

  select email into v_owner_email from public.profiles where id = v_session.user_id;
  if lower(coalesce(v_owner_email, '')) <> 'smartpark.walkin.fyp@gmail.com' then
    raise exception 'DRIVER_MUST_PAY' using errcode = 'P0001';
  end if;

  select * into v_booking from public.bookings where id = v_session.booking_id;
  select * into v_vehicle from public.vehicles where id = v_booking.vehicle_id;
  v_start := coalesce(v_session.parked_at, v_session.started_at);
  v_end := now();
  if v_end <= v_start then
    v_end := v_start + interval '1 minute';
  end if;
  v_price := app_private.price_breakdown(
    v_session.facility_id, v_vehicle.vehicle_type, v_start, v_end
  );
  v_amount := (v_price ->> 'totalMinor')::integer;
  v_key := 'walkin-fee-' || v_session.id::text;

  select * into v_wallet from public.wallets where user_id = v_session.user_id for update;
  if not found then
    raise exception 'WALLET_NOT_FOUND' using errcode = 'P0002';
  end if;
  if v_wallet.balance_minor < v_amount then
    raise exception 'INSUFFICIENT_FUNDS' using errcode = 'P0001';
  end if;

  insert into public.wallet_transactions (
    wallet_user_id, amount_minor, direction, kind, idempotency_key, booking_id
  ) values (
    v_session.user_id, v_amount, 'debit', 'parking_payment', v_key, v_session.booking_id
  ) returning id into v_tx;
  update public.wallets
  set balance_minor = balance_minor - v_amount
  where user_id = v_session.user_id;
  insert into public.payments (
    booking_id, session_id, user_id, amount_minor, status, idempotency_key, wallet_transaction_id
  ) values (
    v_session.booking_id, v_session.id, v_session.user_id, v_amount, 'paid', v_key, v_tx
  ) returning * into v_payment;
  update public.parking_sessions
  set billing_cutoff_at = v_end,
      quoted_base_minor = (v_price ->> 'baseMinor')::integer,
      quoted_surcharge_minor = (v_price ->> 'surchargeMinor')::integer,
      quoted_amount_minor = v_amount,
      checkout_expires_at = now() + interval '10 minutes',
      final_amount_minor = v_amount,
      exit_grace_until = now() + interval '15 minutes'
  where id = v_session.id;

  return jsonb_build_object(
    'idempotent', false,
    'paymentId', v_payment.id,
    'amountMinor', v_amount,
    'status', 'paid'
  );
end;
$$;

revoke all on function public.staff_manual_entry(uuid, text, text) from public;
revoke all on function public.staff_collect_demo_fee(uuid) from public;
grant execute on function public.staff_manual_entry(uuid, text, text) to authenticated;
grant execute on function public.staff_collect_demo_fee(uuid) to authenticated;

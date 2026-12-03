create or replace function public.confirm_vehicle_parked(p_session_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_session public.parking_sessions%rowtype;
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
  if v_session.phase = 'parked' then
    return jsonb_build_object('sessionId', v_session.id, 'phase', 'parked', 'idempotent', true);
  end if;
  if v_session.phase <> 'arriving' then
    raise exception 'INVALID_PHASE' using errcode = 'P0001';
  end if;
  update public.parking_sessions
  set phase = 'parked', parked_at = now()
  where id = v_session.id;
  return jsonb_build_object('sessionId', v_session.id, 'phase', 'parked', 'idempotent', false);
end;
$$;

create or replace function public.quote_checkout(p_session_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user uuid := auth.uid();
  v_session public.parking_sessions%rowtype;
  v_booking public.bookings%rowtype;
  v_vehicle public.vehicles%rowtype;
  v_slot_code text;
  v_facility_name text;
  v_start timestamptz;
  v_end timestamptz;
  v_price jsonb;
  v_balance integer;
begin
  if v_user is null then
    raise exception 'UNAUTHENTICATED' using errcode = '42501';
  end if;
  if not app_private.is_active(v_user) then
    raise exception 'ACCOUNT_BLOCKED' using errcode = '42501';
  end if;
  select * into v_session from public.parking_sessions where id = p_session_id for update;
  if not found or v_session.user_id <> v_user then
    raise exception 'SESSION_NOT_FOUND' using errcode = 'P0002';
  end if;
  if v_session.phase <> 'parked' then
    raise exception 'INVALID_PHASE' using errcode = 'P0001';
  end if;
  if exists (
    select 1 from public.payments
    where session_id = v_session.id and status = 'paid'
  ) then
    raise exception 'ALREADY_PAID' using errcode = 'P0001';
  end if;
  select * into v_booking from public.bookings where id = v_session.booking_id;
  select * into v_vehicle from public.vehicles where id = v_booking.vehicle_id;
  select code into v_slot_code from public.parking_slots where id = v_session.slot_id;
  select name into v_facility_name from public.facilities where id = v_session.facility_id;
  select balance_minor into v_balance from public.wallets where user_id = v_user;
  if v_session.quoted_amount_minor is not null
     and v_session.checkout_expires_at is not null
     and v_session.checkout_expires_at > now()
     and v_session.billing_cutoff_at is not null then
    return jsonb_build_object(
      'sessionId', v_session.id,
      'bookingId', v_session.booking_id,
      'referenceCode', v_booking.reference_code,
      'facilityName', v_facility_name,
      'slotCode', v_slot_code,
      'plate', v_vehicle.registration_number,
      'entryAt', coalesce(v_session.parked_at, v_session.started_at),
      'billingCutoffAt', v_session.billing_cutoff_at,
      'baseMinor', v_session.quoted_base_minor,
      'surchargeMinor', v_session.quoted_surcharge_minor,
      'totalMinor', v_session.quoted_amount_minor,
      'walletBalanceMinor', coalesce(v_balance, 0),
      'expiresAt', v_session.checkout_expires_at,
      'currency', 'PKR',
      'reused', true
    );
  end if;
  v_start := coalesce(v_session.parked_at, v_session.started_at);
  v_end := now();
  if v_end <= v_start then
    v_end := v_start + interval '1 minute';
  end if;
  v_price := app_private.price_breakdown(
    v_session.facility_id, v_vehicle.vehicle_type, v_start, v_end
  );
  update public.parking_sessions
  set billing_cutoff_at = v_end,
      quoted_base_minor = (v_price ->> 'baseMinor')::integer,
      quoted_surcharge_minor = (v_price ->> 'surchargeMinor')::integer,
      quoted_amount_minor = (v_price ->> 'totalMinor')::integer,
      checkout_expires_at = now() + interval '10 minutes'
  where id = v_session.id;
  return jsonb_build_object(
    'sessionId', v_session.id,
    'bookingId', v_session.booking_id,
    'referenceCode', v_booking.reference_code,
    'facilityName', v_facility_name,
    'slotCode', v_slot_code,
    'plate', v_vehicle.registration_number,
    'entryAt', v_start,
    'billingCutoffAt', v_end,
    'durationMinutes', ceil(extract(epoch from (v_end - v_start)) / 60.0)::integer,
    'hours', v_price -> 'hours',
    'baseMinor', v_price -> 'baseMinor',
    'surchargeMinor', v_price -> 'surchargeMinor',
    'totalMinor', v_price -> 'totalMinor',
    'firstHourMinor', v_price -> 'firstHourMinor',
    'nextHourMinor', v_price -> 'nextHourMinor',
    'peakApplied', v_price -> 'peakApplied',
    'walletBalanceMinor', coalesce(v_balance, 0),
    'expiresAt', now() + interval '10 minutes',
    'currency', v_price ->> 'currency',
    'reused', false
  );
end;
$$;

create or replace function public.pay_parking_session(
  p_session_id uuid,
  p_idempotency_key text
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user uuid := auth.uid();
  v_session public.parking_sessions%rowtype;
  v_payment public.payments%rowtype;
  v_wallet public.wallets%rowtype;
  v_tx uuid;
begin
  if v_user is null then
    raise exception 'UNAUTHENTICATED' using errcode = '42501';
  end if;
  if not app_private.is_active(v_user) then
    raise exception 'ACCOUNT_BLOCKED' using errcode = '42501';
  end if;
  if p_idempotency_key is null or length(p_idempotency_key) < 8 then
    raise exception 'INVALID_AMOUNT' using errcode = '22023';
  end if;
  select * into v_payment from public.payments where idempotency_key = p_idempotency_key;
  if found then
    if v_payment.user_id <> v_user then
      raise exception 'FORBIDDEN' using errcode = '42501';
    end if;
    return jsonb_build_object(
      'idempotent', true,
      'paymentId', v_payment.id,
      'amountMinor', v_payment.amount_minor,
      'status', v_payment.status
    );
  end if;
  select * into v_session from public.parking_sessions where id = p_session_id for update;
  if not found or v_session.user_id <> v_user then
    raise exception 'SESSION_NOT_FOUND' using errcode = 'P0002';
  end if;
  if v_session.phase <> 'parked' then
    raise exception 'INVALID_PHASE' using errcode = 'P0001';
  end if;
  select * into v_payment
  from public.payments
  where session_id = v_session.id and status = 'paid'
  for update;
  if found then
    return jsonb_build_object(
      'idempotent', true,
      'paymentId', v_payment.id,
      'amountMinor', v_payment.amount_minor,
      'status', 'paid'
    );
  end if;
  if v_session.quoted_amount_minor is null
     or v_session.checkout_expires_at is null
     or v_session.checkout_expires_at <= now() then
    raise exception 'CHECKOUT_EXPIRED' using errcode = 'P0001';
  end if;
  select * into v_wallet from public.wallets where user_id = v_user for update;
  if not found then
    raise exception 'WALLET_NOT_FOUND' using errcode = 'P0002';
  end if;
  if v_wallet.balance_minor < v_session.quoted_amount_minor then
    raise exception 'INSUFFICIENT_FUNDS' using errcode = 'P0001';
  end if;
  insert into public.wallet_transactions (
    wallet_user_id, amount_minor, direction, kind, idempotency_key, booking_id
  ) values (
    v_user, v_session.quoted_amount_minor, 'debit', 'parking_payment',
    p_idempotency_key, v_session.booking_id
  ) returning id into v_tx;
  update public.wallets
  set balance_minor = balance_minor - v_session.quoted_amount_minor
  where user_id = v_user;
  insert into public.payments (
    booking_id, session_id, user_id, amount_minor, status, idempotency_key, wallet_transaction_id
  ) values (
    v_session.booking_id, v_session.id, v_user, v_session.quoted_amount_minor,
    'paid', p_idempotency_key, v_tx
  ) returning * into v_payment;
  update public.parking_sessions
  set final_amount_minor = v_session.quoted_amount_minor,
      exit_grace_until = now() + interval '15 minutes'
  where id = v_session.id;
  return jsonb_build_object(
    'idempotent', false,
    'paymentId', v_payment.id,
    'amountMinor', v_payment.amount_minor,
    'balanceMinor', v_wallet.balance_minor - v_session.quoted_amount_minor,
    'status', 'paid'
  );
end;
$$;

create or replace function public.authorize_exit(p_session_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_session public.parking_sessions%rowtype;
  v_gate uuid;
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
  if v_session.phase = 'exiting' then
    return jsonb_build_object('authorized', true, 'sessionId', v_session.id, 'idempotent', true);
  end if;
  if v_session.phase <> 'parked' then
    raise exception 'INVALID_PHASE' using errcode = 'P0001';
  end if;
  if not exists (
    select 1 from public.payments
    where session_id = v_session.id and status = 'paid'
  ) then
    raise exception 'PAYMENT_REQUIRED' using errcode = 'P0001';
  end if;
  select id into v_gate
  from public.gates
  where facility_id = v_session.facility_id and direction = 'exit'
  limit 1;
  update public.parking_sessions set phase = 'exiting' where id = v_session.id;
  insert into public.gate_events (facility_id, gate_id, booking_id, session_id, direction, outcome)
  values (v_session.facility_id, v_gate, v_session.booking_id, v_session.id, 'exit', 'authorized');
  return jsonb_build_object(
    'authorized', true,
    'sessionId', v_session.id,
    'slotId', v_session.slot_id,
    'idempotent', false
  );
end;
$$;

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
  select * into v_payment from public.payments
  where session_id = v_session.id and status = 'paid';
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
  values (
    v_payment.id,
    v_session.user_id,
    'RC-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 8)),
    v_payload
  )
  returning id into v_receipt_id;
  return jsonb_build_object(
    'sessionId', v_session.id,
    'receiptId', v_receipt_id,
    'bookingId', v_booking.id,
    'idempotent', false
  );
end;
$$;

create or replace function public.get_active_parking_session()
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_user uuid := auth.uid();
  v_row jsonb;
begin
  if v_user is null then
    raise exception 'UNAUTHENTICATED' using errcode = '42501';
  end if;
  select jsonb_build_object(
    'sessionId', s.id,
    'bookingId', s.booking_id,
    'referenceCode', b.reference_code,
    'phase', s.phase,
    'facilityName', f.name,
    'facilityId', s.facility_id,
    'slotId', s.slot_id,
    'slotCode', sl.code,
    'plate', v.registration_number,
    'vehicleType', v.vehicle_type,
    'startedAt', s.started_at,
    'parkedAt', s.parked_at,
    'billingCutoffAt', s.billing_cutoff_at,
    'quotedAmountMinor', s.quoted_amount_minor,
    'finalAmountMinor', s.final_amount_minor,
    'walletBalanceMinor', w.balance_minor,
    'paymentStatus', case when p.id is null then 'unpaid' else p.status end,
    'exitGraceUntil', s.exit_grace_until
  ) into v_row
  from public.parking_sessions s
  join public.bookings b on b.id = s.booking_id
  join public.facilities f on f.id = s.facility_id
  join public.parking_slots sl on sl.id = s.slot_id
  join public.vehicles v on v.id = b.vehicle_id
  left join public.wallets w on w.user_id = s.user_id
  left join public.payments p on p.session_id = s.id and p.status = 'paid'
  where s.user_id = v_user
    and s.phase in ('arriving', 'parked', 'exiting')
  order by s.started_at desc
  limit 1;
  return v_row;
end;
$$;

create or replace function public.get_parking_receipt(p_booking_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_user uuid := auth.uid();
  v_row jsonb;
begin
  if v_user is null then
    raise exception 'UNAUTHENTICATED' using errcode = '42501';
  end if;
  select jsonb_build_object(
    'receiptId', r.id,
    'referenceCode', r.reference_code,
    'createdAt', r.created_at,
    'payload', r.payload
  ) into v_row
  from public.receipts r
  join public.payments p on p.id = r.payment_id
  where p.booking_id = p_booking_id
    and (r.user_id = v_user or app_private.is_admin(v_user));
  if v_row is null then
    raise exception 'RECEIPT_NOT_FOUND' using errcode = 'P0002';
  end if;
  return v_row;
end;
$$;

create or replace function public.get_parking_history()
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_user uuid := auth.uid();
begin
  if v_user is null then
    raise exception 'UNAUTHENTICATED' using errcode = '42501';
  end if;
  return coalesce((
    select jsonb_agg(item order by item ->> 'endedAt' desc)
    from (
      select jsonb_build_object(
        'sessionId', s.id,
        'bookingId', b.id,
        'referenceCode', b.reference_code,
        'facilityName', f.name,
        'slotCode', sl.code,
        'plate', v.registration_number,
        'startedAt', s.started_at,
        'endedAt', s.ended_at,
        'totalMinor', s.final_amount_minor,
        'receiptId', r.id
      ) as item
      from public.parking_sessions s
      join public.bookings b on b.id = s.booking_id
      join public.facilities f on f.id = s.facility_id
      join public.parking_slots sl on sl.id = s.slot_id
      join public.vehicles v on v.id = b.vehicle_id
      left join public.payments p on p.session_id = s.id and p.status = 'paid'
      left join public.receipts r on r.payment_id = p.id
      where s.user_id = v_user and s.phase = 'completed'
      order by s.ended_at desc nulls last
      limit 50
    ) rows
  ), '[]'::jsonb);
end;
$$;

revoke all on function public.confirm_vehicle_parked(uuid) from public;
revoke all on function public.quote_checkout(uuid) from public;
revoke all on function public.pay_parking_session(uuid, text) from public;
revoke all on function public.authorize_exit(uuid) from public;
revoke all on function public.complete_parking_session(uuid) from public;
revoke all on function public.get_active_parking_session() from public;
revoke all on function public.get_parking_receipt(uuid) from public;
revoke all on function public.get_parking_history() from public;

grant execute on function public.confirm_vehicle_parked(uuid) to authenticated;
grant execute on function public.quote_checkout(uuid) to authenticated;
grant execute on function public.pay_parking_session(uuid, text) to authenticated;
grant execute on function public.authorize_exit(uuid) to authenticated;
grant execute on function public.complete_parking_session(uuid) to authenticated;
grant execute on function public.get_active_parking_session() to authenticated;
grant execute on function public.get_parking_receipt(uuid) to authenticated;
grant execute on function public.get_parking_history() to authenticated;

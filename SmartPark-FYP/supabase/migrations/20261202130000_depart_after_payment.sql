-- The driver who already paid may leave. The server records the exit,
-- frees the bay, completes the session, and issues the receipt.

create or replace function public.depart_after_payment(p_session_id uuid)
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
  v_gate uuid;
  v_payload jsonb;
begin
  if auth.uid() is null or not app_private.is_active(auth.uid()) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;

  select * into v_session from public.parking_sessions where id = p_session_id for update;
  if not found or v_session.user_id <> auth.uid() then
    raise exception 'SESSION_NOT_FOUND' using errcode = 'P0002';
  end if;

  select * into v_payment from public.payments
  where session_id = v_session.id and status = 'paid';
  if not found then
    raise exception 'PAYMENT_REQUIRED' using errcode = 'P0001';
  end if;

  if v_session.phase = 'completed' then
    select id into v_receipt_id from public.receipts where payment_id = v_payment.id;
    return jsonb_build_object(
      'sessionId', v_session.id,
      'receiptId', v_receipt_id,
      'bookingId', v_session.booking_id,
      'idempotent', true
    );
  end if;

  if v_session.phase not in ('parked', 'exiting') then
    raise exception 'INVALID_PHASE' using errcode = 'P0001';
  end if;

  select id into v_gate
  from public.gates
  where facility_id = v_session.facility_id and direction = 'exit'
  limit 1;

  if v_session.phase = 'parked' then
    update public.parking_sessions set phase = 'exiting' where id = v_session.id;
    insert into public.gate_events (facility_id, gate_id, booking_id, session_id, direction, outcome)
    values (v_session.facility_id, v_gate, v_session.booking_id, v_session.id, 'exit', 'authorized');
  end if;

  select * into v_slot from public.parking_slots where id = v_session.slot_id for update;
  update public.parking_slots set physical_occupancy = 'empty' where id = v_slot.id;
  update public.virtual_sensors
  set confirmed_occupancy = 'empty', last_heartbeat_at = now()
  where slot_id = v_slot.id;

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

  insert into public.notifications (user_id, kind, title, body, related_id)
  values (
    v_session.user_id,
    'parking_completed',
    'Parking completed',
    'The fee was paid and the vehicle left bay ' || v_slot.code || '.',
    v_booking.id
  );

  return jsonb_build_object(
    'sessionId', v_session.id,
    'receiptId', v_receipt_id,
    'bookingId', v_booking.id,
    'idempotent', false
  );
end;
$$;

revoke all on function public.depart_after_payment(uuid) from public;
grant execute on function public.depart_after_payment(uuid) to authenticated;

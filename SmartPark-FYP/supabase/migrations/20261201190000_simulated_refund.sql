-- Full simulated refund of one completed paid parking session.
-- Partial refunds are not supported. An active session cannot be refunded.

alter table public.audit_logs add column if not exists detail text;

create or replace function public.issue_simulated_refund(
  p_payment_id uuid,
  p_reason text
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_payment public.payments%rowtype;
  v_phase text;
  v_balance integer;
begin
  if auth.uid() is null or not app_private.is_admin(auth.uid()) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  if p_reason is null or length(trim(p_reason)) < 4 then
    raise exception 'INVALID_INPUT' using errcode = '22023';
  end if;
  select * into v_payment from public.payments where id = p_payment_id for update;
  if not found then
    raise exception 'PAYMENT_NOT_FOUND' using errcode = 'P0002';
  end if;
  if v_payment.status = 'refunded' then
    return jsonb_build_object(
      'idempotent', true,
      'paymentId', v_payment.id,
      'amountMinor', v_payment.amount_minor,
      'status', 'refunded'
    );
  end if;
  if v_payment.status <> 'paid' or v_payment.amount_minor <= 0 then
    raise exception 'REFUND_NOT_ELIGIBLE' using errcode = 'P0001';
  end if;
  select phase into v_phase from public.parking_sessions where id = v_payment.session_id;
  if v_phase is distinct from 'completed' then
    raise exception 'REFUND_NOT_ELIGIBLE' using errcode = 'P0001';
  end if;
  update public.wallets
  set balance_minor = balance_minor + v_payment.amount_minor,
      updated_at = now()
  where user_id = v_payment.user_id
  returning balance_minor into v_balance;
  if v_balance is null then
    raise exception 'WALLET_NOT_FOUND' using errcode = 'P0002';
  end if;
  insert into public.wallet_transactions (
    wallet_user_id, amount_minor, direction, kind, idempotency_key, booking_id
  ) values (
    v_payment.user_id, v_payment.amount_minor, 'credit', 'refund',
    'refund:' || v_payment.id::text, v_payment.booking_id
  );
  update public.payments set status = 'refunded' where id = v_payment.id;
  insert into public.audit_logs (actor_id, action, entity, entity_id, detail)
  values (auth.uid(), 'simulated_refund', 'payments', v_payment.id, left(trim(p_reason), 240));
  return jsonb_build_object(
    'idempotent', false,
    'paymentId', v_payment.id,
    'amountMinor', v_payment.amount_minor,
    'balanceMinor', v_balance,
    'status', 'refunded'
  );
end;
$$;

revoke all on function public.issue_simulated_refund(uuid, text) from public;
grant execute on function public.issue_simulated_refund(uuid, text) to authenticated;

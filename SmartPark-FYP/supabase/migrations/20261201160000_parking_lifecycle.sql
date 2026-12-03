-- Checkout, simulated payment, exit, and receipt completion.
-- Fee policy: quote_checkout freezes the amount for 10 minutes from parked_at
-- (or started_at) until the billing cutoff. pay_parking_session charges that
-- frozen amount once. Later exit does not add another charge. Exit remains
-- allowed for 15 minutes after payment and afterwards; the frozen total stays
-- the receipt total.

alter table public.parking_sessions
  add column if not exists quoted_base_minor integer,
  add column if not exists quoted_surcharge_minor integer,
  add column if not exists quoted_amount_minor integer,
  add column if not exists checkout_expires_at timestamptz,
  add column if not exists exit_grace_until timestamptz;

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


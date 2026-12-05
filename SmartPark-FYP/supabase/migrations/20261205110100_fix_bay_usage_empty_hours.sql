-- least()/greatest() ignore NULLs, so hours with no occupied bay were counted
-- as a full occupied hour. Only sum hours that overlap a real occupied span.

create or replace function public.admin_bay_usage(
  p_facility uuid,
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
  v_to timestamptz := least(p_to, now());
  v_result jsonb;
begin
  if not app_private.is_admin(auth.uid()) then
    raise exception 'FORBIDDEN' using errcode = 'P0001';
  end if;
  if p_from is null or p_to is null or p_from >= p_to
     or p_to - p_from > interval '400 days' then
    raise exception 'INVALID_INPUT' using errcode = 'P0001';
  end if;

  with bays as (
    select s.id, s.code, s.slot_type, s.physical_occupancy,
           s.operational_availability, z.name as zone
    from parking_slots s
    left join parking_zones z on z.id = s.zone_id
    where s.facility_id = p_facility
  ),
  spans as (
    select h.slot_id,
           greatest(h.valid_from, p_from) as s_from,
           least(coalesce(h.valid_to, now()), v_to) as s_to,
           h.valid_from
    from slot_state_history h
    where h.facility_id = p_facility
      and not h.is_test
      and h.physical_occupancy = 'occupied'
      and h.valid_from < v_to
      and coalesce(h.valid_to, now()) > p_from
  ),
  per_bay as (
    select b.id, b.code, b.slot_type, b.zone, b.physical_occupancy,
           b.operational_availability,
           coalesce(sum(extract(epoch from sp.s_to - sp.s_from)), 0)::bigint
             as occupied_seconds,
           count(sp.slot_id) filter (where sp.valid_from >= p_from) as visits,
           max(sp.s_to) as last_occupied_at
    from bays b
    left join spans sp on sp.slot_id = b.id
    group by b.id, b.code, b.slot_type, b.zone, b.physical_occupancy,
             b.operational_availability
  ),
  reservations as (
    select slot_id, count(*) as n
    from bookings
    where facility_id = p_facility
      and not is_test
      and scheduled_arrival_at >= p_from and scheduled_arrival_at < p_to
    group by slot_id
  ),
  revenue as (
    select ps.slot_id, sum(ps.final_amount_minor) as minor
    from parking_sessions ps
    left join bookings bk on bk.id = ps.booking_id
    where ps.facility_id = p_facility
      and ps.ended_at >= p_from and ps.ended_at < p_to
      and coalesce(bk.is_test, false) = false
    group by ps.slot_id
  ),
  hour_grid as (
    select g as h_start, g + interval '1 hour' as h_end
    from generate_series(
      date_trunc('hour', p_from), v_to, interval '1 hour'
    ) g
  ),
  hour_load as (
    select hg.h_start,
           coalesce(sum(extract(epoch from
             least(sp.s_to, hg.h_end) - greatest(sp.s_from, hg.h_start)))
             filter (where sp.slot_id is not null), 0)
             as seconds
    from hour_grid hg
    left join spans sp on sp.s_from < hg.h_end and sp.s_to > hg.h_start
    group by hg.h_start
  ),
  by_hour as (
    select extract(hour from h_start at time zone 'Asia/Karachi')::int as hour,
           sum(seconds)::bigint as occupied_seconds,
           avg(seconds / 3600.0) as avg_bays,
           max(seconds / 3600.0) as peak_bays
    from hour_load
    group by 1
  ),
  by_day as (
    select (h_start at time zone 'Asia/Karachi')::date as day,
           sum(seconds)::bigint as occupied_seconds
    from hour_load
    group by 1
  ),
  day_visits as (
    select (valid_from at time zone 'Asia/Karachi')::date as day, count(*) as visits
    from spans
    where valid_from >= p_from
    group by 1
  )
  select jsonb_build_object(
    'from', p_from,
    'to', v_to,
    'windowSeconds', greatest(extract(epoch from v_to - p_from), 0)::bigint,
    'bays', coalesce((
      select jsonb_agg(jsonb_build_object(
        'slotId', pb.id,
        'code', pb.code,
        'type', pb.slot_type,
        'zone', pb.zone,
        'occupancy', pb.physical_occupancy,
        'availability', pb.operational_availability,
        'occupiedSeconds', pb.occupied_seconds,
        'visits', pb.visits,
        'reservations', coalesce(r.n, 0),
        'revenueMinor', coalesce(rv.minor, 0),
        'lastOccupiedAt', pb.last_occupied_at
      ) order by pb.code)
      from per_bay pb
      left join reservations r on r.slot_id = pb.id
      left join revenue rv on rv.slot_id = pb.id
    ), '[]'::jsonb),
    'hours', coalesce((
      select jsonb_agg(jsonb_build_object(
        'hour', hour,
        'occupiedSeconds', occupied_seconds,
        'averageBays', round(avg_bays::numeric, 3),
        'peakBays', round(peak_bays::numeric, 3)
      ) order by hour)
      from by_hour
    ), '[]'::jsonb),
    'days', coalesce((
      select jsonb_agg(jsonb_build_object(
        'day', d.day,
        'occupiedSeconds', d.occupied_seconds,
        'visits', coalesce(v.n, 0)
      ) order by d.day)
      from by_day d
      left join (select day, visits as n from day_visits) v on v.day = d.day
    ), '[]'::jsonb)
  ) into v_result;

  return v_result;
end;
$$;

revoke all on function public.admin_bay_usage(uuid, timestamptz, timestamptz) from public, anon;
grant execute on function public.admin_bay_usage(uuid, timestamptz, timestamptz) to authenticated;

-- Keep legacy reservations (including any pre-existing overlaps) intact.
create index bookings_live_vehicle_idx on public.bookings (vehicle_id, scheduled_arrival_at)
  where status in ('confirmed', 'checked_in') and not is_test;

create function app_private.guard_vehicle_reservation()
returns trigger
language plpgsql set search_path = ''
as $$
begin
  -- The vehicle row serializes reservations across bays and facilities.
  perform 1 from public.vehicles where id = new.vehicle_id for no key update;
  if exists (
    select 1 from public.bookings b
    where b.vehicle_id = new.vehicle_id and b.slot_id <> new.slot_id
      and b.status in ('confirmed', 'checked_in') and not b.is_test
      and (
        tstzrange(b.scheduled_arrival_at, b.blocked_until, '[)')
          && tstzrange(new.scheduled_arrival_at, new.blocked_until, '[)')
        or (b.status = 'checked_in' and new.scheduled_arrival_at <= now() + interval '15 minutes')
      )
  ) then
    raise exception 'VEHICLE_RESERVATION_CONFLICT' using errcode = 'P0001';
  end if;
  return new;
end;
$$;
create trigger bookings_z_guard_vehicle_reservation
  before insert on public.bookings
  for each row when (new.status = 'confirmed' and not new.is_test)
  execute function app_private.guard_vehicle_reservation();
revoke all on function app_private.guard_vehicle_reservation() from public, anon, authenticated;

-- One transaction, one existing booking/pass per vehicle. No partial batches,
-- client-provided prices, or new ticket/visit lifecycle.
create function public.reserve_multiple_bays(
  p_facility_id uuid,
  p_vehicle_ids uuid[],
  p_arrival timestamptz,
  p_departure timestamptz,
  p_preferred_slot_id uuid default null
)
returns jsonb
language plpgsql security definer set search_path = ''
as $$
declare
  v_user uuid := auth.uid();
  v_quantity int := cardinality(p_vehicle_ids);
  v_owned_count int;
  v_item record;
  v_slot_id uuid;
  v_result jsonb := '[]'::jsonb;
begin
  if v_user is null or not app_private.is_active(v_user) then
    raise exception 'UNAUTHENTICATED' using errcode = '42501';
  end if;
  if p_arrival is null or p_departure is null
     or p_departure <= p_arrival or p_arrival < now() - interval '60 seconds' then
    raise exception 'INVALID_WINDOW' using errcode = '22023';
  end if;
  if v_quantity is null or v_quantity < 1 or array_ndims(p_vehicle_ids) <> 1
     or (select count(distinct id) from unnest(p_vehicle_ids) as u(id)) <> v_quantity then
    raise exception 'SELECT_DISTINCT_VEHICLES' using errcode = '22023';
  end if;
  if not exists (select 1 from public.facilities where id = p_facility_id and status = 'active') then
    raise exception 'FACILITY_DISABLED' using errcode = 'P0001';
  end if;
  if v_quantity > (select count(*) from public.parking_slots where facility_id = p_facility_id
    and operational_availability = 'available') then
    raise exception 'INSUFFICIENT_AVAILABLE_BAYS' using errcode = 'P0001';
  end if;

  -- Lock vehicles in stable order. Skip bays locked by another writer: a
  -- legacy single-booking RPC may already hold a bay while waiting on a
  -- vehicle. Do not deadlock or reserve from a stale pre-lock snapshot.
  perform 1 from public.vehicles
  where id = any(p_vehicle_ids) and user_id = v_user and archived_at is null
  order by id for no key update;
  get diagnostics v_owned_count = row_count;
  if v_owned_count <> v_quantity then
    raise exception 'RESERVATION_VEHICLE_NOT_FOUND' using errcode = 'P0002';
  end if;

  for v_item in
    select v.id, v.vehicle_type, u.position
    from unnest(p_vehicle_ids) with ordinality as u(id, position)
    join public.vehicles v on v.id = u.id
    order by case when p_preferred_slot_id is not null and u.position = 1 then 0
                  when v.vehicle_type = 'car' then 1 else 2 end, u.position
  loop
    select s.id into v_slot_id from public.parking_slots s
    where s.facility_id = p_facility_id and s.operational_availability = 'available'
      and (p_preferred_slot_id is null or v_item.position <> 1 or s.id = p_preferred_slot_id)
      and ((s.slot_type = 'car' and v_item.vehicle_type in ('car', 'ev'))
           or (s.slot_type = 'ev' and v_item.vehicle_type = 'ev')
           or (s.slot_type = 'motorcycle' and v_item.vehicle_type = 'motorcycle'))
      and public.slot_window_available(s.id, p_arrival, p_departure)
    order by (s.slot_type = v_item.vehicle_type) desc, s.code, s.id
    limit 1 for update of s skip locked;
    if not found then
      if p_preferred_slot_id is not null and v_item.position = 1 then
        raise exception 'PREFERRED_BAY_UNAVAILABLE' using errcode = 'P0001';
      end if;
      raise exception 'INSUFFICIENT_AVAILABLE_BAYS' using errcode = 'P0001';
    end if;
    v_result := v_result || jsonb_build_array(
      public.create_booking(v_slot_id, v_item.id, p_arrival, p_departure)
      || jsonb_build_object('position', v_item.position)
    );
  end loop;
  return (select jsonb_agg(item - 'position' order by (item ->> 'position')::int)
          from jsonb_array_elements(v_result) as result(item));
end;
$$;
revoke all on function public.reserve_multiple_bays(uuid, uuid[], timestamptz, timestamptz, uuid)
  from public, anon, authenticated;
grant execute on function public.reserve_multiple_bays(uuid, uuid[], timestamptz, timestamptz, uuid)
  to authenticated;

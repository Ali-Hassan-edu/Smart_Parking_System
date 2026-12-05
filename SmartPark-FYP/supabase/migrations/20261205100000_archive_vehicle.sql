-- Drivers cannot delete vehicle rows (bookings and receipts reference them),
-- so "Remove vehicle" archives the vehicle instead.

alter table public.vehicles
  drop constraint if exists vehicles_user_id_registration_number_key;

create unique index if not exists vehicles_active_plate_idx
  on public.vehicles (user_id, registration_number)
  where archived_at is null;

create or replace function public.archive_vehicle(p_vehicle uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user uuid := auth.uid();
  v_owner uuid;
  v_default boolean;
begin
  if v_user is null then
    raise exception 'UNAUTHENTICATED' using errcode = 'P0001';
  end if;

  select user_id, is_default into v_owner, v_default
  from public.vehicles
  where id = p_vehicle and archived_at is null
  for update;

  if v_owner is null or v_owner <> v_user then
    raise exception 'VEHICLE_NOT_FOUND' using errcode = 'P0001';
  end if;

  if exists (
    select 1 from public.bookings
    where vehicle_id = p_vehicle and status in ('confirmed', 'checked_in')
  ) then
    raise exception 'VEHICLE_IN_USE' using errcode = 'P0001';
  end if;

  update public.vehicles
  set archived_at = now(), is_default = false
  where id = p_vehicle;

  if v_default then
    update public.vehicles
    set is_default = true
    where id = (
      select id from public.vehicles
      where user_id = v_user and archived_at is null
      order by created_at
      limit 1
    );
  end if;
end;
$$;

revoke all on function public.archive_vehicle(uuid) from public, anon;
grant execute on function public.archive_vehicle(uuid) to authenticated;

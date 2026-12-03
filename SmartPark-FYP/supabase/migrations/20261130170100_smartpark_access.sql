-- Helpers stay out of the Data API. Boolean checks are the only functions granted to clients.

create or replace function app_private.is_admin(uid uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = uid and role = 'administrator' and status = 'active'
  );
$$;

create or replace function app_private.is_active(uid uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = uid and status = 'active'
  );
$$;

create or replace function app_private.can_operate(uid uuid, facility uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.profiles p
    where p.id = uid
      and p.status = 'active'
      and (
        p.role = 'administrator'
        or (
          p.role = 'operator'
          and exists (
            select 1 from public.user_facility_access a
            where a.user_id = uid and a.facility_id = facility
          )
        )
      )
  );
$$;

create or replace function app_private.slot_is_reserved(p_slot uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.bookings b
    where b.slot_id = p_slot
      and b.status in ('confirmed', 'checked_in')
      and b.scheduled_arrival_at <= now()
      and b.blocked_until > now()
  );
$$;

revoke all on function app_private.is_admin(uuid) from public;
revoke all on function app_private.is_active(uuid) from public;
revoke all on function app_private.can_operate(uuid, uuid) from public;
revoke all on function app_private.slot_is_reserved(uuid) from public;
grant usage on schema app_private to authenticated, anon;
grant execute on function app_private.is_admin(uuid) to authenticated;
grant execute on function app_private.is_active(uuid) to authenticated;
grant execute on function app_private.can_operate(uuid, uuid) to authenticated;
grant execute on function app_private.slot_is_reserved(uuid) to anon, authenticated;
grant execute on function public.set_updated_at() to authenticated;

create or replace function app_private.prevent_privilege_change()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.role is distinct from old.role or new.status is distinct from old.status then
    if current_user not in ('postgres', 'supabase_admin')
       and not app_private.is_admin(auth.uid()) then
      raise exception 'FORBIDDEN' using errcode = '42501';
    end if;
  end if;
  if new.id is distinct from old.id then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  return new;
end;
$$;

revoke all on function app_private.prevent_privilege_change() from public;

create trigger profiles_no_escalation
  before update on public.profiles
  for each row execute function app_private.prevent_privilege_change();

create or replace function app_private.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, email, full_name, role, status)
  values (
    new.id,
    coalesce(new.email, ''),
    coalesce(new.raw_user_meta_data ->> 'full_name', ''),
    'driver',
    'active'
  );
  insert into public.wallets (user_id) values (new.id);
  return new;
end;
$$;

revoke all on function app_private.handle_new_user() from public;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function app_private.handle_new_user();

create or replace view public.slot_board
with (security_invoker = true) as
select
  s.id,
  s.facility_id,
  s.floor_id,
  s.zone_id,
  s.code,
  s.slot_type,
  s.physical_occupancy,
  s.operational_availability,
  s.geometry,
  s.width_cm,
  s.length_cm,
  vs.device_id,
  vs.health_status,
  vs.confirmed_occupancy,
  vs.last_heartbeat_at,
  app_private.slot_is_reserved(s.id) as currently_reserved
from public.parking_slots s
left join public.virtual_sensors vs on vs.slot_id = s.id;

do $$
declare
  t text;
begin
  foreach t in array array[
    'profiles', 'user_facility_access', 'facilities', 'parking_floors', 'parking_zones',
    'parking_slots', 'parking_layouts', 'gates', 'vehicles', 'pricing_rules', 'bookings',
    'parking_tickets', 'parking_sessions', 'gate_events', 'wallets', 'wallet_transactions',
    'payments', 'receipts', 'virtual_sensors', 'sensor_events', 'sensor_health_events',
    'simulation_runs', 'simulation_events', 'simulator_settings', 'notifications', 'alerts',
    'occupancy_snapshots', 'parking_predictions', 'report_exports', 'audit_logs', 'system_settings'
  ]
  loop
    execute format('alter table public.%I enable row level security', t);
    execute format('revoke all on table public.%I from public, anon, authenticated', t);
  end loop;
end $$;

grant select on public.facilities, public.parking_floors, public.parking_zones,
  public.parking_slots, public.parking_layouts, public.gates, public.pricing_rules,
  public.occupancy_snapshots, public.parking_predictions, public.slot_board
  to anon, authenticated;

grant select on public.virtual_sensors to anon, authenticated;

grant select, update on public.profiles to authenticated;
grant select, insert, update on public.vehicles to authenticated;
grant select on public.bookings, public.parking_tickets, public.parking_sessions,
  public.wallets, public.wallet_transactions, public.payments, public.receipts,
  public.notifications
  to authenticated;
grant select, update on public.alerts to authenticated;
grant select on public.gate_events, public.sensor_events, public.sensor_health_events,
  public.simulation_events, public.simulation_runs, public.audit_logs,
  public.user_facility_access, public.system_settings, public.report_exports,
  public.simulator_settings
  to authenticated;

grant insert, update, delete on public.facilities, public.parking_floors, public.parking_zones,
  public.parking_slots, public.parking_layouts, public.gates, public.pricing_rules
  to authenticated;

create policy profiles_select on public.profiles
  for select to authenticated
  using (id = (select auth.uid()) or app_private.is_admin((select auth.uid())));

create policy profiles_update on public.profiles
  for update to authenticated
  using (id = (select auth.uid()) or app_private.is_admin((select auth.uid())))
  with check (id = (select auth.uid()) or app_private.is_admin((select auth.uid())));

create policy vehicles_all on public.vehicles
  for all to authenticated
  using (user_id = (select auth.uid()) or app_private.is_admin((select auth.uid())))
  with check (user_id = (select auth.uid()) or app_private.is_admin((select auth.uid())));

create policy facilities_read on public.facilities
  for select to anon, authenticated using (true);
create policy floors_read on public.parking_floors
  for select to anon, authenticated using (true);
create policy zones_read on public.parking_zones
  for select to anon, authenticated using (true);
create policy slots_read on public.parking_slots
  for select to anon, authenticated using (true);
create policy layouts_read on public.parking_layouts
  for select to anon, authenticated using (true);
create policy gates_read on public.gates
  for select to anon, authenticated using (true);
create policy pricing_read on public.pricing_rules
  for select to anon, authenticated using (true);
create policy sensors_read on public.virtual_sensors
  for select to anon, authenticated using (true);
create policy snapshots_read on public.occupancy_snapshots
  for select to anon, authenticated using (true);
create policy predictions_read on public.parking_predictions
  for select to anon, authenticated using (true);

create policy facilities_admin on public.facilities
  for all to authenticated
  using (app_private.is_admin((select auth.uid())))
  with check (app_private.is_admin((select auth.uid())));
create policy floors_admin on public.parking_floors
  for all to authenticated
  using (app_private.is_admin((select auth.uid())))
  with check (app_private.is_admin((select auth.uid())));
create policy zones_admin on public.parking_zones
  for all to authenticated
  using (app_private.is_admin((select auth.uid())))
  with check (app_private.is_admin((select auth.uid())));
create policy slots_admin on public.parking_slots
  for all to authenticated
  using (app_private.is_admin((select auth.uid())))
  with check (app_private.is_admin((select auth.uid())));
create policy layouts_admin on public.parking_layouts
  for all to authenticated
  using (app_private.is_admin((select auth.uid())))
  with check (app_private.is_admin((select auth.uid())));
create policy gates_admin on public.gates
  for all to authenticated
  using (app_private.is_admin((select auth.uid())))
  with check (app_private.is_admin((select auth.uid())));
create policy pricing_admin on public.pricing_rules
  for all to authenticated
  using (app_private.is_admin((select auth.uid())))
  with check (app_private.is_admin((select auth.uid())));

create policy bookings_select on public.bookings
  for select to authenticated
  using (
    user_id = (select auth.uid())
    or app_private.can_operate((select auth.uid()), facility_id)
  );

create policy tickets_select on public.parking_tickets
  for select to authenticated
  using (
    exists (
      select 1 from public.bookings b
      where b.id = booking_id and b.user_id = (select auth.uid())
    )
    or exists (
      select 1 from public.bookings b
      where b.id = booking_id
        and app_private.can_operate((select auth.uid()), b.facility_id)
    )
  );

create policy sessions_select on public.parking_sessions
  for select to authenticated
  using (
    user_id = (select auth.uid())
    or app_private.can_operate((select auth.uid()), facility_id)
  );

create policy wallets_select on public.wallets
  for select to authenticated
  using (user_id = (select auth.uid()) or app_private.is_admin((select auth.uid())));

create policy wallet_tx_select on public.wallet_transactions
  for select to authenticated
  using (wallet_user_id = (select auth.uid()) or app_private.is_admin((select auth.uid())));

create policy payments_select on public.payments
  for select to authenticated
  using (user_id = (select auth.uid()) or app_private.is_admin((select auth.uid())));

create policy receipts_select on public.receipts
  for select to authenticated
  using (user_id = (select auth.uid()) or app_private.is_admin((select auth.uid())));

create policy notifications_select on public.notifications
  for select to authenticated
  using (user_id = (select auth.uid()));

create policy notifications_update on public.notifications
  for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy alerts_select on public.alerts
  for select to authenticated
  using (app_private.can_operate((select auth.uid()), facility_id));

create policy alerts_update on public.alerts
  for update to authenticated
  using (app_private.can_operate((select auth.uid()), facility_id))
  with check (app_private.can_operate((select auth.uid()), facility_id));

create policy gate_events_select on public.gate_events
  for select to authenticated
  using (
    app_private.can_operate((select auth.uid()), facility_id)
    or exists (
      select 1 from public.bookings b
      where b.id = booking_id and b.user_id = (select auth.uid())
    )
  );

create policy sensor_events_select on public.sensor_events
  for select to authenticated
  using (app_private.can_operate((select auth.uid()), facility_id));

create policy health_events_select on public.sensor_health_events
  for select to authenticated
  using (app_private.can_operate((select auth.uid()), facility_id));

create policy access_select on public.user_facility_access
  for select to authenticated
  using (user_id = (select auth.uid()) or app_private.is_admin((select auth.uid())));

create policy access_admin on public.user_facility_access
  for all to authenticated
  using (app_private.is_admin((select auth.uid())))
  with check (app_private.is_admin((select auth.uid())));

create policy settings_admin on public.system_settings
  for select to authenticated
  using (app_private.is_admin((select auth.uid())));

create policy audit_admin on public.audit_logs
  for select to authenticated
  using (app_private.is_admin((select auth.uid())));

create policy reports_admin on public.report_exports
  for select to authenticated
  using (requested_by = (select auth.uid()) or app_private.is_admin((select auth.uid())));

create policy sim_runs_select on public.simulation_runs
  for select to authenticated
  using (app_private.can_operate((select auth.uid()), facility_id));

create policy sim_events_select on public.simulation_events
  for select to authenticated
  using (app_private.can_operate((select auth.uid()), facility_id));

create policy sim_settings_select on public.simulator_settings
  for select to authenticated
  using (app_private.can_operate((select auth.uid()), facility_id));

grant update on public.notifications to authenticated;

alter publication supabase_realtime add table public.parking_slots;
alter publication supabase_realtime add table public.bookings;
alter publication supabase_realtime add table public.parking_sessions;
alter publication supabase_realtime add table public.virtual_sensors;
alter publication supabase_realtime add table public.wallets;
alter publication supabase_realtime add table public.notifications;
alter publication supabase_realtime add table public.alerts;

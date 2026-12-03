insert into public.facilities (id, name, address, timezone, hero_image_path)
values (
  '11111111-1111-4111-8111-111111111111',
  'SmartPark Central',
  'SmartPark Central demonstration facility',
  'Asia/Karachi',
  'assets/images/facilities/smartpark_central.png'
)
on conflict (id) do nothing;

insert into public.parking_floors (id, facility_id, name, level_index)
values (
  '22222222-2222-4222-8222-222222222222',
  '11111111-1111-4111-8111-111111111111',
  'Ground Floor',
  0
)
on conflict (id) do nothing;

insert into public.parking_zones (id, facility_id, floor_id, code, name, vehicle_class)
values
  ('33333333-3333-4333-8333-333333333331', '11111111-1111-4111-8111-111111111111', '22222222-2222-4222-8222-222222222222', 'A', 'Zone A — Car Parking', 'car'),
  ('33333333-3333-4333-8333-333333333332', '11111111-1111-4111-8111-111111111111', '22222222-2222-4222-8222-222222222222', 'B', 'Zone B — Motorcycle Parking', 'motorcycle')
on conflict (id) do nothing;

insert into public.parking_slots (
  id, facility_id, floor_id, zone_id, code, slot_type, geometry, width_cm, length_cm
)
values
  ('44444444-4444-4444-8444-444444444401', '11111111-1111-4111-8111-111111111111', '22222222-2222-4222-8222-222222222222', '33333333-3333-4333-8333-333333333331', 'A-01', 'car', '{"x":40,"y":40,"width":80,"height":48}'::jsonb, 250, 500),
  ('44444444-4444-4444-8444-444444444402', '11111111-1111-4111-8111-111111111111', '22222222-2222-4222-8222-222222222222', '33333333-3333-4333-8333-333333333331', 'A-02', 'car', '{"x":140,"y":40,"width":80,"height":48}'::jsonb, 250, 500),
  ('44444444-4444-4444-8444-444444444403', '11111111-1111-4111-8111-111111111111', '22222222-2222-4222-8222-222222222222', '33333333-3333-4333-8333-333333333331', 'A-03', 'car', '{"x":240,"y":40,"width":80,"height":48}'::jsonb, 250, 500),
  ('44444444-4444-4444-8444-444444444404', '11111111-1111-4111-8111-111111111111', '22222222-2222-4222-8222-222222222222', '33333333-3333-4333-8333-333333333331', 'A-04', 'car', '{"x":340,"y":40,"width":80,"height":48}'::jsonb, 250, 500),
  ('44444444-4444-4444-8444-444444444405', '11111111-1111-4111-8111-111111111111', '22222222-2222-4222-8222-222222222222', '33333333-3333-4333-8333-333333333332', 'B-01', 'motorcycle', '{"x":40,"y":200,"width":80,"height":48}'::jsonb, 120, 230),
  ('44444444-4444-4444-8444-444444444406', '11111111-1111-4111-8111-111111111111', '22222222-2222-4222-8222-222222222222', '33333333-3333-4333-8333-333333333332', 'B-02', 'motorcycle', '{"x":140,"y":200,"width":80,"height":48}'::jsonb, 120, 230)
on conflict (id) do nothing;

insert into public.virtual_sensors (id, facility_id, slot_id, device_id)
values
  ('55555555-5555-4555-8555-555555555501', '11111111-1111-4111-8111-111111111111', '44444444-4444-4444-8444-444444444401', 'sensor-a-01'),
  ('55555555-5555-4555-8555-555555555502', '11111111-1111-4111-8111-111111111111', '44444444-4444-4444-8444-444444444402', 'sensor-a-02'),
  ('55555555-5555-4555-8555-555555555503', '11111111-1111-4111-8111-111111111111', '44444444-4444-4444-8444-444444444403', 'sensor-a-03'),
  ('55555555-5555-4555-8555-555555555504', '11111111-1111-4111-8111-111111111111', '44444444-4444-4444-8444-444444444404', 'sensor-a-04'),
  ('55555555-5555-4555-8555-555555555505', '11111111-1111-4111-8111-111111111111', '44444444-4444-4444-8444-444444444405', 'sensor-b-01'),
  ('55555555-5555-4555-8555-555555555506', '11111111-1111-4111-8111-111111111111', '44444444-4444-4444-8444-444444444406', 'sensor-b-02')
on conflict (id) do nothing;

insert into public.gates (id, facility_id, code, direction, geometry)
values
  ('66666666-6666-4666-8666-666666666601', '11111111-1111-4111-8111-111111111111', 'ENTRY', 'entry', '{"x":20,"y":140}'::jsonb),
  ('66666666-6666-4666-8666-666666666602', '11111111-1111-4111-8111-111111111111', 'EXIT', 'exit', '{"x":460,"y":140}'::jsonb)
on conflict (id) do nothing;

insert into public.parking_layouts (id, facility_id, floor_id, name, lane)
values (
  '77777777-7777-4777-8777-777777777777',
  '11111111-1111-4111-8111-111111111111',
  '22222222-2222-4222-8222-222222222222',
  'Ground Floor default',
  '{"x":40,"y":120,"width":380,"height":40}'::jsonb
)
on conflict (id) do nothing;

insert into public.pricing_rules (
  facility_id, vehicle_class, first_hour_minor, next_hour_minor, minimum_fee_minor,
  peak_start, peak_end, peak_multiplier_bps
)
select
  '11111111-1111-4111-8111-111111111111',
  v.class,
  v.first_hour,
  v.next_hour,
  v.first_hour,
  '17:00',
  '20:00',
  12500
from (values
  ('car', 20000, 10000),
  ('motorcycle', 8000, 4000)
) as v(class, first_hour, next_hour)
where not exists (
  select 1 from public.pricing_rules
  where facility_id = '11111111-1111-4111-8111-111111111111'
    and vehicle_class = v.class
);

insert into public.simulator_settings (facility_id)
values ('11111111-1111-4111-8111-111111111111')
on conflict (facility_id) do nothing;

insert into public.system_settings (key, value)
values ('demo', '{"mode":"demonstration","currency":"PKR","wallet":"SmartPark Demo Wallet"}'::jsonb)
on conflict (key) do nothing;

insert into public.occupancy_snapshots (facility_id, observed_at, occupied_count, available_count, source)
select
  '11111111-1111-4111-8111-111111111111',
  gs,
  case when extract(hour from gs at time zone 'Asia/Karachi') between 8 and 18 then 4 else 1 end,
  case when extract(hour from gs at time zone 'Asia/Karachi') between 8 and 18 then 2 else 5 end,
  'demonstration'
from generate_series(
  date_trunc('hour', now() - interval '7 days'),
  date_trunc('hour', now()),
  interval '1 hour'
) as gs
on conflict (facility_id, observed_at) do nothing;

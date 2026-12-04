-- Expand SmartPark Central from 6 bays to 40 aligned bays.
-- Existing A-01..A-04 and B-01..B-02 keep their ids. New codes are inserted.
-- Coordinates match YardDesign (960 by 420) in the Flutter yard painter.

with cols as (
  select generated.i, 48 + generated.i * 90 as x
  from generate_series(0, 9) as generated(i)
),
rows as (
  select *
  from (
    values
      (1, 'A', 1, 'car', '33333333-3333-4333-8333-333333333331'::uuid, 128, 52, 250, 500),
      (2, 'A', 11, 'car', '33333333-3333-4333-8333-333333333331'::uuid, 20, 52, 250, 500),
      (3, 'A', 21, 'car', '33333333-3333-4333-8333-333333333331'::uuid, 240, 52, 250, 500),
      (4, 'B', 1, 'motorcycle', '33333333-3333-4333-8333-333333333332'::uuid, 348, 48, 120, 230)
  ) as layout(row_no, prefix, start_num, slot_type, zone_id, y, height, width_cm, length_cm)
),
planned as (
  select
    rows.prefix || '-' || lpad((rows.start_num + cols.i)::text, 2, '0') as code,
    rows.slot_type,
    rows.zone_id,
    rows.width_cm,
    rows.length_cm,
    jsonb_build_object('x', cols.x, 'y', rows.y, 'width', 72, 'height', rows.height) as geometry
  from rows
  cross join cols
)
insert into public.parking_slots (
  facility_id, floor_id, zone_id, code, slot_type, geometry, width_cm, length_cm
)
select
  '11111111-1111-4111-8111-111111111111',
  '22222222-2222-4222-8222-222222222222',
  planned.zone_id,
  planned.code,
  planned.slot_type,
  planned.geometry,
  planned.width_cm,
  planned.length_cm
from planned
on conflict (facility_id, code) do update
set
  zone_id = excluded.zone_id,
  slot_type = excluded.slot_type,
  geometry = excluded.geometry,
  width_cm = excluded.width_cm,
  length_cm = excluded.length_cm,
  updated_at = now();

insert into public.virtual_sensors (facility_id, slot_id, device_id)
select
  slot.facility_id,
  slot.id,
  'sensor-' || lower(slot.code)
from public.parking_slots as slot
where slot.facility_id = '11111111-1111-4111-8111-111111111111'
on conflict (slot_id) do nothing;

update public.gates
set geometry = '{"x":36,"y":210}'::jsonb
where id = '66666666-6666-4666-8666-666666666601';

update public.gates
set geometry = '{"x":924,"y":210}'::jsonb
where id = '66666666-6666-4666-8666-666666666602';

update public.parking_layouts
set lane = '{"designWidth":960,"designHeight":420,"x":16,"y":192,"width":928,"height":36}'::jsonb
where id = '77777777-7777-4777-8777-777777777777';

-- The booking owner records that their own vehicle is in the assigned bay.
-- This is the driver path when no operator is confirming the visit.

create or replace function public.park_own_vehicle(p_session_id uuid)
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
  if not found or v_session.user_id <> auth.uid() then
    raise exception 'SESSION_NOT_FOUND' using errcode = 'P0002';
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

  update public.parking_slots
  set physical_occupancy = 'occupied'
  where id = v_session.slot_id;

  update public.virtual_sensors
  set confirmed_occupancy = 'occupied',
      pending_occupancy = null,
      pending_count = 0,
      last_heartbeat_at = now()
  where slot_id = v_session.slot_id;

  return jsonb_build_object('sessionId', v_session.id, 'phase', 'parked', 'idempotent', false);
end;
$$;

revoke all on function public.park_own_vehicle(uuid) from public;
grant execute on function public.park_own_vehicle(uuid) to authenticated;

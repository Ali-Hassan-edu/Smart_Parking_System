-- The operator can see the plate and payment state for a visit at their facility.
-- This does not let them change a driver's vehicle or wallet.

create policy vehicles_operate_select on public.vehicles
  for select to authenticated
  using (
    exists (
      select 1 from public.bookings b
      where b.vehicle_id = vehicles.id
        and b.status in ('confirmed', 'checked_in')
        and app_private.can_operate((select auth.uid()), b.facility_id)
    )
  );

create policy payments_operate_select on public.payments
  for select to authenticated
  using (
    exists (
      select 1 from public.parking_sessions s
      where s.id = payments.session_id
        and app_private.can_operate((select auth.uid()), s.facility_id)
    )
  );

-- Fills the confirmation notice with the facility-local day, time, and bay.
-- Runs before the row is stored, so the booking function does not need to change.

create or replace function public.describe_booking_notice()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_booking public.bookings;
  v_code text;
  v_tz text;
  v_when text;
begin
  if new.kind <> 'booking_confirmed' or new.related_id is null then
    return new;
  end if;

  select * into v_booking
  from public.bookings
  where id = new.related_id;
  if not found then
    return new;
  end if;

  select s.code, coalesce(f.timezone, 'Asia/Karachi')
    into v_code, v_tz
  from public.parking_slots s
  join public.facilities f on f.id = s.facility_id
  where s.id = v_booking.slot_id;

  v_when := to_char(v_booking.scheduled_arrival_at at time zone v_tz, 'DD Mon YYYY, HH12:MI AM');
  new.title := 'Booking confirmed';
  new.body := 'Your booking '
    || coalesce(v_booking.reference_code, '')
    || ' is confirmed for '
    || v_when
    || ' at bay '
    || coalesce(v_code, '')
    || '.';
  return new;
end;
$$;

revoke all on function public.describe_booking_notice() from public;

drop trigger if exists describe_booking_notice on public.notifications;

create trigger describe_booking_notice
  before insert on public.notifications
  for each row execute function public.describe_booking_notice();

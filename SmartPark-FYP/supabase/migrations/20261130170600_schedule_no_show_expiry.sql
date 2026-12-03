-- Runs the existing expire_no_shows function every minute on the hosted project.
create extension if not exists pg_cron with schema pg_catalog;

select cron.schedule(
  'expire-smartpark-no-shows',
  '* * * * *',
  $$select public.expire_no_shows();$$
);

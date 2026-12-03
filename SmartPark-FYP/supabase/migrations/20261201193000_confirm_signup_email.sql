-- Demonstration signup can sign in immediately.
-- GoTrue still decides the signup response from its mailer setting, so the
-- app signs in again after this trigger confirms the address.

create or replace function app_private.confirm_signup_email()
returns trigger
language plpgsql
security definer
set search_path = auth, public
as $$
begin
  update auth.users
  set email_confirmed_at = coalesce(email_confirmed_at, now())
  where id = new.id
    and email_confirmed_at is null;
  return new;
end;
$$;

revoke all on function app_private.confirm_signup_email() from public;

drop trigger if exists confirm_signup_email on auth.users;

create trigger confirm_signup_email
  after insert on auth.users
  for each row execute function app_private.confirm_signup_email();

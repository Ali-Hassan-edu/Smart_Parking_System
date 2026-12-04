-- A signed-in user could change their own role or status: the guard trigger runs as its owner, so its
-- current_user check always passed. Judge the caller by auth.uid() instead, and only let people edit their name.

create or replace function app_private.prevent_privilege_change()
returns trigger
language plpgsql
security definer
set search_path to 'public'
as $function$
begin
  if new.id is distinct from old.id then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  if (new.role is distinct from old.role or new.status is distinct from old.status)
     and auth.uid() is not null
     and not app_private.is_admin(auth.uid()) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  return new;
end;
$function$;

revoke update on public.profiles from anon, authenticated;
grant update (full_name) on public.profiles to authenticated;

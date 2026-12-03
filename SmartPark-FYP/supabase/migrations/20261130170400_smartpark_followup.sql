-- Applied on the hosted project after the first schema pass.
alter extension btree_gist set schema extensions;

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

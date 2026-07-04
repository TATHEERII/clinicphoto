create or replace function public.check_org_name_exists(p_name text)
returns boolean
language sql
security definer
set search_path = public, extensions
as $$
  select exists (
    select 1
    from public.organizations
    where lower(name) = lower(p_name)
       or lower(slug) = lower(replace(replace(lower(p_name), ' ', '-'), '_', '-'))
  );
$$;

revoke all on function public.check_org_name_exists(text) from public;
grant execute on function public.check_org_name_exists(text) to anon;
grant execute on function public.check_org_name_exists(text) to authenticated;

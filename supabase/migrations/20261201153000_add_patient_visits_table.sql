create extension if not exists pgcrypto;

create table if not exists public.patient_visits (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  patient_name text not null,
  patient_phone text not null,
  image_url text,
  image_base64 text,
  visit_date timestamptz default now(),
  created_at timestamptz default now()
);

create index if not exists idx_patient_visits_org on public.patient_visits(organization_id);
create index if not exists idx_patient_visits_patient_name on public.patient_visits(patient_name);
create index if not exists idx_patient_visits_patient_phone on public.patient_visits(patient_phone);
create index if not exists idx_patient_visits_visit_date on public.patient_visits(visit_date desc);

alter table public.patient_visits enable row level security;

drop policy if exists "Users can view patient visits in their org" on public.patient_visits;
drop policy if exists "Users can insert patient visits in their org" on public.patient_visits;
drop policy if exists "Users can delete patient visits in their org" on public.patient_visits;

create policy "patient_visits_select_org"
  on public.patient_visits
  for select
  to authenticated
  using (
    exists (
      select 1
      from public.organization_members
      where organization_members.organization_id = patient_visits.organization_id
        and organization_members.user_id = auth.uid()
    )
  );

create policy "patient_visits_insert_org"
  on public.patient_visits
  for insert
  to authenticated
  with check (
    exists (
      select 1
      from public.organization_members
      where organization_members.organization_id = patient_visits.organization_id
        and organization_members.user_id = auth.uid()
    )
  );

create policy "patient_visits_delete_org"
  on public.patient_visits
  for delete
  to authenticated
  using (
    exists (
      select 1
      from public.organization_members
      where organization_members.organization_id = patient_visits.organization_id
        and organization_members.user_id = auth.uid()
    )
  );

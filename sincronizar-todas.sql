begin;

create table if not exists public.central_course (
  owner_id uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  revision integer not null default 1,
  content jsonb not null,
  check (jsonb_typeof(content) = 'object')
);
alter table public.central_course enable row level security;
revoke all on public.central_course from anon, authenticated;
grant select, insert, update on public.central_course to authenticated;
drop policy if exists central_course_admin on public.central_course;
create policy central_course_admin on public.central_course
  for all to authenticated
  using (owner_id = (select auth.uid()) and owner_id = '3cc90891-20ae-432d-a0fc-bd4293aa5fe5'::uuid)
  with check (owner_id = (select auth.uid()) and owner_id = '3cc90891-20ae-432d-a0fc-bd4293aa5fe5'::uuid);

create table if not exists public.central_sync (
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  section text not null,
  revision integer not null default 1,
  payload text not null,
  primary key (owner_id, section)
);
alter table public.central_sync enable row level security;
revoke all on public.central_sync from anon, authenticated;
grant select, insert, update on public.central_sync to authenticated;
drop policy if exists central_sync_admin on public.central_sync;
create policy central_sync_admin on public.central_sync
  for all to authenticated
  using (owner_id = (select auth.uid()) and owner_id = '3cc90891-20ae-432d-a0fc-bd4293aa5fe5'::uuid)
  with check (owner_id = (select auth.uid()) and owner_id = '3cc90891-20ae-432d-a0fc-bd4293aa5fe5'::uuid);

insert into storage.buckets (id, name, public)
values ('minha-central-privado', 'minha-central-privado', false)
on conflict (id) do nothing;

drop policy if exists central_files_admin on storage.objects;
create policy central_files_admin on storage.objects
  for all to authenticated
  using (bucket_id = 'minha-central-privado' and (select auth.uid()) = '3cc90891-20ae-432d-a0fc-bd4293aa5fe5'::uuid)
  with check (bucket_id = 'minha-central-privado' and (select auth.uid()) = '3cc90891-20ae-432d-a0fc-bd4293aa5fe5'::uuid);

notify pgrst, 'reload schema';
commit;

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

notify pgrst, 'reload schema';
commit;

create table public.profiles (
  id uuid primary key references auth.users on delete cascade,
  display_name text not null default '',
  level text not null default 'Beginner',
  interests text[] not null default '{}',
  daily_goal int not null default 6 check (daily_goal between 1 and 50),
  reminder_time text,
  entry_types text[] not null default '{}',
  onboarded boolean not null default false
);

alter table public.profiles enable row level security;
grant select, insert, update on public.profiles to authenticated;

create policy "read own profile" on public.profiles
  for select to authenticated using ((select auth.uid()) = id);
create policy "create own profile" on public.profiles
  for insert to authenticated with check ((select auth.uid()) = id);
create policy "update own profile" on public.profiles
  for update to authenticated
  using ((select auth.uid()) = id) with check ((select auth.uid()) = id);

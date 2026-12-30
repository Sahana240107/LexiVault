alter table public.entries
  add column step int not null default 0 check (step between 0 and 6),
  add column due date,
  add column last_reviewed date,
  add column misses int not null default 0,
  add column confused_with text not null default '';

create table public.reviews (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  entry_id uuid not null references public.entries on delete cascade,
  mode text not null,
  rating text not null check (rating in ('forgot','hard','good','easy')),
  created_at timestamptz not null default now()
);
alter table public.reviews enable row level security;
grant select, insert on public.reviews to authenticated;
create policy "read own reviews" on public.reviews
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "add own reviews" on public.reviews
  for insert to authenticated with check ((select auth.uid()) = user_id);

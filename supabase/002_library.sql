create table public.entries (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  name text not null check (char_length(trim(name)) between 1 and 200),
  type text not null default 'word' check (type in ('word','idiom','phrasal','phrase')),
  meaning text not null default '',
  usage text not null default '',
  example text not null default '',
  context text not null default '',
  category text not null default 'Everyday English',
  favorite boolean not null default false,
  created_at timestamptz not null default now()
);
create table public.collections (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  name text not null check (char_length(trim(name)) between 1 and 40),
  unique (user_id, name)
);
create index on public.entries (user_id, created_at desc);

alter table public.entries enable row level security;
alter table public.collections enable row level security;
grant select, insert, update, delete on public.entries, public.collections to authenticated;

create policy "own entries" on public.entries for all to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "own collections" on public.collections for all to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);

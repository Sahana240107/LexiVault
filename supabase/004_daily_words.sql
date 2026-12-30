create table public.daily_words (
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  day date not null,
  word text not null,
  details jsonb not null,
  primary key (user_id, day)
);

alter table public.daily_words enable row level security;
grant select, insert on public.daily_words to authenticated;

create policy "read own daily words" on public.daily_words
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "add own daily words" on public.daily_words
  for insert to authenticated with check ((select auth.uid()) = user_id);

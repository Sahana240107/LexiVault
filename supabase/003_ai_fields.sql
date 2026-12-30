alter table public.entries
  add column simple text not null default '',
  add column synonyms text[] not null default '{}',
  add column antonyms text[] not null default '{}',
  add column tags text not null default '';

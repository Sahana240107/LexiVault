-- lets a retried sync send the same review twice without duplicating it
alter table public.reviews add column client_id uuid unique;

-- Vitals — cloud sync table
-- Paste this whole file into Supabase → SQL Editor → New query → Run.

create table if not exists public.vitals_state (
  user_id    uuid primary key references auth.users(id) on delete cascade,
  data       jsonb       not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.vitals_state enable row level security;

-- Each person can only ever see and write their own row.
drop policy if exists "vitals_own_row" on public.vitals_state;
create policy "vitals_own_row"
  on public.vitals_state
  for all
  to authenticated
  using      (auth.uid() = user_id)
  with check (auth.uid() = user_id);

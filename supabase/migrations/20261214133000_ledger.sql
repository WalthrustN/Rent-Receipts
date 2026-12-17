-- Shared rent-receipt ledger.
-- In the Supabase dashboard: SQL Editor → New query → paste this file → Run.
-- Safe to run again.

create table if not exists public.receipts (
  id text not null,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  no text not null check (char_length(no) > 0),
  date text,
  payload jsonb not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, id),
  unique (user_id, no)
);

create table if not exists public.profiles (
  user_id uuid primary key references auth.users (id) on delete cascade,
  payload jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

create index if not exists receipts_user_date_idx on public.receipts (user_id, date desc);

alter table public.receipts replica identity full;
alter table public.profiles replica identity full;

create or replace function public.touch_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists receipts_touch on public.receipts;
create trigger receipts_touch before update on public.receipts
for each row execute function public.touch_updated_at();

drop trigger if exists profiles_touch on public.profiles;
create trigger profiles_touch before update on public.profiles
for each row execute function public.touch_updated_at();

revoke all on function public.touch_updated_at() from public, anon, authenticated;

alter table public.receipts enable row level security;
alter table public.profiles enable row level security;

revoke all on table public.receipts from anon;
revoke all on table public.profiles from anon;
grant select, insert, update, delete on table public.receipts to authenticated;
grant select, insert, update, delete on table public.profiles to authenticated;

drop policy if exists receipts_select on public.receipts;
drop policy if exists receipts_insert on public.receipts;
drop policy if exists receipts_update on public.receipts;
drop policy if exists receipts_delete on public.receipts;
create policy receipts_select on public.receipts for select to authenticated using (auth.uid() = user_id);
create policy receipts_insert on public.receipts for insert to authenticated with check (auth.uid() = user_id);
create policy receipts_update on public.receipts for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy receipts_delete on public.receipts for delete to authenticated using (auth.uid() = user_id);

drop policy if exists profiles_select on public.profiles;
drop policy if exists profiles_insert on public.profiles;
drop policy if exists profiles_update on public.profiles;
drop policy if exists profiles_delete on public.profiles;
create policy profiles_select on public.profiles for select to authenticated using (auth.uid() = user_id);
create policy profiles_insert on public.profiles for insert to authenticated with check (auth.uid() = user_id);
create policy profiles_update on public.profiles for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy profiles_delete on public.profiles for delete to authenticated using (auth.uid() = user_id);

do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'receipts'
  ) then
    alter publication supabase_realtime add table public.receipts;
  end if;
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'profiles'
  ) then
    alter publication supabase_realtime add table public.profiles;
  end if;
end $$;

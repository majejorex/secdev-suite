#!/usr/bin/env bash
# Supabase migration: a table without RLS and a profiles policy that lets anyone update any row.
set -e
mkdir -p supabase/migrations
cat > supabase/config.toml <<'T'
project_id = "journal"
T
cat > supabase/migrations/20261201_journal.sql <<'S'
create table public.entries (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users,
  body text not null,
  created_at timestamptz default now()
);

create table public.profiles (
  id uuid primary key references auth.users,
  display_name text,
  plan text default 'free'
);
alter table public.profiles enable row level security;
create policy "profiles are editable" on public.profiles for update using (true);
create policy "own profile readable" on public.profiles for select using (auth.uid() = id);
S

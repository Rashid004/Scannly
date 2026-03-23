-- ============================================================
-- Scannly Database Schema
-- Run this in the Supabase SQL Editor (Dashboard > SQL Editor)
-- ============================================================

-- ─── Profiles ────────────────────────────────────────────────────────────────
-- Extends Supabase auth.users with additional profile data
create table public.profiles (
  id          uuid references auth.users(id) on delete cascade primary key,
  name        text,
  avatar_url  text,
  created_at  timestamptz default now() not null
);

-- Auto-create profile on sign up
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, name)
  values (new.id, new.raw_user_meta_data->>'name');
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- ─── Scans ───────────────────────────────────────────────────────────────────
create table public.scans (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid references auth.users(id) on delete cascade not null,
  image_url   text,
  raw_text    text not null default '',
  summary     text,
  created_at  timestamptz default now() not null
);

create index idx_scans_user_created on public.scans(user_id, created_at desc);

-- ─── Tasks ───────────────────────────────────────────────────────────────────
create table public.tasks (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid references auth.users(id) on delete cascade not null,
  scan_id      uuid references public.scans(id) on delete set null,
  title        text not null,
  is_completed boolean default false not null,
  due_date     timestamptz,
  created_at   timestamptz default now() not null
);

create index idx_tasks_user on public.tasks(user_id, is_completed);
create index idx_tasks_scan on public.tasks(scan_id);

-- ─── Subscriptions ───────────────────────────────────────────────────────────
create table public.subscriptions (
  id                      uuid primary key default gen_random_uuid(),
  user_id                 uuid references auth.users(id) on delete cascade unique not null,
  stripe_customer_id      text unique,
  stripe_subscription_id  text unique,
  plan                    text default 'free' not null,   -- free | pro | enterprise
  status                  text default 'active' not null, -- active | canceled | past_due | trialing
  current_period_end      timestamptz,
  created_at              timestamptz default now() not null
);

-- ─── Scan Usage ──────────────────────────────────────────────────────────────
-- Tracks monthly scan counts for quota enforcement
create table public.scan_usage (
  user_id     uuid references auth.users(id) on delete cascade not null,
  month_year  text not null,  -- format: YYYY-MM
  count       integer default 0 not null,
  primary key (user_id, month_year)
);

-- Atomic increment function called from Edge Functions
create or replace function public.increment_scan_usage(p_user_id uuid, p_month_year text)
returns void language plpgsql security definer as $$
begin
  insert into public.scan_usage (user_id, month_year, count)
  values (p_user_id, p_month_year, 1)
  on conflict (user_id, month_year)
  do update set count = public.scan_usage.count + 1;
end;
$$;

-- ─── Row Level Security ───────────────────────────────────────────────────────
alter table public.profiles enable row level security;
alter table public.scans enable row level security;
alter table public.tasks enable row level security;
alter table public.subscriptions enable row level security;
alter table public.scan_usage enable row level security;

-- Profiles: users can read/update their own profile
create policy "Users can view own profile"
  on public.profiles for select using (auth.uid() = id);
create policy "Users can update own profile"
  on public.profiles for update using (auth.uid() = id);

-- Scans: users can CRUD their own scans
create policy "Users can manage own scans"
  on public.scans for all using (auth.uid() = user_id);

-- Tasks: users can CRUD their own tasks
create policy "Users can manage own tasks"
  on public.tasks for all using (auth.uid() = user_id);

-- Subscriptions: users can only read their subscription (write via service role)
create policy "Users can view own subscription"
  on public.subscriptions for select using (auth.uid() = user_id);

-- Scan usage: users can view their own usage
create policy "Users can view own usage"
  on public.scan_usage for select using (auth.uid() = user_id);

-- ─── Storage Bucket ───────────────────────────────────────────────────────────
-- Run separately in the Supabase Dashboard (Storage > New Bucket)
-- Or via Supabase CLI: supabase storage create scans --public
--
-- INSERT INTO storage.buckets (id, name, public)
-- VALUES ('scans', 'scans', true);
--
-- create policy "Users can upload their own scan images"
--   on storage.objects for insert
--   with check (bucket_id = 'scans' and auth.uid()::text = (storage.foldername(name))[1]);
--
-- create policy "Anyone can view scan images"
--   on storage.objects for select
--   using (bucket_id = 'scans');
--
-- create policy "Users can delete their own scan images"
--   on storage.objects for delete
--   using (bucket_id = 'scans' and auth.uid()::text = (storage.foldername(name))[1]);

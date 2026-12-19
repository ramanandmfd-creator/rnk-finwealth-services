-- RNK Online Investment Receipt: secure single-admin cloud storage
-- Run in Supabase SQL Editor for the existing RNK project.
create extension if not exists pgcrypto;
create table if not exists public.rnk_receipt_admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);
alter table public.rnk_receipt_admins enable row level security;
create or replace function public.rnk_is_receipt_admin()
returns boolean language sql stable security definer set search_path=public,pg_temp
as $$ select exists(select 1 from public.rnk_receipt_admins where user_id=auth.uid()); $$;
revoke all on function public.rnk_is_receipt_admin() from public;
grant execute on function public.rnk_is_receipt_admin() to authenticated;

create table if not exists public.rnk_online_receipts (
 id uuid primary key default gen_random_uuid(),
 sub_broker_name text, sub_broker_code text,
 receipt_no text not null unique, receipt_date date,
 client_name text not null, client_address text,
 nominee_name text, relation text, bank_name text, bank_branch text,
 account_no text, ifsc_code text, investment_date date, maturity_date date,
 paid_by text, amount_paid text, scheme_name text, scheme_benefit text,
 maturity_amount text, lock_in_period text, notes text,
 created_by uuid not null default auth.uid() references auth.users(id),
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create index if not exists rnk_online_receipts_client_idx on public.rnk_online_receipts(client_name);
create index if not exists rnk_online_receipts_created_idx on public.rnk_online_receipts(created_at desc);
alter table public.rnk_online_receipts enable row level security;
drop policy if exists "RNK receipt admin select" on public.rnk_online_receipts;
create policy "RNK receipt admin select" on public.rnk_online_receipts for select to authenticated using(public.rnk_is_receipt_admin());
drop policy if exists "RNK receipt admin insert" on public.rnk_online_receipts;
create policy "RNK receipt admin insert" on public.rnk_online_receipts for insert to authenticated with check(public.rnk_is_receipt_admin() and created_by=auth.uid());
drop policy if exists "RNK receipt admin update" on public.rnk_online_receipts;
create policy "RNK receipt admin update" on public.rnk_online_receipts for update to authenticated using(public.rnk_is_receipt_admin()) with check(public.rnk_is_receipt_admin());
drop policy if exists "RNK receipt admin delete" on public.rnk_online_receipts;
create policy "RNK receipt admin delete" on public.rnk_online_receipts for delete to authenticated using(public.rnk_is_receipt_admin());
grant select,insert,update,delete on public.rnk_online_receipts to authenticated;
do $$ begin alter publication supabase_realtime add table public.rnk_online_receipts;
exception when duplicate_object then null; when undefined_object then raise notice 'Enable Realtime for rnk_online_receipts in Supabase Dashboard.'; end $$;

-- SETUP ADMIN (one time):
-- 1) Supabase Dashboard > Authentication > Users > Add user; create your private admin email/password.
-- 2) Copy that user's UUID and run:
-- insert into public.rnk_receipt_admins(user_id) values ('PASTE-ADMIN-USER-UUID-HERE');
-- 3) Disable public sign-ups in Authentication settings.
-- Never use a service_role/secret key in this website. The publishable key is safe only with these RLS policies enabled.

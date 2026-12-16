-- RNK FINWEALTH CRM: Employee + Sub-Broker roles and investment ledger
-- Additive migration. Apply ONLY after reviewing and testing in a separate Supabase project.
-- Depends on supabase/client-manager-schema.sql and existing rnk_sub_brokers/rnk_clients tables.
-- This migration does not create Auth users, change existing client ownership, or sync NSE data.

-- Reuse the existing account mapping. Existing accounts remain SUB_BROKER by default.
alter table public.rnk_sub_brokers
  add column if not exists member_role text not null default 'SUB_BROKER'
    check (member_role in ('EMPLOYEE','SUB_BROKER')),
  add column if not exists phone text;

create unique index if not exists rnk_sub_brokers_phone_unique
  on public.rnk_sub_brokers (phone)
  where phone is not null;

create index if not exists rnk_sub_brokers_role_active_idx
  on public.rnk_sub_brokers (member_role, active);

-- Each manual/provider-confirmed SIP or Lumpsum order is stored as a separate ledger row.
-- Keep business flow amounts separate from current portfolio valuation.
create table if not exists public.rnk_investment_entries (
  id uuid primary key default gen_random_uuid(),
  client_id uuid not null references public.rnk_clients(id) on delete restrict,
  member_user_id uuid not null references public.rnk_sub_brokers(user_id) on delete restrict,
  investment_type text not null check (investment_type in ('SIP','LUMPSUM')),
  scheme_name text not null,
  amc_name text,
  amount numeric(18,2) not null check (amount > 0),
  transaction_date date not null,
  status text not null default 'PENDING'
    check (status in ('PENDING','SUCCESS','FAILED','CANCELLED')),
  source text not null default 'MANUAL'
    check (source in ('MANUAL','NSE_MF_INVEST','CAMS','KFINTECH')),
  provider_reference text,
  folio_masked text,
  notes text,
  created_by uuid not null default auth.uid() references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists rnk_investment_entries_member_date_idx
  on public.rnk_investment_entries (member_user_id, transaction_date desc);
create index if not exists rnk_investment_entries_client_date_idx
  on public.rnk_investment_entries (client_id, transaction_date desc);
create index if not exists rnk_investment_entries_status_idx
  on public.rnk_investment_entries (status);

alter table public.rnk_investment_entries enable row level security;

drop policy if exists "RNK admin reads all investment entries" on public.rnk_investment_entries;
create policy "RNK admin reads all investment entries"
  on public.rnk_investment_entries for select to authenticated
  using (public.rnk_is_admin());

drop policy if exists "RNK members read own investment entries" on public.rnk_investment_entries;
create policy "RNK members read own investment entries"
  on public.rnk_investment_entries for select to authenticated
  using (
    member_user_id = auth.uid()
    and exists (
      select 1 from public.rnk_sub_brokers b
      where b.user_id = auth.uid() and b.active = true
    )
  );

drop policy if exists "RNK admin inserts investment entries" on public.rnk_investment_entries;
create policy "RNK admin inserts investment entries"
  on public.rnk_investment_entries for insert to authenticated
  with check (public.rnk_is_admin());

drop policy if exists "RNK members insert own investment entries" on public.rnk_investment_entries;
create policy "RNK members insert own investment entries"
  on public.rnk_investment_entries for insert to authenticated
  with check (
    member_user_id = auth.uid()
    and created_by = auth.uid()
    and exists (
      select 1 from public.rnk_sub_brokers b
      where b.user_id = auth.uid() and b.active = true
    )
    and exists (
      select 1 from public.rnk_clients c
      where c.id = client_id and c.sub_broker_user_id = auth.uid()
    )
  );

drop policy if exists "RNK admin updates investment entries" on public.rnk_investment_entries;
create policy "RNK admin updates investment entries"
  on public.rnk_investment_entries for update to authenticated
  using (public.rnk_is_admin()) with check (public.rnk_is_admin());

drop policy if exists "RNK members update own manual entries" on public.rnk_investment_entries;
create policy "RNK members update own manual entries"
  on public.rnk_investment_entries for update to authenticated
  using (member_user_id = auth.uid() and source = 'MANUAL')
  with check (
    member_user_id = auth.uid()
    and source = 'MANUAL'
    and exists (
      select 1 from public.rnk_clients c
      where c.id = client_id and c.sub_broker_user_id = auth.uid()
    )
  );

drop policy if exists "RNK admin deletes investment entries" on public.rnk_investment_entries;
create policy "RNK admin deletes investment entries"
  on public.rnk_investment_entries for delete to authenticated
  using (public.rnk_is_admin());

revoke all on public.rnk_investment_entries from anon;
grant select, insert, update, delete on public.rnk_investment_entries to authenticated;

-- IMPORTANT:
-- 1. Existing client access remains governed by the current rnk_clients RLS policies.
-- 2. Employee/Sub-Broker identity is mapped through rnk_sub_brokers.user_id.
-- 3. Provider rows must be imported only by a trusted server-side sync after NSE approval.
-- 4. Never expose Supabase service_role keys or NSE credentials in browser/mobile code.

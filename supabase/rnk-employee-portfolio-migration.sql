-- RNK FINWEALTH employee portfolio access (additive migration)
-- Review and test in a non-production Supabase project before applying.
-- Depends on public.rnk_is_admin(), public.rnk_sub_brokers from client-manager-schema.sql.
-- This file does NOT create Auth users or enable OTP; those require a trusted admin workflow.

-- Phone is the employee's Supabase Auth OTP login number.
alter table public.rnk_sub_brokers
  add column if not exists phone text;

create unique index if not exists rnk_sub_brokers_phone_unique
  on public.rnk_sub_brokers (phone)
  where phone is not null;

-- Latest/periodic business and portfolio snapshots attributed to the employee's
-- internal Sub-Broker Code. Data must only be populated from provider-authorised
-- reports/APIs or verified admin imports.
create table if not exists public.rnk_employee_portfolio_snapshots (
  id uuid primary key default gen_random_uuid(),
  sub_broker_code text not null references public.rnk_sub_brokers(sub_broker_code) on update cascade on delete restrict,
  provider text not null check (provider in ('NSE_MF_INVEST','CAMS','KFINTECH','MANUAL')),
  sip_monthly_amount numeric(18,2) not null default 0 check (sip_monthly_amount >= 0),
  lumpsum_amount numeric(18,2) not null default 0 check (lumpsum_amount >= 0),
  total_invested numeric(18,2) not null default 0 check (total_invested >= 0),
  current_value numeric(18,2) not null default 0 check (current_value >= 0),
  as_of timestamptz not null,
  source_reference text,
  created_at timestamptz not null default now()
);

create index if not exists rnk_employee_snapshots_code_asof_idx
  on public.rnk_employee_portfolio_snapshots (sub_broker_code, as_of desc);

create table if not exists public.rnk_employee_portfolio_holdings (
  id uuid primary key default gen_random_uuid(),
  sub_broker_code text not null references public.rnk_sub_brokers(sub_broker_code) on update cascade on delete restrict,
  client_ref text not null,
  provider text not null check (provider in ('NSE_MF_INVEST','CAMS','KFINTECH','MANUAL')),
  folio_masked text,
  amc_name text not null,
  scheme_name text not null,
  scheme_code text,
  units numeric(24,6) not null default 0,
  invested_value numeric(18,2) not null default 0,
  current_value numeric(18,2) not null default 0,
  nav numeric(18,6),
  nav_as_of date,
  synced_at timestamptz not null default now()
);

create index if not exists rnk_employee_holdings_code_idx
  on public.rnk_employee_portfolio_holdings (sub_broker_code);
create index if not exists rnk_employee_holdings_client_idx
  on public.rnk_employee_portfolio_holdings (client_ref);

alter table public.rnk_employee_portfolio_snapshots enable row level security;
alter table public.rnk_employee_portfolio_holdings enable row level security;

drop policy if exists "RNK admin reads all employee snapshots" on public.rnk_employee_portfolio_snapshots;
create policy "RNK admin reads all employee snapshots"
  on public.rnk_employee_portfolio_snapshots for select to authenticated
  using (public.rnk_is_admin());

drop policy if exists "RNK employee reads own snapshots" on public.rnk_employee_portfolio_snapshots;
create policy "RNK employee reads own snapshots"
  on public.rnk_employee_portfolio_snapshots for select to authenticated
  using (exists (
    select 1 from public.rnk_sub_brokers b
    where b.user_id = auth.uid()
      and b.active = true
      and b.sub_broker_code = rnk_employee_portfolio_snapshots.sub_broker_code
  ));

drop policy if exists "RNK admin reads all employee holdings" on public.rnk_employee_portfolio_holdings;
create policy "RNK admin reads all employee holdings"
  on public.rnk_employee_portfolio_holdings for select to authenticated
  using (public.rnk_is_admin());

drop policy if exists "RNK employee reads own holdings" on public.rnk_employee_portfolio_holdings;
create policy "RNK employee reads own holdings"
  on public.rnk_employee_portfolio_holdings for select to authenticated
  using (exists (
    select 1 from public.rnk_sub_brokers b
    where b.user_id = auth.uid()
      and b.active = true
      and b.sub_broker_code = rnk_employee_portfolio_holdings.sub_broker_code
  ));

-- No employee write policies: only a trusted server-side sync/import process
-- using a server-only service-role credential may write provider data.
revoke all on public.rnk_employee_portfolio_snapshots from anon;
revoke all on public.rnk_employee_portfolio_holdings from anon;
grant select on public.rnk_employee_portfolio_snapshots to authenticated;
grant select on public.rnk_employee_portfolio_holdings to authenticated;

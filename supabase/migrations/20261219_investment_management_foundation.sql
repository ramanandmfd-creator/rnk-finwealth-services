-- RNK FINWEALTH SERVICES: Investment management foundation
-- Additive migration: preserves existing CRM/client and receipt records.
-- Apply only after reviewing the project backup and confirming the Supabase project.

begin;

alter table public.rnk_clients
  add column if not exists client_user_id uuid references auth.users(id) on delete set null;

create unique index if not exists rnk_clients_client_user_uidx
  on public.rnk_clients(client_user_id)
  where client_user_id is not null;

create or replace function public.rnk_can_view_client(p_client_id uuid)
returns boolean
language sql stable security definer
set search_path = public, pg_temp
as $$
  select exists (
    select 1 from public.rnk_clients c
    where c.id = p_client_id
      and (
        public.rnk_is_admin()
        or c.sub_broker_user_id = auth.uid()
        or c.client_user_id = auth.uid()
      )
  );
$$;
revoke all on function public.rnk_can_view_client(uuid) from public;
grant execute on function public.rnk_can_view_client(uuid) to authenticated;

create or replace function public.rnk_can_manage_client(p_client_id uuid)
returns boolean
language sql stable security definer
set search_path = public, pg_temp
as $$
  select exists (
    select 1 from public.rnk_clients c
    where c.id = p_client_id
      and (public.rnk_is_admin() or
           (public.rnk_is_active_sub_broker() and c.sub_broker_user_id = auth.uid()))
  );
$$;
revoke all on function public.rnk_can_manage_client(uuid) from public;
grant execute on function public.rnk_can_manage_client(uuid) to authenticated;

-- Investment accounts: one client may hold many assets/folios.
create table if not exists public.rnk_investment_accounts (
  id uuid primary key default gen_random_uuid(),
  client_id uuid not null references public.rnk_clients(id) on delete cascade,
  investment_type text not null check (investment_type in
    ('mutual_fund','stock','etf','bond','debenture','fixed_deposit','recurring_deposit','insurance','other')),
  provider_name text,
  scheme_or_asset_name text not null,
  folio_or_account_number text,
  isin text,
  units numeric(24,8),
  purchase_price numeric(20,8),
  invested_amount numeric(18,2) not null default 0 check (invested_amount >= 0),
  investment_date date,
  maturity_date date,
  interest_rate numeric(9,4),
  currency_code char(3) not null default 'INR',
  valuation_method text not null default 'manual'
    check (valuation_method in ('nav','market_price','fixed_rate','manual')),
  active boolean not null default true,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists rnk_investment_accounts_client_idx
  on public.rnk_investment_accounts(client_id);

alter table public.rnk_investment_accounts enable row level security;
drop policy if exists "RNK investment accounts read" on public.rnk_investment_accounts;
create policy "RNK investment accounts read" on public.rnk_investment_accounts
for select to authenticated using (public.rnk_can_view_client(client_id));
drop policy if exists "RNK investment accounts manage" on public.rnk_investment_accounts;
create policy "RNK investment accounts manage" on public.rnk_investment_accounts
for all to authenticated using (public.rnk_can_manage_client(client_id))
with check (public.rnk_can_manage_client(client_id));
grant select, insert, update, delete on public.rnk_investment_accounts to authenticated;

-- Cash-flow ledger is the source for money-weighted returns (XIRR).
create table if not exists public.rnk_investment_transactions (
  id uuid primary key default gen_random_uuid(),
  investment_account_id uuid not null references public.rnk_investment_accounts(id) on delete cascade,
  transaction_date date not null,
  transaction_type text not null check (transaction_type in
    ('purchase','sip','additional_purchase','redemption','dividend','interest','maturity','fee','tax','other')),
  amount numeric(18,2) not null,
  units numeric(24,8),
  nav_or_price numeric(20,8),
  reference_number text,
  notes text,
  created_at timestamptz not null default now()
);
create index if not exists rnk_investment_transactions_account_date_idx
  on public.rnk_investment_transactions(investment_account_id, transaction_date);

alter table public.rnk_investment_transactions enable row level security;
drop policy if exists "RNK investment transactions read" on public.rnk_investment_transactions;
create policy "RNK investment transactions read" on public.rnk_investment_transactions
for select to authenticated using (
  exists (select 1 from public.rnk_investment_accounts a
          where a.id = investment_account_id and public.rnk_can_view_client(a.client_id))
);
drop policy if exists "RNK investment transactions manage" on public.rnk_investment_transactions;
create policy "RNK investment transactions manage" on public.rnk_investment_transactions
for all to authenticated using (
  exists (select 1 from public.rnk_investment_accounts a
          where a.id = investment_account_id and public.rnk_can_manage_client(a.client_id))
) with check (
  exists (select 1 from public.rnk_investment_accounts a
          where a.id = investment_account_id and public.rnk_can_manage_client(a.client_id))
);
grant select, insert, update, delete on public.rnk_investment_transactions to authenticated;

-- Daily NAV/market prices. Feed writes will be performed by a trusted server function.
create table if not exists public.rnk_asset_prices (
  id uuid primary key default gen_random_uuid(),
  provider_name text,
  scheme_or_asset_name text not null,
  isin text,
  price_date date not null,
  price numeric(20,8) not null check (price >= 0),
  price_type text not null default 'nav' check (price_type in ('nav','market_price','interest_rate','manual')),
  source_name text,
  created_at timestamptz not null default now(),
  unique (isin, price_date, price_type)
);
create index if not exists rnk_asset_prices_name_date_idx
  on public.rnk_asset_prices(scheme_or_asset_name, price_date desc);
alter table public.rnk_asset_prices enable row level security;
drop policy if exists "RNK authenticated read asset prices" on public.rnk_asset_prices;
create policy "RNK authenticated read asset prices" on public.rnk_asset_prices
for select to authenticated using (true);
grant select on public.rnk_asset_prices to authenticated;
-- No authenticated write policy: ingestion is server-side only.

-- Valuation snapshots preserve daily history for daily/monthly/yearly performance.
create table if not exists public.rnk_valuation_snapshots (
  id uuid primary key default gen_random_uuid(),
  investment_account_id uuid not null references public.rnk_investment_accounts(id) on delete cascade,
  valuation_date date not null,
  units numeric(24,8),
  price numeric(20,8),
  market_value numeric(18,2) not null check (market_value >= 0),
  invested_value numeric(18,2),
  return_amount numeric(18,2),
  return_percent numeric(12,6),
  source_name text,
  created_at timestamptz not null default now(),
  unique (investment_account_id, valuation_date)
);
create index if not exists rnk_valuation_snapshots_account_date_idx
  on public.rnk_valuation_snapshots(investment_account_id, valuation_date desc);
alter table public.rnk_valuation_snapshots enable row level security;
drop policy if exists "RNK valuation snapshots read" on public.rnk_valuation_snapshots;
create policy "RNK valuation snapshots read" on public.rnk_valuation_snapshots
for select to authenticated using (
  exists (select 1 from public.rnk_investment_accounts a
          where a.id = investment_account_id and public.rnk_can_view_client(a.client_id))
);
drop policy if exists "RNK valuation snapshots manage" on public.rnk_valuation_snapshots;
create policy "RNK valuation snapshots manage" on public.rnk_valuation_snapshots
for all to authenticated using (
  exists (select 1 from public.rnk_investment_accounts a
          where a.id = investment_account_id and public.rnk_can_manage_client(a.client_id))
) with check (
  exists (select 1 from public.rnk_investment_accounts a
          where a.id = investment_account_id and public.rnk_can_manage_client(a.client_id))
);
grant select, insert, update, delete on public.rnk_valuation_snapshots to authenticated;

-- Client users may see only their own client record; no client-side access to other records.
drop policy if exists "RNK client read own profile" on public.rnk_clients;
create policy "RNK client read own profile" on public.rnk_clients
for select to authenticated using (client_user_id = auth.uid());

commit;

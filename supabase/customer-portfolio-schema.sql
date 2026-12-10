-- RNK FINWEALTH customer portfolio schema
-- Depends on public.rnk_is_admin() from client-manager-schema.sql.
-- Run only after reviewing the schema and testing in a non-production Supabase project.

create table if not exists public.rnk_customer_links (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  client_ref text not null,
  provider text not null check (provider in ('NSE_NMFII','CAMS','KFINTECH','MANUAL')),
  active boolean not null default true,
  created_at timestamptz not null default now(),
  unique (user_id, client_ref, provider)
);

create index if not exists rnk_customer_links_user_idx
  on public.rnk_customer_links(user_id) where active = true;
create index if not exists rnk_customer_links_ref_idx
  on public.rnk_customer_links(client_ref);

create table if not exists public.rnk_customer_portfolio_snapshots (
  id uuid primary key default gen_random_uuid(),
  client_ref text not null,
  provider text not null check (provider in ('NSE_NMFII','CAMS','KFINTECH','MANUAL')),
  total_invested numeric(18,2) not null default 0 check (total_invested >= 0),
  current_value numeric(18,2) not null default 0 check (current_value >= 0),
  as_of timestamptz not null,
  source_reference text,
  created_at timestamptz not null default now()
);

create index if not exists rnk_customer_snapshots_ref_asof_idx
  on public.rnk_customer_portfolio_snapshots(client_ref, as_of desc);

create table if not exists public.rnk_customer_holdings (
  id uuid primary key default gen_random_uuid(),
  client_ref text not null,
  provider text not null check (provider in ('NSE_NMFII','CAMS','KFINTECH','MANUAL')),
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

create index if not exists rnk_customer_holdings_ref_idx
  on public.rnk_customer_holdings(client_ref);

alter table public.rnk_customer_links enable row level security;
alter table public.rnk_customer_portfolio_snapshots enable row level security;
alter table public.rnk_customer_holdings enable row level security;

drop policy if exists "Customer reads own active portfolio link" on public.rnk_customer_links;
create policy "Customer reads own active portfolio link"
  on public.rnk_customer_links for select to authenticated
  using (user_id = auth.uid() and active = true);

drop policy if exists "Admin manages customer portfolio links" on public.rnk_customer_links;
create policy "Admin manages customer portfolio links"
  on public.rnk_customer_links for all to authenticated
  using (public.rnk_is_admin()) with check (public.rnk_is_admin());

drop policy if exists "Customer reads linked portfolio snapshots" on public.rnk_customer_portfolio_snapshots;
create policy "Customer reads linked portfolio snapshots"
  on public.rnk_customer_portfolio_snapshots for select to authenticated
  using (exists (
    select 1 from public.rnk_customer_links l
    where l.client_ref = rnk_customer_portfolio_snapshots.client_ref
      and l.active = true and l.user_id = auth.uid()
  ));

drop policy if exists "Admin reads all portfolio snapshots" on public.rnk_customer_portfolio_snapshots;
create policy "Admin reads all portfolio snapshots"
  on public.rnk_customer_portfolio_snapshots for select to authenticated
  using (public.rnk_is_admin());

drop policy if exists "Customer reads linked holdings" on public.rnk_customer_holdings;
create policy "Customer reads linked holdings"
  on public.rnk_customer_holdings for select to authenticated
  using (exists (
    select 1 from public.rnk_customer_links l
    where l.client_ref = rnk_customer_holdings.client_ref
      and l.active = true and l.user_id = auth.uid()
  ));

drop policy if exists "Admin reads all holdings" on public.rnk_customer_holdings;
create policy "Admin reads all holdings"
  on public.rnk_customer_holdings for select to authenticated
  using (public.rnk_is_admin());

-- No customer INSERT/UPDATE/DELETE policies are intentionally provided.
-- Trusted server-side sync jobs write with a server-only service-role credential.
-- Never place that credential in the mobile app or public GitHub repository.

-- RNK FINWEALTH SERVICES: fresh CRM database
-- Run only in the NEW project: RNK-Finwealth-CRM-New.
-- Creates tables and RLS. Does not create Auth users or expose secrets.

create extension if not exists pgcrypto;

create table if not exists public.user_roles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  phone text,
  role text not null check (role in ('ADMIN','EMPLOYEE','SUB_BROKER')),
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.clients (
  id uuid primary key default gen_random_uuid(),
  assigned_user_id uuid not null references public.user_roles(user_id),
  client_name text not null,
  phone text,
  email text,
  address text,
  pan_last4 text,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.investments (
  id uuid primary key default gen_random_uuid(),
  client_id uuid not null references public.clients(id) on delete cascade,
  member_user_id uuid not null references public.user_roles(user_id),
  investment_type text not null check (investment_type in ('SIP','LUMPSUM')),
  scheme_name text not null,
  fund_house text,
  amount numeric(14,2) not null check (amount > 0),
  transaction_date date not null default current_date,
  status text not null default 'PENDING'
    check (status in ('PENDING','SUCCESS','FAILED','CANCELLED')),
  source text not null default 'MANUAL'
    check (source in ('MANUAL','NSE_MF_INVEST','CAMS','KFINTECH')),
  provider_reference text,
  folio_last4 text,
  notes text,
  created_by uuid not null references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists clients_assigned_user_idx on public.clients(assigned_user_id);
create index if not exists investments_member_date_idx on public.investments(member_user_id, transaction_date);
create index if not exists investments_client_idx on public.investments(client_id);

-- SECURITY DEFINER helpers avoid recursive RLS checks on user_roles.
create or replace function public.rnk_is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.user_roles
    where user_id = auth.uid() and role = 'ADMIN' and is_active = true
  );
$$;

create or replace function public.rnk_is_active_member()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.user_roles
    where user_id = auth.uid()
      and role in ('EMPLOYEE','SUB_BROKER')
      and is_active = true
  );
$$;

alter table public.user_roles enable row level security;
alter table public.clients enable row level security;
alter table public.investments enable row level security;

drop policy if exists "roles read self or admin" on public.user_roles;
create policy "roles read self or admin" on public.user_roles
for select to authenticated
using (user_id = auth.uid() or public.rnk_is_admin());

drop policy if exists "admin manage roles" on public.user_roles;
create policy "admin manage roles" on public.user_roles
for all to authenticated
using (public.rnk_is_admin())
with check (public.rnk_is_admin());

drop policy if exists "clients admin all" on public.clients;
create policy "clients admin all" on public.clients
for all to authenticated
using (public.rnk_is_admin())
with check (public.rnk_is_admin());

drop policy if exists "members read own clients" on public.clients;
create policy "members read own clients" on public.clients
for select to authenticated
using (public.rnk_is_active_member() and assigned_user_id = auth.uid());

drop policy if exists "members insert own clients" on public.clients;
create policy "members insert own clients" on public.clients
for insert to authenticated
with check (public.rnk_is_active_member() and assigned_user_id = auth.uid());

drop policy if exists "members update own clients" on public.clients;
create policy "members update own clients" on public.clients
for update to authenticated
using (public.rnk_is_active_member() and assigned_user_id = auth.uid())
with check (public.rnk_is_active_member() and assigned_user_id = auth.uid());

drop policy if exists "members delete own clients" on public.clients;
create policy "members delete own clients" on public.clients
for delete to authenticated
using (public.rnk_is_active_member() and assigned_user_id = auth.uid());

drop policy if exists "investments admin all" on public.investments;
create policy "investments admin all" on public.investments
for all to authenticated
using (public.rnk_is_admin())
with check (public.rnk_is_admin());

drop policy if exists "members read own investments" on public.investments;
create policy "members read own investments" on public.investments
for select to authenticated
using (
  public.rnk_is_active_member()
  and member_user_id = auth.uid()
  and exists (
    select 1 from public.clients c
    where c.id = investments.client_id and c.assigned_user_id = auth.uid()
  )
);

drop policy if exists "members insert own investments" on public.investments;
create policy "members insert own investments" on public.investments
for insert to authenticated
with check (
  public.rnk_is_active_member()
  and member_user_id = auth.uid()
  and created_by = auth.uid()
  and exists (
    select 1 from public.clients c
    where c.id = investments.client_id and c.assigned_user_id = auth.uid()
  )
);

drop policy if exists "members update own manual investments" on public.investments;
create policy "members update own manual investments" on public.investments
for update to authenticated
using (
  public.rnk_is_active_member()
  and member_user_id = auth.uid()
  and source = 'MANUAL'
  and exists (
    select 1 from public.clients c
    where c.id = investments.client_id and c.assigned_user_id = auth.uid()
  )
)
with check (
  public.rnk_is_active_member()
  and member_user_id = auth.uid()
  and source = 'MANUAL'
  and exists (
    select 1 from public.clients c
    where c.id = investments.client_id and c.assigned_user_id = auth.uid()
  )
);

-- Keep updated_at current on edits.
create or replace function public.rnk_set_updated_at()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists clients_set_updated_at on public.clients;
create trigger clients_set_updated_at before update on public.clients
for each row execute function public.rnk_set_updated_at();

drop trigger if exists investments_set_updated_at on public.investments;
create trigger investments_set_updated_at before update on public.investments
for each row execute function public.rnk_set_updated_at();

-- IMPORTANT: after running this schema, create the first Auth user, then
-- promote that user's UUID to ADMIN using a separate one-time trusted step.

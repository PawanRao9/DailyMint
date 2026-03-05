-- =============================================================================
-- DailyMint — Supabase Database Schema
-- =============================================================================
-- Run this in the Supabase SQL Editor:
--   Dashboard → SQL Editor → New Query → paste → Run
-- =============================================================================

-- Enable UUID generation
create extension if not exists "uuid-ossp";

-- =============================================================================
-- ENUM types
-- =============================================================================

create type user_role      as enum ('investor', 'borrower');
create type kyc_status     as enum ('pending', 'verified', 'rejected');
create type wallet_status  as enum ('active', 'frozen', 'closed');
create type loan_status    as enum ('pending', 'funding', 'active', 'completed', 'defaulted', 'cancelled');
create type tx_type        as enum (
  'deposit', 'withdrawal', 'investment',
  'repayment', 'earnings', 'security_deposit', 'loan_disbursement'
);

-- =============================================================================
-- USERS
-- =============================================================================

create table if not exists public.users (
  id              uuid        primary key default uuid_generate_v4(),
  full_name       text        not null,
  email           text        not null unique,
  phone           text        not null,
  password_hash   text        not null,
  role            user_role   not null,
  kyc_status      kyc_status  not null default 'pending',
  wallet_id       uuid,                        -- FK added after wallets table
  created_at      timestamptz not null default now()
);

-- =============================================================================
-- KYC
-- =============================================================================

create table if not exists public.kyc (
  id                  uuid        primary key default uuid_generate_v4(),
  user_id             uuid        not null references public.users(id) on delete cascade,
  aadhaar_number      text        not null,   -- store encrypted in production
  pan_number          text        not null,
  verification_status kyc_status  not null default 'verified',
  created_at          timestamptz not null default now()
);

create unique index if not exists kyc_user_unique on public.kyc(user_id);

-- =============================================================================
-- WALLETS
-- =============================================================================

create table if not exists public.wallets (
  wallet_id   uuid          primary key default uuid_generate_v4(),
  user_id     uuid          not null unique references public.users(id) on delete cascade,
  balance     numeric(12,2) not null default 0.00,
  status      wallet_status not null default 'active',
  created_at  timestamptz   not null default now()
);

-- Back-fill the FK from users → wallets
alter table public.users
  add constraint fk_users_wallet
  foreign key (wallet_id) references public.wallets(wallet_id)
  on delete set null
  deferrable initially deferred;

-- =============================================================================
-- LOANS
-- =============================================================================

create table if not exists public.loans (
  id               uuid         primary key default uuid_generate_v4(),
  borrower_id      uuid         not null references public.users(id) on delete cascade,
  amount           numeric(12,2) not null,
  interest_rate    numeric(6,4)  not null default 0.0025,  -- 0.25%
  duration_days    integer       not null default 100,
  funded_amount    numeric(12,2) not null default 0.00,
  status           loan_status   not null default 'pending',
  repayments_made  integer       not null default 0,
  created_at       timestamptz   not null default now(),
  start_date       timestamptz,
  end_date         timestamptz
);

-- Computed columns as views (Supabase doesn't support generated columns for these)
-- Use funding_percentage = (funded_amount / amount) * 100 in queries

-- =============================================================================
-- INVESTMENTS
-- =============================================================================

create table if not exists public.investments (
  id              uuid          primary key default uuid_generate_v4(),
  investor_id     uuid          not null references public.users(id) on delete cascade,
  loan_id         uuid          not null references public.loans(id)  on delete cascade,
  amount          numeric(12,2) not null,
  total_earnings  numeric(12,2) not null default 0.00,
  created_at      timestamptz   not null default now()
);

create index if not exists investments_investor_idx on public.investments(investor_id);
create index if not exists investments_loan_idx     on public.investments(loan_id);

-- =============================================================================
-- TRANSACTIONS
-- =============================================================================

create table if not exists public.transactions (
  id              uuid          primary key default uuid_generate_v4(),
  wallet_id       uuid          not null references public.wallets(wallet_id) on delete cascade,
  user_id         uuid          not null references public.users(id)          on delete cascade,
  amount          numeric(12,2) not null,
  transaction_type tx_type      not null,
  description     text          not null,
  related_loan_id uuid          references public.loans(id) on delete set null,
  created_at      timestamptz   not null default now()
);

create index if not exists transactions_user_idx   on public.transactions(user_id);
create index if not exists transactions_wallet_idx on public.transactions(wallet_id);

-- =============================================================================
-- ROW LEVEL SECURITY (RLS)
-- =============================================================================
-- Enable RLS on all tables so the service role key bypasses it from the
-- MCP server, while client-side requests are restricted.

alter table public.users        enable row level security;
alter table public.kyc          enable row level security;
alter table public.wallets      enable row level security;
alter table public.loans        enable row level security;
alter table public.investments  enable row level security;
alter table public.transactions enable row level security;

-- Users can read/update their own record
create policy "users: own row" on public.users
  for all using (auth.uid() = id);

-- Wallets: owner only
create policy "wallets: owner" on public.wallets
  for all using (auth.uid() = user_id);

-- Loans: borrower owns, investors can read funding loans
create policy "loans: borrower owns" on public.loans
  for all using (auth.uid() = borrower_id);

create policy "loans: investors see funding" on public.loans
  for select using (status = 'funding');

-- Investments: investor owns
create policy "investments: owner" on public.investments
  for all using (auth.uid() = investor_id);

-- Transactions: user owns
create policy "transactions: owner" on public.transactions
  for all using (auth.uid() = user_id);

-- KYC: user owns
create policy "kyc: owner" on public.kyc
  for all using (auth.uid() = user_id);

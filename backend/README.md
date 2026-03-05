# DailyMint — MCP + Supabase Backend Setup

## Overview

This directory contains the backend configuration for DailyMint:

| File | Purpose |
|------|---------|
| `schema.sql` | All Supabase table definitions + RLS policies |
| `.env.example` | Template for required environment variables |
| `../.mcp.json` | MCP server configuration (project root) |

---

## Prerequisites

| Tool | Minimum Version |
|------|----------------|
| Node.js | 18+ |
| npm | 9+ |
| Supabase account | free tier works |

---

## Step 1 — Create a Supabase Project

1. Go to [supabase.com](https://supabase.com) → **New Project**
2. Choose a name (e.g. `dailymint`), region closest to you, and a strong DB password
3. Wait ~2 minutes for provisioning

---

## Step 2 — Get Your API Keys

In the Supabase Dashboard → **Settings → API**:

| Key | Where to find it |
|-----|-----------------|
| `SUPABASE_URL` | "Project URL" field |
| `SUPABASE_SERVICE_ROLE_KEY` | "service_role" under "Project API keys" |
| `SUPABASE_ANON_KEY` | "anon public" under "Project API keys" |

> ⚠️ **Keep `SUPABASE_SERVICE_ROLE_KEY` strictly server-side.** It bypasses RLS.

---

## Step 3 — Set Up Environment Variables

```bash
# From the backend/ directory
cp .env.example .env
# Edit .env and fill in your actual keys
```

Set these as **system environment variables** (required for the MCP server):

**Windows (PowerShell):**
```powershell
$env:SUPABASE_URL = "https://your-project-ref.supabase.co"
$env:SUPABASE_SERVICE_ROLE_KEY = "your-service-role-key"
```

**Windows (permanent via System Properties → Environment Variables):**
```
Variable: SUPABASE_URL
Value:    https://your-project-ref.supabase.co

Variable: SUPABASE_SERVICE_ROLE_KEY
Value:    your-service-role-key-here
```

---

## Step 4 — Run the Database Schema

1. Supabase Dashboard → **SQL Editor → New Query**
2. Paste the contents of `backend/schema.sql`
3. Click **Run**

This creates all 6 tables:
- `users` — accounts with role, phone, KYC status
- `kyc` — Aadhaar and PAN records
- `wallets` — digital wallets with balance
- `loans` — loan lifecycle management
- `investments` — investor positions
- `transactions` — full transaction log

---

## Step 5 — Verify the MCP Server

The `.mcp.json` at the project root tells your AI tools to use the Supabase MCP server.

**Test manually (no install needed — npx fetches it):**
```bash
cd "c:\Users\spawa\OneDrive\Desktop\Dailymint"
npx -y @supabase/mcp-server-supabase@latest --help
```

The server starts automatically when an MCP-compatible AI tool (like Antigravity) connects to it.

---

## Step 6 — Flutter App Integration

Add Supabase to the Flutter app:

**pubspec.yaml:**
```yaml
dependencies:
  supabase_flutter: ^2.3.0
```

**Pass keys at build time (safe — uses anon key only):**
```powershell
flutter run --dart-define=SUPABASE_URL=https://your-ref.supabase.co `
            --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

**main.dart initialization:**
```dart
await Supabase.initialize(
  url: const String.fromEnvironment('SUPABASE_URL'),
  anonKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
);
```

---

## MCP — Example Operations

Once the MCP server is running, your AI tools can run these against DailyMint:

### Create a user
```sql
insert into public.users (full_name, email, phone, password_hash, role)
values ('Rahul Sharma', 'rahul@example.com', '9876543210', 'hashed_pw', 'borrower');
```

### Get all funding loans
```sql
select id, amount, funded_amount,
       round((funded_amount / amount) * 100, 1) as funding_pct
from public.loans
where status = 'funding'
order by created_at desc;
```

### Invest in a loan
```sql
-- 1. Insert investment
insert into public.investments (investor_id, loan_id, amount)
values ('investor-uuid', 'loan-uuid', 4000.00);

-- 2. Update loan funded_amount
update public.loans
set funded_amount = funded_amount + 4000.00
where id = 'loan-uuid';

-- 3. If fully funded, activate
update public.loans
set status = 'active', start_date = now(),
    end_date = now() + interval '100 days'
where id = 'loan-uuid'
  and funded_amount >= amount;
```

### Record a daily repayment
```sql
update public.loans
set repayments_made = repayments_made + 1,
    status = case
      when repayments_made + 1 >= duration_days then 'completed'
      else status
    end
where id = 'loan-uuid' and status = 'active';
```

### Get a wallet balance
```sql
select wallet_id, balance, status
from public.wallets
where user_id = 'user-uuid';
```

### Transaction history for a user
```sql
select transaction_type, amount, description, created_at
from public.transactions
where user_id = 'user-uuid'
order by created_at desc
limit 50;
```

---

## Folder Structure

```
Dailymint/
├── .mcp.json               ← MCP server config (project root)
├── .gitignore              ← .env excluded
├── backend/
│   ├── .env.example        ← copy to .env and fill values
│   ├── schema.sql          ← run once in Supabase SQL editor
│   └── README.md           ← this file
└── lib/                    ← Flutter source
```

---

## Security Checklist

- [x] `.env` is gitignored — secrets never committed
- [x] `SUPABASE_SERVICE_ROLE_KEY` only in server-side MCP env, not in Flutter app
- [x] Flutter app uses **anon key** only (safe for client)
- [x] Row Level Security (RLS) enabled on all tables
- [x] Users can only access their own data via RLS policies
- [x] Service role key bypasses RLS — used only by the MCP server

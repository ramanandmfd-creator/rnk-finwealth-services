# RNK FINWEALTH Mutual Fund Distributor App

This folder is a separate app workspace. The existing website and CRM at the repository root are intentionally untouched.

## Confirmed product requirements
- Product name: RNK FINWEALTH
- Platforms: Android, iOS, and Web Admin
- Scope: Mutual funds only; no stock trading
- Admin: one owner-controlled Admin account
- Customer: mobile OTP login
- Sub-Broker: accounts created by Admin only
- Data access: Admin can manage all records; each Sub-Broker can access only assigned customers; each customer can access only their own data
- Transaction execution: integrate an authorized mutual-fund transaction provider after ARN, exchange, and provider eligibility checks

## Current status
The accompanying `index.html` is a responsive visual prototype for product review. It is not connected to Supabase, OTP delivery, live NAV data, or transaction APIs. Do not use it to collect real customer information or place transactions.

## Planned implementation
1. Confirm visual design and user journeys.
2. Add a production app framework and shared design system.
3. Implement Supabase Auth and database policies (including role and row-level access).
4. Integrate a verified mutual-fund transaction provider and market data source.
5. Add audit logs, consent, backups, security testing, and operational monitoring.
6. Release Android, iOS, and Web Admin after end-to-end testing.

## Security requirements
- Never put Supabase service-role keys or provider secrets in client-side code.
- Disable open public sign-up for Admin and Sub-Broker accounts.
- Admin creates Sub-Broker accounts through a trusted server-side workflow.
- Enforce access restrictions in the database, not only in the UI.
- Keep this prototype free of real client data and credentials.

# RNK Employee Portfolio — setup notes

This is an additive database migration for the existing RNK CRM.

## What it adds
- An optional unique employee mobile number on `rnk_sub_brokers` for OTP identity mapping.
- Employee-wise portfolio/business snapshots attributed to the internal Sub-Broker Code.
- Scheme/folio-level holdings attributed to the same code.
- Row Level Security: Admin can read all employee portfolio rows; an active employee can read only rows matching their own Sub-Broker Code.
- No employee-side write permissions. Provider sync/import must run on a trusted server.

## Important: not yet applied
Committing this SQL file to GitHub does not change the live Supabase database. Review it and test it in a separate development project first. Back up the existing database before applying it to production. It depends on the existing `rnk_is_admin()` function and `rnk_sub_brokers` table from `client-manager-schema.sql`.

## OTP and employee provisioning
The migration only stores the employee phone number; it does not create Supabase Auth users, send OTPs, or create employee accounts.

A secure admin-only server workflow still needs to:
1. Validate the signed-in Admin using `rnk_is_admin()`.
2. Create/provision the Auth user with the employee's verified phone number using the Supabase Admin API from a server environment.
3. Insert/update `rnk_sub_brokers` with that Auth user's UUID, employee name, unique internal Sub-Broker Code, phone number and active status.
4. Never expose the service-role key in the app, browser, or Git repository.

Configure Supabase Auth > Phone and an approved SMS provider before testing OTP. Employee phone numbers must be verified and access should be disabled promptly when an employee leaves.

## Provider data and attribution
Do not assume an internal Sub-Broker Code automatically appears in NSE MF Invest, CAMS or KFintech reports. The provider's approved UAT documentation/data fields must confirm how investments are attributed. Only import rows whose employee attribution has been verified. Keep business totals (SIP/lumpsum flows) distinct from current holdings/AUM and valuation.

The existing NSE UAT reporting proxy is not yet a customer/employee portfolio sync service. CAMS/KFintech integrations and provider approvals are still pending. Do not populate real portfolio values with mock data.

## Next implementation steps
1. Inspect and back up the existing Supabase schema and confirm the CRM migration is already applied.
2. Test this migration in a development Supabase project.
3. Build an admin-only employee provisioning endpoint and employee OTP login.
4. Add the employee dashboard queries using the RLS-protected tables.
5. Implement provider-specific UAT sync after approved documentation and credentials are received.

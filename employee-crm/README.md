# RNK FINWEALTH Employee + Sub-Broker CRM

This is the isolated development branch for the RNK employee/sub-broker CRM. It does not replace or deploy over the public marketing website.

## Confirmed scope
- Admin, Employee, and Sub-Broker roles.
- Mobile and desktop responsive interface.
- Each Employee/Sub-Broker sees only customers assigned to their own Supabase Auth user ID.
- Admin can view all teams, customers, and investment entries.
- Manual SIP/Lumpsum ledger entry.
- NSE MF Invest automatic sync only after the official API scope, UAT/production credentials, and permitted attribution fields are verified.
- Reports: customer count, SIP flow, Lumpsum flow, transaction status, date range, and member-wise totals.

## Existing project foundation
- Supabase Auth and existing `rnk_sub_brokers` / `rnk_clients` schema.
- Existing client ownership field: `rnk_clients.sub_broker_user_id`.
- Existing employee portfolio snapshot/holding migration is in `supabase/rnk-employee-portfolio-migration.sql`.
- New additive investment ledger migration: `supabase/rnk-employee-subbroker-crm-migration.sql`.

## Important safety gates
1. Neither SQL migration has been applied to production by this branch.
2. Back up the current Supabase database and test migrations in a development project first.
3. Existing member rows default to role `SUB_BROKER`; Admin must explicitly classify employee accounts as `EMPLOYEE`.
4. Account creation and OTP must use an Admin-only server endpoint; never expose service-role credentials.
5. NSE data is not considered synced until the provider's approved API/report fields can reliably map each transaction to a client and member. Do not infer ownership from a member code unless the NSE documentation confirms it.
6. Manual entries are clearly marked `MANUAL`; provider entries must preserve source and provider reference for auditability.

## Next build milestones
- Inspect current frontend and Supabase Auth configuration.
- Build Admin member provisioning and role management.
- Build responsive member dashboard and client CRUD.
- Build SIP/Lumpsum ledger and reports.
- Implement and test NSE UAT sync after documentation/credentials are verified.

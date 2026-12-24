# RNK FINWEALTH — Implementation Blueprint

## Scope
This is a separate application workspace under `rnk-mutual-fund-app/`. The repository-root website and existing CRM are out of scope and must remain unchanged.

## Product roles
- **Owner Admin:** one owner-controlled account; creates and disables Sub-Broker accounts and manages all app records.
- **Sub-Broker:** Admin-provisioned account; can view and manage only customers assigned to that Sub-Broker.
- **Customer:** signs in using verified mobile OTP and can access only their own profile, holdings, transactions and documents.

## Proposed architecture
- **Client apps:** responsive web app first, then Android/iOS packaging using a shared UI and API layer.
- **Authentication:** Supabase Auth phone OTP for customers. Admin and Sub-Broker access must be provisioned by a trusted server-side workflow; no public role self-selection.
- **Database:** Supabase Postgres with Row Level Security (RLS) enabled on every exposed table. Role and assignment data must be stored in a trusted table and never accepted from user-editable metadata.
- **Privileged operations:** server-side Edge Functions with verified user identity and explicit role checks. Never expose service-role or provider secret keys in browser/mobile code.
- **Mutual-fund transactions:** integrate only after verifying the distributor's ARN, exchange/provider eligibility, commercial terms, API documentation and production approval.
- **NAV and scheme data:** use an authorized, documented source; display source and as-of timestamp. Do not show fabricated live performance.

## Core data domains
1. User profiles and role assignments
2. Customer records and Sub-Broker assignment
3. Investor consent and KYC/onboarding status references
4. Folios and holdings (provider-sourced; read-only until reconciliation)
5. Orders and SIP mandates (provider-sourced with status history)
6. Statements and downloadable reports
7. Audit events for sensitive administrative actions

## Mandatory access rules
- A customer can read only records linked to their authenticated user ID.
- A Sub-Broker can read only customers assigned to their trusted Sub-Broker profile.
- Only the Owner Admin can create/disable Sub-Broker accounts or reassign customers.
- Customer and Sub-Broker clients cannot write their own role, assignment, ARN, approval, KYC, order status or transaction reference fields.
- Every privileged action must be authorized on the server and recorded in an audit trail.
- RLS policies must be tested with Admin, Sub-Broker A, Sub-Broker B, Customer A, Customer B and anonymous sessions.

## Delivery sequence
1. Complete the UI and map each screen to a user journey.
2. Confirm the Supabase project and organization before connecting a database.
3. Implement and test authentication, profiles, assignments and RLS in a non-production environment.
4. Build Admin and Sub-Broker CRM workflows.
5. Add provider-backed customer portfolio and transaction journeys after eligibility checks.
6. Run security, privacy, reconciliation and mobile-device tests.
7. Deploy the web app and prepare Android/iOS releases.

## Current boundary
The committed `index.html` is still a visual preview. This blueprint is not a deployed backend, does not activate OTP, and does not place or track real mutual-fund orders. Do not enter real investor data until authentication, RLS, backups and provider integrations have been tested.

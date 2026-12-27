# RNK NIVESH — Mutual Fund Investor & Distributor App

**Business:** RNK FINWEALTH SERVICES  
**Product working name:** RNK NIVESH  
**Scope:** Mutual funds only. No stock trading.

This is the dedicated application workspace. The main RNK FINWEALTH website, Investment Receipt project, and existing Sub-Distributor CRM must remain intact while this app is developed.

## Product goal

Build a polished, mobile-first investor experience with the ease of use expected from modern investment apps, using original RNK branding and workflows. This is not a copy of Groww's branding or interface.

## Confirmed roles and access

- **Owner Admin:** one owner-controlled account. Full access to customers, Sub-Distributors, business reports, settings and audit history.
- **Sub-Distributor:** account created only by Owner Admin. Can access only assigned customers and their permitted investment servicing records.
- **Customer / Investor:** verified mobile OTP login; can access only their own profile, portfolio, SIPs, transactions, statements and documents.

Role assignment and customer-to-sub-distributor mapping must be enforced in the database and trusted server-side functions, never by client-side UI checks alone.

## Main product modules

### Investor app
- Mobile OTP onboarding and profile
- Mutual-fund discovery and scheme information
- SIP and lump-sum investment journeys
- Portfolio, folio and holdings view
- Transaction and SIP status history
- Statements, reports and service requests
- Consent, KYC and onboarding status

### Owner Admin
- Customer and investor management
- Create, disable and manage Sub-Distributor accounts
- Assign/reassign customers
- ARN/EUIN and distributor mapping records
- SIP, lump-sum and transaction oversight
- Business reports, exports and audit trail
- Operational settings and data backup status

### Sub-Distributor workspace
- Secure individual login
- Own assigned customer list only
- Customer servicing and permitted records
- SIP/lump-sum and business reporting for assigned customers only

## Platforms and delivery

1. Responsive web app and Admin console.
2. Shared mobile-ready application/API layer.
3. Android and iOS releases after device testing and production readiness.

## Current implementation status — be accurate

The existing `index.html` is an early visual CRM prototype. It is **not** a production investor app and is not connected to verified OTP delivery, live NAV feeds, a production transaction provider, or reconciled investor portfolios. Do not collect real investor data or place real orders through this prototype.

## Secure technical foundation

- Supabase Auth for verified customer phone OTP.
- Admin and Sub-Distributor accounts provisioned only through trusted server-side workflows.
- PostgreSQL Row Level Security (RLS) on every exposed customer-data table.
- Trusted role and assignment records; users cannot edit their own roles, ARN/EUIN, assignments, KYC approval or order status.
- Edge Functions for privileged workflows with server-side authorization checks.
- No service-role key or provider secret in browser/mobile code.
- Audit trail for sensitive actions, consent records, backups, monitoring and tested recovery.
- Test access separately for Admin, Sub-Distributor A/B, Customer A/B and anonymous sessions.

## Mutual-fund data and transaction safeguards

Live NAV, scheme performance, holdings, orders and SIP mandates must come from authorized, documented sources. Display source and as-of time. Never fabricate live performance or transaction status.

Before enabling transactions, verify the distributor's ARN/EUIN eligibility, provider/exchange onboarding, API documentation, production approval, commercial terms, investor KYC and consent requirements. Until then, transaction screens must be clearly marked as preview/demo and must not imply an order was placed.

## Delivery milestones

1. Confirm the RNK NIVESH design system and screen flows.
2. Build responsive investor, Admin and Sub-Distributor experiences.
3. Confirm the correct Supabase project and establish a non-production environment.
4. Implement authentication, trusted roles, assignments and RLS.
5. Build CRM and investor profile/portfolio data flows.
6. Integrate approved NAV and transaction providers after eligibility checks.
7. Complete security, privacy, reconciliation, backup/restore and mobile testing.
8. Release web, Android and iOS only after end-to-end acceptance.

## Change safety

Do not delete or overwrite existing customer, receipt, CRM or website data. Keep this app's work isolated in its own folder and feature branch until reviewed and verified.

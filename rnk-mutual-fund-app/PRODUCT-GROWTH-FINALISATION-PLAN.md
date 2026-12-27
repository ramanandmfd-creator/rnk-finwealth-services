# RNK FINWEALTH Growth & Product Finalisation Plan

## Objective
Build RNK FINWEALTH as a secure mutual-fund distribution platform for web, Android and iOS. The business target is ₹1 crore of monthly gross inflows; this is a planning target, not a guaranteed outcome or an investment-return promise.

## Product modules
1. Investor acquisition: mobile-first landing pages, referral links/codes, consent capture, enquiry pipeline, lead source and campaign attribution.
2. Investor onboarding: verified mobile OTP, consent/version logs, KYC status tracking, duplicate checks and admin review. Do not collect PAN/bank/KYC documents until secure storage and access controls are approved.
3. Investor dashboard: verified holdings, folios, SIP schedule, transaction history, statements and service requests. Show data only from authorised provider feeds or reconciled records; label stale/unavailable data clearly.
4. Sub-Distributor workspace: Admin-created accounts, unique referral codes, assigned-customer-only access, lead follow-up, SIP/inflow pipeline, tasks and performance summaries.
5. Admin command centre: all leads/customers, team performance, inflows by source, pending KYC/service requests, reconciliation exceptions, audit log and exports.
6. Fund discovery: scheme facts, riskometer, benchmark, expense ratio, exit load, minimum investment and dated NAV/returns from verified sources. No fabricated performance or personalised recommendation without an appropriate suitability process.
7. Service & retention: SIP reminders, review reminders, service alerts, investor education, referral sharing and consent-based WhatsApp/email communications.
8. Analytics: leads, contact rate, conversion, funded accounts, gross inflows, SIP registrations, SIP persistency, average ticket size, source/sub-distributor attribution and month-on-month trends.

## Monthly ₹1 crore operating dashboard
Track the target as gross new investment inflows, separately from redemptions, switches and existing AUM. Show monthly target and actual inflows; remaining gap and working days; leads, qualified leads, meetings and funded conversions; SIP contribution and lump-sum inflows separately; team contribution and referral source; conversion rates at each funnel stage.
Do not count the same investment twice or present SIP annualised value as cash received this month.

## Security and integration gates
- Preserve existing customer, investment and receipt data; no destructive schema changes.
- Review every RLS policy and test Admin, Sub-Distributor and Investor access separately.
- Review the receipt_records RLS-without-policy finding after confirming the intended access model.
- Review execute permissions for rnk_is_receipt_admin() and set a fixed search_path on rnk_assign_receipt_no() without breaking receipt numbering.
- Enable leaked-password protection where supported; add MFA for Admin.
- Keep service-role/API secrets server-side only.
- Integrate NSE/NSEMFD only after reissued API rights, documentation, permitted use, environment and test credentials are verified.
- Reconcile provider transactions and NAV data before displaying as live. Do not place real orders until sandbox/UAT and compliance sign-off pass.

## Release sequence
**P0 — Safe foundation:** repository/build audit, deployment health, backups, RLS/security review, admin authentication and error monitoring.
**P1 — Acquisition MVP:** branded landing, referral capture, secure OTP, lead management and admin/sub-distributor workflows.
**P2 — Investor service MVP:** investor login, portfolio/transactions/receipts from reconciled data, SIP reminders and service requests.
**P3 — Provider integration:** verified scheme/NAV data, transaction initiation/status, payment/mandate flow and reconciliation after API approval.
**P4 — Growth optimisation:** campaign tracking, team scorecards, follow-up automation, investor education and conversion experiments.

## Launch acceptance
- No cross-tenant data access in negative tests.
- No secrets in client bundles or logs.
- OTP, consent, referral attribution and duplicate handling tested.
- All portfolio/NAV values show source and as-of date.
- Order status and payment reconciliation tested end-to-end in provider-approved test environment.
- Backup restore test completed.
- Mobile usability, accessibility, error states and production monitoring verified.
- Legal/compliance review completed before enabling transactions or promotional claims.
# RNK NIVESH — KYC & Investor Onboarding Requirements

KYC is a first-class module in RNK NIVESH, not an optional add-on. This document defines the intended workflow. It does not claim that any KRA, CAMS, CVL/Karvy, or other provider is currently connected.

## Investor journey

1. Customer enters mobile number and completes OTP verification.
2. App collects only the minimum information needed to start onboarding and explains the privacy/consent purpose.
3. Customer checks existing KYC status through an authorized KRA/provider route, where supported.
4. If KYC is already valid, show the verified status and provider reference/last-updated time; do not ask the customer to repeat the process unnecessarily.
5. If KYC is not found, incomplete, on hold, or requires modification, guide the customer to the appropriate authorized KYC process.
6. Customer completes identity/address verification and any required IPV/video verification, document upload, e-sign or other steps through approved provider facilities.
7. Provider/KRA returns a status/reference. RNK NIVESH records the status, timestamp and reference and displays the next required action.
8. Investment journeys remain gated until the provider confirms the required KYC and other applicable onboarding checks.

## KYC statuses

Use explicit states such as:
- Not started
- Mobile verified
- Details pending
- Documents pending
- Verification pending
- On hold / Rejected (with safe reason and next action, where provider permits)
- KYC registered / submitted
- KYC validated
- Modification requested / pending
- Failed / needs support

Do not label a customer “KYC complete” merely because a form was submitted. Use provider-confirmed status and preserve the source and as-of timestamp.

## Provider integration approach

- Evaluate CAMS KRA and CVL KRA (formerly associated with Karvy) as separate authorized KRA options; also consider other SEBI-registered KRAs and the chosen transaction provider's supported onboarding route.
- Confirm current legal entity/product names, access eligibility, API documentation, production approval, commercial terms, security requirements and permitted use directly with the providers.
- Do not assume an existing CAMS, Karvy, RTA, or distributor credential automatically grants API access.
- Prefer the transaction provider's approved KYC workflow if it is the supported route for the distributor arrangement.
- Keep provider adapters modular so the selected KRA/provider can be changed without redesigning the investor experience.
- Never scrape portals or automate a manual login as a substitute for an approved API.

## Customer data and security

- Collect PAN, date of birth, address, bank and identity documents only when required and with clear notice and consent.
- Encrypt sensitive data in transit and at rest; restrict document access and use short-lived signed access where supported.
- Do not store Aadhaar numbers, OTPs, passwords, or identity-document images in ordinary app logs or analytics.
- Never place KYC documents or provider secrets in client-side code, GitHub, public storage, or URLs.
- Store only the minimum required KYC status, provider reference, timestamps and permitted evidence. Retention/deletion rules must follow applicable law and provider contract.
- Admin may view authorized KYC progress; Sub-Distributor sees only assigned customers' permitted status. Customers see only their own status.
- All privileged reads/changes must be access-controlled and audited.

## Admin and support tools

- KYC status dashboard with pending, on-hold, validated and action-required counts.
- Search by customer and provider reference, with role-appropriate access.
- Re-submit or correction actions only when supported by provider workflow and authorized role.
- Clear reason/action display for incomplete cases.
- Reconciliation report comparing RNK status with provider status.
- No manual “mark KYC verified” control unless a tightly controlled, audited compliance process is explicitly approved and legally permitted.

## Investment gating

Before allowing an order or SIP mandate, verify the required investor KYC status, PAN and applicable validations, investor consent, bank/mandate readiness, scheme/order requirements and transaction-provider eligibility. The backend must enforce these gates; hiding a button in the UI is not sufficient.

## Current state

This is a product and engineering specification only. No KRA integration, KYC verification, identity-document processing or transaction capability is currently live. Test only with synthetic data until provider approval, secure implementation and end-to-end validation are complete.

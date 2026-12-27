# RNK FINWEALTH — Referral Attribution Rules

## Customer entry paths
1. Direct RNK: customer arrives with no referral code. The onboarding request is tagged source=RNK_DIRECT; final distributor attribution is the Owner Admin's verified primary distributor code.
2. Sub-Distributor referral: customer arrives through /investor/?ref=CODE or manually enters a code. The code must resolve to one active Sub-Distributor in the trusted database.
3. Invalid, inactive or ambiguous code: stop attribution and ask the customer to correct the code or continue as RNK Direct only after clear confirmation. Never silently assign an invalid code to a different partner.
4. Code locking: after successful server-side verification and OTP identity confirmation, store the resolved Sub-Distributor ID against the onboarding record. Do not trust a role, partner ID or distributor code sent only from client-side metadata.
5. Existing customers: do not overwrite an existing customer's attribution when they revisit with a different referral link. Any reassignment requires Owner Admin approval and an audit record.

## Roles and visibility
- Owner Admin can see all customers, partners, referral sources, attribution events and aggregate business.
- Sub-Distributor can see only customers assigned to their own trusted partner ID.
- Customer can see only their own profile, portfolio and orders.
- Sub-Distributors cannot create or reassign other Sub-Distributors.
- Referral codes must be unique, active/inactive state controlled by Owner Admin.

## Proposed data model
- distributor_profiles: owner distributor identity and primary code.
- sub_distributors: partner profile, unique referral code, status and auth user mapping.
- onboarding_leads: customer contact, source, submitted code, verified partner ID, verification status and timestamps.
- customers: authenticated customer profile and immutable-by-customer attribution link.
- attribution_audit: who/what assigned or changed attribution, previous/new partner, reason and timestamp.

## Transaction mapping
After the authorized transaction provider is identified, map the verified RNK primary distributor code or verified Sub-Distributor code to the provider's supported sub-broker / EUIN / ARN / partner fields. Confirm exact field semantics with the provider before production. Do not assume that an internal referral code is automatically accepted by NSEMFD.

## Current preview boundary
investor/index.html is a UI preview only. It reads a referral code from the URL or input and demonstrates the intended flow. It does not validate codes against the database, send OTP, create customer records, or place orders. Production attribution requires server-side code lookup, OTP verification, database RLS, audit logging and provider confirmation.

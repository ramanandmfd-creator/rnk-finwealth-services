# RNK FINWEALTH Customer App

Expo / React Native starter for Android and iOS.

## Current starter features
- Phone OTP sign-in through Supabase Auth.
- Persistent mobile session.
- Customer portfolio screen with a clear unlinked-account state.
- Reads only the signed-in customer's mapped portfolio, protected by database RLS.
- No mock balances or hard-coded customer data.

## Local setup
1. Install Node.js 20+ and Expo tooling.
2. Copy `.env.example` to `.env` and set the Supabase project URL and publishable/anon key.
3. From this folder run `npm install`, then `npx expo start`.
4. Configure Supabase Auth > Phone and connect an approved SMS provider before testing OTP.
5. Apply `../supabase/customer-portfolio-schema.sql` in the Supabase SQL Editor after confirming the existing `rnk_is_admin()` function is installed.

## Data integration status
The existing parent repository contains an NSEInvest UAT reporting proxy. It is not yet a customer portfolio API. Do not expose that admin-token endpoint to mobile clients. A server-side service must authenticate each customer, retrieve permitted client/fund/transaction data from the approved provider APIs, normalize it, and write snapshots/holdings using a server-only credential.

CAMS and KFintech connectivity requires the relevant distributor/aggregator access, approved API documentation, credentials, consent and permitted use. Do not assume that a public NAV feed provides customer folio holdings.

## Build for stores
Use EAS Build after configuring app identifiers, app icons, privacy policy, support details, and store compliance declarations. Test with internal users before public release.

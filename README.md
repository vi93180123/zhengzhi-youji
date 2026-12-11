# 政治有跡 — MVP 試行版

Next.js Pages Router + Supabase. Run npm install and npm run dev.
Set NEXT_PUBLIC_SUPABASE_URL and NEXT_PUBLIC_SUPABASE_ANON_KEY (publishable/anon key only).
The production database uses UUIDs and the migration in supabase_schema.sql. Do not rerun it against an already migrated database.

Public: people directory, search/filter, person profile, published records/source links, approved comments, replies and likes.
Members: email signup/sign-in, private submissions/reports/corrections and status history.
Admin: assign site_role=admin in trusted app_metadata only through Supabase Auth administration, never user_metadata. Admin must enroll TOTP MFA and have AAL2 to review. Do not grant admin access to an unidentified user. All comments are held for human review in the trial version.
Support: voluntary one-time contributions via a configured hosted custom-amount checkout (NEXT_PUBLIC_SUPPORT_CHECKOUT_URL). The visitor confirms the amount on the provider page; the site does not process or store payments. Keep disabled until a verified merchant account and compliant checkout exist.
Direct, non-political commercial sponsor video: set NEXT_PUBLIC_SPONSOR_VIDEO_URL (HTTPS, authorized video about 60 seconds) and NEXT_PUBLIC_SPONSOR_NAME only after a direct contract. Not an AdSense incentivized placement. No fabricated view or revenue counts. The visitor can skip or stop.
No AI verification or poll aggregation is enabled; do not represent manual review as AI verification. Legal, privacy/retention, source accuracy, abuse controls and end-to-end testing required before public release.

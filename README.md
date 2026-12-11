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

## Party-first release

79 current registry entries imported from MOI with disclosed source dates and three direct logo URLs. Optional PARTY_LOGO_SYNC_ENABLED=true collects additional official logos from bounded MOI requests during build. Unsupported/missing logos display a neutral text identification tile, not a fabricated emblem.
Public directory is server-rendered using the anonymous Supabase key. The database migration supabase_evidence_and_members.sql requires verified email, protects private interactions, requires manual evidence score >=3 before event publication and adds owner withdrawal. The administrator reviews seed official drafts individually. User follows are private bookmarks; automatic external notifications remain disabled.
AI_REVIEW_ENABLED=true, AI_GATEWAY_API_KEY (server only), and AI_REVIEW_MODEL are required for the optional admin-only public-excerpt review endpoint. Enable only after budget and provider terms review; never enter private data. The endpoint does not independently retrieve or verify the web.
NEXT_PUBLIC_GOOGLE_AUTH_ENABLED=true only after Google OAuth provider and redirect URLs configured in Supabase. Configure production SMTP and allowed redirect URLs before public signup. Assign site_role=admin in trusted app_metadata to the owner's explicitly confirmed registered account, enroll MFA. Do not expose keys or grant arbitrary users admin access.

## 更新
政黨依本站收錄人物數排序；新增來源式政見進度、企業合作意願與每日新聞查核流程。啟用外部服務請參考 [正式營運設定](docs/launch-setup.md)。

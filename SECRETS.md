# Secrets and private data

This repository is public. **Never commit** real guest names, addresses,
emails, invite codes, or secret keys.

## Guest data

- Real guest information goes **only into Supabase**, never into a file here.
- The guest address form (`/address/` and `/email/`) sends submissions straight
  to the `address_submissions` table. The website can **add** rows but can
  never **read** them. To see them, log in to Supabase → Table Editor →
  `address_submissions` (you can export to CSV there).
- Only the fictional seed households (Step 4) may live in this repository.

## Keys: what is safe where

| Key | Where it goes | Why |
|---|---|---|
| Supabase project URL | `supabase/public-config.json` (committed) | Public by design. |
| Supabase **publishable** key (`sb_publishable_…`, or the legacy "anon public" key) | `supabase/public-config.json` (committed) | Designed to be visible in the browser. Row level security (`supabase/schema.sql`) only lets it insert form submissions. |
| Supabase **secret** key (`sb_secret_…`) or legacy **service_role** key | **Never** in the repo or the browser. Phase 2: Supabase Edge Function secrets only. | Bypasses row level security. |
| Supabase database password | Your password manager only. | Not needed by the site. |
| Resend API key (Phase 2) | Supabase Edge Function secrets. | Sends email. |

Local development can use a `.env` file for anything private; `.gitignore`
already excludes it.

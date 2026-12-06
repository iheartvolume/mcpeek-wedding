# Secrets and private data

This repository is public. **Never commit** real guest names, addresses,
emails, invite codes, or secret keys.

## Guest data

- Real guest information goes **only into Supabase**, never into a file here.
  That includes invitation names (`invites`), addresses (`address_submissions`),
  and emails (`email_signups`).
- The website can't read any of these tables. The only thing it can look up is
  the envelope name for one invitation, and only with that invitation's code.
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

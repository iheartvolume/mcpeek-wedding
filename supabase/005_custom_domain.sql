-- ============================================================================
-- Step 5: personal address links use the custom domain.
-- Run once in Supabase: SQL Editor → New query → paste this whole file → Run.
-- Updates the site address used to build every link in invite_links.
-- ============================================================================

insert into public.settings (key, value)
values ('site_url', 'https://mcpeek.wedding')
on conflict (key) do update set value = excluded.value;

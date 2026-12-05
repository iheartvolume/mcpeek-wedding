-- ============================================================================
-- Guest address form: database setup.
-- Run once in Supabase: SQL Editor → New query → paste this whole file → Run.
-- Safe to run again; it won't duplicate anything.
--
-- What it does:
--   * address_submissions: one row per form submission (name, email, address).
--   * Guests can ADD a row through the website, but nobody can READ, CHANGE,
--     or DELETE rows through the website. Only you can see them, in the
--     Supabase dashboard (Table Editor → address_submissions).
--   * keep_alive(): a tiny function a scheduled GitHub Action calls every few
--     days so the free project doesn't pause from inactivity.
-- ============================================================================

create table if not exists public.address_submissions (
  id            uuid primary key default gen_random_uuid(),
  created_at    timestamptz not null default now(),
  -- "full" = the address link; "email" = the email-only link
  form_version  text not null default 'full' check (form_version in ('full', 'email')),
  full_name     text not null check (char_length(full_name) between 1 and 200),
  email         text not null check (
                  char_length(email) <= 320
                  and email ~* '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$'
                ),
  address_line1 text check (char_length(address_line1) <= 200),
  address_line2 text check (char_length(address_line2) <= 200),
  city          text check (char_length(city) <= 100),
  state         text check (char_length(state) <= 100),
  postal_code   text check (char_length(postal_code) <= 20),
  country       text check (char_length(country) <= 100),
  note          text check (char_length(note) <= 1000),
  -- The address link must include a street, city, and ZIP/postal code.
  constraint full_form_needs_address check (
    form_version = 'email'
    or (address_line1 is not null and city is not null and postal_code is not null)
  )
);

comment on table public.address_submissions is
  'Guest submissions from the mailing address form. Insert-only from the website.';

-- Row level security: on, with a single policy that only allows inserts.
alter table public.address_submissions enable row level security;

drop policy if exists "Guests can submit the form" on public.address_submissions;
create policy "Guests can submit the form"
  on public.address_submissions
  for insert
  to anon
  with check (true);

-- Table privileges: the public website role may insert these columns only
-- (it can't set id or created_at) and has no other access at all.
revoke all on public.address_submissions from anon, authenticated;
grant insert (
  form_version, full_name, email,
  address_line1, address_line2, city, state, postal_code, country, note
) on public.address_submissions to anon;

-- Keep-alive ping for the scheduled GitHub Action.
create or replace function public.keep_alive()
returns integer
language sql
stable
as $$ select 1 $$;

revoke all on function public.keep_alive() from public;
grant execute on function public.keep_alive() to anon;

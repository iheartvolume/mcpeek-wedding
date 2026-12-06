-- ============================================================================
-- Step 2 of the database setup: personal address links + home page email signups.
-- Run once in Supabase: SQL Editor → New query → paste this whole file → Run.
-- (Run schema.sql first; you already did.) Safe to run again.
--
-- What it adds:
--   * invites: one row per invitation, with the name as you'd write it on the
--     envelope. Each gets a random code, which makes its personal link.
--   * invite_links: a ready-made list of every name and its link, plus whether
--     they've responded. Table Editor → invite_links → Export to CSV.
--   * settings: the website address used to build the links.
--   * email_signups: emails from the home page pop-up. The same email can only
--     be stored once (capital letters don't matter).
--   * The address form now ONLY works with a valid personal link.
--
-- Nothing here is readable from the website except, for someone holding a
-- valid link, the name on that one invitation.
-- ============================================================================

-- ---------- Settings --------------------------------------------------------
create table if not exists public.settings (
  key   text primary key,
  value text not null
);
insert into public.settings (key, value)
values ('site_url', 'https://iheartvolume.github.io/mcpeek-wedding')
on conflict (key) do nothing;
alter table public.settings enable row level security;
revoke all on public.settings from anon, authenticated;

-- ---------- Invitations -----------------------------------------------------
create table if not exists public.invites (
  id           uuid primary key default gen_random_uuid(),
  created_at   timestamptz not null default now(),
  -- Exactly as you'd address the envelope, e.g. "Pat & Sam Rivera".
  display_name text not null check (char_length(display_name) between 1 and 200),
  -- Random, hard-to-guess code for the personal link. Filled in automatically.
  code         text not null unique default substr(replace(gen_random_uuid()::text, '-', ''), 1, 12),
  -- Private notes for you (never shown to guests).
  notes        text
);
alter table public.invites enable row level security;
revoke all on public.invites from anon, authenticated;

-- Link each address submission to the invitation it came from.
alter table public.address_submissions
  add column if not exists invite_id uuid references public.invites (id) on delete set null;

-- Your list of names, links, and who has responded.
create or replace view public.invite_links
with (security_invoker = true) as
select
  i.display_name,
  (select value from public.settings where key = 'site_url') || '/address/?i=' || i.code as link,
  exists (select 1 from public.address_submissions s where s.invite_id = i.id) as responded,
  i.code,
  i.created_at
from public.invites i
order by i.display_name;
revoke all on public.invite_links from anon, authenticated;

-- ---------- What the website may do ----------------------------------------
-- Guests can no longer add rows to address_submissions directly...
drop policy if exists "Guests can submit the form" on public.address_submissions;
revoke insert on public.address_submissions from anon;

-- ...only through these two functions, which require a valid invite code.

-- Returns the envelope name for a code (or nothing if the code is wrong).
create or replace function public.get_invite(invite_code text)
returns table (display_name text)
language sql
stable
security definer
set search_path = public
as $$
  select i.display_name
  from public.invites i
  where i.code = lower(trim(invite_code))
  limit 1;
$$;
revoke all on function public.get_invite(text) from public;
grant execute on function public.get_invite(text) to anon;

-- Saves an address for a valid code. Guests can send corrections; the newest wins.
create or replace function public.submit_address(
  invite_code   text,
  p_email       text,
  p_line1       text,
  p_line2       text,
  p_city        text,
  p_state       text,
  p_postal_code text,
  p_country     text,
  p_note        text
)
returns void
language plpgsql
volatile
security definer
set search_path = public
as $$
declare
  v_invite public.invites;
begin
  select * into v_invite from public.invites where code = lower(trim(invite_code));
  if not found then
    raise exception 'This invitation link is not valid.' using errcode = 'P0002';
  end if;

  insert into public.address_submissions (
    form_version, invite_id, full_name, email,
    address_line1, address_line2, city, state, postal_code, country, note
  ) values (
    'full', v_invite.id, v_invite.display_name, trim(p_email),
    nullif(trim(p_line1), ''), nullif(trim(p_line2), ''), nullif(trim(p_city), ''),
    nullif(trim(p_state), ''), nullif(trim(p_postal_code), ''), nullif(trim(p_country), ''),
    nullif(trim(p_note), '')
  );
end;
$$;
revoke all on function public.submit_address(text, text, text, text, text, text, text, text, text) from public;
grant execute on function public.submit_address(text, text, text, text, text, text, text, text, text) to anon;

-- ---------- Home page email pop-up -----------------------------------------
create table if not exists public.email_signups (
  id         uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  full_name  text not null check (char_length(full_name) between 1 and 200),
  email      text not null check (
               char_length(email) <= 320
               and email ~* '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$'
             )
);
-- One row per email address, ignoring capital letters.
create unique index if not exists email_signups_email_unique on public.email_signups (lower(email));

alter table public.email_signups enable row level security;
drop policy if exists "Visitors can sign up" on public.email_signups;
create policy "Visitors can sign up"
  on public.email_signups
  for insert
  to anon
  with check (true);
revoke all on public.email_signups from anon, authenticated;
grant insert (full_name, email) on public.email_signups to anon;

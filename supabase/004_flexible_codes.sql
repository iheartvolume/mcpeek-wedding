-- ============================================================================
-- Step 4 of the database setup: friendlier invitation codes.
-- Run once in Supabase: SQL Editor → New query → paste this whole file → Run.
-- (Run after schema.sql, 002, and 003.) Safe to run again.
--
-- What it changes:
--   * Codes you type yourself can use capital letters, numbers, and hyphens
--     (e.g. "Rivera417" or "smith-jones"). Capitals don't matter when someone
--     opens the link: "Rivera417" and "rivera417" both work.
--   * Two codes can't differ only by capital letters.
--   * Codes created automatically are now 8 characters instead of 12.
-- ============================================================================

alter table public.invites
  alter column code set default substr(replace(gen_random_uuid()::text, '-', ''), 1, 8);

create unique index if not exists invites_code_lower_unique on public.invites (lower(code));

create or replace function public.get_invite(invite_code text)
returns table (display_name text)
language sql
stable
security definer
set search_path = public
as $$
  select i.display_name
  from public.invites i
  where lower(trim(i.code)) = lower(trim(invite_code))
  limit 1;
$$;
revoke all on function public.get_invite(text) from public;
grant execute on function public.get_invite(text) to anon;

create or replace function public.submit_address(
  invite_code   text,
  p_email       text,
  p_email2      text,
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
  select * into v_invite from public.invites
  where lower(trim(code)) = lower(trim(invite_code))
  limit 1;
  if not found then
    raise exception 'This invitation link is not valid.';
  end if;

  insert into public.address_submissions (
    form_version, invite_id, full_name, email, email2,
    address_line1, address_line2, city, state, postal_code, country, note
  ) values (
    'full', v_invite.id, v_invite.display_name, trim(p_email), nullif(trim(p_email2), ''),
    nullif(trim(p_line1), ''), nullif(trim(p_line2), ''), nullif(trim(p_city), ''),
    nullif(trim(p_state), ''), nullif(trim(p_postal_code), ''), nullif(trim(p_country), ''),
    nullif(trim(p_note), '')
  );
end;
$$;
revoke all on function public.submit_address(text, text, text, text, text, text, text, text, text, text) from public;
grant execute on function public.submit_address(text, text, text, text, text, text, text, text, text, text) to anon;

-- ============================================================================
-- Step 3 of the database setup: optional second email on the address form.
-- Run once in Supabase: SQL Editor → New query → paste this whole file → Run.
-- (Run after schema.sql and 002.) Safe to run again.
-- ============================================================================

alter table public.address_submissions
  add column if not exists email2 text check (
    email2 is null
    or (char_length(email2) <= 320 and email2 ~* '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$')
  );

-- Replace the submit function with one that also accepts the second email.
drop function if exists public.submit_address(text, text, text, text, text, text, text, text, text);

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
  select * into v_invite from public.invites where code = lower(trim(invite_code));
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

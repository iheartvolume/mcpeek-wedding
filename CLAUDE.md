# CLAUDE.md: Katie & Philip wedding website

Context for a fresh session. Items marked **⚠ Unsure** are things this project never confirmed. Ask before acting on them.

## 1. What this is

- A custom wedding website for **Katie and Philip**. The repo is named `mcpeek-wedding`, and the monogram is "M".
- **Wedding:** Saturday, **October 30, 2027**. The ceremony is at **Trinity Lutheran Church, 3637 Golf Rd, Evanston, IL 60203**. The reception follows at the same church.
- **Audience:** about 150 guests, many of them older and on older phones. Pages are designed for phone width first.
- **Who edits it:**
  - Katie, the owner, is technical enough to edit the content file and the stylesheet. She is not a developer.
  - Philip ("Phil") is taking over, so see section 7.
- **Goals:** warm, cozy, and upscale ("candlelit dinner party, not craft fair"). It should match the save the dates, with a few memorable interactive touches.
- **Live site:** https://mcpeek.wedding/, served from the domain root. The old `iheartvolume.github.io/mcpeek-wedding/` address is GitHub's default and redirects to the domain.

## 2. Project structure

```
src/content/site.ts      ALL copy, dates, events, hotels, FAQs, links, photo lists (edit here)
src/content/types.ts     TypeScript shape of site.ts
src/styles/tokens.css    ALL colors and fonts as CSS variables (edit here)
src/styles/global.css    shared layout, the peach .card, buttons, .modal pop-ups, .form-field inputs, reduced-motion rules
src/layouts/BaseLayout.astro   page shell; has a named slot "before" (top of <body>)
src/pages/*.astro        one file per page: index, our-story, schedule, travel,
                         registry, faqs, rsvp, contact, 404, plus the standalone address page
src/components/          Nav, Footer, PageTitle, Announcement, Intro (envelope),
                         LeafCanvas + LeafBed (leaves), CandleGlow, StoryPhoto,
                         Swatches (attire color bar, used on Schedule and FAQs)
src/scripts/leaves.ts    leaf physics and pile engine (plain canvas)
src/scripts/leaf-sprites.ts   leaf shapes drawn in code; optional PNG sprites
src/lib/helpers.ts       href() (adds the base path), date formatting, isPlaceholder()
src/lib/dates.ts         dependency-free date helpers, safe to use in browser scripts
src/assets/fonts/        self-hosted WOFF2 fonts (Natique has been subset, see below)
src/assets/photos/       Our Story photos (optimized at build time)
src/assets/images/       other optimized images (e.g. the FAQ attire guide sketch)
src/components/AddressForm.astro  personal mailing address form (/address/?i=CODE)
src/components/EmailPrompt.astro  home page "Can we get your email?" pop-up
supabase/schema.sql      database setup, part 1 (run once in the Supabase SQL Editor)
supabase/002_invite_links_and_email_signups.sql  part 2: invites, invite_links, settings, email_signups
supabase/003_second_email.sql  part 3: optional second email (address_submissions.email2)
supabase/004_flexible_codes.sql  part 4: case-insensitive codes, custom codes, 8-char default
supabase/005_custom_domain.sql  part 5: settings.site_url = https://mcpeek.wedding
supabase/public-config.json  Supabase project URL + publishable key (public values only)
public/images/seal.webp  wax seal image used in the intro
public/favicon.svg
public/CNAME             the custom domain (mcpeek.wedding); copied into the published site
scripts/convert-natique.py   rebuilds the Natique WOFF2 from the original TTF
.github/workflows/deploy.yml build and deploy to GitHub Pages on push to main
.github/workflows/keep-supabase-awake.yml  pings Supabase every 3 days
README.md, SECRETS.md    owner-facing instructions; where secrets will live
```

- **Pages and content:** each page imports `site` from `src/content/site.ts` and renders it. Components never hold their own copy, colors, or fonts.
- **Internal links:** build them with `href("/path/")` from `src/lib/helpers.ts`. The base is `/`, so it adds no prefix, but it keeps links correct if the base ever changes.
- **The home page (`index.astro`)** puts these into the `before` slot of BaseLayout: `Intro`, then `LeafCanvas`. In the page body it has the `Announcement`, the hero card, and `LeafBed`.
- **Our Story photos:** set by file name in `site.ts`. `StoryPhoto` finds the file anywhere under `src/assets/photos/` by matching only the file name, so subfolders are fine. Astro generates resized WebP versions with srcset. A missing file shows a placeholder labeled `[Photo: name]` and prints a build warning.

## 3. Stack, running, deploying

- **Framework:** Astro 7.4.7 with TypeScript (strict), producing a fully static build. The only runtime dependency is `astro`; there are no UI or animation libraries.
- **Node:** version 22.23.4 or newer, which Astro 7 requires. CI uses Node 22.
- **Image optimization:** `sharp` handles it and comes in as a dependency of Astro.
- **Run locally:**
  - `npm install` once, then `npm run dev`.
  - Open `http://localhost:4321/`.
- **Build:** `npm run build`, which runs `astro check` and then `astro build` into `dist/`. It should report 0 errors and 0 warnings.
- **Preview the build:** `npx astro preview`.
- **Deploy:** every push to `main` runs `.github/workflows/deploy.yml`, which builds and publishes to GitHub Pages. Nothing else is needed.
- **Domain and base path:**
  - `astro.config.ts` sets `site` to `https://` plus `domain` from `site.ts` (`mcpeek.wedding`), and `base: "/"`. There is no `/mcpeek-wedding` prefix anywhere.
  - `public/CNAME` contains `mcpeek.wedding` and is copied into `dist/`, so it stays in the published output.
  - Keep `site.ts` `domain` and `public/CNAME` matching.
- **Backend (Supabase): started early for the guest address form.** The rest of Phase 2 is not built yet. The approved plan:
  - **Supabase:** Postgres with row level security plus Edge Functions. Guest data must never be readable without a valid invite code.
  - **Resend** for emails.
  - **A scheduled GitHub Action** (`keep-supabase-awake.yml`) to ping Supabase every 3 days so the free project doesn't pause after a week of inactivity. It skips itself until `supabase/public-config.json` is filled in. GitHub disables scheduled workflows after 60 days with no commits; re-enable it from the Actions tab if that happens.
  - **Cost:** $0/month.
- **GitHub Pages setup (already done):**
  - The repo was made **public**, because Pages on a private repo needs a paid plan.
  - Pages source is set to "GitHub Actions".
  - `main` is the default branch.
  - The `github-pages` environment has a deployment-branch rule allowing `main`. The first deploys failed until this rule was added, because the rule originally named only the old default branch.
  - If a deploy ever fails with "not allowed to deploy to github-pages", check **Settings → Environments → github-pages** and make sure `main` is listed under deployment branches. Any leftover rule naming an old branch does no harm.

## 4. Decisions and why (including what was ruled out)

**Process**
- Work follows the original brief's build order:
  - Step 0: stack proposal (done)
  - Step 1: foundation (done)
  - Step 2: home page signature moments (done)
  - Step 3: one page at a time, chosen by the owner
  - Step 4: database schema and seed data
  - Phase 2: invite codes and RSVP. Do not start until the owner asks; it is planned for roughly spring to summer 2027.
- The owner said "Phase 2" once when they meant **Step 2**. Confirm which one is meant if it comes up again.

**Fonts**
- **Natique free** has **placeholder bars instead of digits 0–9 and about 60 accented letters**.
  - `scripts/convert-natique.py` strips those glyphs and subsets the font.
  - The `@font-face` `unicode-range` also excludes digits, so any number falls back to Libre Baskerville automatically.
- **Libre Baskerville** is self-hosted from the Fontsource files and is under the OFL license.
- Fonts live in `src/assets/fonts/`, not `public/`, so Vite fingerprints them and the base path resolves correctly.
- **Natique license:** the font file's metadata says "FOR PERSONAL USE ONLY". The owner confirmed the license allows web use. Because the repo is public, anyone could download the WOFF2 from it.
- The original TTF stays out of git: `fonts-source/` is gitignored.

**Opening animation (`Intro.astro`)**
- **What it does now:**
  - A navy paper envelope; the wax seal cracks **horizontally**.
  - The top flap folds up and the bottom flap folds down, revealing the home page.
  - It plays once per browser session, tracked in sessionStorage with a try/catch around it.
  - Skip and Escape both work.
  - It is skipped entirely with reduced motion.
  - An inline script decides before first paint whether to play, and a 5-second failsafe shows the page if the script never loads.
- **Ruled out:**
  - The first version, a transparent overlay with a vertical seal crack and the names fading in. The owner asked for the horizontal split and the envelope.
  - Rotating the flaps past 90° (tried 172°, 180°, and 100°). The 3D perspective made them leave the frame too fast, and back faces showed as light bands in Chromium.
- **Current settings:** the flaps stop at **90°** (edge-on) and have no back faces. Perspective is 3200px on phones and 4500px from 40rem up.
- **Layout choice:** the flaps meet at the seal in the middle of the screen, like a gatefold, rather than folding in literal thirds. The owner's request mentioned thirds, but the owner has **confirmed the current version is final**. Don't revisit the tri-fold idea unless asked.

**Falling leaves (`leaves.ts`, `LeafBed.astro`)**
- **What they do now:**
  - Leaves fall **continuously** on the home page.
  - They build **one full-width pile** that starts empty and grows as leaves land.
  - Pressing a clump or a single leaf kicks it up, and kicked leaves **stay where they land**.
- **Ruled out:**
  - The first version: three pre-seeded piles, a limited "season" of falling leaves, and kicked leaves that flew back into place. The owner said the piles looked like separate hollow domes.
- **How the pile works:**
  - A height map with 4px columns; each landing leaf rolls into a nearby dip and adds a soft bump.
  - Settled leaves are drawn once into cached canvas layers, so only moving leaves are redrawn each frame.
  - Older buried leaves are "baked" into pixels so the number of kickable leaves stays capped, which avoids holes.
- **Placement:** the canvas is a fixed layer **behind** the page content, at z-index 0 in the body's `before` slot, so leaves never cover text.
  - An early bug had the canvas inside `<main>`, which painted it over the cards.
- **Kicking:** the leaf bed is a single full-width `<button>` (it has a label for screen readers, and Enter or Space kicks a random spot).
- **Reduced motion:** a finished static pile is drawn, with no falling and the button disabled.
- **Scope:** leaves appear on the home page only, to keep the other pages light.
- **Not persisted:** the pile resets on every home page load. Nobody asked for persistence.

**Other home page features**
- **Candle glow cursor:** a soft gold radial light that follows a desktop mouse only. It is off for touch devices and reduced motion.
- **Announcement banner:** driven by `site.announcement`, and hidden when that is empty.
- **Countdown:** the number of days is set at build time and refreshed in the browser using Chicago time.

**Our Story**
- **Layout:** a single-column timeline with a gold rail on the left.
  - **Ruled out:** a two-column timeline alternating sides, which was too cramped for long copy with many photos.
- **Gallery:** the separate "Moments" gallery was **dropped**, because all photos now sit inside the story sections.
- **No tap-to-enlarge lightbox:** the owner said no.
- **No cropping:**
  - Multi-photo rows use a 2-column grid. CSS `columns` was **ruled out** because it broke the left-to-right reading order.
  - Single photos are capped at 26rem wide and the header photo at 28rem, because tall portrait photos were overwhelming on desktop.
- **Ending:** the timeline ends with a finale card for the wedding day. Its date comes from `site.weddingDate`, and the owner requested it.
- **Scroll fade-in:** uses IntersectionObserver, with an inline pre-paint class and a failsafe. Everything is visible with reduced motion or without JavaScript.

**Schedule**
- **Events:** three events, as Katie set them.
  - The **Rehearsal Dinner was cut** because it's for the wedding party and immediate family only.
  - **The Ceremony and Reception are one listing**, since both are at Trinity.
  - **Sunday Service** (Trinity's Sunday morning service, with special music led by Phil and Katie on saxophone; all guests welcome) comes before the **Farewell Brunch**.
- **Map links:** any real event address links to a Google Maps search (`mapsLink()` in `src/lib/helpers.ts`) and opens in a new tab. The link keeps the text color and is underlined.
- **`time` field:** optional wording shown instead of the formatted start and end times. The `start` value still drives the "Happening now" label.
- **"Happening now" and "Up next":**
  - They only appear between midnight on the first event's date and the end of the last event's day, in Chicago time.
  - A blank `end` means the event runs until the next event starts, or until the end of that day.
  - The time-zone math lives in `chicagoToUtc()` in `src/lib/dates.ts`.
  - **Preview:** add `?preview-time=2027-10-30T17:00` (Chicago time) to the URL to see the page as it would look at that moment.

**Travel**
- **Order:** the Football Season notice (a gold-framed callout), then the "For Out-of-Town Guests" notes, then hotels grouped by town (Skokie, Evanston), then Getting to Trinity (parking and the map).
- **No accordion:** Katie wanted everyone to see the notes, especially the football note, so everything is visible. An accordion was ruled out because guests often skip collapsed sections.
- **Hotels:** each has a name (linked to its website), an address (linked to Google Maps), a phone number (a `tel:` link), and Parking, Breakfast, Location, and Good to know. The original brief's distance and price-tier fields were dropped, since the Location text covers distance.
- **Map:** Katie's map is a `maps.app.goo.gl` short link, which is blocked from the cloud environment, so it couldn't be turned into an embed. The page shows an "Open our map in Google Maps" button until `mapEmbedUrl` is set.

**FAQs**
- **Questions:** twelve, each in a native `<details>` accordion. Their order is set in `site.ts`, and the answers are Katie's wording with light polish.
- **"What should I wear?"** has `attire: true`, so it pulls each event's dress code and color bar straight from the Schedule data. Both pages always match, and no copy is duplicated.
- **Attire guide pop-up:**
  - It is a native `<dialog>` opened from a link-styled button. It closes with the X, Escape, or a click on the backdrop, and focus returns to the link.
  - The illustration, text, and source credit come from Wed Society San Antonio, with a link to the original article.
  - The image lives in `src/assets/images/`.
- **Contact email:** `mcpeekwedding2027@gmail.com`, set in `site.contactEmail`. It is intentionally public, and the footer and FAQs both use it.

**Guest data collection (pulled forward from Phase 2 at Katie's request)**
- **Why:** Katie needs emails from everyone and addresses from some guests before invitations go out. Save-the-date QR codes send guests to the home page.
- **Ruled out:**
  - A generic `/address/` form plus an `/email/` page. Guests who get a save the date scan straight to the home page, so a separate email link wouldn't reach them.
  - A "pick your name" dropdown, because someone missing from the list could have their feelings hurt.
- **Home page email pop-up (`EmailPrompt.astro`):**
  - Shown to first-time visitors 1.5 seconds after the envelope intro finishes. `Intro.astro` dispatches `kp:intro-done` and sets `data-intro-done`. If the intro doesn't play, it shows 1.5 seconds after load.
  - Asks for name and email, and posts to the `email_signups` table.
  - The table has a unique index on `lower(email)`, so a duplicate returns 409, which the page treats as success.
  - The browser remembers it in `localStorage` key `kp-email-prompt`: after a send it never shows again; after "Maybe later", the X, Escape, or an outside click, it stays hidden for `remindAfterDays` (30).
  - It's not a cookie, but has the same effect per device.
- **Personal address links (`AddressForm.astro`, `/address/?i=CODE`):**
  - Katie adds rows to `invites` with `display_name` written as on the envelope. An 8-character hex code is generated by default (12 before `004`). She can type her own instead.
  - **Code rules:** 3–40 characters of letters, digits, and hyphens. The page checks `^[a-z0-9-]{3,40}$` after lowercasing, and the database matches case-insensitively (`lower(trim(code))`) with a unique index on `lower(code)`. Suggested style: last name plus digits (`rivera417`), since plain last names are guessable.
  - **Bug fixed by `004`:** custom codes with capitals or fewer than 6 characters showed "This link isn't working", because the page only allowed `[a-z0-9]{6,40}` and the database compared case-sensitively.
  - The `invite_links` view builds each link from `settings.site_url` and shows whether that invitation has `responded`. Katie exports it as CSV.
  - The page calls the `get_invite` RPC (a security-definer function that returns only `display_name` for an exact code) to show "This invitation is for …". With no code or a wrong code, it shows "This link isn't working" and no form.
  - Submitting calls the `submit_address` RPC, which rejects unknown codes and inserts into `address_submissions` with `invite_id` and the envelope name.
  - Direct inserts into `address_submissions` from the website were revoked, so the generic form no longer works.
- **Security:** the publishable key can only (1) insert into `email_signups`, (2) call `get_invite` and `submit_address`, and (3) call `keep_alive`. No table is readable from the website.
- **Standalone page:** `/address/` uses `BaseLayout` with `bare`: no nav, footer, or skip link, no links to other pages, and `noindex, nofollow`. Nothing on the site links to it.
- **Spam:** honeypot fields on both forms. Add Cloudflare Turnstile only if spam actually appears.
- **Second email:** the address form has an optional second email for couples, stored in `address_submissions.email2` via `submit_address(…, p_email2, …)`, added by `003`.
- **Live project:** `https://tokusxxvcqdcxomybxto.supabase.co`. Katie ran `schema.sql`, `002`, and `003`. Checked: `submit_address` accepts `p_email2` (an unknown code is rejected with "not valid"), and the old 9-argument version is gone.
- **Real-project checks after `002`** (nothing saved), all as intended:
  - The keep-alive returns 1.
  - `get_invite` with an unknown code returns `[]`.
  - `submit_address` with an unknown code is rejected.
  - Direct inserts into `address_submissions` are denied.
  - An `email_signups` insert reaches the email check.
  - Reads of `invites`, `invite_links`, `settings`, `email_signups`, and `address_submissions` are all denied.
- **Network:** the default cloud environment blocks `*.supabase.co`. A personal environment named **mcpeek-wedding** allows `tokusxxvcqdcxomybxto.supabase.co`, so start sessions for this repo in that environment to reach the database.
- **Pop-ups:** shared `.modal` styles live in `global.css` (the FAQ attire guide uses them too).

**Hidden pages (until invitations go out in 2027)**
- **Hidden:** Schedule, FAQs, RSVP, and Registry are listed in `site.hiddenPages`, at Katie's request. The page files and their content in `site.ts` are kept, not deleted.
- **Effect:** `visibleLinks()` in `helpers.ts` drops hidden paths from the nav (`Nav.astro`) and the home page buttons (`home.links`). Each hidden page's frontmatter checks `isHidden(path)` and returns `Astro.redirect(href("/"), 301)`.
  - In the static build, that redirect becomes a tiny instant meta-refresh page with `noindex` and none of the page's content.
- **To bring a page back,** delete its line from `hiddenPages`. The menu, buttons, and page return automatically.
- **Side effects while hidden:**
  - The home page shows only the "Travel & Stay" button.
  - The FAQ attire pop-up and the Schedule "Happening now" logic are unreachable but unchanged.
- **When hiding another page,** add the same `isHidden` guard to its frontmatter.

**Contact page**
- **What:** `/contact/` ("Contact" in the nav, titled "Contact Us"). One sentence from `site.contact`, with `site.contactEmail` as a `mailto:` link. Added when Registry was hidden.
- **Whitespace:** Astro drops whitespace around a line break between an element and an expression, so the page uses explicit `{" "}` around the link.

**General**
- No analytics or tracking.
- Respect `prefers-reduced-motion` everywhere.
- There is **no Wedding Party page and no separate Gallery page**, by design in the brief.

## 5. Conventions

**Working rules (from the brief, still in force)**
- Build only the current step, then stop and summarize what changed, anything the owner needs to do, and anything noticed but not built.
- Don't add features, pages, or dependencies that aren't in the brief. List ideas instead of building them.
- Ask only when genuinely blocked. Otherwise pick a sensible default and say so in one line.
- **Placeholders must look like placeholders:** put them in `[square brackets]`. `isPlaceholder()` treats `""` or anything starting with `[` as a placeholder.
- **Never hardcode** colors or fonts in components; use `tokens.css`. Never hardcode copy; use `site.ts`.
  - Known exceptions: `public/favicon.svg` has hardcoded hex colors because it's a standalone asset. The seal is an image. The FAQ pop-up's `::backdrop` uses a literal rgba, because older browsers don't pass CSS variables to `::backdrop`.
- **Repo safety:** the repo is public. Never commit real guest names, addresses, emails, invite codes, or keys. Only fictional seed households may live in the repo; see `SECRETS.md`.
- **Publishing:** the owner says "publish", and then `main` is fast-forwarded from the working branch, which triggers the deploy. Don't push to `main` without that go-ahead, and confirm the deploy run succeeded.

**Design**
- **Palette** (from `tokens.css`):
  - terracotta `#bf704d` (frames)
  - peach `#ffbea1` (cards)
  - maroon `#5c1313` (page background)
  - text on peach `#622e2a`
  - cream `#f4e7d3` (text on maroon)
  - gold `#c9a45c` (used sparingly)
  - deep maroon `#3d0b0b`
  - navy `#283358` and deep navy `#161d38` (envelope)
  - leaf colors `--leaf-1` through `--leaf-5`
- **Owner review:** the brief flagged cream and gold for owner review. The owner picked the navy direction (more saturated than `#343A4E`).
- **Layout:**
  - Long text always sits on a peach `.card` with a thin terracotta frame and an inner hairline, never directly on maroon.
  - The maroon background has a fixed vignette.
  - The paper grain is a low-opacity inline SVG noise.
- **Type:**
  - Natique script is for **headings and words only**.
  - Every numeral, date, and time is set in Libre Baskerville. Keep digits out of script titles.
  - Small-caps labels use the `.label` class.
- **Motion:** gentle fades and easing only, with no bouncing or flashing. Tap targets are at least 48px. Focus outlines are visible (gold on maroon, dark on peach).
- **Contrast:** checked to pass WCAG AA for text on peach (6.8:1), cream on maroon (11:1), and gold on maroon (5.7:1).

**Copy tone**
- Warm, first-person "we", low-key, with gentle humor (from Katie's Our Story copy).
- Use curly quotes and apostrophes (“ ” ’) in `site.ts`.

**Naming**
- Our Story photos are named `NN-section-description.jpg` in page order. Extra photos use letter suffixes, for example `01a-…` and `05a-…`.
- Schedule event `id`s (`wedding`, `sunday-service`, `brunch`) must stay stable, because Phase 2 will use them.

**Commits:** short imperative subject lines with a body that explains the change.

## 6. Unfinished, open questions, known issues

- **Step 3:** Our Story, Schedule, and FAQs are done, and Travel is mostly done (see below). Still to polish: Registry and the RSVP placeholder. Do one page at a time, as the owner directs.
- **Hidden until invitations go out (2027):** Schedule, FAQs, RSVP, and Registry (`site.hiddenPages`). Remove them from that list to publish them again.
- **Guest data collection:** built; all three SQL files are run and verified on the live project. A full real submission hasn't been made yet; Katie can test with one invite row and delete it.
- **Step 4 not started:**
  - The data model (households, guests, events, invitations, rsvps) in Supabase.
  - Two fictional seed households: one with a plus-one, one with a child.
  - The demo welcome stub: a URL demo code that shows "Welcome, [household]" and only that household's events.
- **Phase 2 not started:** invite codes, RSVP per person per event, meals and dietary needs, song requests, address confirmation, an admin dashboard with CSV export, emails and reminders, and .ics calendar files.
- **Content still placeholder in `site.ts`:**
  - The schedule intro line. The Farewell Brunch venue reads "TBD" until it's decided.
  - Travel: `mapEmbedUrl` (a button to the Google Maps link stands in for now). Eat & Explore is empty and hidden until Katie sends places.
  - `registry.url`
  - The RSVP message
- **Waiting on the owner:** optional watercolor leaf sprite PNGs. The owner said they will come back to these; they would go in `leaves.spriteImages`.
- **Domain:** connected; the site is served from https://mcpeek.wedding/ at the root. Supabase `settings.site_url` must also be `https://mcpeek.wedding` (`005_custom_domain.sql`), or new personal links will use the old address.
- **Testing gap:** everything was checked only in headless Chromium at 390px and 1280px wide. **It has not been verified on real iOS or Android devices or in Safari.** The 3D envelope fold is the riskiest part.
- **CI notices (harmless for now):** `actions/deploy-pages@v4` targets the deprecated Node 20, and `ubuntu-latest` is migrating to Ubuntu 26.
- **Photos from chat:** photos sent in chat arrive renamed (for example `3.jpg`), so match them by content. Images attached in a message sent **while a turn is running** were not saved to disk, so ask for them to be resent.

## 7. Handoff notes for Phil

- **Repo:** https://github.com/iheartvolume/mcpeek-wedding is public, on **Katie's GitHub account** (`iheartvolume`).
  - For Phil to push or change settings, Katie adds his GitHub account under **Settings → Collaborators**.
- **Making changes:** edit `src/content/site.ts` for words and `src/styles/tokens.css` for colors and fonts. Push or merge to `main` and the site rebuilds in about a minute; check the **Actions** tab.
- **Replacing Our Story photos:** upload a file with the **same name** into `src/assets/photos/` (on GitHub: **Add file → Upload files**). That keeps the exact file name and full quality.
- **Domain:** **mcpeek.wedding** is connected, and the site is served from its root.
  - **Registrar:** Katie believes it's **Cloudflare**.
  - **DNS:** four `A` records on `mcpeek.wedding` (`185.199.108.153`, `185.199.109.153`, `185.199.110.153`, `185.199.111.153`) and a `www` `CNAME` to `iheartvolume.github.io`, all **DNS only** (grey cloud), because Cloudflare's proxy can block GitHub's HTTPS certificate.
  - **GitHub:** **Settings → Pages → Custom domain** is `mcpeek.wedding`, with **Enforce HTTPS** on once offered.
  - **In the repo:** `domain` in `src/content/site.ts` and `public/CNAME` both say `mcpeek.wedding`.
- **Secrets:** see `SECRETS.md`. The Supabase URL and publishable key are public and live in `supabase/public-config.json`. The secret/service_role key and the database password never go in the repo.
- **Guest data in Supabase (Table Editor):** `invites` (add invitations), `invite_links` (names and links; export as CSV), `address_submissions`, `email_signups`, and `settings` (`site_url` should be `https://mcpeek.wedding`).

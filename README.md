# Katie & Philip — wedding website

A static site built with [Astro](https://astro.build), hosted on GitHub Pages.

## Run it locally

You need [Node.js](https://nodejs.org) 22.23 or newer. One time:

```bash
npm install
```

Then, every time:

```bash
npm run dev
```

Open the address it prints (http://localhost:4321/mcpeek-wedding/ until the custom domain is set).

## Where to edit things

| To change… | Edit this file |
|---|---|
| Any words, dates, events, hotels, FAQs, links, email | `src/content/site.ts` |
| Colors and fonts | `src/styles/tokens.css` |
| Our Story photos | put files in `src/assets/photos/` and type the file name in `site.ts`, e.g. `photo: "how-we-met.jpg"` (resized automatically) |

Anything in `[square brackets]` is a placeholder.

**Fonts:** headings use Natique, which has no numbers. Numbers automatically
show in Libre Baskerville, but keep digits out of headings where you can.

## Project layout

```
src/content/site.ts     all site copy
src/styles/tokens.css   all colors and fonts
src/styles/global.css   shared layout and card styles
src/pages/              one file per page
src/components/         nav, footer, page title
src/layouts/            the shared page shell
src/assets/fonts/       self-hosted font files
src/assets/photos/      Our Story and gallery photos
public/                 files served as-is (favicon, seal image)
```

## Guest data (Supabase)

### Personal address links

Each invitation gets its own link, `/address/?i=CODE`. It shows the name exactly
as you'd write it on the envelope, and only works for that invitation. The page
isn't in the menu, has no links to the rest of the site, and is hidden from
search engines.

1. **Add invitations:** Supabase → **Table Editor → invites → Insert row**. Fill in only
   `display_name` (e.g. "Pat & Sam Rivera" or "Jordan Lee & Guest"); an 8-character
   code is created for you. You can type your own code instead (letters, numbers,
   and hyphens, 3–40 characters, e.g. `rivera417`). Adding a few numbers makes it
   hard to guess. For many at once, use **Import data from CSV** with one column
   named `display_name`.
2. **Get the links:** **Table Editor → invite_links** lists every name, its link, and
   whether they've responded. **Export → CSV** to download it.
3. **See addresses:** **Table Editor → address_submissions**. If someone sends a
   correction, the newest row for that invitation is the current one.
4. **After connecting mcpeek.wedding:** change the `site_url` row in
   **Table Editor → settings** to `https://mcpeek.wedding` so new links use it.

### Home page email pop-up

First-time visitors to the home page are asked for their name and email after
the opening animation. Emails land in **Table Editor → email_signups**; each email
address is stored only once.

### One-time setup (done)

Run `supabase/schema.sql`, then `supabase/002_invite_links_and_email_signups.sql`,
then `supabase/003_second_email.sql`, then `supabase/004_flexible_codes.sql`, in **SQL Editor**. The project URL and publishable key live in
`supabase/public-config.json`. The **Keep Supabase awake** workflow pings the
database every three days so the free project doesn't pause.

## Publishing

Every push to `main` builds and deploys automatically (`.github/workflows/deploy.yml`).
One-time setup in GitHub: **Settings → Pages → Build and deployment → Source: GitHub Actions**.

### Custom domain (once you're ready)

1. Put the domain in `domain:` in `src/content/site.ts`, e.g. `"katieandphilip.com"`.
2. In GitHub: **Settings → Pages → Custom domain**, enter the domain, then tick **Enforce HTTPS** once it's available.
3. At your domain registrar, add DNS records:
   - Apex (`katieandphilip.com`): four `A` records to `185.199.108.153`, `185.199.109.153`, `185.199.110.153`, `185.199.111.153`
   - `www`: a `CNAME` record to `iheartvolume.github.io`

See [SECRETS.md](SECRETS.md) for how private data and keys are handled.

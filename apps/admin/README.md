# Bitte Genau Diese Zusammensetzung Bauen File — admin panel

A Next.js admin panel for Bitte Genau Diese Zusammensetzung Bauen File. It uses the **same Supabase project as
the app**: admins sign in with their app account (Supabase Auth), and what they
may read and change is decided by Row Level Security in the database.

## Run it locally

```bash
npm install
cp .env.example .env.local   # the Supabase URL and publishable (anon) key
npm run dev
```

Then open http://127.0.0.1:3001

## Where the data comes from

`lib/supabase.ts` creates the Supabase client from `NEXT_PUBLIC_SUPABASE_URL`
and `NEXT_PUBLIC_SUPABASE_ANON_KEY`. FlutterGo fills both in on every preview
build and Vercel publish from the project's Supabase link, so the panel follows
the app if you re-link it. Never put a service-role key here: this code runs in
the browser.

Admin access: an `admins` table plus an `is_admin()` check in each table's
policies. Ask the FlutterGo agent to build the admin panel — it writes that
migration and a page per table of the app.

## Preview inside FlutterGo

FlutterGo builds this panel as a **static export** and serves it from its CDN,
so there is no server of its own: every page talks to Supabase from the
browser.

```bash
npm run build:static   # same as npm run build, plus the export switches
```

**What a static export cannot do.** No API routes (`app/**/route.ts`), no
server actions (`'use server'`), no SSR, no middleware, no `next/headers` or
`cookies()`. If you add one, `npm run build:static` fails with the exact file,
and the FlutterGo preview shows you that message.

## Deploying

`vercel.json` makes this a one-click Vercel import; FlutterGo's own Publish
sets the Supabase variables for you. `Dockerfile` covers anything else —
`NEXT_PUBLIC_*` is inlined at build time, so pass the values as build args:

```bash
docker build \
  --build-arg NEXT_PUBLIC_SUPABASE_URL=https://YOUR-PROJECT.supabase.co \
  --build-arg NEXT_PUBLIC_SUPABASE_ANON_KEY=YOUR-PUBLISHABLE-KEY \
  -t bitte-genau-diese-zusammensetzung-bauen-file-admin .
docker run -p 3001:3001 bitte-genau-diese-zusammensetzung-bauen-file-admin
```

After deploying, add the panel's address to Supabase Auth's redirect URLs so
password-reset links come back to it.

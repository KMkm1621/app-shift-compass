/** @type {import('next').NextConfig} */

// Set by FlutterGo when it serves this app inside the workspace preview, which
// lives under a path prefix. Unset everywhere else (npm run dev, next build,
// Vercel, Docker), where this whole block is a no-op.
const previewBasePath = (process.env.OD_MODULE_BASE_PATH ?? '').replace(/\/+$/, '');

// Set by FlutterGo's hosted preview builder, which compiles this app to plain
// static files and serves them from a CDN. No server runs, so nothing that
// needs one survives: no API routes, no server actions, no SSR, no middleware.
// This app is a pure browser-side API client, so the static build and the SSR
// build behave identically — see README.md.
const staticExport = process.env.OD_MODULE_STATIC_EXPORT === '1';
const staticBasePath = (process.env.OD_MODULE_STATIC_BASE_PATH ?? '').replace(/\/+$/, '');

const basePath = staticExport ? staticBasePath : previewBasePath;

const nextConfig = {
  // A type-only mistake changes nothing at runtime, so it must not stop the
  // preview or the deploy (both run next build). Check types with:
  // npx tsc --noEmit
  typescript: { ignoreBuildErrors: true },
  ...(basePath ? { basePath } : {}),
  ...(staticExport
    ? {
        output: 'export',
        // Object storage serves keys, not directories: without this the export
        // writes out/users.html while <Link href="/users"> asks for /users,
        // and every navigation 404s on the CDN.
        trailingSlash: true,
        // Required by output: 'export' as soon as any next/image is used.
        images: { unoptimized: true },
      }
    : {}),
};

export default nextConfig;

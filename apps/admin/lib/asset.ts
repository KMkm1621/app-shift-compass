/**
 * The address of a file in public/: asset('/images/hero.jpg').
 *
 * Always use it for images, videos and downloads from public/ (img src,
 * next/image src, CSS url() set from code): FlutterGo's preview serves this
 * app under a path prefix, where "/images/hero.jpg" points at the wrong place.
 * Never work the prefix out from window.location yourself.
 */
const BUILD_PREFIX = (
  (process.env.OD_MODULE_STATIC_EXPORT === '1'
    ? process.env.OD_MODULE_STATIC_BASE_PATH
    : process.env.OD_MODULE_BASE_PATH) ?? ''
).replace(/\/+$/, '');

function prefix(): string {
  if (typeof document === 'undefined') return BUILD_PREFIX;
  // In the browser: where this page's own Next.js scripts were served from.
  const script = document.querySelector<HTMLScriptElement>('script[src*="/_next/"]');
  const src = script?.getAttribute('src');
  if (!src) return BUILD_PREFIX;
  const pathname = new URL(src, window.location.href).pathname;
  const at = pathname.indexOf('/_next/');
  return at > 0 ? pathname.slice(0, at) : '';
}

export function asset(path: string): string {
  if (/^(?:[a-z]+:)?\/\//i.test(path) || path.startsWith('data:')) return path;
  const clean = path.startsWith('/') ? path : `/${path}`;
  const base = prefix();
  // Already an address asset() made (handed on to a component that calls it again): keep it.
  if (base && (clean === base || clean.startsWith(`${base}/`))) return clean;
  return `${base}${clean}`;
}

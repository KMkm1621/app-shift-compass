import {
  GENERATED_API_BASE_URL,
  GENERATED_API_IS_CONFIGURED,
} from './generated/api-config';

/**
 * Where the backend lives.
 *
 * Precedence is deliberate: an explicit NEXT_PUBLIC_API_BASE_URL wins so an
 * operator can repoint the panel without waiting on a regenerated file.
 * Otherwise the generated constant is used, which is what FlutterGo keeps in
 * sync with the backend module's deployment URL.
 *
 * NEXT_PUBLIC_* is inlined by `next build`, NOT read at runtime. Set it where
 * the build happens — a Vercel project env var, or `docker build --build-arg`.
 * Passing `docker run -e` has no effect: the value is already compiled in.
 */
const envBaseUrl = (process.env.NEXT_PUBLIC_API_BASE_URL ?? '').trim();

export const API_BASE_URL = (envBaseUrl || GENERATED_API_BASE_URL).replace(/\/+$/, '');

export const API_IS_CONFIGURED = envBaseUrl.length > 0 || GENERATED_API_IS_CONFIGURED;

/** Joins a path onto the base URL, tolerating a leading slash either way. */
export function apiUrl(path: string): string {
  const suffix = path.startsWith('/') ? path : `/${path}`;
  return `${API_BASE_URL}${suffix}`;
}

import { createClient, type SupabaseClient } from '@supabase/supabase-js';

/**
 * The app's Supabase project: the same database the mobile app uses.
 *
 * FlutterGo fills these in on every preview build and Vercel publish from the
 * project's Supabase link. For `npm run dev`, copy .env.example to .env.local.
 * Only the URL and the PUBLIC (publishable / anon) key belong here — never a
 * service-role key: this code runs in the browser, and Row Level Security is
 * what keeps data safe.
 */
const url = (process.env.NEXT_PUBLIC_SUPABASE_URL ?? '').trim();
const key = (process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY ?? process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY ?? '').trim();

export const SUPABASE_IS_CONFIGURED = url.length > 0 && key.length > 0;

/**
 * Where the sign-in session is kept. FlutterGo's hosted previews share one web
 * address across projects, so there the session stays in this browser tab
 * (sessionStorage) rather than localStorage, which every page on that address
 * can read. On your own domain (Vercel, Docker) localStorage is fine.
 *
 * Always return a real adapter (never `undefined`) so createClient does not
 * crash. Do not set detectSessionInUrl: preview URLs have query params that
 * would otherwise look like a failed login and sign the admin out after a few
 * seconds.
 */
function previewAwareStore(): Storage | null {
  if (typeof window === 'undefined') return null;
  try {
    return window.location.pathname.includes('/static-previews/')
      ? window.sessionStorage
      : window.localStorage;
  } catch {
    return null;
  }
}

const memory = new Map<string, string>();

function authStorage(): Pick<Storage, 'getItem' | 'setItem' | 'removeItem'> {
  return {
    getItem: (keyName) => {
      try {
        return previewAwareStore()?.getItem(keyName) ?? memory.get(keyName) ?? null;
      } catch {
        return memory.get(keyName) ?? null;
      }
    },
    setItem: (keyName, value) => {
      memory.set(keyName, value);
      try {
        previewAwareStore()?.setItem(keyName, value);
      } catch {
        /* private mode / quota — memory still keeps the session this tab */
      }
    },
    removeItem: (keyName) => {
      memory.delete(keyName);
      try {
        previewAwareStore()?.removeItem(keyName);
      } catch {
        /* ignore */
      }
    },
  };
}

export const supabase: SupabaseClient | null = SUPABASE_IS_CONFIGURED
  ? createClient(url, key, {
      auth: {
        persistSession: true,
        autoRefreshToken: true,
        detectSessionInUrl: false,
        storage: authStorage(),
      },
    })
  : null;

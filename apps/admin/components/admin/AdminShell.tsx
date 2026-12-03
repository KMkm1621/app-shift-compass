'use client';

/**
 * FlutterGo admin kit (managed). The panel's frame: a sidebar with the app's
 * name, a "Jump to" search (⌘K / Ctrl+K anywhere), the pages from
 * lib/admin/nav.ts with an indicator that slides to the current one, and the
 * signed-in admin; under 960px it becomes a top bar with a menu button. Each
 * page arrives with its blocks rising in one after another. The attributes on
 * <html> (data-adm-nav, data-adm-tone, …; admin-kit.css) turn the sidebar
 * into an icon rail or a top bar and set its colour.
 */
import Link from 'next/link';
import { usePathname, useRouter } from 'next/navigation';
import { useEffect, useLayoutEffect, useMemo, useRef, useState, type CSSProperties, type ReactNode } from 'react';

import { NAV } from '../../lib/admin/nav';
import { useAdmin } from '../../lib/admin/session';
import { APP_NAME } from '../../lib/app-meta';
import { CommandPalette, type PaletteItem } from './CommandPalette';
import { Icon } from './Icon';

function normalize(path: string): string {
  const trimmed = path.replace(/\/+$/, '');
  return trimmed || '/';
}

export function isActivePath(pathname: string, href: string): boolean {
  const current = normalize(pathname);
  const target = normalize(href);
  if (target === '/') return current === '/';
  return current === target || current.startsWith(`${target}/`);
}

/** Before paint in the browser; a plain effect on the server (no warning). */
const useBeforePaint = typeof window === 'undefined' ? useEffect : useLayoutEffect;

export function AdminShell({ children }: { children: ReactNode }) {
  const pathname = usePathname() ?? '/';
  const router = useRouter();
  const { email, signOut } = useAdmin();
  const [open, setOpen] = useState(false);
  const [palette, setPalette] = useState(false);
  const [mac, setMac] = useState(true);
  const nav = useRef<HTMLElement | null>(null);
  const [indicator, setIndicator] = useState<{ top: number; height: number } | null>(null);
  const initial = APP_NAME.trim().charAt(0).toUpperCase() || 'A';

  useEffect(() => {
    setOpen(false);
  }, [pathname]);

  useEffect(() => {
    if (!open) return;
    const onKey = (event: KeyboardEvent) => {
      if (event.key === 'Escape') setOpen(false);
    };
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }, [open]);

  // ⌘K / Ctrl+K opens "Jump to" from anywhere in the panel.
  useEffect(() => {
    setMac(/mac|iphone|ipad/i.test(navigator.platform || navigator.userAgent));
    const onKey = (event: KeyboardEvent) => {
      if ((event.metaKey || event.ctrlKey) && event.key.toLowerCase() === 'k') {
        event.preventDefault();
        setOpen(false);
        setPalette((value) => !value);
      }
    };
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }, []);

  // The highlight slides to the current page's link.
  useBeforePaint(() => {
    const list = nav.current;
    if (!list) return;
    const place = () => {
      const link = list.querySelector<HTMLElement>('.adm-nav-link.is-active');
      setIndicator(link ? { top: link.offsetTop, height: link.offsetHeight } : null);
    };
    place();
    window.addEventListener('resize', place);
    return () => window.removeEventListener('resize', place);
  }, [pathname]);

  const items = useMemo<PaletteItem[]>(
    () => [
      ...NAV.map((item) => ({
        id: `page:${item.href}`,
        label: item.label,
        hint: 'Page',
        icon: item.icon ?? 'file',
        run: () => router.push(item.href),
      })),
      { id: 'action:sign-out', label: 'Sign out', hint: 'Action', icon: 'logout', keywords: 'log out leave', run: () => void signOut() },
    ],
    [router, signOut],
  );

  const shortcut = mac ? '⌘K' : 'Ctrl K';
  return (
    <div className={`adm-shell${open ? ' is-nav-open' : ''}`}>
      <a className="adm-skip" href="#adm-main">Skip to content</a>
      <header className="adm-topbar">
        <button
          type="button"
          className="adm-icon-button"
          onClick={() => setOpen(true)}
          aria-label="Open menu"
          aria-expanded={open}
          aria-controls="adm-sidebar"
        >
          <Icon name="menu" />
        </button>
        <Link href="/" className="adm-brand adm-brand-compact">
          <span className="adm-brand-mark" aria-hidden="true">{initial}</span>
          <span className="adm-brand-name">{APP_NAME}</span>
        </Link>
        <button type="button" className="adm-icon-button adm-topbar-search" onClick={() => setPalette(true)} aria-label="Jump to a page">
          <Icon name="search" />
        </button>
      </header>

      <aside id="adm-sidebar" className="adm-sidebar" aria-label="Admin">
        <div className="adm-sidebar-head">
          <Link href="/" className="adm-brand">
            <span className="adm-brand-mark" aria-hidden="true">{initial}</span>
            <span className="adm-brand-name">{APP_NAME}</span>
            <span className="adm-brand-tag">Admin</span>
          </Link>
          <button type="button" className="adm-icon-button adm-sidebar-close" onClick={() => setOpen(false)} aria-label="Close menu">
            <Icon name="close" />
          </button>
        </div>
        <button type="button" className="adm-jump" onClick={() => setPalette(true)}>
          <Icon name="search" size={16} />
          <span>Jump to…</span>
          <kbd className="adm-kbd">{shortcut}</kbd>
        </button>
        <nav ref={nav} className={`adm-nav${indicator ? ' has-indicator' : ''}`} aria-label="Pages">
          <span
            className="adm-nav-indicator"
            aria-hidden="true"
            style={indicator ? ({ '--adm-ind-y': `${indicator.top}px`, height: indicator.height } as CSSProperties) : undefined}
          />
          {NAV.map((item) => {
            const active = isActivePath(pathname, item.href);
            return (
              <Link
                key={item.href}
                href={item.href}
                className={`adm-nav-link${active ? ' is-active' : ''}`}
                aria-current={active ? 'page' : undefined}
                title={item.label}
              >
                <Icon name={item.icon ?? 'file'} size={18} />
                <span>{item.label}</span>
              </Link>
            );
          })}
        </nav>
        <div className="adm-sidebar-foot">
          <div className="adm-user" title={email}>
            <span className="adm-avatar" aria-hidden="true">{(email.charAt(0) || '?').toUpperCase()}</span>
            <span className="adm-user-email">{email}</span>
          </div>
          <button type="button" className="adm-nav-link adm-signout" onClick={() => void signOut()} title="Sign out">
            <Icon name="logout" size={18} />
            <span>Sign out</span>
          </button>
        </div>
      </aside>
      <div className="adm-backdrop" onClick={() => setOpen(false)} aria-hidden="true" />

      <main id="adm-main" className="adm-main" tabIndex={-1}>
        <div className="adm-main-inner adm-enter" key={pathname}>
          {children}
        </div>
      </main>
      <CommandPalette open={palette} onClose={() => setPalette(false)} items={items} />
    </div>
  );
}

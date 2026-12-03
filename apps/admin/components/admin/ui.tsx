'use client';

/**
 * FlutterGo admin kit (managed). Small pieces every page uses: PageHeader,
 * Card, Badge, EmptyState, ErrorState, StatCard (with a trend line),
 * ActivityList, BarChart and Pagination. More charts: ./charts.
 */
import Link from 'next/link';
import type { CSSProperties, ReactNode } from 'react';

import { formatRelative } from '../../lib/admin/format';
import type { Tone } from '../../lib/admin/types';
import { CountUp } from '../motion';
import { Sparkline } from './charts';
import { Icon, type IconName } from './Icon';

export function PageHeader({
  title,
  description,
  count,
  actions,
}: {
  title: string;
  description?: ReactNode;
  /** Shown beside the title, e.g. the number of rows. */
  count?: number | null;
  actions?: ReactNode;
}) {
  return (
    <header className="adm-page-header">
      <div className="adm-page-heading">
        <h1 className="adm-page-title">
          {title}
          {typeof count === 'number' ? <span className="adm-count">{count.toLocaleString()}</span> : null}
        </h1>
        {description ? <p className="adm-page-description">{description}</p> : null}
      </div>
      {actions ? <div className="adm-page-actions">{actions}</div> : null}
    </header>
  );
}

export function Card({
  title,
  description,
  actions,
  children,
  flush = false,
  className = '',
}: {
  title?: ReactNode;
  description?: ReactNode;
  actions?: ReactNode;
  children: ReactNode;
  /** No inner padding (tables). */
  flush?: boolean;
  className?: string;
}) {
  return (
    <section className={`adm-card${flush ? ' adm-card-flush' : ''}${className ? ` ${className}` : ''}`}>
      {title || actions ? (
        <header className="adm-card-head">
          <div>
            {title ? <h2 className="adm-card-title">{title}</h2> : null}
            {description ? <p className="adm-card-description">{description}</p> : null}
          </div>
          {actions ? <div className="adm-card-actions">{actions}</div> : null}
        </header>
      ) : null}
      {children}
    </section>
  );
}

export function Badge({ tone = 'neutral', children }: { tone?: Tone; children: ReactNode }) {
  return <span className={`adm-badge adm-badge-${tone}`}>{children}</span>;
}

export function EmptyState({
  icon = 'inbox',
  title,
  text,
  action,
}: {
  icon?: IconName;
  title: string;
  text?: ReactNode;
  action?: ReactNode;
}) {
  return (
    <div className="adm-empty">
      <span className="adm-empty-icon" aria-hidden="true">
        <Icon name={icon} size={22} />
      </span>
      <h2 className="adm-empty-title">{title}</h2>
      {text ? <p className="adm-empty-text">{text}</p> : null}
      {action ? <div className="adm-empty-action">{action}</div> : null}
    </div>
  );
}

export function ErrorState({ message, onRetry }: { message: string; onRetry?: () => void }) {
  return (
    <div className="adm-empty adm-empty-error" role="alert">
      <span className="adm-empty-icon" aria-hidden="true">
        <Icon name="alert" size={22} />
      </span>
      <h2 className="adm-empty-title">Could not load this</h2>
      <p className="adm-empty-text">{message}</p>
      {onRetry ? (
        <div className="adm-empty-action">
          <button type="button" className="adm-btn adm-btn-secondary" onClick={onRetry}>
            <Icon name="refresh" size={16} />
            Try again
          </button>
        </div>
      ) : null}
    </div>
  );
}

/**
 * A count-up's format that settles each frame to the places the final value
 * has: 141 never passes through "83.507" on its way up, £68.02 keeps two.
 */
export function settledFormat(target: number, format: (n: number) => string = (n) => n.toLocaleString()): (n: number) => string {
  const text = String(target);
  const dot = text.indexOf('.');
  const places = !Number.isFinite(target) || dot < 0 ? 0 : /e/i.test(text) ? 4 : Math.min(4, text.length - dot - 1);
  return (n) => format(places === 0 ? Math.round(n) : Number(n.toFixed(places)));
}

/**
 * The letter for a round badge: the text's first character when it is a
 * letter ("Ella Turner" → E). An address, an order number or a price gets no
 * letter ("" → the caller shows an icon), never "7" or a letter from the middle.
 */
export function badgeLetter(text: unknown): string {
  const first = typeof text === 'string' ? text.trim().charAt(0) : '';
  return /\p{L}/u.test(first) ? first.toUpperCase() : '';
}

export function StatCard({
  label,
  value,
  icon,
  delta,
  deltaLabel = 'this week',
  format,
  href,
  trend,
  loading = false,
  error = false,
}: {
  label: string;
  value: number | null | undefined;
  icon?: IconName;
  /** A change to show under the value, e.g. new rows this week. */
  delta?: number | null;
  deltaLabel?: string;
  format?: (n: number) => string;
  href?: string;
  /** Recent values, oldest first (e.g. per day): drawn as a small trend line. */
  trend?: number[] | null;
  loading?: boolean;
  error?: boolean;
}) {
  const spark = !loading && Array.isArray(trend) && trend.length > 1 ? trend : null;
  const body = (
    <>
      <div className="adm-stat-top">
        <span className="adm-stat-label">{label}</span>
        {icon ? (
          <span className="adm-stat-icon" aria-hidden="true">
            <Icon name={icon} size={17} />
          </span>
        ) : null}
      </div>
      {loading ? (
        <div className="skeleton adm-stat-skeleton" />
      ) : error || value === null || value === undefined ? (
        <div className="adm-stat-value adm-stat-value-muted">—</div>
      ) : (
        <div className="adm-stat-value">
          <CountUp value={value} format={settledFormat(value, format)} />
        </div>
      )}
      {!loading && typeof delta === 'number' ? (
        <div className={`adm-stat-delta${delta > 0 ? ' is-up' : ''}`}>
          {delta > 0 ? `+${delta.toLocaleString()}` : delta.toLocaleString()} {deltaLabel}
        </div>
      ) : null}
      {spark ? <Sparkline values={spark} className="adm-stat-spark" /> : null}
    </>
  );
  // The "spark" stat look keeps room under the number for the line: only on cards that have one.
  const className = `adm-stat${spark ? ' has-spark' : ''}`;
  return href ? (
    <Link href={href} className={`${className} lift press`}>
      {body}
    </Link>
  ) : (
    <div className={className}>{body}</div>
  );
}

export interface ActivityItem {
  id: string;
  title: ReactNode;
  /** A second line, e.g. "Ordered 2 sourdough loaves". */
  meta?: ReactNode;
  /** When it happened (ISO date): shown as "5 min ago". */
  time?: string | null;
  /** A letter for the round badge (default: the title's first letter), or an icon. */
  initial?: string;
  icon?: IconName;
  href?: string;
}

/** The latest things that happened: sign-ups, orders, messages. Rows arrive one after another. */
export function ActivityList({
  items,
  loading = false,
  empty = 'Nothing yet.',
  rows = 5,
}: {
  items: ActivityItem[];
  loading?: boolean;
  empty?: string;
  /** How many skeleton rows to show while loading. */
  rows?: number;
}) {
  if (loading) {
    return (
      <ul className="adm-activity" aria-busy="true">
        {Array.from({ length: rows }, (_, i) => (
          <li key={i} className="adm-activity-row">
            <span className="skeleton adm-activity-badge" />
            <span className="skeleton adm-activity-skeleton" />
          </li>
        ))}
      </ul>
    );
  }
  if (items.length === 0) return <p className="adm-activity-empty">{empty}</p>;
  return (
    <ul className="adm-activity">
      {items.map((item, i) => {
        // A title that starts with a number ("74 Morning Ln") gets an icon, not "7".
        const letter = badgeLetter(item.initial ?? item.title);
        const body = (
          <>
            <span className="adm-activity-badge" aria-hidden="true">
              {item.icon ? <Icon name={item.icon} size={16} /> : letter || <Icon name="activity" size={15} />}
            </span>
            <span className="adm-activity-text">
              <span className="adm-activity-title">{item.title}</span>
              {item.meta ? <span className="adm-activity-meta">{item.meta}</span> : null}
            </span>
            {item.time ? <time className="adm-activity-time" dateTime={item.time}>{formatRelative(item.time)}</time> : null}
          </>
        );
        return (
          <li key={item.id} className="adm-activity-row" style={{ '--i': Math.min(i, 9) } as CSSProperties}>
            {item.href ? <Link href={item.href} className="adm-activity-link">{body}</Link> : body}
          </li>
        );
      })}
    </ul>
  );
}

export function BarChart({
  data,
  label,
  height = 180,
  format = (n: number) => n.toLocaleString(),
  loading = false,
}: {
  data: { label: string; value: number }[];
  /** What the chart shows, for screen readers, e.g. "Sign-ups per day". */
  label: string;
  height?: number;
  format?: (n: number) => string;
  loading?: boolean;
}) {
  if (loading) return <div className="skeleton" style={{ height }} aria-busy="true" />;
  const max = Math.max(1, ...data.map((d) => d.value));
  const total = data.reduce((sum, d) => sum + d.value, 0);
  const step = Math.max(1, Math.ceil(data.length / 7));
  return (
    <figure className="adm-chart" style={{ ['--chart-h' as string]: `${height}px` }}>
      <div className="adm-bars" aria-hidden="true">
        {data.map((d, i) => (
          <div key={`${d.label}-${i}`} className="adm-bar-col" title={`${d.label}: ${format(d.value)}`}>
            <div
              className="adm-bar"
              style={{ height: `${Math.max(d.value > 0 ? 3 : 0, (d.value / max) * 100)}%`, '--i': Math.min(i, 30) } as CSSProperties}
            />
          </div>
        ))}
      </div>
      <div className="adm-bar-axis" aria-hidden="true">
        {data.map((d, i) => (
          <span key={`${d.label}-axis-${i}`}>{i % step === 0 || i === data.length - 1 ? d.label : ''}</span>
        ))}
      </div>
      <figcaption className="adm-sr-only">
        {label}: {data.map((d) => `${d.label} ${format(d.value)}`).join(', ')}. Total {format(total)}.
      </figcaption>
    </figure>
  );
}

export function Pagination({
  page,
  pageSize,
  total,
  onPage,
}: {
  page: number;
  pageSize: number;
  total: number;
  onPage: (page: number) => void;
}) {
  if (total <= pageSize) {
    return total > 0 ? <div className="adm-pagination"><span className="adm-pagination-info">{total.toLocaleString()} {total === 1 ? 'item' : 'items'}</span></div> : null;
  }
  const pages = Math.ceil(total / pageSize);
  const from = page * pageSize + 1;
  const to = Math.min(total, (page + 1) * pageSize);
  return (
    <div className="adm-pagination">
      <span className="adm-pagination-info">
        {from.toLocaleString()}–{to.toLocaleString()} of {total.toLocaleString()}
      </span>
      <div className="adm-pagination-buttons">
        <button type="button" className="adm-icon-button" onClick={() => onPage(page - 1)} disabled={page === 0} aria-label="Previous page">
          <Icon name="chevron-left" />
        </button>
        <span className="adm-pagination-page">
          {page + 1} / {pages}
        </span>
        <button type="button" className="adm-icon-button" onClick={() => onPage(page + 1)} disabled={page >= pages - 1} aria-label="Next page">
          <Icon name="chevron-right" />
        </button>
      </div>
    </div>
  );
}

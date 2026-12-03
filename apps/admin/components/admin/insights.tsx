'use client';

/**
 * FlutterGo admin kit (managed). Dashboard parts beyond the basics
 * (2026-11-23: every panel's dashboard was the same stat cards, area chart,
 * donut and latest rows): Heatmap (a calendar of activity by day), Funnel (a
 * status pipeline), HeroStat (one big number over its trend), CompareStat
 * (this period against the one before), RankList (the most common values of
 * a column) and Timeline (what happened, on a line). Pick the ones that
 * answer the owner's questions; the dashboard's shape says where they go.
 */
import Link from 'next/link';
import type { CSSProperties, ReactNode } from 'react';

import type { DayCount } from '../../lib/admin/data';
import { formatRelative } from '../../lib/admin/format';
import { CountUp } from '../motion';
import { AreaChart } from './charts';
import { Icon, type IconName } from './Icon';
import { badgeLetter, settledFormat, type ActivityItem } from './ui';

const plain = (n: number) => n.toLocaleString();

// ---------------------------------------------------------------------------
// Heatmap

const WEEKDAYS = ['Mon', '', 'Wed', '', 'Fri', '', ''];

/** A calendar of the last weeks: one square a day, darker on busier days (Monday first). */
export function Heatmap({
  data,
  label,
  loading = false,
  format = plain,
}: {
  /** Per day, oldest first: `useDailyCounts(table, { days: 182 })`. */
  data: DayCount[];
  /** What a square counts, for screen readers and the tooltip, e.g. "Orders per day". */
  label: string;
  loading?: boolean;
  format?: (n: number) => string;
}) {
  if (loading) return <div className="skeleton adm-heat-skeleton" aria-busy="true" />;
  if (data.length === 0) return <div className="adm-chart-empty">Nothing to show yet.</div>;
  const first = new Date(`${data[0]!.date}T00:00:00`);
  const lead = (first.getDay() + 6) % 7;
  const cells: Array<DayCount | null> = [...Array.from({ length: lead }, () => null), ...data];
  const weeks = Math.ceil(cells.length / 7);
  const max = Math.max(1, ...data.map((d) => d.value));
  const level = (value: number) => (value <= 0 ? 0 : Math.min(4, Math.ceil((value / max) * 4)));
  const total = data.reduce((sum, d) => sum + d.value, 0);
  const busiest = data.reduce((best, d) => (d.value > best.value ? d : best), data[0]!);
  // A month's name over the week its first day falls in.
  const months: Array<{ week: number; name: string }> = [];
  cells.forEach((cell, i) => {
    if (!cell) return;
    const day = new Date(`${cell.date}T00:00:00`);
    if (day.getDate() === 1 || i === lead) {
      const week = Math.floor(i / 7);
      if (!months.some((m) => m.week === week || m.week === week - 1)) {
        months.push({ week, name: day.toLocaleDateString(undefined, { month: 'short' }) });
      }
    }
  });
  return (
    <figure className="adm-heat" style={{ '--weeks': weeks } as CSSProperties}>
      <div className="adm-heat-months" aria-hidden="true">
        {months.map((m) => (
          <span key={`${m.week}-${m.name}`} style={{ gridColumnStart: m.week + 1 }}>{m.name}</span>
        ))}
      </div>
      <div className="adm-heat-body">
        <div className="adm-heat-days" aria-hidden="true">
          {WEEKDAYS.map((d, i) => <span key={i}>{d}</span>)}
        </div>
        <div className="adm-heat-grid" aria-hidden="true">
          {cells.map((cell, i) =>
            cell ? (
              <span
                key={cell.date}
                className="adm-heat-cell"
                data-level={level(cell.value)}
                style={{ '--i': Math.floor(i / 7) } as CSSProperties}
                title={`${cell.label}: ${format(cell.value)}`}
              />
            ) : (
              <span key={`blank-${i}`} className="adm-heat-cell is-blank" />
            ),
          )}
        </div>
      </div>
      <div className="adm-heat-foot">
        <span className="adm-heat-total">
          {format(total)} in {weeks} weeks · busiest {busiest.label} ({format(busiest.value)})
        </span>
        <span className="adm-heat-legend" aria-hidden="true">
          Less {[0, 1, 2, 3, 4].map((l) => <i key={l} className="adm-heat-cell" data-level={l} />)} More
        </span>
      </div>
      <figcaption className="adm-sr-only">
        {label}: {format(total)} in the last {data.length} days; the busiest day was {busiest.label} with {format(busiest.value)}.
      </figcaption>
    </figure>
  );
}

// ---------------------------------------------------------------------------
// Funnel

export interface FunnelStep {
  label: string;
  value: number | null | undefined;
  href?: string;
}

/**
 * The stages of a status column in order (placed → paid → shipped): how many
 * are at each. When every stage is at most the one before (a funnel: 120
 * signed up, 80 ordered, 30 came back), each shows its share of the first;
 * otherwise the stages are separate piles (orders by where they are now) and
 * each shows its share of all of them. `rate="none"` shows no shares.
 */
export function Funnel({
  steps,
  label,
  loading = false,
  format = plain,
  rate = 'auto',
}: {
  steps: FunnelStep[];
  label: string;
  loading?: boolean;
  format?: (n: number) => string;
  /** auto: share of the first stage for a real funnel, else share of all; none: no shares. */
  rate?: 'auto' | 'first' | 'total' | 'none';
}) {
  if (loading) {
    return (
      <div className="adm-funnel" aria-busy="true">
        {steps.map((s, i) => <div key={i} className="skeleton adm-funnel-skeleton" />)}
      </div>
    );
  }
  const values = steps.map((s) => s.value ?? 0);
  const max = Math.max(1, ...values);
  const first = values[0] ?? 0;
  const total = values.reduce((sum, v) => sum + v, 0);
  const narrows = values.every((v, i) => i === 0 || v <= (values[i - 1] ?? 0));
  const mode = rate === 'auto' ? (narrows ? 'first' : 'total') : rate === 'first' && !narrows ? 'total' : rate;
  return (
    <figure className="adm-funnel">
      <ol className="adm-funnel-steps">
        {steps.map((step, i) => {
          const value = values[i] ?? 0;
          const base = mode === 'first' ? first : total;
          const share = mode !== 'none' && base > 0 && (mode === 'total' || i > 0) ? Math.round((value / base) * 100) : null;
          const body = (
            <>
              <span className="adm-funnel-head">
                <span className="adm-funnel-label">{step.label}</span>
                <span className="adm-funnel-value"><CountUp value={value} format={settledFormat(value, format)} /></span>
              </span>
              <span className="adm-funnel-track"><span className="adm-funnel-bar" /></span>
              {share !== null ? <span className="adm-funnel-rate">{mode === 'first' ? `${share}% of ${steps[0]!.label.toLowerCase()}` : `${share}% of all`}</span> : null}
            </>
          );
          return (
            <li key={step.label} className="adm-funnel-step" style={{ '--w': `${Math.max(3, (value / max) * 100)}%`, '--i': i } as CSSProperties}>
              {step.href ? <Link href={step.href} className="adm-funnel-link">{body}</Link> : body}
            </li>
          );
        })}
      </ol>
      <figcaption className="adm-sr-only">{label}: {steps.map((s, i) => `${s.label} ${format(values[i] ?? 0)}`).join(', ')}.</figcaption>
    </figure>
  );
}

// ---------------------------------------------------------------------------
// HeroStat and CompareStat

/** The one number that matters, set large, over its trend per day. */
export function HeroStat({
  label,
  value,
  delta,
  deltaLabel = 'this week',
  data,
  chartLabel,
  icon,
  href,
  format = plain,
  loading = false,
  error = false,
}: {
  label: string;
  value: number | null | undefined;
  delta?: number | null;
  deltaLabel?: string;
  /** Per day, oldest first (`useDailyCounts`). */
  data?: DayCount[] | null;
  chartLabel?: string;
  icon?: IconName;
  href?: string;
  format?: (n: number) => string;
  loading?: boolean;
  error?: boolean;
}) {
  return (
    <section className="adm-card adm-hero-stat">
      <div className="adm-hero-stat-top">
        <span className="adm-stat-label">{label}</span>
        {icon ? <span className="adm-stat-icon" aria-hidden="true"><Icon name={icon} size={18} /></span> : null}
      </div>
      {loading ? (
        <div className="skeleton adm-hero-stat-skeleton" />
      ) : error || value === null || value === undefined ? (
        <div className="adm-hero-stat-value adm-stat-value-muted">—</div>
      ) : (
        <div className="adm-hero-stat-value"><CountUp value={value} format={settledFormat(value, format)} /></div>
      )}
      {!loading && typeof delta === 'number' ? (
        <div className={`adm-stat-delta${delta > 0 ? ' is-up' : ''}`}>
          {delta > 0 ? `+${delta.toLocaleString()}` : delta.toLocaleString()} {deltaLabel}
        </div>
      ) : null}
      <div className="adm-hero-stat-chart">
        <AreaChart data={data ?? []} label={chartLabel ?? `${label} per day`} height={170} loading={loading} format={format} />
      </div>
      {href ? <Link href={href} className="adm-btn adm-btn-ghost adm-btn-sm adm-hero-stat-link">Open {label.toLowerCase()}</Link> : null}
    </section>
  );
}

/** This period against the one before it, e.g. the last 7 days against the 7 before. */
export function CompareStat({
  label,
  current,
  previous,
  currentLabel = 'Last 7 days',
  previousLabel = 'The 7 days before',
  icon,
  href,
  format = plain,
  loading = false,
}: {
  label: string;
  current: number | null | undefined;
  previous: number | null | undefined;
  currentLabel?: string;
  previousLabel?: string;
  icon?: IconName;
  href?: string;
  format?: (n: number) => string;
  loading?: boolean;
}) {
  const now = current ?? 0;
  const before = previous ?? 0;
  const max = Math.max(1, now, before);
  const change = before > 0 ? (now - before) / before : null;
  const trend = change === null ? '' : change > 0.005 ? ' is-up' : change < -0.005 ? ' is-down' : '';
  const body = (
    <>
      <div className="adm-stat-top">
        <span className="adm-stat-label">{label}</span>
        {icon ? <span className="adm-stat-icon" aria-hidden="true"><Icon name={icon} size={17} /></span> : null}
      </div>
      {loading ? (
        <div className="skeleton adm-stat-skeleton" />
      ) : (
        <div className="adm-compare-value">
          <span className="adm-stat-value"><CountUp value={now} format={settledFormat(now, format)} /></span>
          {change !== null ? (
            <span className={`adm-compare-change${trend}`}>
              {change > 0.005 ? '↑' : change < -0.005 ? '↓' : '→'} {Math.abs(Math.round(change * 100))}%
            </span>
          ) : null}
        </div>
      )}
      {!loading ? (
        <div className="adm-compare-bars" aria-hidden="true">
          <span className="adm-compare-bar is-now" style={{ '--w': `${(now / max) * 100}%` } as CSSProperties} />
          <span className="adm-compare-bar" style={{ '--w': `${(before / max) * 100}%` } as CSSProperties} />
        </div>
      ) : null}
      {!loading ? (
        <div className="adm-compare-legend">
          <span>{currentLabel}: {format(now)}</span>
          <span>{previousLabel}: {format(before)}</span>
        </div>
      ) : null}
    </>
  );
  return href ? <Link href={href} className="adm-stat adm-compare lift press">{body}</Link> : <div className="adm-stat adm-compare">{body}</div>;
}

// ---------------------------------------------------------------------------
// RankList

export interface RankItem {
  label: ReactNode;
  value: number;
  meta?: ReactNode;
  href?: string;
}

/** The most common values, largest first, each with a bar (`useGroupCounts`). */
export function RankList({
  items,
  loading = false,
  empty = 'Nothing yet.',
  format = plain,
  rows = 5,
}: {
  items: RankItem[];
  loading?: boolean;
  empty?: string;
  format?: (n: number) => string;
  rows?: number;
}) {
  if (loading) {
    return (
      <ol className="adm-rank" aria-busy="true">
        {Array.from({ length: rows }, (_, i) => <li key={i} className="skeleton adm-rank-skeleton" />)}
      </ol>
    );
  }
  if (items.length === 0) return <p className="adm-activity-empty">{empty}</p>;
  const max = Math.max(1, ...items.map((i) => i.value));
  return (
    <ol className="adm-rank">
      {items.map((item, i) => {
        const body = (
          <>
            <span className="adm-rank-n">{i + 1}</span>
            <span className="adm-rank-text">
              <span className="adm-rank-label">{item.label}</span>
              {item.meta ? <span className="adm-rank-meta">{item.meta}</span> : null}
              <span className="adm-rank-track" aria-hidden="true"><span className="adm-rank-bar" /></span>
            </span>
            <span className="adm-rank-value">{format(item.value)}</span>
          </>
        );
        return (
          <li key={i} className="adm-rank-row" style={{ '--w': `${(item.value / max) * 100}%`, '--i': i } as CSSProperties}>
            {item.href ? <Link href={item.href} className="adm-rank-link">{body}</Link> : body}
          </li>
        );
      })}
    </ol>
  );
}

// ---------------------------------------------------------------------------
// Timeline

/** What happened, newest first, on a line with the time beside each event. */
export function Timeline({
  items,
  loading = false,
  empty = 'Nothing yet.',
  rows = 5,
}: {
  items: ActivityItem[];
  loading?: boolean;
  empty?: string;
  rows?: number;
}) {
  if (loading) {
    return (
      <ol className="adm-timeline" aria-busy="true">
        {Array.from({ length: rows }, (_, i) => (
          <li key={i} className="adm-timeline-row"><span className="skeleton adm-activity-skeleton" /></li>
        ))}
      </ol>
    );
  }
  if (items.length === 0) return <p className="adm-activity-empty">{empty}</p>;
  return (
    <ol className="adm-timeline">
      {items.map((item, i) => {
        const letter = badgeLetter(item.initial ?? item.title);
        const body = (
          <>
            <span className="adm-timeline-dot" aria-hidden="true">{item.icon ? <Icon name={item.icon} size={14} /> : letter || <Icon name="activity" size={13} />}</span>
            <span className="adm-timeline-body">
              <span className="adm-timeline-title">{item.title}</span>
              {item.meta ? <span className="adm-timeline-meta">{item.meta}</span> : null}
            </span>
            {item.time ? <time className="adm-timeline-time" dateTime={item.time}>{formatRelative(item.time)}</time> : null}
          </>
        );
        return (
          <li key={item.id} className="adm-timeline-row" style={{ '--i': Math.min(i, 9) } as CSSProperties}>
            {item.href ? <Link href={item.href} className="adm-timeline-link">{body}</Link> : body}
          </li>
        );
      })}
    </ol>
  );
}

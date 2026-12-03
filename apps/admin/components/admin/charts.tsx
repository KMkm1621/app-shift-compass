'use client';

/**
 * FlutterGo admin kit (managed). Charts drawn in SVG, no library: they draw
 * themselves in on arrival, show the exact value under the pointer, follow the
 * panel's colours in light and dark themes, and read out to screen readers.
 *
 *   <AreaChart data={daily.data ?? []} label="New people per day" loading={daily.loading} />
 *   <DonutChart data={[{ label: 'Paid', value: 42 }, { label: 'Pending', value: 7 }]} label="Orders by status" />
 *   <Sparkline values={[3, 5, 2, 8, 6]} />
 *
 * `BarChart` (components/admin/ui.tsx) is the fourth: values per day or per
 * category as bars.
 */
import { useId, useRef, useState, type CSSProperties, type PointerEvent } from 'react';

import type { Tone } from '../../lib/admin/types';

export interface ChartPoint {
  label: string;
  value: number;
}

const VIEW_W = 600;
const VIEW_H = 220;

/** A round number at or above `max` for the top of the scale (1, 2, 2.5, 5 × 10ⁿ). */
export function niceMax(max: number): number {
  if (!Number.isFinite(max) || max <= 0) return 1;
  const exp = Math.pow(10, Math.floor(Math.log10(max)));
  const f = max / exp;
  const nice = f <= 1 ? 1 : f <= 2 ? 2 : f <= 2.5 ? 2.5 : f <= 5 ? 5 : 10;
  return nice * exp;
}

/** A smooth line through the points that never swings past them (monotone cubic). */
export function smoothPath(points: readonly (readonly [number, number])[]): string {
  const n = points.length;
  if (n === 0) return '';
  const first = points[0] as readonly [number, number];
  if (n === 1) return `M${first[0].toFixed(1)},${first[1].toFixed(1)}`;
  const xs = points.map((p) => p[0]);
  const ys = points.map((p) => p[1]);
  const dx: number[] = [];
  const slope: number[] = [];
  for (let i = 0; i < n - 1; i += 1) {
    const step = (xs[i + 1] as number) - (xs[i] as number) || 1;
    dx.push(step);
    slope.push(((ys[i + 1] as number) - (ys[i] as number)) / step);
  }
  const tangent: number[] = [slope[0] as number];
  for (let i = 1; i < n - 1; i += 1) {
    const a = slope[i - 1] as number;
    const b = slope[i] as number;
    tangent.push(a * b <= 0 ? 0 : (a + b) / 2);
  }
  tangent.push(slope[n - 2] as number);
  for (let i = 0; i < n - 1; i += 1) {
    const s = slope[i] as number;
    if (s === 0) {
      tangent[i] = 0;
      tangent[i + 1] = 0;
      continue;
    }
    const a = (tangent[i] as number) / s;
    const b = (tangent[i + 1] as number) / s;
    const h = a * a + b * b;
    if (h > 9) {
      const k = 3 / Math.sqrt(h);
      tangent[i] = k * a * s;
      tangent[i + 1] = k * b * s;
    }
  }
  let d = `M${first[0].toFixed(1)},${first[1].toFixed(1)}`;
  for (let i = 0; i < n - 1; i += 1) {
    const x0 = xs[i] as number;
    const y0 = ys[i] as number;
    const x1 = xs[i + 1] as number;
    const y1 = ys[i + 1] as number;
    const third = (dx[i] as number) / 3;
    d += `C${(x0 + third).toFixed(1)},${(y0 + (tangent[i] as number) * third).toFixed(1)} ${(x1 - third).toFixed(1)},${(y1 - (tangent[i + 1] as number) * third).toFixed(1)} ${x1.toFixed(1)},${y1.toFixed(1)}`;
  }
  return d;
}

function svgId(raw: string): string {
  return `adm${raw.replace(/[^a-zA-Z0-9_-]/g, '')}`;
}

export function AreaChart({
  data,
  label,
  height = 240,
  format = (n: number) => n.toLocaleString(),
  loading = false,
  color,
}: {
  data: ChartPoint[];
  /** What the chart shows, for screen readers and the tooltip, e.g. "New people per day". */
  label: string;
  height?: number;
  format?: (n: number) => string;
  loading?: boolean;
  /** Any CSS colour (default: the panel's accent). */
  color?: string;
}) {
  const gradient = svgId(useId());
  const plot = useRef<HTMLDivElement | null>(null);
  const [hover, setHover] = useState<number | null>(null);

  if (loading) return <div className="skeleton adm-chart-skeleton" style={{ height }} aria-busy="true" />;
  if (data.length === 0) return <div className="adm-chart-empty" style={{ height }}>Nothing to show yet.</div>;

  const max = niceMax(Math.max(...data.map((d) => d.value)));
  const top = 10;
  const x = (i: number) => (data.length === 1 ? VIEW_W / 2 : (i / (data.length - 1)) * VIEW_W);
  const y = (v: number) => top + (1 - v / max) * (VIEW_H - top);
  const points = data.map((d, i) => [x(i), y(d.value)] as const);
  const line = smoothPath(points);
  const area = `${line}L${x(data.length - 1).toFixed(1)},${VIEW_H}L${x(0).toFixed(1)},${VIEW_H}Z`;
  const ticks = [max, max / 2, 0];
  const total = data.reduce((sum, d) => sum + d.value, 0);
  const step = Math.max(1, Math.ceil(data.length / 6));
  const midLabel = Math.round((data.length - 1) / 2 / step) * step;
  const hovered = hover === null ? null : data[hover] ?? null;

  const onMove = (event: PointerEvent<HTMLDivElement>) => {
    const box = plot.current?.getBoundingClientRect();
    if (!box || box.width === 0) return;
    const ratio = Math.min(1, Math.max(0, (event.clientX - box.left) / box.width));
    setHover(Math.round(ratio * (data.length - 1)));
  };

  const style = { '--chart-h': `${height}px`, ...(color ? { '--chart-color': color } : {}) } as CSSProperties;
  const leftPct = hover === null ? 0 : (x(hover) / VIEW_W) * 100;
  return (
    <figure className="adm-chart adm-area" style={style}>
      <div className="adm-area-body">
        <div className="adm-area-ticks" aria-hidden="true">
          {ticks.map((t) => (
            <span key={t} style={{ top: `${(y(t) / VIEW_H) * 100}%` }}>
              {format(t)}
            </span>
          ))}
        </div>
        <div ref={plot} className="adm-area-plot" onPointerMove={onMove} onPointerLeave={() => setHover(null)}>
          <svg className="adm-area-svg" viewBox={`0 0 ${VIEW_W} ${VIEW_H}`} preserveAspectRatio="none" aria-hidden="true">
            <defs>
              <linearGradient id={gradient} x1="0" y1="0" x2="0" y2="1">
                <stop offset="0%" stopColor="currentColor" stopOpacity="0.32" />
                <stop offset="100%" stopColor="currentColor" stopOpacity="0" />
              </linearGradient>
            </defs>
            {ticks.map((t) => (
              <line key={t} className="adm-area-grid" x1={0} x2={VIEW_W} y1={y(t)} y2={y(t)} vectorEffect="non-scaling-stroke" />
            ))}
            <path className="adm-area-fill" d={area} fill={`url(#${gradient})`} />
            <path className="adm-area-line" d={line} vectorEffect="non-scaling-stroke" />
            {hover !== null ? (
              <line className="adm-area-guide" x1={x(hover)} x2={x(hover)} y1={0} y2={VIEW_H} vectorEffect="non-scaling-stroke" />
            ) : null}
          </svg>
          {hovered && hover !== null ? (
            <>
              <span className="adm-area-dot" style={{ left: `${leftPct}%`, top: `${(y(hovered.value) / VIEW_H) * 100}%` }} />
              <div
                className={`adm-chart-tip${leftPct > 75 ? ' is-left' : leftPct < 25 ? ' is-right' : ''}`}
                style={{ left: `${leftPct}%`, top: `${(y(hovered.value) / VIEW_H) * 100}%` }}
              >
                <strong>{format(hovered.value)}</strong>
                <span>{hovered.label}</span>
              </div>
            </>
          ) : null}
        </div>
        <div className="adm-area-axis" aria-hidden="true">
          {data.map((d, i) => {
            const last = data.length - 1;
            // Every step-th label, never one crowding the last (the last is right-aligned, so it
            // needs most of a step to its left); narrow charts keep first, middle and last.
            if (i !== last && (i % step !== 0 || last - i < step * 0.85)) return null;
            const key = i === 0 || i === last || i === midLabel;
            return (
              <span key={`${d.label}-${i}`} className={key ? undefined : 'is-minor'} style={{ left: `${(x(i) / VIEW_W) * 100}%` }}>
                {d.label}
              </span>
            );
          })}
        </div>
      </div>
      <figcaption className="adm-sr-only">
        {label}: {data.map((d) => `${d.label} ${format(d.value)}`).join(', ')}. Total {format(total)}.
      </figcaption>
    </figure>
  );
}

/** A small trend line for a stat card or a table cell. */
export function Sparkline({
  values,
  height = 34,
  color,
  className = '',
}: {
  values: number[];
  height?: number;
  color?: string;
  className?: string;
}) {
  const gradient = svgId(useId());
  if (values.length < 2) return null;
  const max = Math.max(...values, 1);
  const min = Math.min(...values, 0);
  const span = max - min || 1;
  const x = (i: number) => (i / (values.length - 1)) * 100;
  const y = (v: number) => 2 + (1 - (v - min) / span) * 28;
  const line = smoothPath(values.map((v, i) => [x(i), y(v)] as const));
  const area = `${line}L100,32L0,32Z`;
  return (
    <svg
      className={`adm-spark${className ? ` ${className}` : ''}`}
      viewBox="0 0 100 32"
      preserveAspectRatio="none"
      style={{ height, ...(color ? { color } : {}) }}
      aria-hidden="true"
    >
      <defs>
        <linearGradient id={gradient} x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stopColor="currentColor" stopOpacity="0.28" />
          <stop offset="100%" stopColor="currentColor" stopOpacity="0" />
        </linearGradient>
      </defs>
      <path d={area} fill={`url(#${gradient})`} />
      <path className="adm-spark-line" d={line} vectorEffect="non-scaling-stroke" />
    </svg>
  );
}

/** A status's colour by its tone: the same meaning as its badge on the table page. */
const TONE_COLORS: Record<Tone, string> = {
  accent: 'var(--adm-accent)',
  success: 'var(--adm-success)',
  warning: 'var(--adm-warning)',
  danger: 'var(--adm-danger)',
  info: 'var(--adm-info)',
  neutral: 'color-mix(in srgb, var(--adm-muted) 55%, var(--adm-surface))',
};

function sliceColor(d: { color?: string; tone?: Tone }, i: number): string {
  return d.color ?? (d.tone ? TONE_COLORS[d.tone] : DONUT_COLORS[i % DONUT_COLORS.length]!);
}

const DONUT_COLORS = [
  'var(--adm-accent)',
  'color-mix(in srgb, var(--adm-accent) 55%, var(--adm-surface))',
  'var(--adm-info)',
  'var(--adm-warning)',
  'var(--adm-success)',
  'color-mix(in srgb, var(--adm-accent) 28%, var(--adm-surface))',
  'var(--adm-muted)',
];

/** Parts of a whole: orders by status, people by plan. Up to about six parts. */
export function DonutChart({
  data,
  label,
  size = 168,
  thickness = 22,
  format = (n: number) => n.toLocaleString(),
  totalLabel = 'total',
  loading = false,
}: {
  /** `tone`: the status option's tone (lib/admin/resources.ts), so a slice wears its badge's colour. */
  data: (ChartPoint & { color?: string; tone?: Tone })[];
  label: string;
  size?: number;
  thickness?: number;
  format?: (n: number) => string;
  totalLabel?: string;
  loading?: boolean;
}) {
  if (loading) return <div className="skeleton adm-chart-skeleton" style={{ height: size }} aria-busy="true" />;
  const total = data.reduce((sum, d) => sum + Math.max(0, d.value), 0);
  if (total === 0) return <div className="adm-chart-empty" style={{ height: size }}>Nothing to show yet.</div>;
  const r = (size - thickness) / 2;
  const c = 2 * Math.PI * r;
  const gap = data.length > 1 ? Math.min(4, c * 0.01) : 0;
  let offset = 0;
  return (
    <figure className="adm-chart adm-donut">
      <div className="adm-donut-ring" style={{ width: size, height: size }}>
        <svg viewBox={`0 0 ${size} ${size}`} width={size} height={size} aria-hidden="true">
          <circle className="adm-donut-track" cx={size / 2} cy={size / 2} r={r} strokeWidth={thickness} />
          {data.map((d, i) => {
            const length = (Math.max(0, d.value) / total) * c;
            const segment = (
              <circle
                key={`${d.label}-${i}`}
                className="adm-donut-seg"
                cx={size / 2}
                cy={size / 2}
                r={r}
                strokeWidth={thickness}
                stroke={sliceColor(d, i)}
                strokeDasharray={`${Math.max(0, length - gap).toFixed(2)} ${(c - Math.max(0, length - gap)).toFixed(2)}`}
                strokeDashoffset={(-offset).toFixed(2)}
                style={{ '--c': c.toFixed(2), '--i': i } as CSSProperties}
              />
            );
            offset += length;
            return segment;
          })}
        </svg>
        <div className="adm-donut-center">
          <strong>{format(total)}</strong>
          <span>{totalLabel}</span>
        </div>
      </div>
      <ul className="adm-donut-legend">
        {data.map((d, i) => (
          <li key={`${d.label}-legend-${i}`}>
            <span className="adm-donut-swatch" style={{ background: sliceColor(d, i) }} aria-hidden="true" />
            <span className="adm-donut-name">{d.label}</span>
            <span className="adm-donut-value">{format(d.value)}</span>
            <span className="adm-donut-pct">{Math.round((Math.max(0, d.value) / total) * 100)}%</span>
          </li>
        ))}
      </ul>
      <figcaption className="adm-sr-only">
        {label}: {data.map((d) => `${d.label} ${format(d.value)}`).join(', ')}. Total {format(total)}.
      </figcaption>
    </figure>
  );
}

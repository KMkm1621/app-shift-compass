/**
 * FlutterGo admin kit (managed). Values in the viewer's own locale.
 */
import type { Field, Row } from './types';

const relative = typeof Intl !== 'undefined' && 'RelativeTimeFormat' in Intl
  ? new Intl.RelativeTimeFormat(undefined, { numeric: 'auto' })
  : null;

export function isBlank(value: unknown): boolean {
  return value === null || value === undefined || (typeof value === 'string' && value.trim() === '');
}

function toDate(value: unknown): Date | null {
  if (isBlank(value)) return null;
  const date = value instanceof Date ? value : new Date(String(value));
  return Number.isNaN(date.getTime()) ? null : date;
}

export function formatNumber(value: unknown): string {
  if (isBlank(value)) return '—';
  const n = Number(value);
  return Number.isFinite(n) ? n.toLocaleString() : String(value);
}

export function formatMoney(value: unknown, currency = 'USD'): string {
  if (isBlank(value)) return '—';
  const n = Number(value);
  if (!Number.isFinite(n)) return String(value);
  try {
    return n.toLocaleString(undefined, { style: 'currency', currency });
  } catch {
    return n.toLocaleString();
  }
}

export function formatPercent(value: unknown): string {
  if (isBlank(value)) return '—';
  const n = Number(value);
  return Number.isFinite(n) ? `${(n <= 1 && n >= -1 ? n * 100 : n).toLocaleString(undefined, { maximumFractionDigits: 1 })}%` : String(value);
}

export function formatDate(value: unknown, withTime = false): string {
  const date = toDate(value);
  if (!date) return '—';
  return withTime
    ? date.toLocaleString(undefined, { dateStyle: 'medium', timeStyle: 'short' })
    : date.toLocaleDateString(undefined, { dateStyle: 'medium' });
}

export function formatRelative(value: unknown): string {
  const date = toDate(value);
  if (!date) return '—';
  const seconds = Math.round((date.getTime() - Date.now()) / 1000);
  const abs = Math.abs(seconds);
  if (!relative) return formatDate(date, true);
  if (abs < 45) return 'just now';
  if (abs < 3600) return relative.format(Math.round(seconds / 60), 'minute');
  if (abs < 86400) return relative.format(Math.round(seconds / 3600), 'hour');
  if (abs < 86400 * 7) return relative.format(Math.round(seconds / 86400), 'day');
  return formatDate(date);
}

/** A row's display name: its title column, else the first text value. */
export function rowTitle(row: Row, titleColumn?: string): string {
  const preferred = titleColumn ? row[titleColumn] : undefined;
  if (!isBlank(preferred)) return String(preferred);
  for (const key of ['name', 'title', 'email', 'label', 'subject']) {
    if (!isBlank(row[key])) return String(row[key]);
  }
  return 'this item';
}

function pad(n: number): string {
  return String(n).padStart(2, '0');
}

/** A database value as the string an <input> of this field shows. */
export function toInputValue(field: Field, value: unknown): string {
  if (isBlank(value)) return '';
  switch (field.type) {
    case 'date': {
      const date = toDate(value);
      if (!date) return String(value).slice(0, 10);
      // A date-only column comes back as "2026-11-12": keep it as is.
      if (/^\d{4}-\d{2}-\d{2}$/.test(String(value))) return String(value);
      return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}`;
    }
    case 'datetime': {
      const date = toDate(value);
      if (!date) return '';
      return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}T${pad(date.getHours())}:${pad(date.getMinutes())}`;
    }
    case 'tags':
      return Array.isArray(value) ? value.join(', ') : String(value);
    case 'boolean':
      return value ? 'true' : 'false';
    case 'money': {
      // 112.5 reads as a price only as "112.50".
      const amount = Number(value);
      return Number.isFinite(amount) ? amount.toFixed(2) : String(value);
    }
    default:
      return typeof value === 'object' ? JSON.stringify(value) : String(value);
  }
}

/** What to send to the database for this field's input string. */
export function fromInputValue(field: Field, raw: string): unknown {
  const text = raw.trim();
  switch (field.type) {
    case 'boolean':
      return raw === 'true';
    case 'number':
    case 'money': {
      if (text === '') return null;
      const n = Number(text.replace(/,/g, ''));
      return Number.isFinite(n) ? n : text;
    }
    case 'datetime':
      return text === '' ? null : new Date(text).toISOString();
    case 'date':
      return text === '' ? null : text;
    case 'tags':
      return text === '' ? [] : text.split(',').map((t) => t.trim()).filter(Boolean);
    case 'relation':
    case 'select':
      return text === '' ? null : raw;
    default:
      return text === '' ? null : raw;
  }
}

/** CSV with a header row; cells quoted when needed. */
export function toCsv(headers: string[], rows: unknown[][]): string {
  const cell = (v: unknown) => {
    const s = v === null || v === undefined ? '' : Array.isArray(v) ? v.join('; ') : typeof v === 'object' ? JSON.stringify(v) : String(v);
    return /[",\n\r]/.test(s) ? `"${s.replace(/"/g, '""')}"` : s;
  };
  return [headers, ...rows].map((r) => r.map(cell).join(',')).join('\r\n');
}

'use client';

/**
 * FlutterGo admin kit (managed). Reads and writes the app's tables through
 * the browser Supabase client. What an admin may do is decided by the
 * database's access rules (is_admin()), never by this code.
 */
import { useCallback, useEffect, useRef, useState } from 'react';

import { supabase } from '../supabase';
import { toCsv } from './format';
import type { Option, Relation, Resource, Row } from './types';

export interface ListQuery {
  search?: string;
  filters?: Record<string, string>;
  sort?: { key: string; ascending: boolean } | null;
  page: number;
  pageSize: number;
}

export interface ListResult {
  rows: Row[];
  total: number;
}

function client() {
  if (!supabase) throw Object.assign(new Error('The database is not connected.'), { code: 'NOT_CONFIGURED' });
  return supabase;
}

export function primaryKeyOf(resource: Resource): string {
  return resource.primaryKey ?? 'id';
}

/** Words for "contains" search, safe inside a PostgREST or() filter. */
export function cleanSearch(term: string): string {
  return term.replace(/[%,()"\\*:]/g, ' ').replace(/\s+/g, ' ').trim();
}

/* eslint-disable @typescript-eslint/no-explicit-any */
function applyQuery(builder: any, resource: Resource, query: Omit<ListQuery, 'page' | 'pageSize'>): any {
  let q = builder;
  const term = cleanSearch(query.search ?? '');
  if (term && resource.search?.length) {
    q = q.or(resource.search.map((column) => `${column}.ilike.%${term}%`).join(','));
  }
  for (const [key, value] of Object.entries(query.filters ?? {})) {
    if (value === '' || value === undefined) continue;
    const filter = resource.filters?.find((f) => f.key === key);
    if (filter?.boolean) q = q.eq(key, value === 'true');
    else q = q.eq(key, value);
  }
  const sort = query.sort ?? (resource.defaultSort
    ? { key: resource.defaultSort.key, ascending: resource.defaultSort.ascending ?? false }
    : null);
  if (sort) q = q.order(sort.key, { ascending: sort.ascending, nullsFirst: false });
  return q;
}

export async function listRows(resource: Resource, query: ListQuery): Promise<ListResult> {
  const from = query.page * query.pageSize;
  const to = from + query.pageSize - 1;
  const base = client().from(resource.table).select(resource.select ?? '*', { count: 'exact' });
  const { data, error, count } = await applyQuery(base, resource, query).range(from, to);
  if (error) throw error;
  return { rows: (data ?? []) as Row[], total: count ?? (data ?? []).length };
}

export async function insertRow(resource: Resource, values: Row): Promise<Row> {
  const { data, error } = await client().from(resource.table).insert(values).select(resource.select ?? '*').single();
  if (error) throw error;
  return data as unknown as Row;
}

export async function updateRow(resource: Resource, id: unknown, values: Row): Promise<Row> {
  const { data, error } = await client()
    .from(resource.table)
    .update(values)
    .eq(primaryKeyOf(resource), id)
    .select(resource.select ?? '*')
    .single();
  if (error) throw error;
  return data as unknown as Row;
}

export async function deleteRow(resource: Resource, id: unknown): Promise<void> {
  const { error, count } = await client()
    .from(resource.table)
    .delete({ count: 'exact' })
    .eq(primaryKeyOf(resource), id);
  if (error) throw error;
  // Row Level Security hides rows instead of refusing: nothing deleted means not allowed.
  if (count === 0) throw Object.assign(new Error('not allowed'), { code: '42501' });
}

/** Filtered rows (up to 5,000) as a CSV file the browser downloads. */
export async function exportRows(resource: Resource, query: Omit<ListQuery, 'page' | 'pageSize'>): Promise<number> {
  const base = client().from(resource.table).select(resource.select ?? '*');
  const { data, error } = await applyQuery(base, resource, query).range(0, 4999);
  if (error) throw error;
  const rows = (data ?? []) as Row[];
  const keys = [...new Set(rows.flatMap((row) => Object.keys(row)))];
  const csv = toCsv(keys, rows.map((row) => keys.map((k) => row[k])));
  const blob = new Blob([csv], { type: 'text/csv;charset=utf-8' });
  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url;
  a.download = `${resource.table}-${new Date().toISOString().slice(0, 10)}.csv`;
  document.body.appendChild(a);
  a.click();
  a.remove();
  setTimeout(() => URL.revokeObjectURL(url), 1000);
  return rows.length;
}

const optionCache = new Map<string, Promise<Option[]>>();

/** Rows of another table as picker options (first 1,000, by label). */
export function loadOptions(relation: Relation): Promise<Option[]> {
  const valueColumn = relation.valueColumn ?? 'id';
  const key = `${relation.table}:${valueColumn}:${relation.labelColumn}`;
  const cached = optionCache.get(key);
  if (cached) return cached;
  const pending = (async () => {
    const { data, error } = await client()
      .from(relation.table)
      .select(`${valueColumn}, ${relation.labelColumn}`)
      .order(relation.labelColumn, { ascending: true })
      .range(0, 999);
    if (error) throw error;
    return ((data ?? []) as unknown as Row[]).map((row) => ({
      value: String(row[valueColumn]),
      label: row[relation.labelColumn] === null || row[relation.labelColumn] === undefined
        ? String(row[valueColumn])
        : String(row[relation.labelColumn]),
    }));
  })();
  optionCache.set(key, pending);
  pending.catch(() => optionCache.delete(key));
  return pending;
}

/** Forget cached picker options after rows of that table change. */
export function clearOptionCache(table?: string): void {
  for (const key of [...optionCache.keys()]) {
    if (!table || key.startsWith(`${table}:`)) optionCache.delete(key);
  }
}

export interface CountOptions {
  /** Only rows whose `column` (default created_at) is at or after this date. */
  since?: Date;
  column?: string;
  /** Equality filters, e.g. { status: 'pending' }. */
  eq?: Record<string, string | number | boolean>;
  /** Only rows whose `column` is before this date. */
  until?: Date;
}

export async function countRows(table: string, options: CountOptions = {}): Promise<number> {
  let q: any = client().from(table).select('*', { count: 'exact', head: true });
  if (options.since) q = q.gte(options.column ?? 'created_at', options.since.toISOString());
  if (options.until) q = q.lt(options.column ?? 'created_at', options.until.toISOString());
  for (const [key, value] of Object.entries(options.eq ?? {})) q = q.eq(key, value);
  const { count, error } = await q;
  if (error) throw error;
  return count ?? 0;
}

export interface DayCount {
  date: string;
  label: string;
  value: number;
}

/** How many rows were created on each of the last `days` days (oldest first). */
export async function dailyCounts(table: string, options: { column?: string; days?: number } = {}): Promise<DayCount[]> {
  const column = options.column ?? 'created_at';
  // Up to a year and a week: a Heatmap shows 26 or 52 weeks.
  const days = Math.max(1, Math.min(options.days ?? 14, 371));
  const start = new Date();
  start.setHours(0, 0, 0, 0);
  start.setDate(start.getDate() - (days - 1));
  const { data, error } = await client()
    .from(table)
    .select(column)
    .gte(column, start.toISOString())
    .order(column, { ascending: true })
    .range(0, 9999);
  if (error) throw error;
  const buckets = new Map<string, number>();
  for (let i = 0; i < days; i += 1) {
    const d = new Date(start);
    d.setDate(start.getDate() + i);
    buckets.set(d.toDateString(), 0);
  }
  for (const row of (data ?? []) as unknown as Row[]) {
    const d = new Date(String(row[column]));
    const key = d.toDateString();
    if (buckets.has(key)) buckets.set(key, (buckets.get(key) ?? 0) + 1);
  }
  return [...buckets.entries()].map(([key, value]) => {
    const d = new Date(key);
    return { date: d.toISOString().slice(0, 10), label: d.toLocaleDateString(undefined, { month: 'short', day: 'numeric' }), value };
  });
}

export interface GroupCount {
  value: string;
  count: number;
}

/**
 * The most common values of `column` among the latest `sample` rows, most
 * first (a status, a category, a city; each value of a list column counts).
 * Counted in the browser: fine for a panel's few thousand rows.
 */
export async function groupCounts(
  table: string,
  column: string,
  options: { limit?: number; sample?: number; since?: Date; dateColumn?: string } = {},
): Promise<GroupCount[]> {
  const sample = Math.max(1, Math.min(options.sample ?? 2000, 10000));
  const dateColumn = options.dateColumn ?? 'created_at';
  let q: any = client().from(table).select(column);
  if (options.since) q = q.gte(dateColumn, options.since.toISOString());
  const { data, error } = await q.order(dateColumn, { ascending: false }).range(0, sample - 1);
  if (error) throw error;
  const counts = new Map<string, number>();
  for (const row of (data ?? []) as unknown as Row[]) {
    const raw = row[column];
    for (const v of Array.isArray(raw) ? raw : [raw]) {
      if (v === null || v === undefined || v === '') continue;
      counts.set(String(v), (counts.get(String(v)) ?? 0) + 1);
    }
  }
  return [...counts.entries()]
    .map(([value, count]) => ({ value, count }))
    .sort((a, b) => b.count - a.count)
    .slice(0, options.limit ?? 6);
}

/** Rows in the last `days` days (today included) and in the `days` before them. */
export async function periodCounts(
  table: string,
  options: { days?: number; column?: string; eq?: Record<string, string | number | boolean> } = {},
): Promise<{ current: number; previous: number }> {
  const days = Math.max(1, options.days ?? 7);
  const start = daysAgo(days - 1);
  const before = daysAgo(days * 2 - 1);
  const [current, previous] = await Promise.all([
    countRows(table, { since: start, column: options.column, eq: options.eq }),
    countRows(table, { since: before, until: start, column: options.column, eq: options.eq }),
  ]);
  return { current, previous };
}

export async function recentRows(table: string, options: { limit?: number; order?: string; select?: string } = {}): Promise<Row[]> {
  const { data, error } = await client()
    .from(table)
    .select(options.select ?? '*')
    .order(options.order ?? 'created_at', { ascending: false })
    .range(0, (options.limit ?? 5) - 1);
  if (error) throw error;
  return (data ?? []) as unknown as Row[];
}

/** Uploads to a PUBLIC Storage bucket and returns the file's public address. */
export async function uploadImage(bucket: string, file: File, folder = ''): Promise<string> {
  const ext = (file.name.split('.').pop() || 'jpg').toLowerCase().replace(/[^a-z0-9]/g, '');
  const name = `${Date.now().toString(36)}-${Math.random().toString(36).slice(2, 8)}.${ext}`;
  const path = folder ? `${folder.replace(/^\/+|\/+$/g, '')}/${name}` : name;
  const storage = client().storage.from(bucket);
  const { error } = await storage.upload(path, file, { cacheControl: '3600', upsert: false, contentType: file.type || undefined });
  if (error) throw error;
  return storage.getPublicUrl(path).data.publicUrl;
}
/* eslint-enable @typescript-eslint/no-explicit-any */

export interface AsyncState<T> {
  data: T | null;
  error: unknown;
  loading: boolean;
  reload: () => void;
}

/** Runs `load` on mount and whenever `deps` change; reload() runs it again. */
export function useAsync<T>(load: () => Promise<T>, deps: unknown[]): AsyncState<T> {
  const [data, setData] = useState<T | null>(null);
  const [error, setError] = useState<unknown>(null);
  const [loading, setLoading] = useState(true);
  const [tick, setTick] = useState(0);
  const loadRef = useRef(load);
  loadRef.current = load;
  useEffect(() => {
    let cancelled = false;
    setLoading(true);
    setError(null);
    loadRef.current().then(
      (value) => {
        if (cancelled) return;
        setData(value);
        setLoading(false);
      },
      (err: unknown) => {
        if (cancelled) return;
        setError(err);
        setLoading(false);
      },
    );
    return () => {
      cancelled = true;
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [tick, ...deps]);
  const reload = useCallback(() => setTick((t) => t + 1), []);
  return { data, error, loading, reload };
}

/** Rows in `table` (with options); for dashboard cards. */
export function useCount(table: string, options: CountOptions = {}): AsyncState<number> {
  const key = JSON.stringify({ ...options, since: options.since?.toISOString() });
  return useAsync(() => countRows(table, options), [table, key]);
}

export function useDailyCounts(table: string, options: { column?: string; days?: number } = {}): AsyncState<DayCount[]> {
  return useAsync(() => dailyCounts(table, options), [table, options.column, options.days]);
}

/** The most common values of a column (`groupCounts`), for a RankList or a DonutChart. */
export function useGroupCounts(
  table: string,
  column: string,
  options: { limit?: number; sample?: number; since?: Date; dateColumn?: string } = {},
): AsyncState<GroupCount[]> {
  const key = JSON.stringify({ ...options, since: options.since?.toISOString() });
  return useAsync(() => groupCounts(table, column, options), [table, column, key]);
}

/** This period against the one before (`periodCounts`), for a CompareStat. */
export function usePeriodCounts(
  table: string,
  options: { days?: number; column?: string; eq?: Record<string, string | number | boolean> } = {},
): AsyncState<{ current: number; previous: number }> {
  const key = JSON.stringify(options);
  return useAsync(() => periodCounts(table, options), [table, key]);
}

export function useRecent(table: string, options: { limit?: number; order?: string; select?: string } = {}): AsyncState<Row[]> {
  return useAsync(() => recentRows(table, options), [table, options.limit, options.order, options.select]);
}

/** The start of the current week (Monday), for "+N this week". */
export function startOfWeek(): Date {
  const d = new Date();
  const day = (d.getDay() + 6) % 7;
  d.setHours(0, 0, 0, 0);
  d.setDate(d.getDate() - day);
  return d;
}

export function daysAgo(days: number): Date {
  const d = new Date();
  d.setHours(0, 0, 0, 0);
  d.setDate(d.getDate() - days);
  return d;
}

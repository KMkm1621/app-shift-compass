import { queryOptions } from "@tanstack/react-query";
import { supabase } from "@/integrations/supabase/client";
import { DAY, DEFAULT_SHIFTZEITEN, DEFAULT_ZUSCHLAEGE, dayStart, weekStart } from "@/lib/time";
import type { Break, Entry, ShiftTimes, Zuschlaege } from "@/lib/time";

export type Machine = {
  id: string;
  name: string;
  line: number;
  status: string;
  unit: string;
  stock: number;
  target: number;
  warn_pct: number;
  active: boolean;
  created_by: string | null;
  machine_assignments: { user_id: string }[];
};

export type Fault = {
  id: string;
  machine_id: string | null;
  machine_name: string;
  line: number | null;
  description: string;
  priority: string;
  status: "gemeldet" | "in_bearbeitung" | "maschine_erreicht" | "behoben";
  reported_by: string;
  reported_at: string;
  handled_by: string | null;
  updated_at: string;
  resolved_at: string | null;
};

export type Message = {
  id: string;
  author_id: string;
  body: string;
  kind: string;
  created_at: string;
};

export type Person = {
  id: string;
  display_name: string;
  line: number | null;
  active: boolean;
  user_roles: { role: string }[];
  area_access: import("@/lib/areas").AreaAccess;
};

export const machinesOptions = queryOptions({
  queryKey: ["machines"],
  queryFn: async () => {
    const { data, error } = await supabase
      .from("machines")
      .select("*, machine_assignments(user_id)")
      .order("line")
      .order("name");
    if (error) throw error;
    return (data ?? []) as Machine[];
  },
});

export const faultsOptions = queryOptions({
  queryKey: ["faults"],
  queryFn: async () => {
    const { data, error } = await supabase
      .from("faults")
      .select("*")
      .order("reported_at", { ascending: false })
      .limit(60);
    if (error) throw error;
    return (data ?? []) as Fault[];
  },
});

export const messagesOptions = queryOptions({
  queryKey: ["messages"],
  queryFn: async () => {
    const { data, error } = await supabase
      .from("messages")
      .select("*")
      .order("created_at", { ascending: false })
      .limit(60);
    if (error) throw error;
    return (data ?? []) as Message[];
  },
});

export const teamOptions = queryOptions({
  queryKey: ["team"],
  queryFn: async () => {
    // No foreign key between profiles and user_roles, so the two are read
    // separately and joined here instead of with an embedded select.
    const [profiles, roles] = await Promise.all([
      supabase.from("profiles").select("id, display_name, line, active, area_access").order("created_at"),
      supabase.from("user_roles").select("user_id, role"),
    ]);
    if (profiles.error) throw profiles.error;
    if (roles.error) throw roles.error;
    const map = new Map<string, string[]>();
    for (const r of roles.data ?? []) {
      const list = map.get(r.user_id) ?? [];
      list.push(r.role);
      map.set(r.user_id, list);
    }
    return (profiles.data ?? []).map((p) => ({
      ...p,
      user_roles: (map.get(p.id) ?? []).map((role) => ({ role })),
    })) as Person[];
  },
});

export function settingOptions<T>(key: string, fallback: T) {
  return queryOptions({
    queryKey: ["settings", key],
    queryFn: async () => {
      const { data, error } = await supabase
        .from("app_settings")
        .select("value")
        .eq("key", key)
        .maybeSingle();
      if (error) throw error;
      return { ...(fallback as object), ...((data?.value ?? {}) as object) } as T;
    },
  });
}

export const zuschlaegeOptions = settingOptions<Zuschlaege>("zuschlaege", DEFAULT_ZUSCHLAEGE);
export const schichtzeitenOptions = settingOptions<ShiftTimes>("schichtzeiten", DEFAULT_SHIFTZEITEN);

/** My own time entries: today's plus an open one from yesterday, with their breaks. */
export function myWorkOptions(userId: string) {
  return queryOptions({
    queryKey: ["work", "me", userId],
    queryFn: async () => {
      const from = new Date(dayStart(Date.now())).toISOString();
      const [entries, openRow, breaks] = await Promise.all([
        supabase
          .from("work_entries")
          .select("*")
          .eq("user_id", userId)
          .gte("starts_at", from)
          .order("starts_at", { ascending: false }),
        supabase
          .from("work_entries")
          .select("*")
          .eq("user_id", userId)
          .is("ends_at", null)
          .maybeSingle(),
        supabase.from("work_breaks").select("*").eq("user_id", userId).gte("starts_at", from),
      ]);
      if (entries.error) throw entries.error;
      if (breaks.error) throw breaks.error;
      const list = (entries.data ?? []) as Entry[];
      const open = (openRow.data ?? null) as Entry | null;
      if (open && !list.some((e) => e.id === open.id)) list.unshift(open);
      return { entries: list, breaks: (breaks.data ?? []) as Break[], open };
    },
  });
}

/** My own entries inside an arbitrary window (statistics, weekly report). */
export function myWorkInRangeOptions(userId: string, fromMs: number, toMs: number) {
  return queryOptions({
    queryKey: ["work", "me", userId, "range", fromMs, toMs],
    queryFn: async () => {
      const from = new Date(fromMs).toISOString();
      const to = new Date(toMs).toISOString();
      const [entries, breaks] = await Promise.all([
        supabase
          .from("work_entries")
          .select("*")
          .eq("user_id", userId)
          .gte("starts_at", from)
          .lte("starts_at", to)
          .order("starts_at", { ascending: false }),
        supabase
          .from("work_breaks")
          .select("*")
          .eq("user_id", userId)
          .gte("starts_at", from)
          .lte("starts_at", to),
      ]);
      if (entries.error) throw entries.error;
      if (breaks.error) throw breaks.error;
      return { entries: (entries.data ?? []) as Entry[], breaks: (breaks.data ?? []) as Break[] };
    },
  });
}

/** Time entries of everyone (only visible to Schichtleitung / Entwicklung through RLS). */
export function teamWorkOptions(fromMs: number, toMs: number) {
  return queryOptions({
    queryKey: ["work", "team", fromMs, toMs],
    queryFn: async () => {
      const { data, error } = await supabase
        .from("work_entries")
        .select("*")
        .gte("starts_at", new Date(fromMs).toISOString())
        .lte("starts_at", new Date(toMs).toISOString())
        .order("starts_at", { ascending: false });
      if (error) throw error;
      return (data ?? []) as Entry[];
    },
  });
}

function planRows(fromMs: number, spanDays: number, userId?: string) {
  return queryOptions({
    queryKey: ["plan", userId ?? "team", fromMs, spanDays],
    queryFn: async () => {
      let q = supabase
        .from("shift_assignments")
        .select("*")
        .gte("work_date", new Date(fromMs).toISOString().slice(0, 10))
        .lte("work_date", new Date(fromMs + (spanDays - 1) * DAY).toISOString().slice(0, 10));
      if (userId) q = q.eq("user_id", userId);
      const { data, error } = await q;
      if (error) throw error;
      return data ?? [];
    },
  });
}

export const myAssignmentsOptions = (userId: string, fromMs = weekStart(Date.now()), spanDays = 7) =>
  planRows(fromMs, spanDays, userId);

export const teamAssignmentsOptions = (fromMs = weekStart(Date.now()), spanDays = 7) =>
  planRows(fromMs, spanDays);

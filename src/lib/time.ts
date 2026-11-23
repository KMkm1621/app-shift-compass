export const DAY = 86_400_000;

export type Zuschlaege = {
  nacht_pct: number;
  ueberstd_pct: number;
  nacht_von: string;
  nacht_bis: string;
  tag_soll_stunden: number;
  woche_soll_stunden: number;
  stunden_lohn: number;
  /** Frei definierbare Zuschläge, z. B. Sonntag, Feiertag, Samstag. */
  extra: ExtraZuschlag[];
};

/** tage: 0 = Sonntag … 6 = Samstag. von = bis bedeutet ganzer Tag. daten: genaue Tage (z. B. Feiertage) als "JJJJ-MM-TT". */
export type ExtraZuschlag = { id: string; name: string; pct: number; tage: number[]; von: string; bis: string; daten?: string[]; steuer_pct?: number };

export const DEFAULT_ZUSCHLAEGE: Zuschlaege = {
  nacht_pct: 25,
  ueberstd_pct: 25,
  nacht_von: "22:00",
  nacht_bis: "06:00",
  tag_soll_stunden: 8,
  woche_soll_stunden: 40,
  stunden_lohn: 18.5,
  extra: [
    { id: "sonntag", name: "Sonntagszuschlag", pct: 50, tage: [0], von: "00:00", bis: "00:00" },
    { id: "samstag", name: "Samstagszuschlag", pct: 0, tage: [6], von: "00:00", bis: "00:00" },
    { id: "spaet", name: "Spätschichtzuschlag", pct: 0, tage: [1, 2, 3, 4, 5], von: "14:00", bis: "22:00" },
  ],
};

export type ShiftTime = { label: string; von: string; bis: string };
export type ShiftTimes = { frueh: ShiftTime; spaet: ShiftTime; nacht: ShiftTime };

export const DEFAULT_SHIFTZEITEN: ShiftTimes = {
  frueh: { label: "Frühschicht", von: "06:00", bis: "14:00" },
  spaet: { label: "Spätschicht", von: "14:00", bis: "22:00" },
  nacht: { label: "Nachtschicht", von: "22:00", bis: "06:00" },
};

export type Entry = {
  id: string;
  user_id: string;
  starts_at: string;
  ends_at: string | null;
  note: string | null;
};

export type Break = {
  id: string;
  entry_id: string;
  user_id: string;
  starts_at: string;
  ends_at: string | null;
};

export const dayStart = (t: number) => {
  const d = new Date(t);
  d.setHours(0, 0, 0, 0);
  return d.getTime();
};

const atTime = (dayStartMs: number, hhmm: string) => {
  const parts = (hhmm || "00:00").split(":");
  const h = Number(parts[0]) || 0;
  const m = Number(parts[1]) || 0;
  return dayStartMs + h * 3_600_000 + m * 60_000;
};

/** Minutes of [start,end] that fall inside the night window (handles windows past midnight). */
export function nightMinutes(start: number, end: number, von: string, bis: string) {
  if (end <= start) return 0;
  let total = 0;
  for (let d = dayStart(start) - DAY; d <= dayStart(end); d += DAY) {
    const wStart = atTime(d, von);
    const wEnd = bis <= von ? atTime(d + DAY, bis) : atTime(d, bis);
    const s = Math.max(start, wStart);
    const e = Math.min(end, wEnd);
    if (e > s) total += (e - s) / 60_000;
  }
  return total;
}

/** Minuten von [start,end], die in ein Zeitfenster an bestimmten Wochentagen fallen. */
export function windowMinutes(start: number, end: number, tage: number[], von: string, bis: string) {
  if (end <= start) return 0;
  let total = 0;
  for (let d = dayStart(start) - DAY; d <= dayStart(end); d = dayStart(d + DAY + 3_600_000 * 3)) {
    if (!tage.includes(new Date(d).getDay())) continue;
    const wStart = atTime(d, von);
    const wEnd = bis <= von ? atTime(dayStart(d + DAY + 3_600_000 * 3), bis) : atTime(d, bis);
    const s = Math.max(start, wStart);
    const e = Math.min(end, wEnd);
    if (e > s) total += (e - s) / 60_000;
  }
  return total;
}

/** Minuten von [start,end], die auf einen der genauen Tage fallen (Feiertage, "JJJJ-MM-TT"). */
export function dateMinutes(start: number, end: number, daten: string[], von = "00:00", bis = "00:00") {
  return extraMinutes(start, end, { id: "dates", name: "", pct: 0, tage: [], daten, von, bis });
}

/** Union of weekday/date windows; pauses and overlapping windows count only once. */
export function extraMinutes(start: number, end: number, x: ExtraZuschlag, pauses: Break[] = [], now = end) {
  if (end <= start) return 0;
  const dates = new Set(x.daten ?? []);
  let total = 0;
  const day = new Date(start);
  day.setHours(0, 0, 0, 0);
  day.setDate(day.getDate() - 1);
  while (day.getTime() < end) {
    const iso = `${day.getFullYear()}-${String(day.getMonth() + 1).padStart(2, "0")}-${String(day.getDate()).padStart(2, "0")}`;
    if (x.tage.includes(day.getDay()) || dates.has(iso)) {
      const from = new Date(day);
      const to = new Date(day);
      const [fh = 0, fm = 0] = x.von.split(":").map(Number);
      const [th = 0, tm = 0] = x.bis.split(":").map(Number);
      from.setHours(fh, fm, 0, 0);
      if (x.bis <= x.von) to.setDate(to.getDate() + 1);
      to.setHours(th, tm, 0, 0);
      const s = Math.max(start, from.getTime());
      const e = Math.min(end, to.getTime());
      if (e > s) {
        let cursor = s;
        for (const [bs, be] of pauses.map((b) => [Math.max(s, new Date(b.starts_at).getTime()), Math.min(e, b.ends_at ? new Date(b.ends_at).getTime() : now)] as const).filter(([bs, be]) => be > bs).sort((a, b) => a[0] - b[0])) {
          total += Math.max(0, bs - cursor);
          cursor = Math.max(cursor, be);
        }
        total += Math.max(0, e - cursor);
      }
    }
    day.setDate(day.getDate() + 1);
  }
  return total / 60_000;
}

/** Worked minutes of one entry, minus its breaks. */
export function workedMinutes(entry: Entry, breaks: Break[], now: number) {
  const start = new Date(entry.starts_at).getTime();
  const end = entry.ends_at ? new Date(entry.ends_at).getTime() : now;
  let ms = end - start;
  for (const b of breaks) {
    const bs = new Date(b.starts_at).getTime();
    const be = b.ends_at ? new Date(b.ends_at).getTime() : now;
    ms -= Math.max(0, Math.min(be, end) - Math.max(bs, start));
  }
  return Math.max(0, ms) / 60_000;
}

export function breakMinutes(breaks: Break[], now: number) {
  return (
    breaks.reduce((acc, b) => {
      const be = b.ends_at ? new Date(b.ends_at).getTime() : now;
      return acc + Math.max(0, be - new Date(b.starts_at).getTime());
    }, 0) / 60_000
  );
}

export type Summary = {
  worked: number;
  night: number;
  overtime: number;
  nightEuro: number;
  overtimeEuro: number;
  extras: { name: string; pct: number; minutes: number; euro: number; taxPct: number; taxEuro: number; netEuro: number }[];
  extraEuro: number;
  taxEuro: number;
  netEuro: number;
  totalEuro: number;
};

export function summarise(
  entries: Entry[],
  breaks: Break[],
  now: number,
  s: Zuschlaege,
): Summary {
  let worked = 0;
  let night = 0;
  const list = (s.extra ?? []).filter(
    (x) => x.pct > 0 && (x.tage.length > 0 || (x.daten?.length ?? 0) > 0),
  );
  const extraMin = list.map(() => 0);
  for (const e of entries) {
    const start = new Date(e.starts_at).getTime();
    const end = e.ends_at ? new Date(e.ends_at).getTime() : now;
    worked += workedMinutes(e, breaks.filter((b) => b.entry_id === e.id), now);
    night += nightMinutes(start, end, s.nacht_von, s.nacht_bis);
    list.forEach((x, i) => {
      extraMin[i] =
        (extraMin[i] ?? 0) +
        extraMinutes(start, end, x, breaks.filter((b) => b.entry_id === e.id), now);
    });
  }
  const extras = list.map((x, i) => {
    const minutes = extraMin[i] ?? 0;
    const euro = (minutes / 60) * s.stunden_lohn * (x.pct / 100);
    const taxPct = Number.isFinite(x.steuer_pct) ? Math.min(100, Math.max(0, x.steuer_pct ?? 0)) : 0;
    const taxEuro = euro * taxPct / 100;
    return { name: x.name, pct: x.pct, minutes, euro, taxPct, taxEuro, netEuro: euro - taxEuro };
  });
  const extraEuro = extras.reduce((a, x) => a + x.euro, 0);
  const overtime = Math.max(0, worked - s.tag_soll_stunden * 60);
  const nightEuro = (night / 60) * s.stunden_lohn * (s.nacht_pct / 100);
  const overtimeEuro = (overtime / 60) * s.stunden_lohn * (s.ueberstd_pct / 100);
  const totalEuro = nightEuro + overtimeEuro + extraEuro;
  const taxEuro = extras.reduce((a, x) => a + x.taxEuro, 0);
  return { worked, night, overtime, nightEuro, overtimeEuro, extras, extraEuro, totalEuro, taxEuro, netEuro: totalEuro - taxEuro };
}

export const fmtHM = (min: number) => {
  const m = Math.max(0, Math.round(min));
  return `${Math.floor(m / 60)}:${String(m % 60).padStart(2, "0")}`;
};

export const fmtHMin = (min: number) => `${fmtHM(min)} h`;

export function fmtClock(ms: number) {
  const s = Math.max(0, Math.floor(ms / 1000));
  return [Math.floor(s / 3600), Math.floor((s % 3600) / 60), s % 60]
    .map((n) => String(n).padStart(2, "0"))
    .join(":");
}

export const fmtEuro = (v: number) =>
  `${v.toLocaleString("de-DE", { minimumFractionDigits: 2, maximumFractionDigits: 2 })} €`;

export const fmtTime = (t: number | string) =>
  new Date(t).toLocaleTimeString("de-DE", { hour: "2-digit", minute: "2-digit" });

export const fmtDate = (t: number | string) =>
  new Date(t).toLocaleDateString("de-DE", { day: "2-digit", month: "2-digit" });

/** Monday-based week start for a date. */
export function weekStart(t: number) {
  const d = new Date(t);
  d.setHours(0, 0, 0, 0);
  const dow = (d.getDay() + 6) % 7; // Monday = 0
  return d.getTime() - dow * DAY;
}

export function isoWeek(t: number) {
  const d = new Date(t);
  d.setHours(0, 0, 0, 0);
  const target = new Date(d.valueOf());
  const dayNr = (d.getDay() + 6) % 7;
  target.setDate(target.getDate() - dayNr + 3);
  const firstThursday = new Date(target.getFullYear(), 0, 4);
  const firstDayNr = (firstThursday.getDay() + 6) % 7;
  firstThursday.setDate(firstThursday.getDate() - firstDayNr + 3);
  const week = 1 + Math.round((target.valueOf() - firstThursday.valueOf()) / (7 * DAY));
  return { year: target.getFullYear(), week };
}

export const weekLabel = (t: number) => {
  const { week } = isoWeek(t);
  const ws = weekStart(t);
  return `KW ${week} (${fmtDate(ws)} – ${fmtDate(ws + 6 * DAY)})`;
};

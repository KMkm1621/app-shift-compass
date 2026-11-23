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
export type ExtraZuschlag = { id: string; name: string; pct: number; tage: number[]; von: string; bis: string; daten?: string[] };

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
export function dateMinutes(start: number, end: number, daten: string[]) {
  if (end <= start || daten.length === 0) return 0;
  let total = 0;
  for (const iso of daten) {
    const d = new Date(`${iso}T00:00:00`);
    if (Number.isNaN(d.getTime())) continue;
    const dayS = d.getTime();
    const dayE = dayS + DAY;
    const s = Math.max(start, dayS);
    const e = Math.min(end, dayE);
    if (e > s) total += (e - s) / 60_000;
  }
  return total;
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
  extras: { name: string; pct: number; minutes: number; euro: number }[];
  extraEuro: number;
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
        windowMinutes(start, end, x.tage, x.von, x.bis) +
        dateMinutes(start, end, x.daten ?? []);
    });
  }
  const extras = list.map((x, i) => {
    const minutes = extraMin[i] ?? 0;
    return { name: x.name, pct: x.pct, minutes, euro: (minutes / 60) * s.stunden_lohn * (x.pct / 100) };
  });
  const extraEuro = extras.reduce((a, x) => a + x.euro, 0);
  const overtime = Math.max(0, worked - s.tag_soll_stunden * 60);
  const nightEuro = (night / 60) * s.stunden_lohn * (s.nacht_pct / 100);
  const overtimeEuro = (overtime / 60) * s.stunden_lohn * (s.ueberstd_pct / 100);
  return { worked, night, overtime, nightEuro, overtimeEuro, extras, extraEuro, totalEuro: nightEuro + overtimeEuro + extraEuro };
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

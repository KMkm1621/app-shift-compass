import { requireArea } from "@/lib/area-guard";
import { createFileRoute } from "@tanstack/react-router";
import { useEffect, useState } from "react";
import { useQuery, useQueryClient } from "@tanstack/react-query";
import { Pause, Play, Square, TimerReset } from "lucide-react";
import { AppShell, Card, meta } from "@/components/AppShell";
import { useAccess } from "@/lib/access";
import { useNow } from "@/lib/use-now";
import { myWorkOptions, schichtzeitenOptions, zuschlaegeOptions } from "@/lib/data";
import {
  DEFAULT_SHIFTZEITEN,
  DEFAULT_ZUSCHLAEGE,
  fmtClock,
  fmtHMin,
  fmtTime,
  summarise,
  workedMinutes,
} from "@/lib/time";
import { supabase } from "@/integrations/supabase/client";

export const Route = createFileRoute("/_authenticated/zeit")({
  beforeLoad: () => requireArea("zeit"),
  head: () => meta("Zeiterfassung – SchichtZeit", "Arbeitsbeginn, Pausen und Arbeitsende erfassen."),
  component: Zeit,
});

function Zeit() {
  const { data: access } = useAccess();
  const queryClient = useQueryClient();
  const now = useNow();
  const userId = access?.userId ?? "";
  const { data: work } = useQuery(myWorkOptions(userId));
  const { data: zuschlaege } = useQuery(zuschlaegeOptions);
  const { data: schichtzeiten } = useQuery(schichtzeitenOptions);
  const [note, setNote] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const z = zuschlaege ?? DEFAULT_ZUSCHLAEGE;
  const sz = schichtzeiten ?? DEFAULT_SHIFTZEITEN;
  const entries = work?.entries ?? [];
  const breaks = work?.breaks ?? [];
  const open = work?.open ?? null;
  const openBreak = breaks.find((b) => b.entry_id === open?.id && !b.ends_at) ?? null;

  useEffect(() => setNote(open?.note ?? ""), [open?.id, open?.note]);

  const run = async (fn: () => Promise<unknown>) => {
    setBusy(true);
    setError(null);
    try {
      await fn();
      queryClient.invalidateQueries({ queryKey: ["work"] });
    } catch (err) {
      setError(err instanceof Error ? err.message : "Das Speichern hat nicht geklappt.");
    } finally {
      setBusy(false);
    }
  };

  const start = () =>
    run(async () => {
      const { error } = await supabase
        .from("work_entries")
        .insert({ user_id: userId, starts_at: new Date().toISOString() });
      if (error) throw error;
    });

  const stop = () =>
    run(async () => {
      if (!open) return;
      const iso = new Date().toISOString();
      const openB = breaks.find((b) => b.entry_id === open.id && !b.ends_at);
      if (openB) await supabase.from("work_breaks").update({ ends_at: iso }).eq("id", openB.id);
      await supabase.from("work_entries").update({ ends_at: iso }).eq("id", open.id);
    });

  const pause = () =>
    run(async () => {
      if (!open) return;
      if (openBreak) {
        await supabase.from("work_breaks").update({ ends_at: new Date().toISOString() }).eq("id", openBreak.id);
      } else {
        await supabase
          .from("work_breaks")
          .insert({ entry_id: open.id, user_id: userId, starts_at: new Date().toISOString() });
      }
    });

  const saveNote = () =>
    run(async () => {
      if (!open) return;
      await supabase.from("work_entries").update({ note }).eq("id", open.id);
    });

  const summary = summarise(entries, breaks, now, z);
  const elapsed = open ? workedMinutes(open, breaks.filter((b) => b.entry_id === open.id), now) : 0;

  const currentShift = (() => {
    const t = new Date();
    const hhmm = `${String(t.getHours()).padStart(2, "0")}:${String(t.getMinutes()).padStart(2, "0")}`;
    const inWindow = (w: { von: string; bis: string }) =>
      w.von <= w.bis ? hhmm >= w.von && hhmm < w.bis : hhmm >= w.von || hhmm < w.bis;
    const hit = (["frueh", "spaet", "nacht"] as const).find((k) => inWindow(sz[k]));
    return hit ? sz[hit].label : "keine Schichtzeit";
  })();

  return (
    <AppShell title="Zeiterfassung" icon={TimerReset}>
      <Card className="border-primary py-6 text-center glow">
        <p className="flex items-center justify-center gap-2 text-lg">
          <span className={`h-3 w-3 rounded-full ${open ? "bg-success" : "bg-muted-foreground"}`} />
          {open ? (openBreak ? "Pause" : "Läuft") : "Gestoppt"}
        </p>
        <p className="my-2 font-mono text-5xl font-bold">{fmtClock(elapsed * 60_000)}</p>
        <p className="text-sm text-muted-foreground">
          {open
            ? `Seit ${fmtTime(open.starts_at)} Uhr (${currentShift})`
            : "Noch nicht gestartet"}
        </p>
      </Card>

      {error && <p className="rounded-lg bg-destructive/15 p-2.5 text-sm">{error}</p>}

      <button
        onClick={open ? stop : start}
        disabled={busy || !userId}
        className={`flex w-full items-center justify-center gap-2 rounded-xl py-3 text-lg font-semibold disabled:opacity-60 ${
          open ? "bg-destructive" : "bg-primary"
        }`}
      >
        {open ? <Square className="h-5 w-5 fill-current" /> : <Play className="h-5 w-5 fill-current" />}
        {open ? "Arbeit beenden" : "Arbeit beginnen"}
      </button>

      {open && (
        <button
          onClick={pause}
          disabled={busy}
          className="flex w-full items-center justify-center gap-2 rounded-xl border bg-card py-2.5 font-semibold disabled:opacity-60"
        >
          <Pause className="h-4 w-4" />
          {openBreak ? "Pause beenden" : "Pause beginnen"}
        </button>
      )}

      <Card className="divide-y text-sm">
        {[
          ["Schichtart", currentShift],
          ["Nachtzuschlag", `+${z.nacht_pct} %`],
          ["Überstundenzuschlag", `+${z.ueberstd_pct} %`],
          ["Nachtstunden heute", fmtHMin(summary.night)],
          ["Überstunden heute", fmtHMin(summary.overtime)],
          ["Zuschläge heute", `${summary.totalEuro.toLocaleString("de-DE", { minimumFractionDigits: 2, maximumFractionDigits: 2 })} €`],
        ].map(([a, b]) => (
          <div key={a} className="flex justify-between px-3 py-2.5">
            <span className="text-muted-foreground">{a}</span>
            <span className="font-semibold">{b}</span>
          </div>
        ))}
      </Card>

      {open && (
        <div className="flex items-center gap-2">
          <input
            value={note}
            onChange={(e) => setNote(e.target.value)}
            placeholder="Notiz (optional)"
            className="flex-1 rounded-xl border bg-card px-3 py-2.5 text-sm outline-none"
          />
          <button
            onClick={saveNote}
            disabled={busy}
            className="rounded-xl border bg-secondary px-3 py-2.5 text-sm font-semibold"
          >
            Speichern
          </button>
        </div>
      )}

      <Card className="divide-y">
        <p className="px-3 pt-3 pb-1 text-sm font-semibold">Heute</p>
        {entries.length === 0 && <p className="px-3 pb-3 text-sm text-muted-foreground">Noch keine Einträge.</p>}
        {entries.map((e) => (
          <div key={e.id} className="flex items-center justify-between px-3 py-2 text-sm">
            <span>
              {fmtTime(e.starts_at)} – {e.ends_at ? fmtTime(e.ends_at) : "läuft"}
            </span>
            <span className="font-semibold">{fmtHMin(workedMinutes(e, breaks.filter((b) => b.entry_id === e.id), now))}</span>
          </div>
        ))}
      </Card>
    </AppShell>
  );
}

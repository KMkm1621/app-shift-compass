import { requireArea } from "@/lib/area-guard";
import { createFileRoute, Link } from "@tanstack/react-router";
import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { BarChart3, Hourglass, Clock, Coins, ChevronRight } from "lucide-react";
import { AppShell, Card, Segmented, meta } from "@/components/AppShell";
import { useAccess } from "@/lib/access";
import { myWorkInRangeOptions, zuschlaegeOptions } from "@/lib/data";
import { DAY, DEFAULT_ZUSCHLAEGE, isoWeek, summarise, weekStart } from "@/lib/time";

export const Route = createFileRoute("/_authenticated/statistik")({
  beforeLoad: () => requireArea("statistik"),
  head: () => meta("Statistiken – SchichtZeit", "Arbeitszeit, Überstunden und Zuschläge auswerten."),
  component: Statistik,
});

function Statistik() {
  const { data: access } = useAccess();
  const [view, setView] = useState("Monat");
  const userId = access?.userId ?? "";
  const { data: z } = useQuery(zuschlaegeOptions);
  const zus = z ?? DEFAULT_ZUSCHLAEGE;

  const now = Date.now();
  const from =
    view === "Woche" ? weekStart(now) : view === "Monat" ? weekStart(now) - 4 * 7 * DAY : now - 365 * DAY;
  const { data: work } = useQuery(myWorkInRangeOptions(userId, from, now + DAY));

  const entries = work?.entries ?? [];
  const breaks = work?.breaks ?? [];
  const sum = summarise(entries, breaks, now, zus);

  const bars = (() => {
    if (view === "Woche") {
      const ws = weekStart(now);
      return Array.from({ length: 7 }, (_, i) => {
        const t = ws + i * DAY;
        const day = entries.filter((e) => new Date(e.starts_at).toDateString() === new Date(t).toDateString());
        const s = summarise(day, breaks, now, zus);
        return { label: new Date(t).toLocaleDateString("de-DE", { weekday: "short" }), value: s.worked / 60 };
      });
    }
    if (view === "Monat") {
      const ws = weekStart(now);
      return Array.from({ length: 5 }, (_, i) => {
        const start = ws - (4 - i) * 7 * DAY;
        const day = entries.filter((e) => {
          const t = new Date(e.starts_at).getTime();
          return t >= start && t < start + 7 * DAY;
        });
        return { label: `KW ${isoWeek(start).week}`, value: summarise(day, breaks, now, zus).worked / 60 };
      });
    }
    return Array.from({ length: 6 }, (_, i) => {
      const d = new Date();
      d.setDate(1);
      d.setMonth(d.getMonth() - (5 - i));
      const start = d.getTime();
      const end = new Date(d.getFullYear(), d.getMonth() + 1, 1).getTime();
      const day = entries.filter((e) => {
        const t = new Date(e.starts_at).getTime();
        return t >= start && t < end;
      });
      return {
        label: d.toLocaleDateString("de-DE", { month: "short" }),
        value: summarise(day, breaks, now, zus).worked / 60,
      };
    });
  })();

  const max = Math.max(1, ...bars.map((b) => b.value));

  return (
    <AppShell title="Statistiken" icon={BarChart3}>
      <Segmented options={["Woche", "Monat", "Jahr"]} value={view} onChange={setView} />
      <p className="text-center font-semibold">
        {view === "Woche" ? "Diese Woche" : view === "Monat" ? "Letzte 5 Wochen" : "Letzte 6 Monate"}
      </p>
      <div className="grid grid-cols-3 gap-2">
        {[
          [Hourglass, "Arbeitszeit", `${sum.worked.toFixed(0)} h`],
          [Clock, "Überstunden", `${(sum.overtime / 60).toFixed(1)} h`],
          [Coins, "Zuschläge", `${sum.totalEuro.toFixed(2)} €`],
        ].map(([I, a, b]) => {
          const Icon = I as typeof Clock;
          return (
            <Card key={a as string} className="p-2 text-center">
              <Icon className="mx-auto h-5 w-5" />
              <p className="text-xs text-muted-foreground">{a as string}</p>
              <p className="text-lg font-bold">{b as string}</p>
            </Card>
          );
        })}
      </div>
      <Card className="flex h-48 items-end justify-around p-3">
        {bars.map((b) => (
          <div key={b.label} className="flex h-full flex-col items-center justify-end gap-1">
            <span className="text-[10px] text-muted-foreground">{b.value.toFixed(1)}</span>
            <div className="w-8 rounded-t bg-primary glow" style={{ height: `${(b.value / max) * 85}%` }} />
            <span className="text-[10px]">{b.label}</span>
          </div>
        ))}
      </Card>
      <Card className="divide-y text-sm">
        <div className="flex justify-between px-3 py-2">
          <span className="text-muted-foreground">Nachtstunden</span>
          <span>{(sum.night / 60).toFixed(1)} h</span>
        </div>
        <div className="flex justify-between px-3 py-2">
          <span className="text-muted-foreground">Nachtzuschlag</span>
          <span>{sum.nightEuro.toFixed(2)} €</span>
        </div>
        <div className="flex justify-between px-3 py-2">
          <span className="text-muted-foreground">Überstundenzuschlag</span>
          <span>{sum.overtimeEuro.toFixed(2)} €</span>
        </div>
        <div className="flex justify-between px-3 py-2 font-semibold">
          <span>Zuschläge gesamt</span>
          <span>{sum.totalEuro.toFixed(2)} €</span>
        </div>
      </Card>
      <Link to="/berichte" className="flex items-center justify-center gap-2 rounded-xl border bg-card py-3 text-sm">
        Wochenbericht erstellen <ChevronRight className="h-4 w-4" />
      </Link>
    </AppShell>
  );
}

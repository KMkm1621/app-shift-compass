import { createFileRoute, Link } from "@tanstack/react-router";
import { useState } from "react";
import { BarChart3, Hourglass, Clock, Coins, ChevronRight } from "lucide-react";
import { AppShell, Card, Segmented, meta } from "@/components/AppShell";

export const Route = createFileRoute("/statistik")({
  head: () => meta("Statistiken – SchichtZeit", "Arbeitszeit, Überstunden und Zuschläge auswerten."),
  component: St,
});

const bars = [["KW 40", 34], ["KW 41", 36], ["KW 42", 39], ["KW 43", 46], ["KW 44", 37]] as const;

function St() {
  const [v, setV] = useState("Monat");
  return (
    <AppShell title="Statistiken" icon={BarChart3}>
      <Segmented options={["Woche", "Monat", "Jahr"]} value={v} onChange={setV} />
      <p className="text-center font-semibold">Oktober 2026</p>
      <div className="grid grid-cols-3 gap-2">
        {[[Hourglass, "Arbeitszeit", "168,0 h"], [Clock, "Überstunden", "12,5 h"], [Coins, "Zuschläge", "42,38 €"]].map(([I, a, b]) => {
          const Icon = I as typeof Clock;
          return (
            <Card key={a as string} className="p-2 text-center">
              <Icon className="mx-auto h-5 w-5" /><p className="text-xs">{a as string}</p><p className="text-lg font-bold">{b as string}</p>
            </Card>
          );
        })}
      </div>
      <Card className="flex h-48 items-end justify-around p-3">
        {bars.map(([k, h]) => (
          <div key={k} className="flex h-full flex-col items-center justify-end gap-1">
            <div className="w-8 rounded-t bg-primary glow" style={{ height: `${(h / 50) * 100}%` }} />
            <span className="text-[10px]">{k}</span>
          </div>
        ))}
      </Card>
      <Link to="/berichte" className="flex items-center justify-center gap-2 rounded-xl border bg-card py-3 text-sm">Details & Auswertung <ChevronRight className="h-4 w-4" /></Link>
    </AppShell>
  );
}

import { createFileRoute } from "@tanstack/react-router";
import { ChevronRight } from "lucide-react";
import { AppShell, Card, meta } from "@/components/AppShell";

export const Route = createFileRoute("/maschinen")({
  head: () => meta("Maschinen – SchichtZeit", "Status und Materialvorrat aller Maschinen."),
  component: M,
});

const items = [
  { n: "Abwicklung", l: 1, ok: true, info: "Rollenvorrat: 8.430 Stk.", p: 88 },
  { n: "Druckwerk", l: 1, ok: true, info: "Keine Auffälligkeiten" },
  { n: "Verpackung", l: 2, ok: false, info: "Rest: 1.250 Stk.", p: 12 },
  { n: "Schneidstation", l: 3, ok: true, info: "Rest: 6.980 Stk.", p: 69 },
];

function M() {
  return (
    <AppShell title="Maschinen">
      {items.map((m) => (
        <Card key={m.n} className="flex items-center gap-3 p-3">
          <span className={`h-4 w-4 shrink-0 self-start mt-1 rounded-full ${m.ok ? "bg-success" : "bg-warning"}`} />
          <div className="flex-1 text-sm">
            <p className="text-base"><b>{m.n}</b> (Linie {m.l})</p>
            <p className={m.ok ? "text-success" : "text-warning"}>{m.ok ? "● Läuft" : "Material fast leer!"}</p>
            <p>{m.info}</p>
            {m.p !== undefined && (
              <div className="mt-1 flex items-center gap-2">
                <div className="h-1.5 flex-1 rounded-full bg-secondary">
                  <div className={`h-full rounded-full ${m.p > 30 ? "bg-success" : "bg-warning"}`} style={{ width: `${m.p}%` }} />
                </div>
                <span className="text-xs">{m.p} %</span>
              </div>
            )}
          </div>
          <ChevronRight className="h-5 w-5" />
        </Card>
      ))}
    </AppShell>
  );
}

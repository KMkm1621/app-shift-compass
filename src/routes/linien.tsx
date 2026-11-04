import { createFileRoute } from "@tanstack/react-router";
import { Layers, AlertTriangle, ChevronRight } from "lucide-react";
import { AppShell, Card, meta } from "@/components/AppShell";

export const Route = createFileRoute("/linien")({
  head: () => meta("Linienübersicht – SchichtZeit", "Produktionsstatus aller Linien auf einen Blick."),
  component: L,
});

const lines = [
  { n: 1, ok: true, s: "Produktion läuft", a: "2/2" },
  { n: 2, ok: false, s: "Achtung: Eingriff nötig", a: "1/2" },
  { n: 3, ok: true, s: "Produktion läuft", a: "2/2" },
];

function L() {
  return (
    <AppShell title="Linienübersicht" icon={Layers}>
      {lines.map((l) => (
        <Card key={l.n} className={`flex items-center gap-3 border-l-4 p-4 ${l.ok ? "border-l-success" : "border-l-warning"}`}>
          {l.ok ? <Layers className="h-9 w-9 text-success" /> : <AlertTriangle className="h-9 w-9 text-warning" />}
          <div className="flex-1">
            <p className="text-lg font-bold">Linie {l.n}</p>
            <p className={l.ok ? "text-success" : "text-warning"}>{l.s}</p>
            <p className="text-sm">{l.a} Maschinen aktiv</p>
          </div>
          <ChevronRight />
        </Card>
      ))}
    </AppShell>
  );
}

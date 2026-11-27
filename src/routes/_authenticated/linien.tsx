import { requireArea } from "@/lib/area-guard";
import { createFileRoute } from "@tanstack/react-router";
import { useMemo } from "react";
import { useQuery } from "@tanstack/react-query";
import { Layers, AlertTriangle, ChevronRight } from "lucide-react";
import { Link } from "@tanstack/react-router";
import { AppShell, Card, meta } from "@/components/AppShell";
import { faultsOptions, machinesOptions } from "@/lib/data";

export const Route = createFileRoute("/_authenticated/linien")({
  beforeLoad: () => requireArea("linien"),
  head: () => meta("Linienübersicht – SchichtZeit", "Produktionsstatus aller Linien auf einen Blick."),
  component: Linien,
});

function Linien() {
  const { data: machines = [] } = useQuery(machinesOptions);
  const { data: faults = [] } = useQuery(faultsOptions);

  const lines = useMemo(() => {
    const nums = [...new Set(machines.map((m) => m.line))].sort((a, b) => a - b);
    return nums.map((n) => {
      const ms = machines.filter((m) => m.line === n);
      const running = ms.filter((m) => m.status === "läuft").length;
      const low = ms.filter((m) => m.target > 0 && (m.stock / m.target) * 100 <= m.warn_pct);
      const open = faults.filter((f) => f.line === n && f.status !== "behoben");
      const people = new Set(ms.flatMap((m) => m.machine_assignments?.map((a) => a.user_id) ?? [])).size;
      return {
        n,
        ok: running === ms.length && low.length === 0 && open.length === 0,
        running,
        total: ms.length,
        people,
        note: open.length
          ? `Achtung: ${open.length} Störung${open.length === 1 ? "" : "en"} offen`
          : low.length
            ? "Achtung: Material fast leer"
            : running === ms.length
              ? "Produktion läuft"
              : "Achtung: Eingriff nötig",
      };
    });
  }, [machines, faults]);

  return (
    <AppShell title="Linienübersicht" icon={Layers}>
      {lines.length === 0 && (
        <p className="rounded-xl border bg-card p-4 text-center text-sm text-muted-foreground">
          Noch keine Maschinen angelegt – bitte zuerst unter „Maschinen“ hinzufügen.
        </p>
      )}
      {lines.map((l) => (
        <Card key={l.n} className={`flex items-center gap-3 border-l-4 p-4 ${l.ok ? "border-l-success" : "border-l-warning"}`}>
          {l.ok ? <Layers className="h-9 w-9 text-success" /> : <AlertTriangle className="h-9 w-9 text-warning" />}
          <div className="flex-1">
            <p className="text-lg font-bold">Linie {l.n}</p>
            <p className={l.ok ? "text-success" : "text-warning"}>{l.note}</p>
            <p className="text-sm text-muted-foreground">
              {l.running}/{l.total} Maschinen aktiv • {l.people} Mitarbeiter
            </p>
          </div>
          <Link to="/maschinen" aria-label={`Maschinen der Linie ${l.n}`}>
            <ChevronRight className="h-5 w-5" />
          </Link>
        </Card>
      ))}
    </AppShell>
  );
}

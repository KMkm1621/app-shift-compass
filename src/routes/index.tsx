import { createFileRoute, Link } from "@tanstack/react-router";
import { Factory, Timer, CalendarDays, Users, AlertTriangle, Layers, BarChart3, Mail, FileText } from "lucide-react";
import { AppShell, meta } from "@/components/AppShell";

export const Route = createFileRoute("/")({
  head: () => meta("SchichtZeit – Start", "Zeiterfassung und Schichtplanung für die Druckerei."),
  component: Index,
});

const tiles = [
  { to: "/zeit", label: "Zeiterfassung", icon: Timer, cls: "bg-primary glow" },
  { to: "/schichtplan", label: "Schichtplan", icon: CalendarDays, cls: "bg-card" },
  { to: "/maschinen", label: "Maschinen", icon: Users, cls: "bg-card" },
  { to: "/stoerung", label: "Störung melden", icon: AlertTriangle, cls: "bg-destructive" },
  { to: "/linien", label: "Linienübersicht", icon: Layers, cls: "bg-card" },
  { to: "/statistik", label: "Statistik", icon: BarChart3, cls: "bg-card" },
  { to: "/nachrichten", label: "Nachrichten", icon: Mail, cls: "bg-card" },
  { to: "/berichte", label: "Berichte", icon: FileText, cls: "bg-card" },
] as const;

function Index() {
  return (
    <AppShell>
      <div className="pt-6">
        <div className="flex items-center gap-2">
          <Factory className="h-10 w-10 text-primary" />
          <h1 className="text-2xl font-bold">SchichtZeit App</h1>
        </div>
        <p className="mt-4 text-lg font-semibold">Guten Morgen, Korbinian</p>
        <p className="text-muted-foreground">Spätschicht • Linie 2</p>
      </div>
      <div className="grid grid-cols-2 gap-3">
        {tiles.map(({ to, label, icon: I, cls }) => (
          <Link key={to} to={to} className={`flex flex-col items-center gap-2 rounded-xl border py-4 text-sm font-medium ${cls}`}>
            <I className="h-7 w-7" />{label}
          </Link>
        ))}
      </div>
    </AppShell>
  );
}

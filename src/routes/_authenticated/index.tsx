import { createFileRoute, Link } from "@tanstack/react-router";
import {
  Factory,
  Timer,
  CalendarDays,
  Users,
  AlertTriangle,
  Layers,
  BarChart3,
  Mail,
  FileText,
  ShieldCheck,
  Wrench,
  ChevronRight,
} from "lucide-react";
import { AppShell, Card, meta } from "@/components/AppShell";
import { useAccess } from "@/lib/access";
import { useNow } from "@/lib/use-now";
import {
  faultsOptions,
  myWorkOptions,
  schichtzeitenOptions,
  teamOptions,
  zuschlaegeOptions,
} from "@/lib/data";
import { DEFAULT_ZUSCHLAEGE, fmtHMin, summarise } from "@/lib/time";
import { useQuery } from "@tanstack/react-query";
import { canOpenArea } from "@/lib/areas";

export const Route = createFileRoute("/_authenticated/")({
  head: () => meta("SchichtZeit – Start", "Zeiterfassung und Schichtplanung für die Druckerei."),
  component: Index,
});

const tiles = [
  { to: "/zeit", label: "Zeiterfassung", icon: Timer, cls: "text-primary" },
  { to: "/schichtplan", label: "Schichtplan", icon: CalendarDays, cls: "bg-early/20 border-early/60 text-early" },
  { to: "/maschinen", label: "Maschinen", icon: Users, cls: "bg-late/20 border-late/60 text-late" },
  { to: "/stoerung", label: "Störung melden", icon: AlertTriangle, cls: "text-destructive" },
  { to: "/linien", label: "Linienübersicht", icon: Layers, cls: "bg-warning/15 border-warning/60 text-warning" },
  { to: "/statistik", label: "Statistik", icon: BarChart3, cls: "bg-night/20 border-night/60 text-night" },
  { to: "/nachrichten", label: "Nachrichten", icon: Mail, cls: "bg-success/15 border-success/60 text-success" },
  { to: "/berichte", label: "Berichte", icon: FileText, cls: "bg-accent border-primary/60 text-primary" },
] as const;

function greeting() {
  const h = new Date().getHours();
  if (h < 5) return "Gute Nacht";
  if (h < 11) return "Guten Morgen";
  if (h < 18) return "Guten Tag";
  return "Guten Abend";
}

function Index() {
  const { data: access } = useAccess();
  const now = useNow();
  const { data: work } = useQuery(myWorkOptions(access?.userId ?? ""));
  const { data: zuschlaege } = useQuery(zuschlaegeOptions);
  const { data: schichtzeiten } = useQuery(schichtzeitenOptions);
  const { data: faults } = useQuery(faultsOptions);
  const { data: team } = useQuery(teamOptions);

  const open = work?.open ?? null;
  const summary = summarise(work?.entries ?? [], work?.breaks ?? [], now, zuschlaege ?? DEFAULT_ZUSCHLAEGE);

  const today = new Date().toISOString().slice(0, 10);
  const mine = (team ?? []).find((p) => p.id === access?.userId);
  const openFaults = (faults ?? []).filter((f) => f.status !== "behoben").length;

  const shiftLabel = (() => {
    const t = new Date();
    const hhmm = `${String(t.getHours()).padStart(2, "0")}:${String(t.getMinutes()).padStart(2, "0")}`;
    const z = schichtzeiten;
    if (!z) return "";
    const inWindow = (w: { von: string; bis: string }) =>
      w.von <= w.bis ? hhmm >= w.von && hhmm < w.bis : hhmm >= w.von || hhmm < w.bis;
    const hit = (["frueh", "spaet", "nacht"] as const).find((k) => inWindow(z[k]));
    return hit ? z[hit].label : "";
  })();

  const extra = [
    ...(access?.isLead
      ? [{ to: "/leitung", label: "Leitung", icon: ShieldCheck, cls: "bg-card" }]
      : []),
    ...(access?.isDev
      ? [{ to: "/entwicklung", label: "Entwickler", icon: Wrench, cls: "bg-card" }]
      : []),
  ];

  return (
    <AppShell>
      <div className="pb-1 pt-2">
        <div className="flex items-center gap-2">
          <div className="flex h-11 w-11 shrink-0 items-center justify-center rounded-lg border border-primary/40 bg-primary/15"><Factory className="h-6 w-6 text-primary" /></div>
          <h1 className="text-2xl font-bold">SchichtZeit</h1>
        </div>
        <p className="mt-5 break-words text-lg font-semibold">{greeting()}, {access?.displayName || "…"}</p>
        <p className="text-muted-foreground">
          {shiftLabel ? `${shiftLabel}` : "Heute keine Schichtzeit eingetragen"}
          {mine?.line ? ` • Linie ${mine.line}` : ""}
        </p>
      </div>

      <Card className={`p-4 ${open ? "border-primary glow" : ""}`}>
        <div className="flex items-center justify-between">
          <div>
            <p className="text-sm text-muted-foreground">Heute erfasst</p>
             <p className="my-1 text-3xl font-bold tabular-nums">{fmtHMin(summary.worked)}</p>
            <p className="text-xs text-muted-foreground">
              Überstunden {fmtHMin(summary.overtime)} • Zuschläge{" "}
              {summary.totalEuro.toLocaleString("de-DE", {
                minimumFractionDigits: 2,
                maximumFractionDigits: 2,
              })}{" "}
              €
            </p>
          </div>
          <span className="flex shrink-0 items-center gap-1.5 text-xs text-muted-foreground"><span className={`h-2 w-2 rounded-full ${open ? "bg-success" : "bg-muted-foreground"}`} />{open ? "Läuft" : "Beendet"}</span>
        </div>
        {canOpenArea(access, "/zeit") && <Link
          to="/zeit"
          className="mt-4 flex min-h-11 items-center justify-center gap-2 rounded-md bg-primary px-3 py-2 text-sm font-semibold text-primary-foreground transition-colors hover:bg-primary/90"
        >
          {open ? "Zeit läuft – öffnen" : "Arbeit beginnen"}
          <ChevronRight className="h-4 w-4" />
        </Link>}
      </Card>

      {access?.isLead && canOpenArea(access, "/leitung") && openFaults > 0 && (
        <Card className="flex items-center gap-3 border-warning p-3">
          <AlertTriangle className="h-6 w-6 text-warning" />
          <p className="flex-1 text-sm">
            <b>{openFaults}</b> offene Störung{openFaults === 1 ? "" : "en"}
          </p>
          <Link to="/leitung" className="text-sm underline">
            zur Übersicht
          </Link>
        </Card>
      )}

      <div className="grid grid-cols-2 gap-3 pb-2">
        {[...tiles, ...extra].filter(({ to }) => canOpenArea(access, to)).map(({ to, label, icon: I, cls }) => (
          <Link
            key={to}
            to={to}
            className="dashboard-tile space-panel flex min-h-28 min-w-0 flex-col items-start justify-center gap-3 rounded-lg border p-4 text-sm font-semibold"
          >
            <span className={`flex h-9 w-9 items-center justify-center rounded-md border ${cls}`}><I className="h-5 w-5" /></span>
            <span className="max-w-full break-words">{label}</span>
          </Link>
        ))}
      </div>
    </AppShell>
  );
}

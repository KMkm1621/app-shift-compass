import { createFileRoute } from "@tanstack/react-router";
import { useEffect, useState } from "react";
import { Square, Play, Pencil } from "lucide-react";
import { AppShell, Card, meta } from "@/components/AppShell";

export const Route = createFileRoute("/zeit")({
  head: () => meta("Zeiterfassung – SchichtZeit", "Arbeitsbeginn, Pausen und Arbeitsende erfassen."),
  component: Zeit,
});

const KEY = "schichtzeit-start";
const fmt = (ms: number) => {
  const s = Math.floor(ms / 1000);
  return [s / 3600, (s % 3600) / 60, s % 60].map((n) => String(Math.floor(n)).padStart(2, "0")).join(":");
};

function Zeit() {
  const [start, setStart] = useState<number | null>(null);
  const [now, setNow] = useState(Date.now());
  useEffect(() => {
    const v = localStorage.getItem(KEY);
    if (v) setStart(Number(v));
    const t = setInterval(() => setNow(Date.now()), 1000);
    return () => clearInterval(t);
  }, []);
  const toggle = () => {
    if (start) { localStorage.removeItem(KEY); setStart(null); }
    else { const n = Date.now(); localStorage.setItem(KEY, String(n)); setStart(n); }
  };
  return (
    <AppShell title="Zeiterfassung">
      <Card className="border-primary py-6 text-center glow">
        <p className="flex items-center justify-center gap-2 text-lg">
          <span className={`h-3 w-3 rounded-full ${start ? "bg-success" : "bg-muted-foreground"}`} />
          {start ? "Läuft" : "Gestoppt"}
        </p>
        <p className="my-2 font-mono text-5xl font-bold">{start ? fmt(now - start) : "00:00:00"}</p>
        <p className="text-sm text-muted-foreground">
          {start ? `Seit ${new Date(start).toLocaleTimeString("de-DE", { hour: "2-digit", minute: "2-digit" })} Uhr (Spätschicht)` : "Noch nicht gestartet"}
        </p>
      </Card>
      <button onClick={toggle}
        className={`flex w-full items-center justify-center gap-2 rounded-xl py-3 text-lg font-semibold ${start ? "bg-destructive" : "bg-primary"}`}>
        {start ? <Square className="h-5 w-5 fill-current" /> : <Play className="h-5 w-5 fill-current" />}
        {start ? "Arbeit beenden" : "Arbeit beginnen"}
      </button>
      <Card className="divide-y text-sm">
        {[["Schichtart", "Spätschicht"], ["Zuschläge", "+25 % (Nacht)"], ["Überstunden", "1:27 h"]].map(([a, b]) => (
          <div key={a} className="flex justify-between px-3 py-2.5"><span>{a}</span><span>{b}</span></div>
        ))}
      </Card>
      <label className="flex items-center rounded-xl border bg-card px-3">
        <input placeholder="Notiz (optional)" className="flex-1 bg-transparent py-2.5 text-sm outline-none" />
        <Pencil className="h-4 w-4 text-muted-foreground" />
      </label>
    </AppShell>
  );
}

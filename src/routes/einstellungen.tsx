import { createFileRoute } from "@tanstack/react-router";
import { useState } from "react";
import { Settings, Percent, Clock, Bell, Users, Database, Cloud, Monitor, Info, ChevronRight } from "lucide-react";
import { AppShell, Card, meta } from "@/components/AppShell";

export const Route = createFileRoute("/einstellungen")({
  head: () => meta("Einstellungen – SchichtZeit", "Zuschläge, Schichtzeiten und Mitarbeiter verwalten."),
  component: E,
});

function E() {
  const [notif, setNotif] = useState(true);
  const rows = [
    [Percent, "Zuschläge anpassen"], [Clock, "Schichtzeiten (Nacht: 22 – 06 Uhr)"], [Bell, "Benachrichtigungen"],
    [Users, "Mitarbeiterverwaltung"], [Database, "Zentraldatenbank / Server"], [Cloud, "Daten sichern (Backup)"],
    [Monitor, "Darstellung"], [Info, "App-Info & Version"],
  ] as const;
  return (
    <AppShell title="Einstellungen" icon={Settings}>
      <Card className="divide-y">
        {rows.map(([I, label]) => (
          <div key={label} className="flex items-center gap-3 px-3 py-3 text-sm">
            <I className="h-5 w-5" />
            <div className="flex-1">{label}{label.startsWith("Zentral") && <p className="text-success">● Verbunden</p>}</div>
            {label === "Benachrichtigungen" ? (
              <button onClick={() => setNotif(!notif)} aria-label="Benachrichtigungen umschalten"
                className={`h-6 w-11 rounded-full p-0.5 ${notif ? "bg-primary" : "bg-secondary"}`}>
                <span className={`block h-5 w-5 rounded-full bg-primary-foreground transition ${notif ? "translate-x-5" : ""}`} />
              </button>
            ) : <ChevronRight className="h-5 w-5" />}
          </div>
        ))}
      </Card>
    </AppShell>
  );
}

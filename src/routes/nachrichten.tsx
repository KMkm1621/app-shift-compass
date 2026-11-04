import { createFileRoute } from "@tanstack/react-router";
import { useState } from "react";
import { Mail, Pencil } from "lucide-react";
import { AppShell, Card, Segmented, meta } from "@/components/AppShell";

export const Route = createFileRoute("/nachrichten")({
  head: () => meta("Nachrichten – SchichtZeit", "Interne Nachrichten und Hinweise der Leitung."),
  component: N,
});

const msgs = [
  { f: "Abteilungsleiter", t: "08:21", m: "Linie 2 heute priorisieren.", unread: true, k: "Leitung" },
  { f: "Produktion", t: "Gestern", m: "Materiallieferung kommt um 14:00 Uhr.", k: "Intern" },
  { f: "Instandhaltung", t: "Gestern", m: "Wartung Linie 3 am Freitag.", k: "Intern" },
];

function N() {
  const [v, setV] = useState("Alle");
  return (
    <AppShell title="Nachrichten" icon={Mail}>
      <Segmented options={["Alle", "Intern", "Leitung"]} value={v} onChange={setV} />
      <Card className="divide-y">
        {msgs.filter((x) => v === "Alle" || x.k === v).map((x) => (
          <div key={x.f} className="flex gap-3 p-3">
            <span className={`mt-1.5 h-3 w-3 shrink-0 rounded-full ${x.unread ? "bg-primary" : "bg-muted-foreground"}`} />
            <div className="flex-1"><p className="font-bold">{x.f}</p><p className="text-sm">{x.m}</p></div>
            <span className="text-xs text-muted-foreground">{x.t}</span>
          </div>
        ))}
      </Card>
      <button aria-label="Neue Nachricht" className="fixed bottom-20 right-6 rounded-full bg-primary p-4 glow"><Pencil className="h-5 w-5" /></button>
    </AppShell>
  );
}

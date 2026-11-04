import { createFileRoute } from "@tanstack/react-router";
import { useState } from "react";
import { AppShell, Card, Segmented, meta } from "@/components/AppShell";

export const Route = createFileRoute("/schichtplan")({
  head: () => meta("Schichtplan – SchichtZeit", "Wochen- und Monatsübersicht der Schichten."),
  component: Plan,
});

const days = [
  ["Mo, 03.11.", "Frühschicht", "06:00 – 14:00", "text-early"],
  ["Di, 04.11.", "Spätschicht", "14:00 – 22:00", "text-late", true],
  ["Mi, 05.11.", "Spätschicht", "14:00 – 22:00", "text-late"],
  ["Do, 06.11.", "Nachtschicht", "22:00 – 06:00", "text-night"],
  ["Fr, 07.11.", "Nachtschicht", "22:00 – 06:00", "text-night"],
  ["Sa, 08.11.", "Frei", "", ""],
  ["So, 09.11.", "Frei", "", ""],
] as const;

function Plan() {
  const [v, setV] = useState("Woche");
  return (
    <AppShell title="Schichtplan">
      <Segmented options={["Woche", "Monat"]} value={v} onChange={setV} />
      <p className="text-center font-semibold">KW 45 (03.11. – 09.11.)</p>
      <Card className="divide-y overflow-hidden">
        {days.map(([d, s, t, c, today]) => (
          <div key={d} className={`grid grid-cols-2 px-3 py-2 text-sm ${today ? "bg-primary/40" : ""}`}>
            <span className="self-center">{d}</span>
            <div><p className={c}>{s}</p>{t && <p className="text-xs">{t}</p>}</div>
          </div>
        ))}
      </Card>
    </AppShell>
  );
}

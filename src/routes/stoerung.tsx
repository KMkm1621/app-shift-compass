import { createFileRoute } from "@tanstack/react-router";
import { useState } from "react";
import { AlertTriangle, Camera, Send } from "lucide-react";
import { AppShell, meta } from "@/components/AppShell";

export const Route = createFileRoute("/stoerung")({
  head: () => meta("Störung melden – SchichtZeit", "Maschinenstörungen schnell an die Leitung melden."),
  component: S,
});

const field = "w-full rounded-lg border bg-card px-3 py-2.5 text-sm outline-none";

function S() {
  const [prio, setPrio] = useState("Mittel");
  const [sent, setSent] = useState(false);
  return (
    <AppShell title="Störung melden" icon={AlertTriangle}>
      <label className="block text-sm font-semibold">Linie
        <select defaultValue="Linie 2" className={`${field} mt-1`}><option>Linie 1</option><option>Linie 2</option><option>Linie 3</option></select>
      </label>
      <label className="block text-sm font-semibold">Maschine
        <select defaultValue="Verpackung" className={`${field} mt-1`}><option>Abwicklung</option><option>Druckwerk</option><option>Verpackung</option><option>Schneidstation</option></select>
      </label>
      <div className="text-sm font-semibold">Priorität
        <div className="mt-1 grid grid-cols-3 gap-2">
          {["Niedrig", "Mittel", "Hoch"].map((p) => (
            <button key={p} onClick={() => setPrio(p)}
              className={`rounded-lg border py-2 font-normal ${prio === p ? (p === "Hoch" ? "bg-destructive" : "bg-primary") : p === "Hoch" ? "text-destructive bg-card" : "bg-card"}`}>{p}</button>
          ))}
        </div>
      </div>
      <label className="block text-sm font-semibold">Beschreibung
        <textarea rows={4} className={`${field} mt-1`} placeholder="Was ist passiert?" />
      </label>
      <button className="flex w-full items-center justify-center gap-2 rounded-lg border bg-card py-2.5 text-sm"><Camera className="h-4 w-4" />Foto hinzufügen</button>
      <button onClick={() => setSent(true)} className="flex w-full items-center justify-center gap-2 rounded-lg bg-primary py-3 font-semibold glow">
        <Send className="h-4 w-4" />{sent ? "Störung gesendet ✓" : "Störung senden"}
      </button>
    </AppShell>
  );
}

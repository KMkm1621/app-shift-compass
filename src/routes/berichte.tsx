import { createFileRoute } from "@tanstack/react-router";
import { FileText, Factory, Send } from "lucide-react";
import { AppShell, meta } from "@/components/AppShell";

export const Route = createFileRoute("/berichte")({
  head: () => meta("Wochenbericht – SchichtZeit", "Wochenbericht im Format DIN A6 erstellen und versenden."),
  component: B,
});

const rows = [["Arbeitszeit gesamt:", "168,0 h"], ["Überstunden:", "12,5 h"], ["Nachtzuschlag (25 %):", "31,25 €"], ["Schichtzuschlag:", "11,13 €"], ["Zuschläge gesamt:", "42,38 €"]];

function B() {
  return (
    <AppShell title="Wochenbericht (DIN A6)" icon={FileText}>
      <div className="space-y-3 rounded-xl bg-paper p-4 text-paper-foreground">
        <div className="text-center">
          <p className="flex items-center justify-center gap-2 text-lg font-bold"><Factory className="h-6 w-6" />SchichtZeit App</p>
          <p className="font-bold">Wochenbericht</p>
          <p className="text-xs">KW 45 (03.11. – 09.11.2026)</p>
        </div>
        <div className="divide-y divide-paper-foreground/20 text-xs">
          <div className="flex justify-between py-1"><span>Mitarbeiter:</span><span>Korbinian Bräuner</span></div>
          {rows.map(([a, b]) => <div key={a} className="flex justify-between py-1"><span>{a}</span><b>{b}</b></div>)}
          <div className="flex justify-between rounded bg-primary/20 px-2 py-1 font-bold"><span>Gesamtvergütung (Zuschläge):</span><span>42,38 €</span></div>
        </div>
        <p className="ml-auto w-1/2 border-t border-paper-foreground/40 pt-1 text-center text-[10px]">Unterschrift Mitarbeiter</p>
        <button onClick={() => window.print()} className="flex w-full items-center justify-center gap-2 rounded-lg bg-primary py-2.5 text-sm font-semibold text-primary-foreground"><FileText className="h-4 w-4" />PDF erstellen</button>
        <button className="flex w-full items-center justify-center gap-2 rounded-lg bg-accent py-2.5 text-sm font-semibold text-accent-foreground"><Send className="h-4 w-4" />An Abteilungsleiter senden</button>
      </div>
    </AppShell>
  );
}

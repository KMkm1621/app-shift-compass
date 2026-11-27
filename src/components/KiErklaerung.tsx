import { useState } from "react";
import { useMutation } from "@tanstack/react-query";
import { useServerFn } from "@tanstack/react-start";
import { Sparkles } from "lucide-react";
import { erklaereZuschlaege } from "@/lib/ki-erklaerung.functions";
import { fmtDate, fmtEuro, fmtHMin, fmtTime, summarise, type Break, type Entry, type Zuschlaege } from "@/lib/time";

export function KiErklaerung({ entries, breaks, zus }: { entries: Entry[]; breaks: Break[]; zus: Zuschlaege }) {
  const done = entries.filter((e) => e.ends_at);
  const [sel, setSel] = useState<string[] | null>(null);
  const chosen = sel ?? done.map((e) => e.id);
  const fn = useServerFn(erklaereZuschlaege);
  const ask = useMutation({
    mutationFn: async () => {
      const es = done.filter((e) => chosen.includes(e.id));
      const sum = summarise(es, breaks, Date.now(), zus);
      const text = `Stundenlohn: ${fmtEuro(zus.stunden_lohn)}
Schichten:
${es.map((e) => `- ${new Date(e.starts_at).toLocaleDateString("de-DE", { weekday: "long" })} ${fmtDate(e.starts_at)} ${fmtTime(e.starts_at)}–${fmtTime(e.ends_at!)}`).join("\n")}
Arbeitszeit: ${fmtHMin(sum.worked)}, davon Nacht (${zus.nacht_von}–${zus.nacht_bis}): ${fmtHMin(sum.night)}, Überstunden: ${fmtHMin(sum.overtime)}
Nachtzuschlag ${zus.nacht_pct} %: ${fmtEuro(sum.nightEuro)}
Überstundenzuschlag ${zus.ueberstd_pct} %: ${fmtEuro(sum.overtimeEuro)}
${sum.extras.map((x) => `${x.name} ${x.pct} %: ${fmtHMin(x.minutes)}, ${fmtEuro(x.euro)}`).join("\n")}
Zuschläge gesamt brutto: ${fmtEuro(sum.totalEuro)}`;
      const r = await fn({ data: { text } });
      if (r.error) throw new Error(r.error);
      return r.text;
    },
  });
  return (
    <div className="space-y-2 rounded-xl border border-primary/40 bg-card p-3 text-sm">
      <p className="flex items-center gap-2 font-semibold"><Sparkles className="h-5 w-5 text-primary" /> KI-Erklärung: steuerfrei oder steuerpflichtig?</p>
      {done.length === 0 && <p className="text-xs text-muted-foreground">Diese Woche gibt es noch keine abgeschlossenen Schichten.</p>}
      {done.map((e) => (
        <label key={e.id} className="flex items-center gap-2 text-xs">
          <input type="checkbox" checked={chosen.includes(e.id)} onChange={() => setSel(chosen.includes(e.id) ? chosen.filter((c) => c !== e.id) : [...chosen, e.id])} />
          {fmtDate(e.starts_at)} {fmtTime(e.starts_at)}–{fmtTime(e.ends_at!)} Uhr
        </label>
      ))}
      <button disabled={chosen.length === 0 || ask.isPending} onClick={() => ask.mutate()} className="w-full rounded-lg bg-primary py-2.5 font-semibold text-primary-foreground disabled:opacity-60">
        {ask.isPending ? "Erklärung wird erstellt…" : "Erklärung erstellen"}
      </button>
      {ask.isError && <p className="text-xs text-destructive">{ask.error.message}</p>}
      {ask.data && <p className="whitespace-pre-line text-xs">{ask.data}</p>}
      <p className="text-[10px] text-muted-foreground">Schätzung zum Verstehen – verbindlich ist nur Ihre Lohnabrechnung.</p>
    </div>
  );
}

import { useEffect, useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Gauge } from "lucide-react";
import { Card } from "@/components/AppShell";
import { machinesOptions, zuschlaegeOptions } from "@/lib/data";
import { DEFAULT_ZUSCHLAEGE } from "@/lib/time";
import { supabase } from "@/integrations/supabase/client";

const field = "w-full rounded-lg border bg-card px-2 py-1.5 text-sm outline-none";

export function DevSettings() {
  const qc = useQueryClient();
  const { data: z } = useQuery(zuschlaegeOptions);
  const { data: machines = [] } = useQuery(machinesOptions);
  const [zus, setZus] = useState(DEFAULT_ZUSCHLAEGE);
  const [warn, setWarn] = useState<Record<string, number>>({});
  const [msg, setMsg] = useState<string | null>(null);
  useEffect(() => setZus(z ?? DEFAULT_ZUSCHLAEGE), [z]);
  useEffect(() => setWarn(Object.fromEntries(machines.map((m) => [m.id, m.warn_pct]))), [machines]);

  const save = useMutation({
    mutationFn: async () => {
      const nums = [zus.nacht_pct, zus.ueberstd_pct, zus.stunden_lohn, zus.tag_soll_stunden, zus.woche_soll_stunden];
      if (nums.some((n) => !Number.isFinite(n) || n < 0)) throw new Error("Bitte nur Zahlen ab 0 eintragen.");
      if (Object.values(warn).some((n) => !Number.isFinite(n) || n < 0 || n > 100)) throw new Error("Warngrenzen müssen zwischen 0 und 100 % liegen.");
      const { error } = await supabase.from("app_settings").update({ value: zus, updated_at: new Date().toISOString() }).eq("key", "zuschlaege");
      if (error) throw error;
      for (const m of machines) {
        if (warn[m.id] !== m.warn_pct) {
          const { error: e } = await supabase.from("machines").update({ warn_pct: warn[m.id] ?? m.warn_pct }).eq("id", m.id);
          if (e) throw e;
        }
      }
    },
    onSuccess: () => {
      setMsg("Gespeichert");
      qc.invalidateQueries({ queryKey: ["settings"] });
      qc.invalidateQueries({ queryKey: ["machines"] });
    },
  });

  const num = (label: string, k: "nacht_pct" | "ueberstd_pct" | "stunden_lohn" | "tag_soll_stunden" | "woche_soll_stunden", step = "1") => (
    <label>
      {label}
      <input aria-label={label} className={`${field} mt-1`} type="number" step={step} value={zus[k]} onChange={(e) => { setMsg(null); setZus({ ...zus, [k]: Number(e.target.value) }); }} />
    </label>
  );

  return (
    <Card className="p-3">
      <p className="mb-2 flex items-center gap-2 text-sm font-semibold"><Gauge className="h-5 w-5" /> Einstellungen & Grenzwerte</p>
      <div className="grid grid-cols-2 gap-2 text-xs">
        {num("Stundenlohn (€)", "stunden_lohn", "0.01")}
        {num("Nachtzuschlag %", "nacht_pct")}
        {num("Überstundenzuschlag %", "ueberstd_pct")}
        {num("Soll pro Tag (h)", "tag_soll_stunden", "0.5")}
        {num("Soll pro Woche (h)", "woche_soll_stunden", "0.5")}
        <label>Nacht von<input aria-label="Nacht von" className={`${field} mt-1`} type="time" value={zus.nacht_von} onChange={(e) => setZus({ ...zus, nacht_von: e.target.value })} /></label>
        <label>Nacht bis<input aria-label="Nacht bis" className={`${field} mt-1`} type="time" value={zus.nacht_bis} onChange={(e) => setZus({ ...zus, nacht_bis: e.target.value })} /></label>
      </div>
      <p className="mt-3 text-sm font-semibold">Warnung „Material fast leer“ ab</p>
      {machines.length === 0 && <p className="text-xs text-muted-foreground">Noch keine Maschinen angelegt.</p>}
      <div className="mt-1 space-y-1 text-xs">
        {machines.map((m) => (
          <label key={m.id} className="grid grid-cols-[minmax(0,1fr)_5rem_auto] items-center gap-2">
            <span className="min-w-0 truncate">{m.name}</span>
            <input aria-label={`Warngrenze ${m.name}`} className={field} type="number" min="0" max="100" value={warn[m.id] ?? m.warn_pct} onChange={(e) => { setMsg(null); setWarn({ ...warn, [m.id]: Number(e.target.value) }); }} />
            <span>%</span>
          </label>
        ))}
      </div>
      <button onClick={() => save.mutate()} disabled={save.isPending} className="mt-3 w-full rounded-lg bg-primary py-2.5 text-sm font-semibold text-primary-foreground disabled:opacity-60">
        Einstellungen speichern
      </button>
      {save.isError && <p className="mt-1 text-xs text-destructive">{save.error.message}</p>}
      {msg && <p className="mt-1 text-xs text-success">{msg}</p>}
    </Card>
  );
}

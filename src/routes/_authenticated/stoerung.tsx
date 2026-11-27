import { requireArea } from "@/lib/area-guard";
import { createFileRoute, Link } from "@tanstack/react-router";
import { useMemo, useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { AlertTriangle, Send } from "lucide-react";
import { AppShell, Card, Segmented, meta } from "@/components/AppShell";
import { useAccess } from "@/lib/access";
import { faultsOptions, machinesOptions } from "@/lib/data";
import { fmtDate, fmtTime } from "@/lib/time";
import { supabase } from "@/integrations/supabase/client";

export const Route = createFileRoute("/_authenticated/stoerung")({
  beforeLoad: () => requireArea("stoerung"),
  head: () => meta("Störung melden – SchichtZeit", "Maschinenstörungen schnell an die Leitung melden."),
  component: Stoerung,
});

const field =
  "w-full rounded-lg border bg-card px-3 py-2.5 text-sm outline-none focus:ring-2 focus:ring-ring";
const STEPS = ["gemeldet", "in_bearbeitung", "maschine_erreicht", "behoben"] as const;
const LABELS: Record<string, string> = {
  gemeldet: "Störung gemeldet",
  in_bearbeitung: "In Bearbeitung",
  maschine_erreicht: "Maschine erreicht",
  behoben: "Störung behoben",
};

function Stoerung() {
  const { data: access } = useAccess();
  const queryClient = useQueryClient();
  const { data: machines = [] } = useQuery(machinesOptions);
  const { data: faults = [] } = useQuery(faultsOptions);
  const [line, setLine] = useState("1");
  const [machineId, setMachineId] = useState("");
  const [prio, setPrio] = useState("mittel");
  const [text, setText] = useState("");
  const [done, setDone] = useState(false);

  const lines = useMemo(() => [...new Set(machines.map((m) => m.line))].sort(), [machines]);
  const shown = machines.filter((m) => String(m.line) === line);
  const machine = shown.find((m) => m.id === machineId) ?? shown[0];

  const send = useMutation({
    mutationFn: async () => {
      if (!access || !machine) return;
      const { error } = await supabase.from("faults").insert({
        machine_id: machine.id,
        machine_name: machine.name,
        line: machine.line,
        description: text.trim(),
        priority: prio,
        reported_by: access.userId,
      });
      if (error) throw error;
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["faults"] });
      setText("");
      setDone(true);
    },
  });

  return (
    <AppShell title="Störung melden" icon={AlertTriangle}>
      <label className="block text-sm font-semibold">
        Linie
        <select
          className={`${field} mt-1`}
          value={line}
          onChange={(e) => {
            setLine(e.target.value);
            setMachineId("");
          }}
        >
          {(lines.length ? lines : [1, 2, 3]).map((l) => (
            <option key={l} value={String(l)}>
              Linie {l}
            </option>
          ))}
        </select>
      </label>

      <label className="block text-sm font-semibold">
        Maschine
        <select className={`${field} mt-1`} value={machine?.id ?? ""} onChange={(e) => setMachineId(e.target.value)}>
          {shown.length === 0 && <option value="">Keine Maschine in dieser Linie</option>}
          {shown.map((m) => (
            <option key={m.id} value={m.id}>
              {m.name}
            </option>
          ))}
        </select>
      </label>

      <div className="text-sm font-semibold">
        Priorität
        <div className="mt-1 grid grid-cols-3 gap-2">
          {["niedrig", "mittel", "hoch"].map((p) => (
            <button
              key={p}
              onClick={() => setPrio(p)}
              className={`rounded-lg border py-2 font-normal capitalize ${
                prio === p ? (p === "hoch" ? "bg-destructive" : "bg-primary") : p === "hoch" ? "bg-card text-destructive" : "bg-card"
              }`}
            >
              {p}
            </button>
          ))}
        </div>
      </div>

      <label className="block text-sm font-semibold">
        Beschreibung
        <textarea
          rows={4}
          className={`${field} mt-1`}
          placeholder="Was ist passiert?"
          value={text}
          onChange={(e) => setText(e.target.value)}
        />
      </label>

      <button
        onClick={() => send.mutate()}
        disabled={!text.trim() || !machine || send.isPending}
        className="flex w-full items-center justify-center gap-2 rounded-lg bg-primary py-3 font-semibold glow disabled:opacity-60"
      >
        <Send className="h-4 w-4" />
        {send.isPending ? "Wird gesendet …" : done ? "Erneut melden" : "Störung senden"}
      </button>
      {send.isError && <p className="text-sm text-destructive">{String(send.error.message)}</p>}
      {done && !send.isPending && (
        <p className="rounded-lg bg-success/15 p-2.5 text-sm text-success">
          Meldung ist gespeichert und bei der Leitung sichtbar.
        </p>
      )}

      <Card className="divide-y">
        <p className="px-3 pt-3 pb-1 text-sm font-semibold">Meine Meldungen</p>
        {faults.filter((f) => f.reported_by === access?.userId).length === 0 && (
          <p className="px-3 pb-3 text-sm text-muted-foreground">Noch keine Meldungen.</p>
        )}
        {faults
          .filter((f) => f.reported_by === access?.userId)
          .slice(0, 6)
          .map((f) => (
            <div key={f.id} className="px-3 py-2.5 text-sm">
              <div className="flex items-center justify-between">
                <b>
                  {f.machine_name} (Linie {f.line})
                </b>
                <span className="text-xs text-muted-foreground">
                  {fmtDate(f.reported_at)}, {fmtTime(f.reported_at)}
                </span>
              </div>
              <p className="text-muted-foreground">{f.description}</p>
              <div className="mt-1 flex flex-wrap gap-1">
                {STEPS.map((s) => (
                  <span
                    key={s}
                    className={`rounded-full px-2 py-0.5 text-[11px] ${
                      s === f.status ? "bg-primary text-primary-foreground" : "bg-secondary text-muted-foreground"
                    }`}
                  >
                    {LABELS[s]}
                  </span>
                ))}
              </div>
            </div>
          ))}
      </Card>

      {access?.isLead && (
        <Link to="/leitung" className="block rounded-xl border bg-card py-3 text-center text-sm">
          Alle Störungen in der Leitungspflicht
        </Link>
      )}
    </AppShell>
  );
}

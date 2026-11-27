import { requireArea } from "@/lib/area-guard";
import { createFileRoute } from "@tanstack/react-router";
import { useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { AlertTriangle, ChevronRight, Plus, Settings, Users, X } from "lucide-react";
import { AppShell, Card, Segmented, meta } from "@/components/AppShell";
import { useAccess } from "@/lib/access";
import { machinesOptions } from "@/lib/data";
import type { Machine } from "@/lib/data";
import { supabase } from "@/integrations/supabase/client";

export const Route = createFileRoute("/_authenticated/maschinen")({
  beforeLoad: () => requireArea("maschinen"),
  head: () => meta("Maschinen – SchichtZeit", "Status und Materialvorrat aller Maschinen."),
  component: Maschinen,
});

const field =
  "w-full rounded-lg border bg-card px-3 py-2 text-sm outline-none focus:ring-2 focus:ring-ring";
const STATUSES = ["läuft", "stillstand", "wartung"] as const;

const pct = (m: Machine) =>
  m.target > 0 ? Math.max(0, Math.min(100, Math.round((m.stock / m.target) * 100))) : 0;

type MachinePatch = { status?: string; stock?: number; target?: number };

function Maschinen() {
  const { data: access } = useAccess();
  const queryClient = useQueryClient();
  const { data: machines = [] } = useQuery(machinesOptions);
  const [adding, setAdding] = useState(false);
  const [openId, setOpenId] = useState<string | null>(null);
  const [draft, setDraft] = useState({ name: "", line: "1", status: "läuft", stock: "0", target: "100", warn: "20", unit: "Stk." });

  const refresh = () => queryClient.invalidateQueries({ queryKey: ["machines"] });

  const add = useMutation({
    mutationFn: async () => {
      const { error } = await supabase.from("machines").insert({
        name: draft.name.trim(),
        line: Number(draft.line),
        status: draft.status,
        stock: Number(draft.stock),
        target: Number(draft.target),
        warn_pct: Number(draft.warn),
        unit: draft.unit.trim() || "Stk.",
        created_by: access?.userId ?? null,
      });
      if (error) throw error;
    },
    onSuccess: () => {
      refresh();
      setAdding(false);
      setDraft({ name: "", line: "1", status: "läuft", stock: "0", target: "100", warn: "20", unit: "Stk." });
    },
  });

  const save = useMutation({
    mutationFn: async ({ id, patch }: { id: string; patch: MachinePatch }) => {
      const { error } = await supabase.from("machines").update(patch).eq("id", id);
      if (error) throw error;
    },
    onSuccess: refresh,
  });

  const remove = useMutation({
    mutationFn: async (id: string) => {
      const { error } = await supabase.from("machines").delete().eq("id", id);
      if (error) throw error;
    },
    onSuccess: (_d, id) => {
      setOpenId(null);
      refresh();
    },
  });

  const toggleAssign = useMutation({
    mutationFn: async ({ id, assigned }: { id: string; assigned: boolean }) => {
      if (!access) return;
      const { error } = assigned
        ? await supabase
            .from("machine_assignments")
            .delete()
            .eq("machine_id", id)
            .eq("user_id", access.userId)
        : await supabase.from("machine_assignments").insert({ machine_id: id, user_id: access.userId });
      if (error) throw error;
    },
    onSuccess: refresh,
  });

  return (
    <AppShell title="Maschinen" icon={Settings}>
      <button
        onClick={() => setAdding(!adding)}
        className="flex w-full items-center justify-center gap-2 rounded-xl bg-primary py-3 font-semibold glow"
      >
        <Plus className="h-5 w-5" />
        {adding ? "Abbrechen" : "Maschine hinzufügen"}
      </button>

      {adding && (
        <Card className="space-y-2 p-3">
          <input className={field} placeholder="Name der Maschine" value={draft.name} onChange={(e) => setDraft({ ...draft, name: e.target.value })} />
          <div className="grid grid-cols-2 gap-2">
            <label className="text-xs">
              Linie
              <select className={`${field} mt-1`} value={draft.line} onChange={(e) => setDraft({ ...draft, line: e.target.value })}>
                {[1, 2, 3, 4, 5].map((n) => (
                  <option key={n}>{n}</option>
                ))}
              </select>
            </label>
            <label className="text-xs">
              Status
              <select className={`${field} mt-1`} value={draft.status} onChange={(e) => setDraft({ ...draft, status: e.target.value })}>
                {STATUSES.map((s) => (
                  <option key={s}>{s}</option>
                ))}
              </select>
            </label>
            <label className="text-xs">
              Vorrat jetzt
              <input className={`${field} mt-1`} type="number" value={draft.stock} onChange={(e) => setDraft({ ...draft, stock: e.target.value })} />
            </label>
            <label className="text-xs">
              Vorrat voll
              <input className={`${field} mt-1`} type="number" value={draft.target} onChange={(e) => setDraft({ ...draft, target: e.target.value })} />
            </label>
            <label className="text-xs">
              Warnen unter %
              <input className={`${field} mt-1`} type="number" value={draft.warn} onChange={(e) => setDraft({ ...draft, warn: e.target.value })} />
            </label>
            <label className="text-xs">
              Einheit
              <input className={`${field} mt-1`} value={draft.unit} onChange={(e) => setDraft({ ...draft, unit: e.target.value })} />
            </label>
          </div>
          <button
            onClick={() => add.mutate()}
            disabled={!draft.name.trim() || add.isPending}
            className="w-full rounded-lg bg-primary py-2.5 text-sm font-semibold disabled:opacity-60"
          >
            Speichern
          </button>
          {add.isError && <p className="text-sm text-destructive">{String(add.error.message)}</p>}
        </Card>
      )}

      {machines.length === 0 && !adding && (
        <p className="rounded-xl border bg-card p-4 text-center text-sm text-muted-foreground">
          Noch keine Maschinen. Tippen Sie oben auf „Maschine hinzufügen“.
        </p>
      )}

      {machines.map((m) => {
        const p = pct(m);
        const low = p <= m.warn_pct;
        const open = openId === m.id;
        const assigned = m.machine_assignments?.some((a) => a.user_id === access?.userId);
        return (
          <Card key={m.id} className="overflow-hidden">
            <button className="flex w-full items-center gap-3 p-3 text-left" onClick={() => setOpenId(open ? null : m.id)}>
              <span
                className={`mt-1 h-4 w-4 shrink-0 self-start rounded-full ${
                  m.status === "läuft" ? "bg-success" : m.status === "wartung" ? "bg-warning" : "bg-destructive"
                }`}
              />
              <div className="flex-1 text-sm">
                <p className="text-base">
                  <b>{m.name}</b> (Linie {m.line})
                </p>
                <p className={low ? "text-warning" : "text-muted-foreground"}>
                  {low ? "Material fast leer!" : m.status === "läuft" ? "● Läuft" : `● ${m.status}`}
                </p>
                <div className="mt-1 flex items-center gap-2">
                  <div className="h-1.5 flex-1 rounded-full bg-secondary">
                    <div className={`h-full rounded-full ${p > m.warn_pct ? "bg-success" : "bg-warning"}`} style={{ width: `${p}%` }} />
                  </div>
                  <span className="text-xs">
                    {m.stock.toLocaleString("de-DE")} / {m.target.toLocaleString("de-DE")} {m.unit}
                  </span>
                </div>
                <p className="mt-1 text-xs text-muted-foreground">
                  {m.machine_assignments?.length ? `${m.machine_assignments.length} Mitarbeiter zugewiesen` : "Niemand zugewiesen"}
                </p>
              </div>
              <ChevronRight className={`h-5 w-5 shrink-0 transition ${open ? "rotate-90" : ""}`} />
            </button>

            {open && (
              <div className="space-y-3 border-t p-3 text-sm">
                <div>
                  <p className="mb-1 text-xs font-semibold text-muted-foreground">Status</p>
                  <Segmented
                    options={[...STATUSES]}
                    value={m.status}
                    onChange={(status) => save.mutate({ id: m.id, patch: { status } })}
                  />
                </div>
                <div className="grid grid-cols-2 gap-2">
                  <label className="text-xs">
                    Vorrat jetzt
                    <input
                      className={`${field} mt-1`}
                      type="number"
                      defaultValue={m.stock}
                      onBlur={(e) => save.mutate({ id: m.id, patch: { stock: Number(e.target.value) } })}
                    />
                  </label>
                  <label className="text-xs">
                    Vorrat voll
                    <input
                      className={`${field} mt-1`}
                      type="number"
                      defaultValue={m.target}
                      onBlur={(e) => save.mutate({ id: m.id, patch: { target: Number(e.target.value) } })}
                    />
                  </label>
                </div>
                <div className="flex gap-2">
                  <button
                    onClick={() => toggleAssign.mutate({ id: m.id, assigned: !!assigned })}
                    className="flex flex-1 items-center justify-center gap-2 rounded-lg border bg-secondary py-2 text-sm font-semibold"
                  >
                    <Users className="h-4 w-4" />
                    {assigned ? "Von mir abmelden" : "Mir zuweisen"}
                  </button>
                  {access?.isLead && (
                    <button
                      onClick={() => remove.mutate(m.id)}
                      className="flex items-center justify-center gap-1 rounded-lg border border-destructive px-3 py-2 text-sm"
                    >
                      <X className="h-4 w-4" /> Löschen
                    </button>
                  )}
                </div>
                {low && (
                  <p className="flex items-center gap-2 rounded-lg bg-warning/15 p-2 text-warning">
                    <AlertTriangle className="h-4 w-4" /> Vorrat unter {m.warn_pct} % – nachfüllen.
                  </p>
                )}
                {save.isError && <p className="text-destructive">{String(save.error.message)}</p>}
              </div>
            )}
          </Card>
        );
      })}
    </AppShell>
  );
}

import { requireArea } from "@/lib/area-guard";
import { createFileRoute, Link } from "@tanstack/react-router";
import { useMemo, useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { AlertTriangle, ShieldCheck, Send, Users } from "lucide-react";
import { AppShell, Card, Segmented, meta } from "@/components/AppShell";
import { useAccess } from "@/lib/access";
import {
  faultsOptions,
  machinesOptions,
  messagesOptions,
  teamAssignmentsOptions,
  teamOptions,
  teamWorkOptions,
  zuschlaegeOptions,
} from "@/lib/data";
import type { Fault } from "@/lib/data";
import { DAY, DEFAULT_ZUSCHLAEGE, dayStart, fmtHMin, fmtTime, summarise, weekStart } from "@/lib/time";
import { supabase } from "@/integrations/supabase/client";
import { Invites } from "@/components/Invites";
import { Button } from "@/components/ui/button";
import { changeUserRole, ROLE_LABELS, type Role } from "@/lib/roles";

export const Route = createFileRoute("/_authenticated/_leitung/leitung")({
  beforeLoad: () => requireArea("leitung"),
  head: () => meta("Leitung – SchichtZeit", "Mitarbeiter, Maschinen, Störungen und Notizen im Blick."),
  component: Leitung,
});

const STEPS = ["gemeldet", "in_bearbeitung", "maschine_erreicht", "behoben"] as const;
const LABELS: Record<string, string> = {
  gemeldet: "gemeldet",
  in_bearbeitung: "in Bearbeitung",
  maschine_erreicht: "Maschine erreicht",
  behoben: "behoben",
};

function Leitung() {
  const { data: access } = useAccess();
  const queryClient = useQueryClient();
  const { data: team = [] } = useQuery(teamOptions);
  const { data: machines = [] } = useQuery(machinesOptions);
  const { data: faults = [] } = useQuery(faultsOptions);
  const { data: msgs = [] } = useQuery(messagesOptions);
  const { data: z } = useQuery(zuschlaegeOptions);
  const zus = z ?? DEFAULT_ZUSCHLAEGE;

  const todayFrom = dayStart(Date.now());
  const { data: teamWork = [] } = useQuery(teamWorkOptions(todayFrom, todayFrom + DAY));
  const { data: plan = [] } = useQuery(teamAssignmentsOptions(weekStart(Date.now()), 7));
  const [note, setNote] = useState("");
  const [who, setWho] = useState("");
  const grantRole = useMutation({
    mutationFn: changeUserRole,
    onSuccess: async () => {
      await Promise.all([
        queryClient.invalidateQueries({ queryKey: ["team"] }),
        queryClient.invalidateQueries({ queryKey: ["access"] }),
      ]);
    },
  });

  const byPerson = useMemo(() => {
    const map = new Map<string, { worked: number; overtime: number; open: boolean }>();
    for (const p of team) {
      const rows = teamWork.filter((e) => e.user_id === p.id);
      const s = summarise(rows, [], Date.now(), zus);
      map.set(p.id, { worked: s.worked, overtime: s.overtime, open: rows.some((e) => !e.ends_at) });
    }
    return map;
  }, [team, teamWork, zus]);

  const setStatus = useMutation({
    mutationFn: async ({ id, status }: { id: string; status: Fault["status"] }) => {
      const iso = new Date().toISOString();
      const handled_by = access?.userId ?? null;
      const { error } =
        status === "behoben"
          ? await supabase
              .from("faults")
              .update({ status, updated_at: iso, handled_by, resolved_at: iso })
              .eq("id", id)
          : await supabase
              .from("faults")
              .update({ status, updated_at: iso, handled_by })
              .eq("id", id);
      if (error) throw error;
    },
    onSuccess: () => queryClient.invalidateQueries({ queryKey: ["faults"] }),
  });

  const postNote = useMutation({
    mutationFn: async () => {
      if (!access) return;
      const { error } = await supabase
        .from("messages")
        .insert({ author_id: access.userId, body: note.trim(), kind: "ansage" });
      if (error) throw error;
    },
    onSuccess: () => {
      setNote("");
      queryClient.invalidateQueries({ queryKey: ["messages"] });
    },
  });

  const assign = useMutation({
    mutationFn: async ({ userId, date, shift }: { userId: string; date: string; shift: string }) => {
      const { error } = await supabase
        .from("shift_assignments")
        .upsert({ user_id: userId, work_date: date, shift_key: shift }, { onConflict: "user_id,work_date" });
      if (error) throw error;
    },
    onSuccess: () => queryClient.invalidateQueries({ queryKey: ["plan"] }),
  });

  const openFaults = faults.filter((f) => f.status !== "behoben");
  const todayIso = new Date().toISOString().slice(0, 10);

  return (
    <AppShell title="Leitung" icon={ShieldCheck}>
      <Invites />
      <Card className="p-3">
        <p className="mb-2 flex items-center gap-2 text-sm font-semibold"><ShieldCheck className="h-5 w-5" /> Rollen vergeben</p>
        {team.map((person) => {
          const developer = person.user_roles.some((r) => r.role === "entwicklung");
          return <div key={person.id} className="space-y-2 border-t py-3 text-sm">
            <div className="min-w-0"><b className="break-words">{person.display_name}</b><p className="text-xs text-muted-foreground">{person.user_roles.map((r) => ROLE_LABELS[r.role as Role]).join(" · ") || "Keine Rolle"}</p></div>
            <div className="flex flex-wrap gap-2">{(["mitarbeiter", "schichtleitung"] as const).map((role) => {
              const assigned = person.user_roles.some((r) => r.role === role);
              return <Button key={role} size="sm" variant="outline" aria-label={`${ROLE_LABELS[role]} vergeben für ${person.display_name}`}
                disabled={grantRole.isPending || assigned || (!access?.isDev && (developer || person.id === access?.userId))}
                onClick={() => grantRole.mutate({ userId: person.id, role, enabled: true })}>
                {ROLE_LABELS[role]} {developer && !access?.isDev ? "· Geschützt" : assigned ? "· Vergeben" : "+"}
              </Button>;
            })}</div>
          </div>;
        })}
        {grantRole.isError && <p role="alert" className="text-xs text-destructive">{grantRole.error.message}</p>}
        {grantRole.isSuccess && <p role="status" className="text-xs text-success">Rolle gespeichert.</p>}
      </Card>
      <Card className="p-3">
        <p className="mb-2 flex items-center gap-2 text-sm font-semibold">
          <Users className="h-5 w-5" /> Mitarbeiter heute
        </p>
        {team.length === 0 && <p className="text-sm text-muted-foreground">Noch keine Konten angelegt.</p>}
        <div className="divide-y">
          {team.map((p) => {
            const s = byPerson.get(p.id);
            const shift = plan.find((a) => a.user_id === p.id && a.work_date === todayIso)?.shift_key ?? "frei";
            return (
              <div key={p.id} className="flex items-center gap-2 py-2 text-sm">
                <span className={`h-2.5 w-2.5 rounded-full ${s?.open ? "bg-success" : "bg-muted-foreground"}`} />
                <div className="flex-1">
                  <p className="font-semibold">
                    {p.display_name} {!p.active && <span className="text-xs text-destructive">(deaktiviert)</span>}
                  </p>
                  <p className="text-xs text-muted-foreground">
                    {s ? `${fmtHMin(s.worked)} • Überstunden ${fmtHMin(s.overtime)}` : "keine Zeit erfasst"} •{" "}
                    {shift === "frei" ? "frei" : shift}
                  </p>
                </div>
                <select
                  className="rounded-lg border bg-card px-2 py-1 text-xs"
                  value={shift}
                  onChange={(e) => assign.mutate({ userId: p.id, date: todayIso, shift: e.target.value })}
                >
                  {["frei", "frueh", "spaet", "nacht"].map((k) => (
                    <option key={k} value={k}>
                      {k}
                    </option>
                  ))}
                </select>
              </div>
            );
          })}
        </div>
      </Card>

      <Card className="p-3">
        <p className="mb-2 text-sm font-semibold">Maschinenbelegung</p>
        {machines.length === 0 && <p className="text-sm text-muted-foreground">Noch keine Maschinen.</p>}
        {machines.map((m) => (
          <div key={m.id} className="flex items-center justify-between py-1.5 text-sm">
            <span>
              {m.name} <span className="text-xs text-muted-foreground">(Linie {m.line})</span>
            </span>
            <span className="text-xs">
              {m.machine_assignments?.length
                ? m.machine_assignments
                    .map((a) => team.find((p) => p.id === a.user_id)?.display_name ?? "?")
                    .join(", ")
                : "frei"}
            </span>
          </div>
        ))}
      </Card>

      <Card className="p-3">
        <p className="mb-2 flex items-center gap-2 text-sm font-semibold">
          <AlertTriangle className="h-5 w-5" /> Offene Störungen ({openFaults.length})
        </p>
        {openFaults.length === 0 && <p className="text-sm text-muted-foreground">Keine offenen Störungen.</p>}
        {openFaults.map((f) => (
          <div key={f.id} className="border-t py-2 text-sm first:border-0">
            <div className="flex items-center justify-between">
              <b>
                {f.machine_name} (Linie {f.line})
              </b>
              <span className="text-xs text-muted-foreground">{fmtTime(f.reported_at)}</span>
            </div>
            <p className="text-muted-foreground">{f.description}</p>
            <div className="mt-1">
              <Segmented
                options={[...STEPS]}
                value={f.status}
                onChange={(status) => setStatus.mutate({ id: f.id, status: status as Fault["status"] })}
              />
            </div>
            <p className="mt-1 text-xs text-muted-foreground">
              Status: {LABELS[f.status]} • Priorität {f.priority}
            </p>
          </div>
        ))}
        {setStatus.isError && <p className="text-sm text-destructive">{String(setStatus.error.message)}</p>}
      </Card>

      <Card className="space-y-2 p-3">
        <p className="text-sm font-semibold">Notiz / Ansage an alle</p>
        <textarea
          rows={3}
          value={note}
          onChange={(e) => setNote(e.target.value)}
          placeholder="Kurze Notiz für die Mitarbeiter …"
          className="w-full rounded-lg border bg-card px-3 py-2 text-sm outline-none"
        />
        <button
          onClick={() => postNote.mutate()}
          disabled={!note.trim() || postNote.isPending}
          className="flex w-full items-center justify-center gap-2 rounded-lg bg-primary py-2 text-sm font-semibold disabled:opacity-60"
        >
          <Send className="h-4 w-4" /> Senden
        </button>
        {postNote.isError && <p className="text-sm text-destructive">{String(postNote.error.message)}</p>}
        <div className="max-h-40 space-y-1 overflow-y-auto text-xs">
          {msgs.slice(0, 8).map((m) => (
            <p key={m.id} className="rounded bg-secondary/60 p-1.5">
              <b>{m.kind === "ansage" ? "Leitung" : "Mitarbeiter"}</b> • {fmtTime(m.created_at)} • {m.body.slice(0, 80)}
            </p>
          ))}
        </div>
      </Card>

      <div className="grid grid-cols-2 gap-2">
        <Link to="/berichte" className="rounded-xl border bg-card py-3 text-center text-sm">
          Wochenbericht
        </Link>
        <Link to="/statistik" className="rounded-xl border bg-card py-3 text-center text-sm">
          Statistik
        </Link>
      </div>
    </AppShell>
  );
}

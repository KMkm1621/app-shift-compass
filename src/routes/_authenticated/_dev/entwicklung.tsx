import { createFileRoute } from "@tanstack/react-router";
import { useEffect, useState, type ReactNode } from "react";
import { ArrowDown, ArrowUp, Eye, EyeOff, SlidersHorizontal } from "lucide-react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Database as DatabaseIcon, ShieldCheck, Users, Wrench } from "lucide-react";
import { AppShell, Card, meta } from "@/components/AppShell";
import { DevSettings } from "@/components/DevSettings";
import { DbTable } from "@/components/DbEditor";
import { useAccess } from "@/lib/access";
import { teamOptions } from "@/lib/data";
import { supabase } from "@/integrations/supabase/client";
import type { Database } from "@/integrations/supabase/types";
import { Button } from "@/components/ui/button";
import { changeUserRole, ROLE_LABELS, roleTasksOptions } from "@/lib/roles";
import { RoleTasksEditor } from "@/components/RoleTasksEditor";
import { AreaAssignment } from "@/components/AreaAssignment";

export const Route = createFileRoute("/_authenticated/_dev/entwicklung")({
  head: () => meta("Entwickler – SchichtZeit", "Benutzer, Rollen und technische Übersicht der Web-App."),
  component: Entwicklung,
});

type Role = Database["public"]["Enums"]["app_role"];

const TABLES = [
  "profiles",
  "user_roles",
  "work_entries",
  "work_breaks",
  "shift_assignments",
  "machines",
  "faults",
  "messages",
  "reports",
  "app_settings",
  "machine_assignments",
  "invites",
] as const;

const SECTIONS = { settings: "Einstellungen & Grenzwerte", server: "Server & Datenbank", users: "Benutzer und Rollen", db: "Datenbank-Inhalt" } as const;
type SectionKey = keyof typeof SECTIONS;
type Layout = { order: SectionKey[]; hidden: SectionKey[] };
const DEFAULT_LAYOUT: Layout = { order: ["settings", "server", "users", "db"], hidden: [] };
const LAYOUT_KEY = "schichtzeit-dev-layout";

const ROLES: Role[] = ["mitarbeiter", "schichtleitung", "abteilungsleitung", "dvd", "entwicklung"];

function Entwicklung() {
  const { data: access } = useAccess();
  const { data: roleTasks } = useQuery(roleTasksOptions);
  const queryClient = useQueryClient();
  const { data: team = [] } = useQuery(teamOptions);

  const counts = useQuery({
    queryKey: ["counts"],
    queryFn: async () => {
      const out: Record<string, number> = {};
      for (const t of TABLES) {
        const { count } = await supabase.from(t).select("*", { count: "exact", head: true });
        out[t] = count ?? 0;
      }
      return out;
    },
  });

  const server = useQuery({
    queryKey: ["server-check"],
    refetchInterval: 20_000,
    queryFn: async () => {
      const t0 = performance.now();
      const { error } = await supabase.from("app_settings").select("key").limit(1);
      return { ok: !error, ms: Math.round(performance.now() - t0) };
    },
  });

  const toggleRole = useMutation({
    mutationFn: changeUserRole,
    onSuccess: async () => {
      await Promise.all([
        queryClient.invalidateQueries({ queryKey: ["team"] }),
        queryClient.invalidateQueries({ queryKey: ["access"] }),
        queryClient.invalidateQueries({ queryKey: ["counts"] }),
      ]);
    },
  });

  const toggleActive = useMutation({
    mutationFn: async ({ userId, active }: { userId: string; active: boolean }) => {
      const { error } = await supabase.from("profiles").update({ active }).eq("id", userId);
      if (error) throw error;
    },
    onSuccess: () => queryClient.invalidateQueries({ queryKey: ["team"] }),
  });

  const [layout, setLayout] = useState<Layout>(DEFAULT_LAYOUT);
  const [edit, setEdit] = useState(false);
  const [rolesFor, setRolesFor] = useState<string | null>(null);
  const [permissionsFor, setPermissionsFor] = useState<string | null>(null);
  useEffect(() => {
    try {
      const raw = localStorage.getItem(LAYOUT_KEY);
      if (raw) {
        const l = JSON.parse(raw) as Layout;
        const order = [...l.order.filter((k) => k in SECTIONS), ...DEFAULT_LAYOUT.order.filter((k) => !l.order.includes(k))];
        setLayout({ order, hidden: l.hidden.filter((k) => k in SECTIONS) });
      }
    } catch { /* ignore */ }
  }, []);
  const saveLayout = (l: Layout) => {
    setLayout(l);
    localStorage.setItem(LAYOUT_KEY, JSON.stringify(l));
  };
  const move = (k: SectionKey, dir: -1 | 1) => {
    const o = [...layout.order];
    const i = o.indexOf(k);
    const j = i + dir;
    if (j < 0 || j >= o.length) return;
    const current = o[i];
    const adjacent = o[j];
    if (!current || !adjacent) return;
    [o[i], o[j]] = [adjacent, current];
    saveLayout({ ...layout, order: o });
  };
  const toggleHidden = (k: SectionKey) =>
    saveLayout({ ...layout, hidden: layout.hidden.includes(k) ? layout.hidden.filter((h) => h !== k) : [...layout.hidden, k] });

  const sections: Record<SectionKey, ReactNode> = {
    settings: <DevSettings />,
    server: (
      <Card className="p-3 text-sm">
        <p className="mb-1 flex items-center gap-2 font-semibold">
          <DatabaseIcon className="h-5 w-5" /> Server & Datenbank
        </p>
        <p className={server.data?.ok ? "text-success" : "text-destructive"}>
          {server.data?.ok ? `● Verbunden (${server.data.ms} ms)` : "● Nicht erreichbar"}
        </p>
        <p className="text-xs text-muted-foreground">
          Automatische Sicherungen laufen beim Anbieter. Eigene Sicherungs- und
          Wiederherstellungspunkte kommen mit dem Auto-Care-Ausbau.
        </p>
      </Card>
    ),
    users: (
      <Card className="p-3">
        <p className="mb-2 flex items-center gap-2 text-sm font-semibold">
          <Users className="h-5 w-5" /> Rollen und Berechtigungen
        </p>
        <p className="mb-3 text-xs text-muted-foreground">Vollständige Rollenverwaltung durch die Entwicklung. Schichtleiter dürfen Mitarbeiter- und Schichtleitungsrollen vergeben. Vorhandene Entwicklerrollen und Verwaltungszugänge bleiben geschützt.</p>
        {team.map((p) => {
          const has = (r: string) => p.user_roles.some((x) => x.role === r);
          const self = p.id === access?.userId;
          return (
            <div key={p.id} className="border-t py-2 text-sm first:border-0">
              <div className="flex items-center justify-between">
                <b>{p.display_name}</b>
                <Button variant="outline" size="sm"
                  onClick={() => toggleActive.mutate({ userId: p.id, active: !p.active })}
                  disabled={self || has("entwicklung") || toggleActive.isPending}
                  className={`shrink-0 ${
                    p.active ? "text-success" : "text-destructive"
                  }`}
                >
                  {p.active ? "aktiv" : "deaktiviert"}
                </Button>
              </div>
              <p className="mt-1 text-xs text-muted-foreground">{ROLES.filter(has).map((r) => ROLE_LABELS[r]).join(" · ") || "Keine Rolle vergeben"}</p>
              <div className="mt-2 flex flex-wrap gap-2">
                <Button variant="outline" size="sm" aria-expanded={rolesFor === p.id} onClick={() => { toggleRole.reset(); setRolesFor(rolesFor === p.id ? null : p.id); }}><Users /> Rollen verwalten</Button>
                <Button variant="outline" size="sm" aria-expanded={permissionsFor === p.id} onClick={() => setPermissionsFor(permissionsFor === p.id ? null : p.id)}><ShieldCheck /> Berechtigungen</Button>
              </div>
              {rolesFor === p.id && <div className="mt-3 space-y-2">
                {ROLES.map((r) => (
                  <div key={r} className="flex items-center justify-between gap-2">
                    <span>{ROLE_LABELS[r]}</span>
                    <Button size="sm" variant={has(r) ? "secondary" : "default"}
                      aria-label={`${ROLE_LABELS[r]} ${has(r) ? "entfernen" : "hinzufügen"} für ${p.display_name}`}
                      disabled={!access?.isDev || toggleRole.isPending || (has("entwicklung") && has(r))}
                      onClick={() => toggleRole.mutate({ userId: p.id, role: r, enabled: !has(r) })}>
                      {has("entwicklung") && has(r) ? "Geschützt" : has(r) ? "Entfernen" : "Hinzufügen"}
                    </Button>
                  </div>
                ))}
              </div>}
              {permissionsFor === p.id && <div className="mt-3 space-y-2 text-xs">
                <AreaAssignment person={p} />
                {ROLES.filter(has).map((r) => <div key={r}><b>{ROLE_LABELS[r]}</b><ul className="list-disc pl-4 text-muted-foreground">{(roleTasks?.[r] ?? []).map((permission) => <li key={permission}>{permission}</li>)}</ul></div>)}
              </div>}
            </div>
          );
        })}
        {access?.isDev && <RoleTasksEditor />}
        {toggleRole.isError && <p className="text-sm text-destructive">{String(toggleRole.error.message)}</p>}
        {toggleRole.isSuccess && <p role="status" className="mt-2 text-xs text-success">Rolle gespeichert.</p>}
      </Card>
    ),
    db: (
      <Card className="p-3">
        <p className="mb-2 flex items-center gap-2 text-sm font-semibold">
          <ShieldCheck className="h-5 w-5" /> Datenbank-Inhalt
        </p>
        <p className="mb-2 text-xs text-muted-foreground">Bereich antippen zum Öffnen. Felder ändern und speichern, Schalter antippen zum Aktivieren/Deaktivieren.</p>
        <div className="space-y-1">
          {TABLES.map((t) => (
            <DbTable key={t} table={t} count={counts.data?.[t]} />
          ))}
        </div>
      </Card>
    ),
  };

  return (
    <AppShell title="Entwickler" icon={Wrench}>
      <button
        onClick={() => setEdit(!edit)}
        className="flex w-full items-center justify-center gap-2 rounded-xl border border-primary/60 bg-card py-2.5 text-sm font-semibold text-primary"
      >
        <SlidersHorizontal className="h-4 w-4" /> {edit ? "Fertig" : "Dashboard anpassen"}
      </button>
      {edit && (
        <Card className="space-y-2 p-3 text-sm">
          <p className="text-xs text-muted-foreground">Bereiche verschieben oder ausblenden. Wird auf diesem Gerät gemerkt.</p>
          {layout.order.map((k, i) => {
            const hidden = layout.hidden.includes(k);
            return (
              <div key={k} className="grid grid-cols-[minmax(0,1fr)_auto] items-center gap-2 rounded-lg bg-secondary/60 px-2 py-1.5">
                <span className={`min-w-0 truncate ${hidden ? "text-muted-foreground line-through" : ""}`}>{SECTIONS[k]}</span>
                <div className="flex shrink-0 gap-1">
                  <button aria-label={`${SECTIONS[k]} nach oben`} disabled={i === 0} onClick={() => move(k, -1)} className="rounded-full border p-2 disabled:opacity-30"><ArrowUp className="h-4 w-4" /></button>
                  <button aria-label={`${SECTIONS[k]} nach unten`} disabled={i === layout.order.length - 1} onClick={() => move(k, 1)} className="rounded-full border p-2 disabled:opacity-30"><ArrowDown className="h-4 w-4" /></button>
                  <button aria-label={`${SECTIONS[k]} ${hidden ? "einblenden" : "ausblenden"}`} onClick={() => toggleHidden(k)} className="rounded-full border p-2">{hidden ? <EyeOff className="h-4 w-4" /> : <Eye className="h-4 w-4" />}</button>
                </div>
              </div>
            );
          })}
          <button onClick={() => saveLayout(DEFAULT_LAYOUT)} className="w-full rounded-lg border py-2 text-xs">Zurücksetzen</button>
        </Card>
      )}
      {layout.order.filter((k) => !layout.hidden.includes(k)).map((k) => (
        <div key={k}>{sections[k]}</div>
      ))}
    </AppShell>
  );
}

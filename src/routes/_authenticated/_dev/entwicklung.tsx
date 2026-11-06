import { createFileRoute } from "@tanstack/react-router";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Database as DatabaseIcon, ShieldCheck, Users, Wrench } from "lucide-react";
import { AppShell, Card, meta } from "@/components/AppShell";
import { useAccess } from "@/lib/access";
import { teamOptions } from "@/lib/data";
import { supabase } from "@/integrations/supabase/client";
import type { Database } from "@/integrations/supabase/types";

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
] as const;

const ROLES: Role[] = ["mitarbeiter", "schichtleitung", "entwicklung"];

function Entwicklung() {
  const { data: access } = useAccess();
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
    mutationFn: async ({ userId, role, on }: { userId: string; role: Role; on: boolean }) => {
      const { error } = on
        ? await supabase.from("user_roles").delete().eq("user_id", userId).eq("role", role)
        : await supabase.from("user_roles").insert({ user_id: userId, role });
      if (error) throw error;
    },
    onSuccess: () => queryClient.invalidateQueries({ queryKey: ["team"] }),
  });

  const toggleActive = useMutation({
    mutationFn: async ({ userId, active }: { userId: string; active: boolean }) => {
      const { error } = await supabase.from("profiles").update({ active }).eq("id", userId);
      if (error) throw error;
    },
    onSuccess: () => queryClient.invalidateQueries({ queryKey: ["team"] }),
  });

  return (
    <AppShell title="Entwickler" icon={Wrench}>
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

      <Card className="p-3">
        <p className="mb-2 flex items-center gap-2 text-sm font-semibold">
          <Users className="h-5 w-5" /> Benutzer und Rollen
        </p>
        {team.map((p) => {
          const has = (r: string) => p.user_roles.some((x) => x.role === r);
          const self = p.id === access?.userId;
          return (
            <div key={p.id} className="border-t py-2 text-sm first:border-0">
              <div className="flex items-center justify-between">
                <b>{p.display_name}</b>
                <button
                  onClick={() => toggleActive.mutate({ userId: p.id, active: !p.active })}
                  disabled={self}
                  className={`rounded-full border px-2 py-0.5 text-xs disabled:opacity-40 ${
                    p.active ? "text-success" : "text-destructive"
                  }`}
                >
                  {p.active ? "aktiv" : "deaktiviert"}
                </button>
              </div>
              <div className="mt-1 flex flex-wrap gap-1">
                {ROLES.map((r) => (
                  <button
                    key={r}
                    disabled={self && r === "entwicklung"}
                    onClick={() => toggleRole.mutate({ userId: p.id, role: r, on: has(r) })}
                    className={`rounded-full px-2 py-0.5 text-xs disabled:opacity-40 ${
                      has(r) ? "bg-primary text-primary-foreground" : "bg-secondary text-muted-foreground"
                    }`}
                  >
                    {r}
                  </button>
                ))}
              </div>
            </div>
          );
        })}
        {toggleRole.isError && <p className="text-sm text-destructive">{String(toggleRole.error.message)}</p>}
      </Card>

      <Card className="p-3">
        <p className="mb-2 flex items-center gap-2 text-sm font-semibold">
          <ShieldCheck className="h-5 w-5" /> Datenbank-Inhalt
        </p>
        <div className="grid grid-cols-2 gap-1 text-xs">
          {TABLES.map((t) => (
            <div key={t} className="flex justify-between rounded bg-secondary/60 px-2 py-1">
              <span className="text-muted-foreground">{t}</span>
              <b>{counts.data?.[t] ?? "…"}</b>
            </div>
          ))}
        </div>
      </Card>
    </AppShell>
  );
}

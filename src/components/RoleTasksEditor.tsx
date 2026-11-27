import { useEffect, useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Plus, Trash2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { supabase } from "@/integrations/supabase/client";
import { getAccess } from "@/lib/access";
import { roleTasksOptions, ROLE_LABELS, type Role, type RoleTasks } from "@/lib/roles";

const ROLES: Role[] = ["mitarbeiter", "schichtleitung", "abteilungsleitung", "dvd", "entwicklung"];
const field = "w-full rounded-lg border bg-card px-2 py-1.5 text-xs outline-hidden";

export function RoleTasksEditor() {
  const { data } = useQuery(roleTasksOptions);
  const [tasks, setTasks] = useState<RoleTasks | null>(null);
  const [role, setRole] = useState<Role>("mitarbeiter");
  const queryClient = useQueryClient();
  useEffect(() => { if (data) setTasks(data); }, [data]);

  const save = useMutation({
    mutationFn: async () => {
      const access = await getAccess();
      if (!access.isDev) throw new Error("Nur die Entwicklung darf Aufgaben der Rollen ändern.");
      const clean = Object.fromEntries(ROLES.map((r) => [r, (tasks?.[r] ?? []).map((t) => t.trim()).filter(Boolean)]));
      const { error } = await supabase.from("app_settings").upsert({ key: "rollen_aufgaben", value: clean, updated_at: new Date().toISOString() }, { onConflict: "key" });
      if (error) throw new Error("Aufgaben konnten nicht gespeichert werden.");
    },
    onSuccess: () => queryClient.invalidateQueries({ queryKey: ["settings", "rollen_aufgaben"] }),
  });

  if (!tasks) return null;
  const list = tasks[role] ?? [];
  const setList = (next: string[]) => setTasks({ ...tasks, [role]: next });

  return <div className="mt-3 space-y-2 rounded-lg border border-primary/40 bg-accent/40 p-2 text-xs">
    <p className="text-sm font-semibold">Aufgaben der Rollen bearbeiten</p>
    <div className="flex flex-wrap gap-1">{ROLES.map((r) => <button key={r} onClick={() => setRole(r)} className={`rounded-full px-2.5 py-1 ${r === role ? "bg-primary text-primary-foreground" : "bg-secondary text-muted-foreground"}`}>{ROLE_LABELS[r]}</button>)}</div>
    {list.map((t, i) => <div key={i} className="flex gap-2">
      <input aria-label={`Aufgabe ${i + 1}`} className={field} value={t} onChange={(e) => setList(list.map((x, j) => (j === i ? e.target.value : x)))} />
      <button aria-label="Aufgabe entfernen" onClick={() => setList(list.filter((_, j) => j !== i))} className="rounded-full border p-2"><Trash2 className="h-4 w-4" /></button>
    </div>)}
    <button onClick={() => setList([...list, ""])} className="flex w-full items-center justify-center gap-1 rounded-lg border border-dashed border-primary py-2 text-primary"><Plus className="h-4 w-4" /> Aufgabe hinzufügen</button>
    <Button size="sm" className="w-full" onClick={() => save.mutate()} disabled={save.isPending}>Aufgaben speichern</Button>
    <p className="text-muted-foreground">Die Aufgaben beschreiben die Rolle. Was jemand wirklich öffnen darf, regeln Rollen und Bereiche.</p>
    {save.isError && <p role="alert" className="text-destructive">{save.error.message}</p>}
    {save.isSuccess && <p role="status" className="text-success">Aufgaben gespeichert.</p>}
  </div>;
}

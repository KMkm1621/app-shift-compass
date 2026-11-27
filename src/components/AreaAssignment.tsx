import { useState } from "react";
import { useRouter } from "@tanstack/react-router";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { Button } from "@/components/ui/button";
import { AREAS, type AreaAccess } from "@/lib/areas";
import { getAccess } from "@/lib/access";
import { supabase } from "@/integrations/supabase/client";
import type { Person } from "@/lib/data";
export function AreaAssignment({ person }: { person: Person }) {
  const [selection, setSelection] = useState<AreaAccess>(person.area_access);
  const queryClient = useQueryClient();
  const router = useRouter();
  const protectedAccount = person.user_roles.some((r) => r.role === "entwicklung");
  const save = useMutation({
    mutationFn: async () => {
      const access = await getAccess();
      if (!access.isDev || protectedAccount) throw new Error("Nur Entwickler dürfen Mitarbeiterbereiche ändern; Entwicklerkonten bleiben geschützt.");
      const { error } = await supabase.from("profiles").update({ area_access: selection }).eq("id", person.id);
      if (error) throw new Error("Bereiche konnten nicht gespeichert werden.");
    },
    onSuccess: async () => {
      await Promise.all([queryClient.invalidateQueries({ queryKey: ["team"] }), queryClient.invalidateQueries({ queryKey: ["access"] })]);
      await router.invalidate();
    },
  });
  return <div className="mt-3 space-y-2">
    <p className="text-xs font-semibold">Bereiche für {person.display_name}</p>
    {protectedAccount ? <p className="text-xs text-muted-foreground">Alle Bereiche · Entwicklerzugang geschützt</p> : <>
      <div className="grid grid-cols-2 gap-2">{Object.entries(AREAS).map(([area, label]) => {
        const key = area as keyof typeof AREAS;
        return <label key={area} className="flex items-center gap-2 text-xs"><input type="checkbox" checked={selection[key] !== false} disabled={save.isPending} onChange={(event) => setSelection({ ...selection, [key]: event.target.checked })} />{label}</label>;
      })}</div>
      <p className="text-xs text-muted-foreground">Leitungsrechte benötigen zusätzlich eine Leitungsrolle.</p>
      <Button size="sm" onClick={() => save.mutate()} disabled={save.isPending}>Bereiche speichern</Button>
    </>}
    {save.isError && <p role="alert" className="text-xs text-destructive">{save.error.message}</p>}
    {save.isSuccess && <p role="status" className="text-xs text-success">Bereiche gespeichert.</p>}
  </div>;
}
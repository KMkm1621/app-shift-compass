import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { useState } from "react";
import { Link2, Copy, Trash2 } from "lucide-react";
import { supabase } from "@/integrations/supabase/client";
import { Card } from "@/components/AppShell";
import { Button } from "@/components/ui/button";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { useAccess } from "@/lib/access";
import { ROLE_LABELS, type Role } from "@/lib/roles";

export function inviteUrl(token: string) {
  return `${window.location.origin}/auth?einladung=${token}`;
}

export function Invites() {
  const qc = useQueryClient();
  const { data: access } = useAccess();
  const [role, setRole] = useState<Role>("mitarbeiter");
  const [note, setNote] = useState("");
  const [copied, setCopied] = useState<string | null>(null);
  const { data = [] } = useQuery({
    queryKey: ["invites"],
    queryFn: async () => {
      const { data, error } = await supabase.from("invites").select("*").order("created_at", { ascending: false }).limit(30);
      if (error) throw error;
      return data;
    },
  });
  const create = useMutation({
    mutationFn: async () => {
      const { data, error } = await supabase.from("invites").insert({ note: note.trim() || null, assigned_role: role }).select("token").single();
      if (error) throw error;
      return data.token;
    },
    onSuccess: async (token) => {
      setNote("");
      try { await navigator.clipboard.writeText(inviteUrl(token)); setCopied(token); } catch { /* ignore */ }
      qc.invalidateQueries({ queryKey: ["invites"] });
    },
  });
  const remove = useMutation({
    mutationFn: async (id: string) => {
      const { error } = await supabase.from("invites").delete().eq("id", id);
      if (error) throw error;
    },
    onSuccess: () => qc.invalidateQueries({ queryKey: ["invites"] }),
  });

  return (
    <Card className="space-y-2 border-primary/50 p-3">
      <p className="flex items-center gap-2 text-sm font-semibold">
        <Link2 className="h-5 w-5 text-primary" /> Einladungslinks
      </p>
      <p className="text-xs text-muted-foreground">
        Nur wer einen Link von Ihnen bekommt, kann ein Konto anlegen. Jeder Link gilt einmal und 14 Tage.
      </p>
      <div className="space-y-2">
        <input value={note} onChange={(e) => setNote(e.target.value)} placeholder="Für wen? (z. B. Max)"
          aria-label="Name des neuen Mitarbeiters" className="w-full rounded-lg border bg-background px-3 py-2 text-sm" />
        <label className="block text-xs text-muted-foreground" htmlFor="invite-role">Rolle für neuen Mitarbeiter</label>
        <Select value={role} onValueChange={(value) => { if (value === "mitarbeiter" || ((value === "schichtleitung" || value === "entwicklung" || value === "abteilungsleitung" || value === "dvd") && access?.isDev)) setRole(value); }}>
          <SelectTrigger id="invite-role" aria-label="Rolle für neuen Mitarbeiter"><SelectValue /></SelectTrigger>
          <SelectContent>
            <SelectItem value="mitarbeiter">Mitarbeiter</SelectItem>
            {access?.isDev && <SelectItem value="schichtleitung">Schichtleitung</SelectItem>}
            {access?.isDev && <SelectItem value="abteilungsleitung">Abteilungsleitung</SelectItem>}
            {access?.isDev && <SelectItem value="dvd">DVD</SelectItem>}
            {access?.isDev && <SelectItem value="entwicklung">Entwicklung</SelectItem>}
          </SelectContent>
        </Select>
        <Button className="w-full" onClick={() => create.mutate()} disabled={create.isPending}>Link erstellen</Button>
      </div>
      {create.isError && <p className="text-sm text-destructive">{create.error.message}</p>}
      {data.map((i) => {
        const used = !!i.used_at;
        const expired = new Date(i.expires_at) < new Date();
        return (
          <div key={i.id} className="flex items-center gap-2 border-t pt-2 text-sm">
            <div className="flex-1">
              <b>{i.note || "Einladung"}</b>
              <p className="text-xs text-muted-foreground">{ROLE_LABELS[i.assigned_role]}</p>
              <p className={`text-xs ${used ? "text-success" : expired ? "text-destructive" : "text-warning"}`}>
                {used ? "benutzt" : expired ? "abgelaufen" : copied === i.token ? "kopiert – jetzt verschicken" : "offen"}
              </p>
            </div>
            {!used && !expired && (
              <button aria-label="Link kopieren" onClick={async () => { await navigator.clipboard.writeText(inviteUrl(i.token)); setCopied(i.token); }}
                className="rounded-full border p-2"><Copy className="h-4 w-4" /></button>
            )}
            <button aria-label="Löschen" onClick={() => remove.mutate(i.id)} className="rounded-full border p-2">
              <Trash2 className="h-4 w-4" />
            </button>
          </div>
        );
      })}
    </Card>
  );
}

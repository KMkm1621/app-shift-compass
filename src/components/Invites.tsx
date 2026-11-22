import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { useState } from "react";
import { Link2, Copy, Trash2 } from "lucide-react";
import { supabase } from "@/integrations/supabase/client";
import { Card } from "@/components/AppShell";

export function inviteUrl(token: string) {
  return `${window.location.origin}/auth?einladung=${token}`;
}

export function Invites() {
  const qc = useQueryClient();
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
      const { data, error } = await supabase.from("invites").insert({ note: note.trim() || null }).select("token").single();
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
      <div className="flex gap-2">
        <input value={note} onChange={(e) => setNote(e.target.value)} placeholder="Für wen? (z. B. Max)"
          className="flex-1 rounded-lg border bg-background px-3 py-2 text-sm" />
        <button onClick={() => create.mutate()} disabled={create.isPending}
          className="rounded-lg bg-primary px-3 py-2 text-sm font-semibold text-primary-foreground">Link erstellen</button>
      </div>
      {create.isError && <p className="text-sm text-destructive">{create.error.message}</p>}
      {data.map((i) => {
        const used = !!i.used_at;
        const expired = new Date(i.expires_at) < new Date();
        return (
          <div key={i.id} className="flex items-center gap-2 border-t pt-2 text-sm">
            <div className="flex-1">
              <b>{i.note || "Einladung"}</b>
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

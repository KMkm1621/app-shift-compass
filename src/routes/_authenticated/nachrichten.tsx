import { requireArea } from "@/lib/area-guard";
import { createFileRoute } from "@tanstack/react-router";
import { useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Mail, Pencil } from "lucide-react";
import { AppShell, Card, Segmented, meta } from "@/components/AppShell";
import { useAccess } from "@/lib/access";
import { messagesOptions } from "@/lib/data";
import { fmtDate, fmtTime } from "@/lib/time";
import { supabase } from "@/integrations/supabase/client";

export const Route = createFileRoute("/_authenticated/nachrichten")({
  beforeLoad: () => requireArea("nachrichten"),
  head: () => meta("Nachrichten – SchichtZeit", "Interne Nachrichten und Hinweise der Leitung."),
  component: Nachrichten,
});

function Nachrichten() {
  const { data: access } = useAccess();
  const queryClient = useQueryClient();
  const { data: msgs = [] } = useQuery(messagesOptions);
  const [view, setView] = useState("Alle");
  const [text, setText] = useState("");
  const [asAnsage, setAsAnsage] = useState(false);

  const send = useMutation({
    mutationFn: async () => {
      if (!access) return;
      const { error } = await supabase.from("messages").insert({
        author_id: access.userId,
        body: text.trim(),
        kind: asAnsage && access.isLead ? "ansage" : "notiz",
      });
      if (error) throw error;
    },
    onSuccess: () => {
      setText("");
      queryClient.invalidateQueries({ queryKey: ["messages"] });
    },
  });

  const shown = msgs.filter((m) => {
    if (view === "Alle") return true;
    if (view === "Leitung") return m.kind === "ansage";
    return m.kind !== "ansage";
  });

  const titleOf = (m: (typeof msgs)[number]) =>
    m.author_id === access?.userId ? "Ich" : m.kind === "ansage" ? "Leitung" : "Mitarbeiter";

  return (
    <AppShell title="Nachrichten" icon={Mail}>
      <Segmented options={["Alle", "Leitung", "Intern"]} value={view} onChange={setView} />

      <Card className="space-y-2 p-3">
        <p className="text-sm font-semibold">Neue Nachricht</p>
        <textarea
          rows={3}
          value={text}
          onChange={(e) => setText(e.target.value)}
          placeholder={asAnsage ? "Ansage an alle Mitarbeiter …" : "Nachricht an die Schichtleitung …"}
          className="w-full rounded-lg border bg-card px-3 py-2 text-sm outline-none"
        />
        {access?.isLead && (
          <label className="flex items-center gap-2 text-sm">
            <input type="checkbox" checked={asAnsage} onChange={(e) => setAsAnsage(e.target.checked)} />
            Als Ansage an alle
          </label>
        )}
        <button
          onClick={() => send.mutate()}
          disabled={!text.trim() || send.isPending}
          className="w-full rounded-lg bg-primary py-2 text-sm font-semibold disabled:opacity-60"
        >
          {send.isPending ? "Senden …" : "Senden"}
        </button>
        {send.isError && <p className="text-sm text-destructive">{String(send.error.message)}</p>}
      </Card>

      <Card className="divide-y">
        {shown.length === 0 && (
          <p className="p-3 text-sm text-muted-foreground">Noch keine Nachrichten in dieser Ansicht.</p>
        )}
        {shown.map((m) => (
          <div key={m.id} className="flex gap-3 p-3">
            <span className={`mt-1.5 h-3 w-3 shrink-0 rounded-full ${m.kind === "ansage" ? "bg-primary" : "bg-muted-foreground"}`} />
            <div className="flex-1">
              <p className="font-bold">{titleOf(m)}</p>
              <p className="text-sm whitespace-pre-line">{m.body}</p>
            </div>
            <span className="text-xs text-muted-foreground">
              {fmtDate(m.created_at)}, {fmtTime(m.created_at)}
            </span>
          </div>
        ))}
      </Card>
    </AppShell>
  );
}

import { createFileRoute } from "@tanstack/react-router";
import { useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { FileText, Factory, Send } from "lucide-react";
import { AppShell, meta } from "@/components/AppShell";
import { useAccess } from "@/lib/access";
import { myWorkInRangeOptions, zuschlaegeOptions } from "@/lib/data";
import { DAY, DEFAULT_ZUSCHLAEGE, fmtDate, fmtEuro, fmtHMin, isoWeek, summarise, weekLabel, weekStart } from "@/lib/time";
import { supabase } from "@/integrations/supabase/client";

export const Route = createFileRoute("/_authenticated/berichte")({
  head: () => meta("Wochenbericht – SchichtZeit", "Wochenbericht im Format DIN A6 erstellen und versenden."),
  component: Berichte,
});

function Berichte() {
  const { data: access } = useAccess();
  const queryClient = useQueryClient();
  const userId = access?.userId ?? "";
  const ws = weekStart(Date.now());
  const { data: work } = useQuery(myWorkInRangeOptions(userId, ws, ws + 7 * DAY));
  const { data: z } = useQuery(zuschlaegeOptions);
  const zus = z ?? DEFAULT_ZUSCHLAEGE;
  const [sentAt, setSentAt] = useState<string | null>(null);

  const sum = summarise(work?.entries ?? [], work?.breaks ?? [], Date.now(), zus);
  const { week } = isoWeek(ws);

  const body = `Wochenbericht KW ${week} (${fmtDate(ws)} – ${fmtDate(ws + 6 * DAY)})
Mitarbeiter: ${access?.displayName ?? ""}
Arbeitszeit: ${fmtHMin(sum.worked)}
Überstunden: ${fmtHMin(sum.overtime)}
Nachtstunden: ${fmtHMin(sum.night)}
Nachtzuschlag: ${fmtEuro(sum.nightEuro)}
Überstundenzuschlag: ${fmtEuro(sum.overtimeEuro)}${sum.extras.map((x) => `\n${x.name}: ${fmtEuro(x.euro)}`).join("")}
Zuschläge gesamt: ${fmtEuro(sum.totalEuro)}`;

  const send = useMutation({
    mutationFn: async () => {
      if (!access) return;
      const { error } = await supabase.from("messages").insert({
        author_id: access.userId,
        body,
        kind: "bericht",
      });
      if (error) throw error;
      await supabase.from("reports").upsert(
        {
          user_id: access.userId,
          week_start: new Date(ws).toISOString().slice(0, 10),
          payload: {
            worked: sum.worked,
            overtime: sum.overtime,
            night: sum.night,
            nightEuro: sum.nightEuro,
            overtimeEuro: sum.overtimeEuro,
            totalEuro: sum.totalEuro,
          },
          sent_at: new Date().toISOString(),
        },
        { onConflict: "user_id,week_start" },
      );
    },
    onSuccess: () => {
      setSentAt(new Date().toISOString());
      queryClient.invalidateQueries({ queryKey: ["messages"] });
      queryClient.invalidateQueries({ queryKey: ["reports"] });
    },
  });

  return (
    <AppShell title="Wochenbericht (DIN A6)" icon={FileText}>
      <div className="space-y-3 rounded-xl bg-paper p-4 text-paper-foreground">
        <div className="text-center">
          <p className="flex items-center justify-center gap-2 text-lg font-bold">
            <Factory className="h-6 w-6" />
            SchichtZeit App
          </p>
          <p className="font-bold">Wochenbericht</p>
          <p className="text-xs">{weekLabel(ws)}</p>
        </div>
        <div className="divide-y divide-paper-foreground/20 text-xs">
          <div className="flex justify-between py-1">
            <span>Mitarbeiter:</span>
            <span>{access?.displayName ?? "…"}</span>
          </div>
          {[
            ["Arbeitszeit gesamt:", fmtHMin(sum.worked)],
            ["Überstunden:", fmtHMin(sum.overtime)],
            [`Nachtzuschlag (${zus.nacht_pct} %):`, fmtEuro(sum.nightEuro)],
            [`Überstundenzuschlag (${zus.ueberstd_pct} %):`, fmtEuro(sum.overtimeEuro)],
            ...sum.extras.map((x) => [`${x.name} (${x.pct} %):`, fmtEuro(x.euro)] as [string, string]),
            ["Zuschläge gesamt:", fmtEuro(sum.totalEuro)],
          ].map(([a, b]) => (
            <div key={a} className="flex justify-between py-1">
              <span>{a}</span>
              <b>{b}</b>
            </div>
          ))}
          <div className="flex justify-between rounded bg-primary/20 px-2 py-1 font-bold">
            <span>Gesamtvergütung (Zuschläge):</span>
            <span>{fmtEuro(sum.totalEuro)}</span>
          </div>
        </div>
        <p className="ml-auto w-1/2 border-t border-paper-foreground/40 pt-1 text-center text-[10px]">
          Unterschrift Mitarbeiter
        </p>
        <button
          onClick={() => window.print()}
          className="flex w-full items-center justify-center gap-2 rounded-lg bg-primary py-2.5 text-sm font-semibold text-primary-foreground"
        >
          <FileText className="h-4 w-4" />
          PDF erstellen
        </button>
        <button
          onClick={() => send.mutate()}
          disabled={send.isPending}
          className="flex w-full items-center justify-center gap-2 rounded-lg bg-accent py-2.5 text-sm font-semibold text-accent-foreground disabled:opacity-60"
        >
          <Send className="h-4 w-4" />
          {send.isPending ? "Wird gesendet …" : "An Abteilungsleiter senden"}
        </button>
        {sentAt && (
          <p className="text-center text-xs text-success">
            Gesendet am {new Date(sentAt).toLocaleString("de-DE")} – die Leitung sieht ihn unter Nachrichten.
          </p>
        )}
        {send.isError && <p className="text-center text-xs text-destructive">{String(send.error.message)}</p>}
      </div>
    </AppShell>
  );
}

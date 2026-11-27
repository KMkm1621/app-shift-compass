import { requireArea } from "@/lib/area-guard";
import { createFileRoute } from "@tanstack/react-router";
import { useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { CalendarDays } from "lucide-react";
import { AppShell, Card, Segmented, meta } from "@/components/AppShell";
import { useAccess } from "@/lib/access";
import {
  myAssignmentsOptions,
  schichtzeitenOptions,
  teamAssignmentsOptions,
  teamOptions,
} from "@/lib/data";
import { DAY, weekLabel, weekStart } from "@/lib/time";
import { supabase } from "@/integrations/supabase/client";

export const Route = createFileRoute("/_authenticated/schichtplan")({
  beforeLoad: () => requireArea("schichtplan"),
  head: () => meta("Schichtplan – SchichtZeit", "Wochen- und Monatsübersicht der Schichten."),
  component: Plan,
});

const KEYS = ["frei", "frueh", "spaet", "nacht"] as const;
const LABEL: Record<string, string> = {
  frei: "Frei",
  frueh: "Frühschicht",
  spaet: "Spätschicht",
  nacht: "Nachtschicht",
};
const TEXT: Record<string, string> = {
  frei: "text-muted-foreground",
  frueh: "text-early",
  spaet: "text-late",
  nacht: "text-night",
};
const BG: Record<string, string> = {
  frei: "bg-secondary text-muted-foreground",
  frueh: "bg-early/20 text-early",
  spaet: "bg-late/20 text-late",
  nacht: "bg-night/20 text-night",
};

const iso = (t: number) => new Date(t).toISOString().slice(0, 10);
const dayLabel = (t: number) =>
  new Date(t).toLocaleDateString("de-DE", { weekday: "short", day: "2-digit", month: "2-digit" });

function Plan() {
  const { data: access } = useAccess();
  const queryClient = useQueryClient();
  const [view, setView] = useState("Woche");
  const userId = access?.userId ?? "";
  const ws = weekStart(Date.now());
  const days = Array.from({ length: 7 }, (_, i) => ws + i * DAY);
  const monthStart = new Date(new Date(ws).getFullYear(), new Date(ws).getMonth(), 1).getTime();

  const { data: mine = [] } = useQuery(
    myAssignmentsOptions(
      userId,
      view === "Woche" ? ws : monthStart,
      view === "Woche" ? 7 : 31,
    ),
  );
  const { data: all = [] } = useQuery(teamAssignmentsOptions(ws, 7));
  const { data: team = [] } = useQuery(teamOptions);
  const { data: sz } = useQuery(schichtzeitenOptions);

  const [who, setWho] = useState("");
  const [day, setDay] = useState(iso(ws));
  const [shift, setShift] = useState<string>("frueh");
  const [line, setLine] = useState("1");

  const assign = useMutation({
    mutationFn: async () => {
      const { error } = await supabase.from("shift_assignments").upsert(
        { user_id: who, work_date: day, shift_key: shift, line: Number(line) },
        { onConflict: "user_id,work_date" },
      );
      if (error) throw error;
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["plan"] });
    },
  });

  const myShift = (t: number) => mine.find((a) => a.work_date === iso(t))?.shift_key ?? "frei";
  const timeOf = (key: string) => {
    if (!sz || key === "frei") return "";
    const s = sz[key as "frueh" | "spaet" | "nacht"];
    return s ? `${s.von} – ${s.bis}` : "";
  };

  return (
    <AppShell title="Schichtplan" icon={CalendarDays}>
      <Segmented options={["Woche", "Monat"]} value={view} onChange={setView} />
      <p className="text-center font-semibold">{weekLabel(ws)}</p>

      {access?.isLead && (
        <Card className="space-y-2 p-3">
          <p className="text-sm font-semibold">Schicht zuteilen</p>
          <div className="grid grid-cols-2 gap-2 text-xs">
            <label>
              Mitarbeiter
              <select
                className="mt-1 w-full rounded-lg border bg-card px-2 py-2 text-sm outline-none"
                value={who}
                onChange={(e) => setWho(e.target.value)}
              >
                <option value="">Bitte wählen</option>
                {team.map((p) => (
                  <option key={p.id} value={p.id}>
                    {p.display_name}
                  </option>
                ))}
              </select>
            </label>
            <label>
              Tag
              <select className="mt-1 w-full rounded-lg border bg-card px-2 py-2 text-sm outline-none" value={day} onChange={(e) => setDay(e.target.value)}>
                {days.map((t) => (
                  <option key={t} value={iso(t)}>
                    {dayLabel(t)}
                  </option>
                ))}
              </select>
            </label>
            <label>
              Schicht
              <select className="mt-1 w-full rounded-lg border bg-card px-2 py-2 text-sm outline-none" value={shift} onChange={(e) => setShift(e.target.value)}>
                {KEYS.map((k) => (
                  <option key={k} value={k}>
                    {LABEL[k]}
                  </option>
                ))}
              </select>
            </label>
            <label>
              Linie
              <select className="mt-1 w-full rounded-lg border bg-card px-2 py-2 text-sm outline-none" value={line} onChange={(e) => setLine(e.target.value)}>
                {[1, 2, 3, 4, 5].map((n) => (
                  <option key={n}>{n}</option>
                ))}
              </select>
            </label>
          </div>
          <button
            onClick={() => assign.mutate()}
            disabled={!who || assign.isPending}
            className="w-full rounded-lg bg-primary py-2 text-sm font-semibold disabled:opacity-60"
          >
            {assign.isPending ? "Speichern …" : "Zuteilen"}
          </button>
          {assign.isError && <p className="text-sm text-destructive">{String(assign.error.message)}</p>}
        </Card>
      )}

      {view === "Woche" ? (
        <Card className="divide-y overflow-hidden">
          {days.map((t) => {
            const key = myShift(t);
            const today = iso(t) === iso(Date.now());
            return (
              <div key={t} className={`grid grid-cols-2 px-3 py-2 text-sm ${today ? "bg-primary/25" : ""}`}>
                <span className="self-center">
                  {dayLabel(t)}
                  {today ? " •" : ""}
                </span>
                <div>
                  <p className={TEXT[key]}>{LABEL[key]}</p>
                  {timeOf(key) && <p className="text-xs text-muted-foreground">{timeOf(key)}</p>}
                </div>
              </div>
            );
          })}
        </Card>
      ) : (
        <Card className="grid grid-cols-7 gap-1 p-2">
          {Array.from({ length: 31 }, (_, i) => {
            const d = new Date(ws);
            d.setDate(1);
            d.setDate(d.getDate() + i);
            if (d.getMonth() !== new Date(ws).getMonth()) return <span key={i} />;
            const key = mine.find((a) => a.work_date === iso(d.getTime()))?.shift_key ?? "frei";
            return (
              <div key={i} className={`rounded-md p-1 text-center text-[11px] ${BG[key]}`}>
                <p>{d.getDate()}</p>
                <p className="truncate">{key === "frei" ? "–" : key.slice(0, 2)}</p>
              </div>
            );
          })}
        </Card>
      )}

      {access?.isLead && (
        <Card className="divide-y">
          <p className="px-3 pt-3 pb-1 text-sm font-semibold">Ganze Woche – alle Mitarbeiter</p>
          {team.map((p) => (
            <div key={p.id} className="px-3 py-2 text-sm">
              <p className="font-semibold">{p.display_name}</p>
              <div className="mt-1 flex flex-wrap gap-1">
                {days.map((t) => {
                  const row = all.find((a) => a.user_id === p.id && a.work_date === iso(t));
                  const key = row?.shift_key ?? "frei";
                  return (
                    <span key={t} className={`rounded px-1.5 py-0.5 text-[11px] ${BG[key]}`}>
                      {new Date(t).getDate()}. {key === "frei" ? "–" : key.slice(0, 2)}
                    </span>
                  );
                })}
              </div>
            </div>
          ))}
        </Card>
      )}
    </AppShell>
  );
}

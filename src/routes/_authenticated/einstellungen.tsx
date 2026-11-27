import { requireArea } from "@/lib/area-guard";
import { createFileRoute, Link } from "@tanstack/react-router";
import { useEffect, useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import {
  Settings,
  Percent,
  Clock,
  Bell,
  Users,
  Database,
  Cloud,
  Info,
  ChevronRight,
  LogOut,
  Plus,
  Trash2,
} from "lucide-react";
import { AppShell, Card, meta } from "@/components/AppShell";
import { useAccess } from "@/lib/access";
import { performSignOut } from "@/lib/sign-out";
import { useNavigate } from "@tanstack/react-router";
import { schichtzeitenOptions, zuschlaegeOptions } from "@/lib/data";
import { DEFAULT_SHIFTZEITEN, DEFAULT_ZUSCHLAEGE, type ExtraZuschlag } from "@/lib/time";
import { supabase } from "@/integrations/supabase/client";
import { Button } from "@/components/ui/button";
import { SpaceDesignSettings } from "@/components/SpaceDesign";

export const Route = createFileRoute("/_authenticated/einstellungen")({
  beforeLoad: () => requireArea("einstellungen"),
  head: () => meta("Einstellungen – SchichtZeit", "Zuschläge, Schichtzeiten und Mitarbeiter verwalten."),
  component: Einstellungen,
});

const field = "w-full rounded-lg border bg-card px-2 py-1.5 text-sm outline-none";

function Einstellungen() {
  const { data: access } = useAccess();
  const queryClient = useQueryClient();
  const navigate = useNavigate();
  const canEdit = !!access?.isLead;

  const { data: z } = useQuery(zuschlaegeOptions);
  const { data: sz } = useQuery(schichtzeitenOptions);
  const [zusch, setZusch] = useState(DEFAULT_ZUSCHLAEGE);
  const [zeiten, setZeiten] = useState(DEFAULT_SHIFTZEITEN);
  const [notif, setNotif] = useState(false);
  const [saved, setSaved] = useState<string | null>(null);
  const [neuerFeiertag, setNeuerFeiertag] = useState<Record<string, string>>({});

  useEffect(() => setZusch(z ?? DEFAULT_ZUSCHLAEGE), [z]);
  useEffect(() => setZeiten(sz ?? DEFAULT_SHIFTZEITEN), [sz]);
  useEffect(() => setNotif(localStorage.getItem("schichtzeit-notifications") === "on"), []);

  const server = useQuery({
    queryKey: ["server-check"],
    refetchInterval: 20_000,
    queryFn: async () => {
      const t0 = performance.now();
      const { error } = await supabase.from("app_settings").select("key").limit(1);
      return { ok: !error, ms: Math.round(performance.now() - t0) };
    },
  });

  const saveZusch = useMutation({
    mutationFn: async () => {
      if ((zusch.extra ?? []).some((x) => !Number.isFinite(x.steuer_pct ?? 0) || (x.steuer_pct ?? 0) < 0 || (x.steuer_pct ?? 0) > 100)) {
        throw new Error("Der Steuerabzug muss zwischen 0 und 100 % liegen.");
      }
      const { error } = await supabase
        .from("app_settings")
        .update({ value: zusch, updated_at: new Date().toISOString() })
        .eq("key", "zuschlaege");
      if (error) throw error;
    },
    onSuccess: () => {
      setSaved("Zuschläge gespeichert");
      queryClient.invalidateQueries({ queryKey: ["settings"] });
    },
  });

  const saveZeiten = useMutation({
    mutationFn: async () => {
      const { error } = await supabase
        .from("app_settings")
        .update({ value: zeiten, updated_at: new Date().toISOString() })
        .eq("key", "schichtzeiten");
      if (error) throw error;
    },
    onSuccess: () => {
      setSaved("Schichtzeiten gespeichert");
      queryClient.invalidateQueries({ queryKey: ["settings"] });
    },
  });

  async function toggleNotif() {
    if (!notif) {
      if (!("Notification" in window)) {
        setSaved("Dieser Browser kann keine Benachrichtigungen zeigen.");
        return;
      }
      const perm = await Notification.requestPermission();
      if (perm !== "granted") {
        setSaved("Benachrichtigungen wurden im Browser blockiert.");
        return;
      }
      localStorage.setItem("schichtzeit-notifications", "on");
      setNotif(true);
      setSaved("Benachrichtigungen sind an. Neue Störungen erscheinen als Hinweis.");
    } else {
      localStorage.setItem("schichtzeit-notifications", "off");
      setNotif(false);
      setSaved("Benachrichtigungen sind aus.");
    }
  }

  return (
    <AppShell title="Einstellungen" icon={Settings}>
      {saved && <p className="rounded-lg bg-secondary p-2.5 text-sm">{saved}</p>}

      <Card className="p-3">
        <p className="mb-2 flex items-center gap-2 text-sm font-semibold">
          <Percent className="h-5 w-5" /> Zuschläge anpassen
        </p>
        {!canEdit && <p className="mb-2 text-xs text-muted-foreground">Nur Schichtleitung und Entwickler können das ändern.</p>}
        <div className="grid grid-cols-2 gap-2 text-xs">
          <label>
            Nachtzuschlag %
            <input className={`${field} mt-1`} type="number" disabled={!canEdit} value={zusch.nacht_pct} onChange={(e) => setZusch({ ...zusch, nacht_pct: Number(e.target.value) })} />
          </label>
          <label>
            Überstundenzuschlag %
            <input className={`${field} mt-1`} type="number" disabled={!canEdit} value={zusch.ueberstd_pct} onChange={(e) => setZusch({ ...zusch, ueberstd_pct: Number(e.target.value) })} />
          </label>
          <label>
            Nacht von
            <input className={`${field} mt-1`} type="time" disabled={!canEdit} value={zusch.nacht_von} onChange={(e) => setZusch({ ...zusch, nacht_von: e.target.value })} />
          </label>
          <label>
            Nacht bis
            <input className={`${field} mt-1`} type="time" disabled={!canEdit} value={zusch.nacht_bis} onChange={(e) => setZusch({ ...zusch, nacht_bis: e.target.value })} />
          </label>
          <label>
            Sollarbeit pro Tag (h)
            <input className={`${field} mt-1`} type="number" disabled={!canEdit} value={zusch.tag_soll_stunden} onChange={(e) => setZusch({ ...zusch, tag_soll_stunden: Number(e.target.value) })} />
          </label>
          <label>
            Sollarbeit pro Woche (h)
            <input className={`${field} mt-1`} type="number" disabled={!canEdit} value={zusch.woche_soll_stunden} onChange={(e) => setZusch({ ...zusch, woche_soll_stunden: Number(e.target.value) })} />
          </label>
          <label>
            Stundenlohn (€)
            <input className={`${field} mt-1`} type="number" step="0.01" disabled={!canEdit} value={zusch.stunden_lohn} onChange={(e) => setZusch({ ...zusch, stunden_lohn: Number(e.target.value) })} />
          </label>
        </div>
        <p className="mt-3 text-sm font-semibold">Weitere Zuschläge</p>
        <p className="text-xs text-muted-foreground">Tage antippen. „von“ gleich „bis“ heißt ganzer Tag. 0 % = aus.</p>
        {(zusch.extra ?? []).map((x, i) => {
          const set = (patch: Partial<ExtraZuschlag>) =>
            setZusch({ ...zusch, extra: zusch.extra.map((y, j) => (j === i ? { ...y, ...patch } : y)) });
          return (
            <div key={x.id} className="mt-2 space-y-2 rounded-lg border border-primary/40 bg-accent/40 p-2 text-xs">
              <div className="flex gap-2">
                <input className={`${field} flex-1`} disabled={!canEdit} value={x.name} onChange={(e) => set({ name: e.target.value })} aria-label="Name" />
                <input className={`${field} w-20`} type="number" disabled={!canEdit} value={x.pct} onChange={(e) => set({ pct: Number(e.target.value) })} aria-label="Prozent" />
                <span className="self-center">%</span>
                {canEdit && (
                  <button aria-label="Zuschlag entfernen" onClick={() => setZusch({ ...zusch, extra: zusch.extra.filter((_, j) => j !== i) })} className="rounded-full border p-2">
                    <Trash2 className="h-4 w-4" />
                  </button>
                )}
              </div>
              <div className="flex flex-wrap gap-1">
                {["So", "Mo", "Di", "Mi", "Do", "Fr", "Sa"].map((d, n) => {
                  const on = x.tage.includes(n);
                  return (
                    <button key={d} disabled={!canEdit} onClick={() => set({ tage: on ? x.tage.filter((t) => t !== n) : [...x.tage, n] })}
                      className={`rounded-full px-2.5 py-1 ${on ? "bg-primary text-primary-foreground" : "bg-secondary text-muted-foreground"}`}>
                      {d}
                    </button>
                  );
                })}
              </div>
              <div className="grid grid-cols-2 gap-2">
                 <label>Von (Uhr)<input aria-label={`Zuschlagsbeginn ${x.name}`} className={`${field} mt-1`} type="time" disabled={!canEdit} value={x.von} onChange={(e) => set({ von: e.target.value })} /></label>
                 <label>Bis (Uhr)<input aria-label={`Zuschlagsende ${x.name}`} className={`${field} mt-1`} type="time" disabled={!canEdit} value={x.bis} onChange={(e) => set({ bis: e.target.value })} /></label>
              </div>
              <p className="font-semibold text-primary">{x.von === x.bis ? "Gilt den ganzen Tag" : `Gilt von ${x.von} Uhr bis ${x.bis} Uhr${x.bis < x.von ? " (über Mitternacht)" : ""}`}</p>
               <label className="block">Steuerabzug (Schätzung) %
                 <input aria-label={`Steuerabzug ${x.name}`} className={`${field} mt-1`} type="number" min="0" max="100" step="0.1" disabled={!canEdit} value={x.steuer_pct ?? 0} onChange={(e) => set({ steuer_pct: Number(e.target.value) })} />
               </label>
               <p className="text-muted-foreground">Manueller Abzug nur von diesem Zuschlag, keine Lohnabrechnung. 0 % bestätigt keine gesetzliche Steuerfreiheit.</p>
              <div>
                <p className="font-semibold">Feiertage (genaue Tage)</p>
                 <p className="text-muted-foreground">Es gilt die Zeit von oben, auch über Mitternacht. Gleiche Uhrzeiten bedeuten ganzer Tag.</p>
                <div className="mt-1 flex flex-wrap gap-1">
                  {(x.daten ?? []).map((iso) => (
                    <button
                      key={iso}
                      disabled={!canEdit}
                      aria-label={`Feiertag ${iso} entfernen`}
                      onClick={() => set({ daten: (x.daten ?? []).filter((d) => d !== iso) })}
                      className="rounded-full bg-secondary px-2.5 py-1"
                    >
                      {new Date(`${iso}T00:00:00`).toLocaleDateString("de-DE")} ✕
                    </button>
                  ))}
                  {(x.daten ?? []).length === 0 && <span className="text-muted-foreground">Noch keine Feiertage eingetragen.</span>}
                </div>
                {canEdit && (
                  <div className="mt-1 flex gap-2">
                    <input
                      className={`${field} flex-1`}
                      type="date"
                      aria-label="Feiertag wählen"
                      value={neuerFeiertag[x.id] ?? ""}
                      onChange={(e) => setNeuerFeiertag({ ...neuerFeiertag, [x.id]: e.target.value })}
                    />
                    <button
                      onClick={() => {
                        const iso = neuerFeiertag[x.id];
                        if (!iso || (x.daten ?? []).includes(iso)) return;
                        set({ daten: [...(x.daten ?? []), iso].sort() });
                        setNeuerFeiertag({ ...neuerFeiertag, [x.id]: "" });
                      }}
                      className="rounded-lg bg-primary px-3 text-primary-foreground"
                    >
                      <Plus className="h-4 w-4" />
                    </button>
                  </div>
                )}
              </div>
            </div>
          );
        })}
        {canEdit && (
          <div className="mt-2 grid grid-cols-2 gap-2">
            <button
              onClick={() => setZusch({ ...zusch, extra: [...(zusch.extra ?? []), { id: crypto.randomUUID(), name: "Neuer Zuschlag", pct: 10, tage: [1, 2, 3, 4, 5], von: "00:00", bis: "00:00", daten: [] }] })}
              className="flex items-center justify-center gap-1 rounded-lg border border-dashed border-primary py-2 text-sm text-primary"
            >
              <Plus className="h-4 w-4" /> Zuschlag hinzufügen
            </button>
            <button
              onClick={() => setZusch({ ...zusch, extra: [...(zusch.extra ?? []), { id: crypto.randomUUID(), name: "Feiertagszuschlag", pct: 100, tage: [], von: "00:00", bis: "00:00", daten: [] }] })}
              className="flex items-center justify-center gap-1 rounded-lg border border-dashed border-primary py-2 text-sm text-primary"
            >
              <Plus className="h-4 w-4" /> Feiertagszuschlag
            </button>
          </div>
        )}
        {canEdit && (
           <Button onClick={() => saveZusch.mutate()} disabled={saveZusch.isPending} className="mt-2 w-full text-sm font-semibold">
            Zuschläge speichern
           </Button>
        )}
        {saveZusch.isError && <p className="mt-1 text-xs text-destructive">{String(saveZusch.error.message)}</p>}
      </Card>

      <Card className="p-3">
        <p className="mb-2 flex items-center gap-2 text-sm font-semibold">
          <Clock className="h-5 w-5" /> Schichtzeiten
        </p>
        <div className="space-y-2 text-xs">
          {(["frueh", "spaet", "nacht"] as const).map((k) => (
            <div key={k} className="grid grid-cols-3 items-center gap-2">
              <span className="capitalize">{sz?.[k]?.label ?? k}</span>
              <input className={field} type="time" disabled={!canEdit} value={zeiten[k].von} onChange={(e) => setZeiten({ ...zeiten, [k]: { ...zeiten[k], von: e.target.value } })} />
              <input className={field} type="time" disabled={!canEdit} value={zeiten[k].bis} onChange={(e) => setZeiten({ ...zeiten, [k]: { ...zeiten[k], bis: e.target.value } })} />
            </div>
          ))}
        </div>
        {canEdit && (
          <button onClick={() => saveZeiten.mutate()} disabled={saveZeiten.isPending} className="mt-2 w-full rounded-lg bg-primary py-2 text-sm font-semibold disabled:opacity-60">
            Schichtzeiten speichern
          </button>
        )}
        {saveZeiten.isError && <p className="mt-1 text-xs text-destructive">{String(saveZeiten.error.message)}</p>}
      </Card>

      <Card className="divide-y">
        <div className="flex items-center gap-3 px-3 py-3 text-sm">
          <Bell className="h-5 w-5" />
          <div className="flex-1">
            Benachrichtigungen
            <p className="text-xs text-muted-foreground">Hinweis im Browser, wenn eine Störung gemeldet wird</p>
          </div>
          <button
            onClick={toggleNotif}
            aria-label="Benachrichtigungen umschalten"
            className={`h-6 w-11 rounded-full p-0.5 ${notif ? "bg-primary" : "bg-secondary"}`}
          >
            <span className={`block h-5 w-5 rounded-full bg-primary-foreground transition ${notif ? "translate-x-5" : ""}`} />
          </button>
        </div>

        {access?.isLead && (
          <Link to="/leitung" className="flex items-center gap-3 px-3 py-3 text-sm">
            <Users className="h-5 w-5" />
            <span className="flex-1">Mitarbeiterverwaltung</span>
            <ChevronRight className="h-5 w-5" />
          </Link>
        )}

        <div className="flex items-center gap-3 px-3 py-3 text-sm">
          <Database className="h-5 w-5" />
          <div className="flex-1">
            Zentraldatenbank / Server
            <p className={server.data?.ok ? "text-success" : "text-destructive"}>
              {server.data?.ok ? `● Verbunden (${server.data.ms} ms)` : "● Nicht erreichbar"}
            </p>
          </div>
        </div>

        <div className="flex items-center gap-3 px-3 py-3 text-sm">
          <Cloud className="h-5 w-5" />
          <div className="flex-1">
            Daten sichern
            <p className="text-xs text-muted-foreground">
              Die Datenbank wird vom Anbieter automatisch gesichert – Sie müssen nichts tun.
            </p>
          </div>
        </div>

        {access?.isDev && (
          <Link to="/entwicklung" className="flex items-center gap-3 px-3 py-3 text-sm">
            <Settings className="h-5 w-5" />
            <span className="flex-1">Entwickler-Dashboard</span>
            <ChevronRight className="h-5 w-5" />
          </Link>
        )}

        <div className="flex items-center gap-3 px-3 py-3 text-sm">
          <Info className="h-5 w-5" />
          <div className="flex-1">
            App-Info
            <p className="text-xs text-muted-foreground">SchichtZeit • Web-App im Browser • Version 0.1</p>
          </div>
        </div>
      </Card>

      <button
        onClick={() => performSignOut({ queryClient, navigate })}
        className="flex w-full items-center justify-center gap-2 rounded-xl border bg-card py-3 text-sm font-semibold"
      >
        <LogOut className="h-4 w-4" /> Abmelden
      </button>
      <SpaceDesignSettings />
    </AppShell>
  );
}

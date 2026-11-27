import { useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { ChevronDown, ChevronRight, Trash2 } from "lucide-react";
import { supabase } from "@/integrations/supabase/client";

type Row = Record<string, unknown>;
type TableName =
  | "profiles" | "user_roles" | "work_entries" | "work_breaks" | "shift_assignments"
  | "machines" | "machine_assignments" | "faults" | "messages" | "reports" | "app_settings" | "invites";

const KEYS: Partial<Record<TableName, string[]>> = {
  app_settings: ["key"],
  machine_assignments: ["machine_id", "user_id"],
};
const READONLY = new Set(["id", "created_at", "updated_at", "token"]);

const field = "w-full min-w-0 rounded border bg-card px-1.5 py-1 text-xs outline-none";

function match(q: any, keys: string[], row: Row) {
  for (const k of keys) q = q.eq(k, row[k]);
  return q;
}

function RowEditor({ table, row, keys, onDone }: { table: TableName; row: Row; keys: string[]; onDone: () => void }) {
  const [draft, setDraft] = useState<Row>({});
  const [err, setErr] = useState<string | null>(null);
  const update = useMutation({
    mutationFn: async (patch: Row) => {
      const { error } = await match(supabase.from(table).update(patch as never), keys, row);
      if (error) throw error;
    },
    onSuccess: () => { setDraft({}); setErr(null); onDone(); },
    onError: (e) => setErr(e instanceof Error ? e.message : "Speichern nicht erlaubt"),
  });
  const del = useMutation({
    mutationFn: async () => {
      const { error } = await match(supabase.from(table).delete(), keys, row);
      if (error) throw error;
    },
    onSuccess: onDone,
    onError: (e) => setErr(e instanceof Error ? e.message : "Löschen nicht erlaubt"),
  });

  return (
    <div className="space-y-1 rounded-lg border bg-card/60 p-2">
      {Object.entries(row).map(([k, v]) => {
        if (v !== null && typeof v === "object" && !Array.isArray(v) && !(k === "value" || k === "payload")) return null;
        const editable = !READONLY.has(k) && !keys.includes(k);
        const cur = k in draft ? draft[k] : v;
        return (
          <div key={k} className="grid grid-cols-[6.5rem_minmax(0,1fr)] items-center gap-1 text-xs">
            <span className="truncate text-muted-foreground">{k}</span>
            {typeof v === "boolean" ? (
              <button
                aria-label={`${k} umschalten`}
                disabled={!editable || update.isPending}
                onClick={() => update.mutate({ [k]: !v })}
                className={`w-fit rounded-full px-3 py-1 font-semibold ${v ? "bg-success/20 text-success" : "bg-destructive/20 text-destructive"}`}
              >
                {v ? "aktiv – tippen zum Deaktivieren" : "deaktiviert – tippen zum Aktivieren"}
              </button>
            ) : editable ? (
              <input
                aria-label={k}
                className={field}
                value={typeof cur === "object" && cur !== null ? JSON.stringify(cur) : String(cur ?? "")}
                onChange={(e) => setDraft({ ...draft, [k]: e.target.value })}
              />
            ) : (
              <span className="truncate">{String(v ?? "–")}</span>
            )}
          </div>
        );
      })}
      {err && <p className="text-xs text-destructive">Nicht möglich: {err}</p>}
      <div className="flex gap-2">
        {Object.keys(draft).length > 0 && (
          <button
            onClick={() => {
              const patch: Row = {};
              for (const [k, val] of Object.entries(draft)) {
                const orig = row[k];
                const s = String(val);
                if (typeof orig === "number") patch[k] = s === "" ? null : Number(s);
                else if (orig !== null && typeof orig === "object") { try { patch[k] = JSON.parse(s); } catch { setErr(`${k}: ungültiges Format`); return; } }
                else patch[k] = s === "" && orig === null ? null : s;
              }
              update.mutate(patch);
            }}
            className="flex-1 rounded-lg bg-primary py-1.5 text-xs font-semibold text-primary-foreground"
          >
            Speichern
          </button>
        )}
        <button
          aria-label="Eintrag löschen"
          onClick={() => { if (confirm("Diesen Eintrag wirklich löschen?")) del.mutate(); }}
          className="rounded-lg border border-destructive/60 px-3 py-1.5 text-destructive"
        >
          <Trash2 className="h-4 w-4" />
        </button>
      </div>
    </div>
  );
}

export function DbTable({ table, count }: { table: TableName; count: number | undefined }) {
  const [open, setOpen] = useState(false);
  const qc = useQueryClient();
  const keys = KEYS[table] ?? ["id"];
  const rows = useQuery({
    enabled: open,
    queryKey: ["db-editor", table],
    queryFn: async () => {
      const { data, error } = await supabase.from(table).select("*").limit(50);
      if (error) throw error;
      return (data ?? []) as Row[];
    },
  });
  const refresh = () => {
    qc.invalidateQueries({ queryKey: ["db-editor", table] });
    qc.invalidateQueries({ queryKey: ["counts"] });
    qc.invalidateQueries();
  };
  return (
    <div className="rounded bg-secondary/60">
      <button onClick={() => setOpen(!open)} className="flex w-full items-center justify-between px-2 py-2 text-xs">
        <span className="flex items-center gap-1">{open ? <ChevronDown className="h-4 w-4" /> : <ChevronRight className="h-4 w-4" />}{table}</span>
        <b>{count ?? "…"}</b>
      </button>
      {open && (
        <div className="space-y-2 px-2 pb-2">
          {rows.isError && <p className="text-xs text-destructive">Konnte nicht geladen werden.</p>}
          {rows.data?.length === 0 && <p className="text-xs text-muted-foreground">Keine Einträge.</p>}
          {rows.data?.map((r) => (
            <RowEditor key={keys.map((k) => String(r[k])).join("|")} table={table} row={r} keys={keys} onDone={refresh} />
          ))}
          {(rows.data?.length ?? 0) >= 50 && <p className="text-xs text-muted-foreground">Es werden die ersten 50 Einträge gezeigt.</p>}
        </div>
      )}
    </div>
  );
}

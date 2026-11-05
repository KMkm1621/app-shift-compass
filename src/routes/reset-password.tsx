import { createFileRoute, useNavigate } from "@tanstack/react-router";
import { useEffect, useState } from "react";
import { KeyRound } from "lucide-react";
import { supabase } from "@/integrations/supabase/client";
import { meta } from "@/components/AppShell";

export const Route = createFileRoute("/reset-password")({
  ssr: false,
  head: () => meta("Neues Passwort – SchichtZeit", "Neues Passwort für Ihr SchichtZeit-Konto setzen."),
  component: ResetPassword,
});

const field =
  "w-full rounded-lg border bg-card px-3 py-2.5 text-sm outline-none focus:ring-2 focus:ring-ring";

function ResetPassword() {
  const navigate = useNavigate();
  const [ready, setReady] = useState(false);
  const [password, setPassword] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    // The recovery link carries #type=recovery; without it nobody may set a password.
    supabase.auth.getSession().then(({ data }) => {
      const hash = window.location.hash || "";
      const isRecovery = hash.includes("type=recovery");
      if (isRecovery && data.session) {
        setReady(true);
        return;
      }
      setError("Dieser Link ist abgelaufen. Bitte fordern Sie ihn neu an.");
    });
  }, []);

  async function submit(e: React.FormEvent) {
    e.preventDefault();
    setBusy(true);
    setError(null);
    const { error } = await supabase.auth.updateUser({ password });
    setBusy(false);
    if (error) {
      setError(error.message);
      return;
    }
    await navigate({ to: "/", replace: true });
  }

  return (
    <div className="mx-auto flex min-h-screen max-w-md flex-col justify-center px-5 py-10">
      <h1 className="mb-2 text-xl font-bold">Neues Passwort</h1>
      <p className="mb-4 text-sm text-muted-foreground">
        Geben Sie Ihr neues Passwort ein. Danach sind Sie sofort angemeldet.
      </p>
      <form onSubmit={submit} className="space-y-3 rounded-xl border bg-card p-4">
        <label className="block text-sm font-semibold">
          Neues Passwort
          <input
            className={`${field} mt-1`}
            type="password"
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            minLength={6}
            autoComplete="new-password"
            required
          />
        </label>
        {error && <p className="rounded-lg bg-destructive/15 p-2.5 text-sm">{error}</p>}
        <button
          type="submit"
          disabled={busy || !ready}
          className="flex w-full items-center justify-center gap-2 rounded-lg bg-primary py-3 font-semibold glow disabled:opacity-60"
        >
          <KeyRound className="h-5 w-5" />
          {busy ? "Bitte warten …" : "Passwort speichern"}
        </button>
      </form>
    </div>
  );
}

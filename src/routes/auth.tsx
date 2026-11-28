import { createFileRoute, useNavigate } from "@tanstack/react-router";
import { useState } from "react";
import { Factory, LogIn, MailCheck, UserPlus } from "lucide-react";
import { supabase } from "@/integrations/supabase/client";
import { lovable } from "@/integrations/lovable";
import { Button } from "@/components/ui/button";
import { meta } from "@/components/AppShell";

export const Route = createFileRoute("/auth")({
  ssr: false,
  head: () => meta("Anmeldung – SchichtZeit", "Mit E-Mail und Passwort bei SchichtZeit anmelden."),
  component: Auth,
});

const field =
  "w-full rounded-lg border bg-card px-3 py-2.5 text-sm outline-none focus:ring-2 focus:ring-ring";

function Auth() {
  const navigate = useNavigate();
  const invite = typeof window !== "undefined" ? new URLSearchParams(window.location.search).get("einladung") : null;
  const [mode, setMode] = useState<"login" | "signup">(invite ? "signup" : "login");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [name, setName] = useState("");
  const [busy, setBusy] = useState(false);
  const [info, setInfo] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  async function submit(e: React.FormEvent) {
    e.preventDefault();
    setBusy(true);
    setError(null);
    setInfo(null);
    try {
      if (mode === "signup") {
        const { data, error } = await supabase.auth.signUp({
          email: email.trim(),
          password,
          options: {
            data: { display_name: name.trim(), invite: invite ?? "" },
            emailRedirectTo: window.location.origin,
          },
        });
        if (error) throw new Error(error.message.includes("Database error") ? "Der Einladungslink ist ungültig, abgelaufen oder schon benutzt." : error.message);
        if (data.session) {
          await navigate({ to: "/", replace: true });
          return;
        }
        setInfo(
          "Fast fertig: Bitte öffnen Sie Ihre E-Mail und bestätigen Sie den Link. Danach können Sie sich anmelden.",
        );
      } else {
        const { error } = await supabase.auth.signInWithPassword({
          email: email.trim(),
          password,
        });
        if (error) throw error;
        await navigate({ to: "/", replace: true });
      }
    } catch (err) {
      setError(
        err instanceof Error
          ? err.message.replace("Invalid login credentials", "E-Mail oder Passwort stimmt nicht.")
          : "Das hat nicht geklappt. Bitte erneut versuchen.",
      );
    } finally {
      setBusy(false);
    }
  }

  async function appleSignIn() {
    setBusy(true);
    setError(null);
    setInfo(null);
    const result = await lovable.auth.signInWithOAuth("apple", {
      redirect_uri: window.location.origin,
    });
    if (result.error) {
      setBusy(false);
      setError("Die Anmeldung mit Apple hat nicht geklappt. Bitte erneut versuchen oder mit E-Mail anmelden.");
      return;
    }
    if (result.redirected) return; // Der Browser öffnet jetzt Apple.
    await navigate({ to: "/", replace: true });
  }

  async function forgot() {
    setBusy(true);
    setError(null);
    setInfo(null);
    const { error } = await supabase.auth.resetPasswordForEmail(email.trim(), {
      redirectTo: `${window.location.origin}/reset-password`,
    });
    setBusy(false);
    if (error) setError(error.message);
    else setInfo("Wir haben Ihnen einen Link zum neuen Passwort geschickt.");
  }

  return (
    <div className="mx-auto flex min-h-screen max-w-md flex-col justify-center px-5 py-10">
      <div className="mb-6 flex flex-col items-center gap-2 text-center">
        <Factory className="h-12 w-12 text-primary" />
        <h1 className="text-2xl font-bold">SchichtZeit</h1>
        <p className="text-sm text-muted-foreground">
          Zeiterfassung und Schichtplanung für die Druckerei
        </p>
      </div>

      <form onSubmit={submit} className="space-y-3 rounded-xl border bg-card p-4">
        {mode === "signup" && (
          <label className="block text-sm font-semibold">
            Name
            <input
              className={`${field} mt-1`}
              value={name}
              onChange={(e) => setName(e.target.value)}
              placeholder="Korbinian Bräuner"
              autoComplete="name"
              required
            />
          </label>
        )}
        <label className="block text-sm font-semibold">
          E-Mail
          <input
            className={`${field} mt-1`}
            type="email"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            placeholder="name@firma.de"
            autoComplete="email"
            required
          />
        </label>
        <label className="block text-sm font-semibold">
          Passwort
          <input
            className={`${field} mt-1`}
            type="password"
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            placeholder="mindestens 6 Zeichen"
            autoComplete={mode === "signup" ? "new-password" : "current-password"}
            minLength={6}
            required
          />
        </label>

        {info && (
          <p className="flex items-start gap-2 rounded-lg bg-success/15 p-2.5 text-sm text-success">
            <MailCheck className="mt-0.5 h-4 w-4 shrink-0" />
            {info}
          </p>
        )}
        {error && <p className="rounded-lg bg-destructive/15 p-2.5 text-sm">{error}</p>}

        <button
          type="submit"
          disabled={busy}
          className="flex w-full items-center justify-center gap-2 rounded-lg bg-primary py-3 font-semibold glow disabled:opacity-60"
        >
          {mode === "signup" ? (
            <UserPlus className="h-5 w-5" />
          ) : (
            <LogIn className="h-5 w-5" />
          )}
          {busy ? "Bitte warten …" : mode === "signup" ? "Konto anlegen" : "Anmelden"}
        </button>

        {mode === "login" && (
          <>
            <div className="flex items-center gap-3 text-xs text-muted-foreground">
              <span className="h-px flex-1 bg-border" />
              oder
              <span className="h-px flex-1 bg-border" />
            </div>
            <Button
              type="button"
              onClick={appleSignIn}
              disabled={busy}
              className="apple-signin-button h-12 w-full rounded-lg text-[21px] font-medium"
            >
              <img src="/apple-logo.svg" alt="" aria-hidden="true" className="h-6 w-auto" />
              Mit Apple anmelden
            </Button>
          </>
        )}

        <div className="flex items-center justify-between text-sm">
          {invite && (<button
            type="button"
            onClick={() => {
              setMode(mode === "signup" ? "login" : "signup");
              setError(null);
              setInfo(null);
            }}
            className="underline"
          >
            {mode === "signup" ? "Schon ein Konto? Anmelden" : "Konto anlegen"}
          </button>)}
          {mode === "login" && (
            <button type="button" onClick={forgot} disabled={busy || !email} className="underline">
              Passwort vergessen
            </button>
          )}
        </div>
      </form>

      <p className="mt-4 text-center text-xs text-muted-foreground">
        Neue Konten nur mit Einladungslink der Schichtleitung.
      </p>
    </div>
  );
}

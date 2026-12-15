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
  "h-12 w-full rounded-lg border bg-background/70 px-3 text-base outline-none focus:ring-2 focus:ring-ring";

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
    <div className="auth-page mx-auto flex min-h-screen max-w-md flex-col justify-center px-6 py-10">
      <div className="mb-8 flex flex-col items-start gap-3">
        <span className="mb-2 flex h-14 w-14 items-center justify-center rounded-lg border border-primary/40 bg-primary/15"><Factory className="h-7 w-7 text-primary" /></span>
        <h1 className="text-4xl font-bold">SchichtZeit</h1>
        <p className="max-w-64 text-sm leading-relaxed text-muted-foreground">
          Zeiterfassung und Schichtplanung für die Druckerei
        </p>
      </div>

      <form onSubmit={submit} className="space-y-4 border-t border-border pt-6">
        <h2 className="pb-1 text-xl font-semibold">{mode === "signup" ? "Konto anlegen" : "Willkommen zurück"}</h2>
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

        <Button
          type="submit"
          disabled={busy}
          className="h-12 w-full rounded-lg font-semibold glow"
        >
          {mode === "signup" ? (
            <UserPlus className="h-5 w-5" />
          ) : (
            <LogIn className="h-5 w-5" />
          )}
          {busy ? "Bitte warten …" : mode === "signup" ? "Konto anlegen" : "Anmelden"}
        </Button>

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
          {invite && (<Button
            variant="link"
            type="button"
            onClick={() => {
              setMode(mode === "signup" ? "login" : "signup");
              setError(null);
              setInfo(null);
            }}
            className="h-auto whitespace-normal px-0 py-2"
          >
            {mode === "signup" ? "Schon ein Konto? Anmelden" : "Konto anlegen"}
          </Button>)}
          {mode === "login" && (
            <Button variant="link" type="button" onClick={forgot} disabled={busy || !email} className="h-auto px-0 py-2 text-muted-foreground">
              Passwort vergessen
            </Button>
          )}
        </div>
      </form>

      <p className="mt-6 text-xs leading-relaxed text-muted-foreground">
        Neue Konten nur mit Einladungslink der Schichtleitung.
      </p>
    </div>
  );
}

'use client';

/**
 * FlutterGo admin kit (managed). Wraps every page: signs the admin in with
 * the app's own accounts and lets only admins (is_admin() in the database)
 * through. Covers "forgot password", the reset link's "choose a new
 * password", accounts without admin access, and a database that is not set up
 * yet. The database decides who is an admin; this screen only reports it.
 */
import { useCallback, useEffect, useMemo, useState, type FormEvent, type ReactNode } from 'react';
import type { Session } from '@supabase/supabase-js';

import { APP_NAME } from '../../lib/app-meta';
import { friendlyError, isMissingSetup } from '../../lib/admin/errors';
import { AdminSessionContext, type AdminSession } from '../../lib/admin/session';
import { SUPABASE_IS_CONFIGURED, supabase } from '../../lib/supabase';
import { Icon } from './Icon';
import { useToast } from './Toast';

type GateState =
  | { kind: 'loading' }
  | { kind: 'signed-out' }
  | { kind: 'recovery' }
  | { kind: 'checking'; session: Session }
  | { kind: 'admin'; session: Session }
  | { kind: 'not-admin'; session: Session }
  | { kind: 'setup-missing'; session: Session }
  | { kind: 'error'; session: Session; message: string };

function inRecoveryLink(): boolean {
  if (typeof window === 'undefined') return false;
  return /type=recovery/.test(window.location.hash);
}

function clearAuthHash(): void {
  if (typeof window === 'undefined' || !window.location.hash) return;
  window.history.replaceState(null, '', window.location.pathname + window.location.search);
}

export function AdminGate({ children }: { children: ReactNode }) {
  const [state, setState] = useState<GateState>({ kind: 'loading' });
  const [attempt, setAttempt] = useState(0);

  const checkAdmin = useCallback(async (session: Session) => {
    if (!supabase) return;
    setState({ kind: 'checking', session });
    const { data, error } = await supabase.rpc('is_admin');
    if (error) {
      setState(isMissingSetup(error)
        ? { kind: 'setup-missing', session }
        : { kind: 'error', session, message: friendlyError(error) });
      return;
    }
    setState(data === true ? { kind: 'admin', session } : { kind: 'not-admin', session });
  }, []);

  useEffect(() => {
    if (!supabase) return;
    const client = supabase;
    let cancelled = false;
    const recovering = inRecoveryLink();
    if (recovering) setState({ kind: 'recovery' });
    void client.auth.getSession().then(({ data }) => {
      if (cancelled || recovering) return;
      if (data.session) void checkAdmin(data.session);
      else setState({ kind: 'signed-out' });
    });
    const { data: listener } = client.auth.onAuthStateChange((event, session) => {
      if (cancelled) return;
      if (event === 'PASSWORD_RECOVERY') {
        setState({ kind: 'recovery' });
        return;
      }
      if (event === 'SIGNED_OUT') {
        setState({ kind: 'signed-out' });
        return;
      }
      // A reset link signs the person in too: they choose a password first.
      if (event === 'SIGNED_IN' && session && !inRecoveryLink()) void checkAdmin(session);
    });
    return () => {
      cancelled = true;
      listener.subscription.unsubscribe();
    };
  }, [checkAdmin, attempt]);

  const signOut = useCallback(async () => {
    await supabase?.auth.signOut();
    setState({ kind: 'signed-out' });
  }, []);

  const adminSession = useMemo<AdminSession | null>(() => {
    if (state.kind !== 'admin') return null;
    return {
      session: state.session,
      user: state.session.user,
      email: state.session.user.email ?? '',
      signOut,
    };
  }, [state, signOut]);

  if (!SUPABASE_IS_CONFIGURED || !supabase) {
    return (
      <GateCard icon="link" title="Connect your database">
        <p className="adm-gate-text">
          This panel manages the same data as {APP_NAME}. In FlutterGo, connect Supabase for this project
          (Project settings, Supabase), then rebuild the preview.
        </p>
      </GateCard>
    );
  }

  switch (state.kind) {
    case 'loading':
    case 'checking':
      return <GateLoading />;
    case 'signed-out':
      return <SignIn />;
    case 'recovery':
      return (
        <NewPassword
          onDone={(session) => {
            clearAuthHash();
            if (session) void checkAdmin(session);
            else setState({ kind: 'signed-out' });
          }}
        />
      );
    case 'not-admin':
      return (
        <GateCard icon="lock" title="No admin access">
          <p className="adm-gate-text">
            {state.session.user.email ?? 'This account'} can sign in to {APP_NAME}, but it is not an admin.
            An admin can add you on the Users page.
          </p>
          <button type="button" className="adm-btn adm-btn-secondary adm-btn-block" onClick={() => void signOut()}>
            Sign out
          </button>
        </GateCard>
      );
    case 'setup-missing':
      return (
        <GateCard icon="shield" title="Admin access is not set up yet">
          <p className="adm-gate-text">
            The database does not have its admin rules yet. Ask FlutterGo to build the admin panel: it sets
            them up and makes your account the first admin.
          </p>
          <button type="button" className="adm-btn adm-btn-secondary adm-btn-block" onClick={() => void signOut()}>
            Sign out
          </button>
        </GateCard>
      );
    case 'error':
      return (
        <GateCard icon="alert" title="Could not open the panel">
          <p className="adm-gate-text">{state.message}</p>
          <button
            type="button"
            className="adm-btn adm-btn-primary adm-btn-block"
            onClick={() => {
              setState({ kind: 'loading' });
              setAttempt((n) => n + 1);
            }}
          >
            Try again
          </button>
        </GateCard>
      );
    case 'admin':
      return <AdminSessionContext.Provider value={adminSession}>{children}</AdminSessionContext.Provider>;
    default:
      return null;
  }
}

function Brand() {
  return (
    <div className="adm-gate-brand">
      <span className="adm-brand-mark" aria-hidden="true">{APP_NAME.trim().charAt(0).toUpperCase() || 'A'}</span>
      <span className="adm-gate-brand-name">{APP_NAME}</span>
      <span className="adm-brand-tag">Admin</span>
    </div>
  );
}

/**
 * The brand panel of the split sign-in (`data-adm-gate="split"` on <html>,
 * picked by FlutterGo); the other sign-in looks hide it.
 */
function GateAside() {
  return (
    <aside className="adm-gate-aside" aria-hidden="true">
      <span className="adm-gate-aside-mark">{APP_NAME.trim().charAt(0).toUpperCase() || 'A'}</span>
      <span className="adm-gate-aside-name">{APP_NAME}</span>
      <span className="adm-gate-aside-line">Admin</span>
    </aside>
  );
}

function GateCard({ icon, title, children }: { icon?: Parameters<typeof Icon>[0]['name']; title: string; children: ReactNode }) {
  return (
    <main className="adm-gate">
      <GateAside />
      <div className="adm-gate-card reveal is-in">
        <Brand />
        {icon ? (
          <span className="adm-gate-icon" aria-hidden="true">
            <Icon name={icon} size={22} />
          </span>
        ) : null}
        <h1 className="adm-gate-title">{title}</h1>
        {children}
      </div>
    </main>
  );
}

function GateLoading() {
  return (
    <main className="adm-gate" aria-busy="true">
      <GateAside />
      <div className="adm-gate-card">
        <Brand />
        <div className="skeleton" style={{ height: 22, width: '55%', marginTop: 8 }} />
        <div className="skeleton" style={{ height: 40, marginTop: 20 }} />
        <div className="skeleton" style={{ height: 40, marginTop: 12 }} />
        <span className="adm-sr-only">Loading</span>
      </div>
    </main>
  );
}

function SignIn() {
  const [mode, setMode] = useState<'sign-in' | 'forgot' | 'sent'>('sign-in');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');

  async function signIn(event: FormEvent) {
    event.preventDefault();
    if (!supabase) return;
    setBusy(true);
    setError('');
    const { error: signInError } = await supabase.auth.signInWithPassword({ email: email.trim(), password });
    setBusy(false);
    if (signInError) setError(friendlyError(signInError));
  }

  async function sendReset(event: FormEvent) {
    event.preventDefault();
    if (!supabase) return;
    setBusy(true);
    setError('');
    // The link must come back to THIS page (preview or live), never the Site URL.
    const { error: resetError } = await supabase.auth.resetPasswordForEmail(email.trim(), {
      redirectTo: window.location.origin + window.location.pathname,
    });
    setBusy(false);
    if (resetError) setError(friendlyError(resetError));
    else setMode('sent');
  }

  if (mode === 'sent') {
    return (
      <GateCard icon="mail" title="Check your email">
        <p className="adm-gate-text">
          If {email.trim() || 'that address'} has an account, a link to choose a new password is on its way. Open it on this
          device.
        </p>
        <button type="button" className="adm-btn adm-btn-secondary adm-btn-block" onClick={() => setMode('sign-in')}>
          Back to sign in
        </button>
      </GateCard>
    );
  }

  if (mode === 'forgot') {
    return (
      <GateCard title="Reset your password">
        <p className="adm-gate-text">We will email you a link to choose a new password.</p>
        <form className="adm-gate-form" onSubmit={sendReset} noValidate>
          <label className="adm-label" htmlFor="adm-reset-email">Email</label>
          <input
            id="adm-reset-email"
            className="adm-input"
            type="email"
            autoComplete="email"
            value={email}
            onChange={(event) => setEmail(event.target.value)}
            required
          />
          {error ? <p className="adm-form-error shake" role="alert">{error}</p> : null}
          <button type="submit" className="adm-btn adm-btn-primary adm-btn-block press" disabled={busy || !email.trim()}>
            {busy ? 'Sending…' : 'Send reset link'}
          </button>
          <button type="button" className="adm-link-button" onClick={() => { setMode('sign-in'); setError(''); }}>
            Back to sign in
          </button>
        </form>
      </GateCard>
    );
  }

  return (
    <GateCard title="Sign in">
      <p className="adm-gate-text">Use your {APP_NAME} account.</p>
      <form className="adm-gate-form" onSubmit={signIn} noValidate>
        <label className="adm-label" htmlFor="adm-email">Email</label>
        <input
          id="adm-email"
          className="adm-input"
          type="email"
          autoComplete="email"
          value={email}
          onChange={(event) => setEmail(event.target.value)}
          required
        />
        <label className="adm-label" htmlFor="adm-password">Password</label>
        <div className="adm-input-group">
          <input
            id="adm-password"
            className="adm-input"
            type={showPassword ? 'text' : 'password'}
            autoComplete="current-password"
            value={password}
            onChange={(event) => setPassword(event.target.value)}
            required
          />
          <button
            type="button"
            className="adm-icon-button"
            onClick={() => setShowPassword((v) => !v)}
            aria-label={showPassword ? 'Hide password' : 'Show password'}
          >
            <Icon name={showPassword ? 'eye-off' : 'eye'} size={17} />
          </button>
        </div>
        {error ? <p className="adm-form-error shake" role="alert">{error}</p> : null}
        <button type="submit" className="adm-btn adm-btn-primary adm-btn-block press" disabled={busy || !email.trim() || !password}>
          {busy ? 'Signing in…' : 'Sign in'}
        </button>
        <button type="button" className="adm-link-button" onClick={() => { setMode('forgot'); setError(''); }}>
          Forgot password?
        </button>
      </form>
    </GateCard>
  );
}

function NewPassword({ onDone }: { onDone: (session: Session | null) => void }) {
  const toast = useToast();
  const [password, setPassword] = useState('');
  const [repeat, setRepeat] = useState('');
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');

  async function save(event: FormEvent) {
    event.preventDefault();
    if (!supabase) return;
    if (password.length < 6) {
      setError('Use at least 6 characters.');
      return;
    }
    if (password !== repeat) {
      setError('The two passwords are different.');
      return;
    }
    setBusy(true);
    setError('');
    const { error: updateError } = await supabase.auth.updateUser({ password });
    setBusy(false);
    if (updateError) {
      setError(friendlyError(updateError));
      return;
    }
    toast.success('Password changed');
    const { data } = await supabase.auth.getSession();
    onDone(data.session);
  }

  return (
    <GateCard icon="lock" title="Choose a new password">
      <form className="adm-gate-form" onSubmit={save} noValidate>
        <label className="adm-label" htmlFor="adm-new-password">New password</label>
        <input
          id="adm-new-password"
          className="adm-input"
          type="password"
          autoComplete="new-password"
          value={password}
          onChange={(event) => setPassword(event.target.value)}
          minLength={6}
          required
        />
        <label className="adm-label" htmlFor="adm-repeat-password">Repeat it</label>
        <input
          id="adm-repeat-password"
          className="adm-input"
          type="password"
          autoComplete="new-password"
          value={repeat}
          onChange={(event) => setRepeat(event.target.value)}
          required
        />
        {error ? <p className="adm-form-error shake" role="alert">{error}</p> : null}
        <button type="submit" className="adm-btn adm-btn-primary adm-btn-block press" disabled={busy || !password || !repeat}>
          {busy ? 'Saving…' : 'Save password'}
        </button>
      </form>
    </GateCard>
  );
}

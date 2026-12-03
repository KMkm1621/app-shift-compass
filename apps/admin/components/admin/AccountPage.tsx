'use client';

/**
 * FlutterGo admin kit (managed). The signed-in admin's own account: email,
 * a new password, and sign out.
 */
import { useState, type FormEvent } from 'react';

import { friendlyError } from '../../lib/admin/errors';
import { formatDate } from '../../lib/admin/format';
import { useAdmin } from '../../lib/admin/session';
import { supabase } from '../../lib/supabase';
import { Icon } from './Icon';
import { useToast } from './Toast';
import { Card, PageHeader } from './ui';

export function AccountPage() {
  const { email, user, signOut } = useAdmin();
  const toast = useToast();
  const [password, setPassword] = useState('');
  const [repeat, setRepeat] = useState('');
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');

  const save = async (event: FormEvent) => {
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
    setPassword('');
    setRepeat('');
    toast.success('Password changed');
  };

  return (
    <>
      <PageHeader title="Account" description="Your sign-in for this panel. It is the same account you use in the app." />
      <div className="adm-stack">
        <Card title="Signed in as">
          <div className="adm-person adm-person-lg">
            <span className="adm-avatar" aria-hidden="true">{(email.charAt(0) || '?').toUpperCase()}</span>
            <div>
              <div className="adm-strong">{email}</div>
              {user.created_at ? <div className="adm-muted">Account since {formatDate(user.created_at)}</div> : null}
            </div>
          </div>
        </Card>
        <Card title="Change password" description="Use at least 6 characters.">
          <form className="adm-form adm-form-narrow" onSubmit={save} noValidate>
            <div className="adm-field">
              <label className="adm-label" htmlFor="adm-account-password">New password</label>
              <input
                id="adm-account-password"
                className="adm-input"
                type="password"
                autoComplete="new-password"
                value={password}
                onChange={(event) => setPassword(event.target.value)}
              />
            </div>
            <div className="adm-field">
              <label className="adm-label" htmlFor="adm-account-repeat">Repeat it</label>
              <input
                id="adm-account-repeat"
                className="adm-input"
                type="password"
                autoComplete="new-password"
                value={repeat}
                onChange={(event) => setRepeat(event.target.value)}
              />
            </div>
            {error ? <p className="adm-form-error shake" role="alert">{error}</p> : null}
            <div>
              <button type="submit" className="adm-btn adm-btn-primary press" disabled={busy || !password || !repeat}>
                {busy ? 'Saving…' : 'Save new password'}
              </button>
            </div>
          </form>
        </Card>
        <Card title="Sign out" description="Sign out of this panel on this device.">
          <button type="button" className="adm-btn adm-btn-secondary" onClick={() => void signOut()}>
            <Icon name="logout" size={16} />
            Sign out
          </button>
        </Card>
      </div>
    </>
  );
}

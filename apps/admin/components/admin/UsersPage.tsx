'use client';

/**
 * FlutterGo admin kit (managed). The app's accounts (public.profiles) and who
 * is an admin (public.admins). Admins add and remove admins here; nobody can
 * remove their own admin access, and the database enforces that too.
 */
import { useEffect, useState } from 'react';

import { cleanSearch, useAsync } from '../../lib/admin/data';
import { friendlyError, isMissingSetup } from '../../lib/admin/errors';
import { formatDate, formatRelative } from '../../lib/admin/format';
import { useAdmin } from '../../lib/admin/session';
import { supabase } from '../../lib/supabase';
import { ConfirmDialog } from './Dialogs';
import { Icon } from './Icon';
import { useToast } from './Toast';
import { Badge, Card, EmptyState, ErrorState, PageHeader, Pagination } from './ui';

interface Person {
  id: string;
  email: string | null;
  created_at: string | null;
}

const PAGE_SIZE = 25;

export function UsersPage({ description }: { description?: string }) {
  const { user } = useAdmin();
  const toast = useToast();
  const [search, setSearch] = useState('');
  const [debounced, setDebounced] = useState('');
  const [page, setPage] = useState(0);
  const [onlyAdmins, setOnlyAdmins] = useState(false);
  const [busyId, setBusyId] = useState<string | null>(null);
  // Both directions are confirmed: granting admin hands over the whole panel.
  const [pending, setPending] = useState<{ person: Person; makeAdmin: boolean } | null>(null);

  useEffect(() => {
    const timer = window.setTimeout(() => setDebounced(cleanSearch(search)), 300);
    return () => window.clearTimeout(timer);
  }, [search]);
  useEffect(() => setPage(0), [debounced, onlyAdmins]);

  const admins = useAsync(async () => {
    if (!supabase) return new Set<string>();
    const { data, error } = await supabase.from('admins').select('user_id').range(0, 4999);
    if (error) throw error;
    return new Set(((data ?? []) as { user_id: string }[]).map((row) => row.user_id));
  }, []);

  const people = useAsync(async () => {
    if (!supabase) return { rows: [] as Person[], total: 0 };
    let query = supabase.from('profiles').select('id, email, created_at', { count: 'exact' });
    if (debounced) query = query.ilike('email', `%${debounced}%`);
    if (onlyAdmins) {
      const ids = [...(admins.data ?? new Set<string>())];
      query = query.in('id', ids.length ? ids : ['00000000-0000-0000-0000-000000000000']);
    }
    const from = page * PAGE_SIZE;
    const { data, error, count } = await query.order('created_at', { ascending: false }).range(from, from + PAGE_SIZE - 1);
    if (error) throw error;
    return { rows: (data ?? []) as Person[], total: count ?? 0 };
  }, [debounced, page, onlyAdmins, admins.data]);

  const setAdmin = async (person: Person, makeAdmin: boolean) => {
    if (!supabase) return;
    setBusyId(person.id);
    try {
      if (makeAdmin) {
        const { error } = await supabase.from('admins').insert({ user_id: person.id });
        if (error) throw error;
        toast.success(`${person.email ?? 'That account'} is now an admin`);
      } else {
        const { error, count } = await supabase.from('admins').delete({ count: 'exact' }).eq('user_id', person.id);
        if (error) throw error;
        if (count === 0) throw Object.assign(new Error('not allowed'), { code: '42501' });
        toast.success(`${person.email ?? 'That account'} is no longer an admin`);
      }
      admins.reload();
    } catch (error) {
      toast.error(friendlyError(error));
    } finally {
      setBusyId(null);
      setPending(null);
    }
  };

  const missing = isMissingSetup(people.error) || isMissingSetup(admins.error);
  const rows = people.data?.rows ?? [];
  const total = people.data?.total ?? 0;
  const adminCount = admins.data?.size ?? null;

  let body;
  if (missing) {
    body = (
      <EmptyState
        icon="users"
        title="The user list is not set up yet"
        text="Ask FlutterGo to build the admin panel: it adds the list of accounts and admin roles."
      />
    );
  } else if (people.error || admins.error) {
    body = <ErrorState message={friendlyError(people.error ?? admins.error)} onRetry={() => { admins.reload(); people.reload(); }} />;
  } else if (!people.loading && rows.length === 0) {
    body = (
      <EmptyState
        icon="users"
        title={debounced || onlyAdmins ? 'Nobody matches' : 'No accounts yet'}
        text={debounced || onlyAdmins ? 'Try a different search.' : 'People who sign up in the app show up here.'}
      />
    );
  } else {
    body = (
      <div className="adm-table-wrap">
        <table className="adm-table">
          <thead>
            <tr>
              <th scope="col">Email</th>
              <th scope="col" className="adm-hide-mobile">Joined</th>
              <th scope="col">Role</th>
              <th scope="col" className="adm-th-actions"><span className="adm-sr-only">Actions</span></th>
            </tr>
          </thead>
          <tbody>
            {(people.loading && !people.data ? Array.from({ length: 6 }, () => null) : rows).map((person, i) =>
              person === null ? (
                <tr key={`s-${i}`} className="adm-row-skeleton" aria-hidden="true">
                  <td><div className="skeleton" style={{ height: 14, width: '60%' }} /></td>
                  <td className="adm-hide-mobile"><div className="skeleton" style={{ height: 14, width: '40%' }} /></td>
                  <td><div className="skeleton" style={{ height: 14, width: 52 }} /></td>
                  <td />
                </tr>
              ) : (
                <tr key={person.id}>
                  <td className="adm-cell-title" data-label="Email">
                    <span className="adm-person">
                      <span className="adm-avatar adm-avatar-sm" aria-hidden="true">{(person.email ?? '?').charAt(0).toUpperCase()}</span>
                      <span>
                        {person.email ?? 'No email'}
                        {person.id === user.id ? <span className="adm-muted"> (you)</span> : null}
                      </span>
                    </span>
                  </td>
                  <td className="adm-hide-mobile" data-label="Joined">
                    <span title={formatDate(person.created_at, true)}>{formatRelative(person.created_at)}</span>
                  </td>
                  <td data-label="Role">
                    {admins.data?.has(person.id) ? <Badge tone="accent">Admin</Badge> : <Badge>User</Badge>}
                  </td>
                  <td className="adm-cell-actions">
                    {person.id === user.id ? null : admins.data?.has(person.id) ? (
                      <button type="button" className="adm-btn adm-btn-ghost adm-btn-sm" onClick={() => setPending({ person, makeAdmin: false })} disabled={busyId === person.id}>
                        Remove admin
                      </button>
                    ) : (
                      <button type="button" className="adm-btn adm-btn-secondary adm-btn-sm" onClick={() => setPending({ person, makeAdmin: true })} disabled={busyId === person.id}>
                        <Icon name="shield" size={15} />
                        {busyId === person.id ? 'Saving…' : 'Make admin'}
                      </button>
                    )}
                  </td>
                </tr>
              ),
            )}
          </tbody>
        </table>
      </div>
    );
  }

  return (
    <>
      <PageHeader
        title="Users"
        description={description ?? (adminCount !== null ? `${adminCount} ${adminCount === 1 ? 'admin' : 'admins'}. Admins can open this panel and manage everything in it.` : 'Everyone with an account, and who can open this panel.')}
        count={people.data ? total : null}
      />
      <Card flush>
        {!missing ? (
          <div className="adm-toolbar">
            <label className="adm-search">
              <Icon name="search" size={16} />
              <span className="adm-sr-only">Search by email</span>
              <input type="search" value={search} onChange={(event) => setSearch(event.target.value)} placeholder="Search by email" />
            </label>
            <label className="adm-filter">
              <span className="adm-sr-only">Show</span>
              <select value={onlyAdmins ? 'admins' : 'all'} onChange={(event) => setOnlyAdmins(event.target.value === 'admins')}>
                <option value="all">Everyone</option>
                <option value="admins">Admins only</option>
              </select>
            </label>
          </div>
        ) : null}
        {body}
        {!missing && !people.error ? <Pagination page={page} pageSize={PAGE_SIZE} total={total} onPage={setPage} /> : null}
      </Card>
      <ConfirmDialog
        open={pending !== null}
        danger={!pending?.makeAdmin}
        icon="shield"
        title={pending?.makeAdmin ? 'Make this person an admin?' : 'Remove admin access?'}
        message={
          pending
            ? pending.makeAdmin
              ? <>{pending.person.email ?? 'This account'} will be able to open this panel and see and change everything in it.</>
              : <>{pending.person.email ?? 'This account'} will no longer be able to open this panel. Their account stays.</>
            : null
        }
        confirmLabel={pending?.makeAdmin ? 'Make admin' : 'Remove admin'}
        busy={busyId !== null}
        onConfirm={() => pending && void setAdmin(pending.person, pending.makeAdmin)}
        onCancel={() => setPending(null)}
      />
    </>
  );
}

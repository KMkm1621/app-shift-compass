'use client';

/**
 * FlutterGo admin kit (managed). A complete page for one table:
 *
 *   // app/orders/page.tsx
 *   'use client';
 *   import { ResourcePage } from '../../components/admin/ResourcePage';
 *   import { orders } from '../../lib/admin/resources';
 *   export default function OrdersPage() { return <ResourcePage resource={orders} />; }
 *
 * Search, filters, sorting, paging, add / edit in a side sheet, delete with a
 * confirm, CSV export, and loading, empty and error states, all from the
 * Resource description in lib/admin/resources.ts.
 */
import { useEffect, useId, useMemo, useState, type ReactNode } from 'react';

import {
  clearOptionCache,
  deleteRow,
  exportRows,
  insertRow,
  listRows,
  loadOptions,
  primaryKeyOf,
  updateRow,
  useAsync,
} from '../../lib/admin/data';
import { friendlyError, isMissingSetup } from '../../lib/admin/errors';
import { rowTitle } from '../../lib/admin/format';
import type { Option, Resource, Row } from '../../lib/admin/types';
import { DataTable, type RelationLabels, type SortState } from './DataTable';
import { ConfirmDialog, Drawer } from './Dialogs';
import { Icon } from './Icon';
import { RecordForm } from './RecordForm';
import { useToast } from './Toast';
import { Card, EmptyState, ErrorState, PageHeader, Pagination } from './ui';

export function ResourcePage({
  resource,
  title,
  description,
  actions,
  /** Extra content above the table (a summary card, tabs). */
  intro,
}: {
  resource: Resource;
  title?: string;
  description?: ReactNode;
  actions?: ReactNode;
  intro?: ReactNode;
}) {
  const toast = useToast();
  const formId = useId();
  const pageSize = resource.pageSize ?? 25;
  const canCreate = resource.canCreate !== false;
  const canEdit = resource.canEdit !== false;
  const canDelete = resource.canDelete !== false;
  const label = resource.label.toLowerCase();
  const plural = resource.plural.toLowerCase();

  const [search, setSearch] = useState('');
  const [debounced, setDebounced] = useState('');
  const [filters, setFilters] = useState<Record<string, string>>({});
  const [sort, setSort] = useState<SortState | null>(null);
  const [page, setPage] = useState(0);
  const [editing, setEditing] = useState<Row | 'new' | null>(null);
  const [deleting, setDeleting] = useState<Row | null>(null);
  const [saving, setSaving] = useState(false);
  const [saveError, setSaveError] = useState<string | null>(null);
  const [exporting, setExporting] = useState(false);

  useEffect(() => {
    const timer = window.setTimeout(() => setDebounced(search.trim()), 300);
    return () => window.clearTimeout(timer);
  }, [search]);

  const filterKey = JSON.stringify(filters);
  const sortKey = JSON.stringify(sort);
  useEffect(() => {
    setPage(0);
  }, [debounced, filterKey, sortKey]);

  const list = useAsync(
    () => listRows(resource, { search: debounced, filters, sort, page, pageSize }),
    [resource.table, debounced, filterKey, sortKey, page, pageSize],
  );

  const relationColumns = useMemo(() => resource.columns.filter((c) => c.relation), [resource]);
  const labels = useAsync<RelationLabels>(async () => {
    const out: RelationLabels = {};
    await Promise.all(
      relationColumns.map(async (column) => {
        const options = await loadOptions(column.relation!);
        out[column.key] = new Map(options.map((o) => [o.value, o.label]));
      }),
    );
    return out;
  }, [resource.table, list.data]);

  const filterOptions = useAsync<Record<string, Option[]>>(async () => {
    const out: Record<string, Option[]> = {};
    for (const filter of resource.filters ?? []) {
      if (filter.options) out[filter.key] = filter.options;
      else if (filter.boolean) out[filter.key] = [{ value: 'true', label: 'Yes' }, { value: 'false', label: 'No' }];
      else if (filter.relation) out[filter.key] = await loadOptions(filter.relation).catch(() => []);
    }
    return out;
  }, [resource.table]);

  const rows = list.data?.rows ?? [];
  const total = list.data?.total ?? 0;
  const filtering = Boolean(debounced) || Object.values(filters).some(Boolean);

  const closeEditor = () => {
    if (saving) return;
    setEditing(null);
    setSaveError(null);
  };

  const save = async (values: Row) => {
    setSaving(true);
    setSaveError(null);
    try {
      if (editing === 'new') {
        await insertRow(resource, values);
        toast.success(`${resource.label} added`);
      } else if (editing) {
        await updateRow(resource, editing[primaryKeyOf(resource)], values);
        toast.success(`${resource.label} saved`);
      }
      clearOptionCache(resource.table);
      setEditing(null);
      list.reload();
    } catch (error) {
      setSaveError(friendlyError(error));
    } finally {
      setSaving(false);
    }
  };

  const confirmDelete = async () => {
    if (!deleting) return;
    setSaving(true);
    try {
      await deleteRow(resource, deleting[primaryKeyOf(resource)]);
      toast.success(`${resource.label} deleted`);
      clearOptionCache(resource.table);
      setDeleting(null);
      if (rows.length === 1 && page > 0) setPage(page - 1);
      else list.reload();
    } catch (error) {
      toast.error(friendlyError(error));
    } finally {
      setSaving(false);
    }
  };

  const exportCsv = async () => {
    setExporting(true);
    try {
      const count = await exportRows(resource, { search: debounced, filters, sort });
      toast.success(count === 1 ? 'Exported 1 row' : `Exported ${count.toLocaleString()} rows`);
    } catch (error) {
      toast.error(friendlyError(error));
    } finally {
      setExporting(false);
    }
  };

  const headerActions = (
    <>
      {actions}
      {resource.exportCsv !== false && total > 0 ? (
        <button type="button" className="adm-btn adm-btn-secondary" onClick={() => void exportCsv()} disabled={exporting}>
          <Icon name="download" size={16} />
          {exporting ? 'Exporting…' : 'Export'}
        </button>
      ) : null}
      {canCreate ? (
        <button type="button" className="adm-btn adm-btn-primary press" onClick={() => setEditing('new')}>
          <Icon name="plus" size={16} />
          Add {label}
        </button>
      ) : null}
    </>
  );

  let body: ReactNode;
  if (list.error) {
    body = isMissingSetup(list.error) ? (
      <EmptyState
        icon="layers"
        title={`${resource.plural} are not set up yet`}
        text="This table is not in the database yet. Ask FlutterGo to finish setting it up."
      />
    ) : (
      <ErrorState message={friendlyError(list.error)} onRetry={list.reload} />
    );
  } else if (!list.loading && rows.length === 0) {
    body = filtering ? (
      <EmptyState
        icon="search"
        title="Nothing matches"
        text={debounced ? `No ${plural} match “${debounced}”.` : `No ${plural} match these filters.`}
        action={
          <button
            type="button"
            className="adm-btn adm-btn-secondary"
            onClick={() => {
              setSearch('');
              setFilters({});
            }}
          >
            Clear search and filters
          </button>
        }
      />
    ) : (
      <EmptyState
        icon={resource.icon ?? 'inbox'}
        title={`No ${plural} yet`}
        text={canCreate ? `Add the first ${label} and it shows up here.` : `New ${plural} show up here.`}
        action={
          canCreate ? (
            <button type="button" className="adm-btn adm-btn-primary press" onClick={() => setEditing('new')}>
              <Icon name="plus" size={16} />
              Add {label}
            </button>
          ) : undefined
        }
      />
    );
  } else {
    body = (
      <DataTable
        resource={resource}
        rows={rows}
        loading={list.loading && !list.data}
        sort={sort ?? (resource.defaultSort ? { key: resource.defaultSort.key, ascending: resource.defaultSort.ascending ?? false } : null)}
        onSort={setSort}
        onEdit={canEdit ? (row) => setEditing(row) : undefined}
        onDelete={canDelete ? (row) => setDeleting(row) : undefined}
        labels={labels.data ?? undefined}
      />
    );
  }

  const showToolbar = Boolean(resource.search?.length) || Boolean(resource.filters?.length);

  return (
    <>
      <PageHeader
        title={title ?? resource.plural}
        description={description ?? resource.description}
        count={list.data ? total : null}
        actions={headerActions}
      />
      {intro}
      <Card flush>
        {showToolbar ? (
          <div className="adm-toolbar">
            {resource.search?.length ? (
              <label className="adm-search">
                <Icon name="search" size={16} />
                <span className="adm-sr-only">Search {plural}</span>
                <input
                  type="search"
                  value={search}
                  onChange={(event) => setSearch(event.target.value)}
                  placeholder={`Search ${plural}`}
                />
              </label>
            ) : null}
            {(resource.filters ?? []).map((filter) => (
              <label key={filter.key} className="adm-filter">
                <span className="adm-filter-label">{filter.label}</span>
                <select
                  value={filters[filter.key] ?? ''}
                  onChange={(event) => setFilters((current) => ({ ...current, [filter.key]: event.target.value }))}
                >
                  <option value="">All</option>
                  {(filterOptions.data?.[filter.key] ?? []).map((option) => (
                    <option key={option.value} value={option.value}>{option.label}</option>
                  ))}
                </select>
              </label>
            ))}
            {filtering ? (
              <button
                type="button"
                className="adm-btn adm-btn-ghost adm-btn-sm"
                onClick={() => {
                  setSearch('');
                  setFilters({});
                }}
              >
                Clear
              </button>
            ) : null}
            {list.loading && list.data ? <span className="adm-toolbar-busy" aria-live="polite">Updating…</span> : null}
          </div>
        ) : null}
        {body}
        {!list.error ? <Pagination page={page} pageSize={pageSize} total={total} onPage={setPage} /> : null}
      </Card>

      <Drawer
        open={editing !== null}
        title={editing === 'new' ? `Add ${label}` : `Edit ${label}`}
        description={editing && editing !== 'new' ? rowTitle(editing, resource.titleColumn) : undefined}
        onClose={closeEditor}
        footer={
          <>
            {editing && editing !== 'new' && canDelete ? (
              <button
                type="button"
                className="adm-btn adm-btn-danger-ghost adm-footer-left"
                onClick={() => {
                  const row = editing;
                  setEditing(null);
                  setDeleting(row);
                }}
                disabled={saving}
              >
                <Icon name="trash" size={16} />
                Delete
              </button>
            ) : null}
            <button type="button" className="adm-btn adm-btn-secondary" onClick={closeEditor} disabled={saving}>
              Cancel
            </button>
            <button type="submit" form={formId} className="adm-btn adm-btn-primary press" disabled={saving}>
              {saving ? 'Saving…' : editing === 'new' ? `Add ${label}` : 'Save changes'}
            </button>
          </>
        }
      >
        {editing !== null ? (
          <RecordForm
            key={editing === 'new' ? 'new' : String(editing[primaryKeyOf(resource)])}
            resource={resource}
            mode={editing === 'new' ? 'create' : 'edit'}
            initial={editing === 'new' ? null : editing}
            formId={formId}
            onSubmit={save}
            error={saveError}
          />
        ) : null}
      </Drawer>

      <ConfirmDialog
        open={deleting !== null}
        title={`Delete this ${label}?`}
        message={deleting ? <>“{rowTitle(deleting, resource.titleColumn)}” will be removed for good. This cannot be undone.</> : null}
        confirmLabel={`Delete ${label}`}
        busy={saving}
        onConfirm={() => void confirmDelete()}
        onCancel={() => setDeleting(null)}
      />
    </>
  );
}

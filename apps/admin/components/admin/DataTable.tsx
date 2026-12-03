'use client';

/**
 * FlutterGo admin kit (managed). The rows of a Resource as a table: sortable
 * headers, formatted cells, edit and delete on each row. Under 720px each row
 * becomes a card.
 */
import type { KeyboardEvent, ReactNode } from 'react';

import { formatDate, formatMoney, formatNumber, formatPercent, formatRelative, isBlank } from '../../lib/admin/format';
import type { Column, Resource, Row } from '../../lib/admin/types';
import { Icon } from './Icon';
import { Badge } from './ui';

export type RelationLabels = Record<string, Map<string, string>>;

export interface SortState {
  key: string;
  ascending: boolean;
}

function shortId(value: unknown): string {
  const text = String(value);
  return text.length > 10 ? `${text.slice(0, 8)}…` : text;
}

export function Cell({ column, value, labels }: { column: Column; value: unknown; labels?: RelationLabels }): ReactNode {
  if (column.format === 'image' && (isBlank(value) || typeof value !== 'string')) {
    return (
      <span className="adm-thumb adm-thumb-empty" aria-hidden="true">
        <Icon name="image" size={16} />
      </span>
    );
  }
  if (column.format !== 'boolean' && isBlank(value)) return <span className="adm-muted">—</span>;
  switch (column.format) {
    case 'badge': {
      const option = column.options?.find((o) => o.value === String(value));
      return <Badge tone={option?.tone ?? 'neutral'}>{option?.label ?? String(value)}</Badge>;
    }
    case 'boolean':
      return value ? <Badge tone="success">Yes</Badge> : <Badge tone="neutral">No</Badge>;
    case 'money':
      return <span className="adm-num">{formatMoney(value, column.currency)}</span>;
    case 'number':
      return <span className="adm-num">{formatNumber(value)}</span>;
    case 'percent':
      return <span className="adm-num">{formatPercent(value)}</span>;
    case 'date':
      return <span title={formatDate(value, true)}>{formatDate(value)}</span>;
    case 'datetime':
      return <span>{formatDate(value, true)}</span>;
    case 'relative':
      return <span title={formatDate(value, true)}>{formatRelative(value)}</span>;
    case 'image':
      // eslint-disable-next-line @next/next/no-img-element
      return <img className="adm-thumb" src={String(value)} alt="" loading="lazy" width={36} height={36} />;
    case 'email':
      return (
        <a className="adm-cell-link" href={`mailto:${String(value)}`} onClick={(event) => event.stopPropagation()}>
          {String(value)}
        </a>
      );
    case 'url':
      return (
        <a className="adm-cell-link" href={String(value)} target="_blank" rel="noopener noreferrer" onClick={(event) => event.stopPropagation()}>
          <span className="adm-truncate">{String(value).replace(/^https?:\/\//, '')}</span>
          <Icon name="external" size={13} />
        </a>
      );
    case 'relation': {
      const label = labels?.[column.key]?.get(String(value));
      return label ? <span>{label}</span> : <span className="adm-muted" title={String(value)}>{shortId(value)}</span>;
    }
    case 'tags': {
      const tags = Array.isArray(value) ? value : String(value).split(',');
      return (
        <span className="adm-tags">
          {tags.slice(0, 4).map((tag, i) => (
            <span key={`${String(tag)}-${i}`} className="adm-tag">{String(tag).trim()}</span>
          ))}
          {tags.length > 4 ? <span className="adm-muted">+{tags.length - 4}</span> : null}
        </span>
      );
    }
    default:
      return <span className="adm-clamp" title={typeof value === 'string' && value.length > 60 ? value : undefined}>{typeof value === 'object' ? JSON.stringify(value) : String(value)}</span>;
  }
}

function isSortable(column: Column): boolean {
  if (column.sortable !== undefined) return column.sortable;
  // A relation column holds the other row's id, so sorting it would order by id, not by the name shown.
  return column.format !== 'image' && column.format !== 'tags' && column.format !== 'relation';
}

export function DataTable({
  resource,
  rows,
  loading = false,
  sort,
  onSort,
  onEdit,
  onDelete,
  labels,
}: {
  resource: Resource;
  rows: Row[];
  loading?: boolean;
  sort?: SortState | null;
  onSort?: (sort: SortState) => void;
  onEdit?: (row: Row) => void;
  onDelete?: (row: Row) => void;
  labels?: RelationLabels;
}) {
  const key = resource.primaryKey ?? 'id';
  const canEdit = Boolean(onEdit) && resource.canEdit !== false;
  const canDelete = Boolean(onDelete) && resource.canDelete !== false;
  const hasActions = canEdit || canDelete;
  const titleKey = resource.titleColumn ?? resource.columns[0]?.key;

  const toggleSort = (column: Column) => {
    if (!onSort || !isSortable(column)) return;
    const ascending = sort?.key === column.key ? !sort.ascending : column.format === 'text' || !column.format;
    onSort({ key: column.key, ascending });
  };

  const onRowKey = (event: KeyboardEvent<HTMLTableRowElement>, row: Row) => {
    if (!canEdit) return;
    if (event.key === 'Enter' || event.key === ' ') {
      event.preventDefault();
      onEdit?.(row);
    }
  };

  return (
    <div className="adm-table-wrap">
      <table className="adm-table">
        <thead>
          <tr>
            {resource.columns.map((column) => {
              const sorted = sort?.key === column.key;
              const align = ['money', 'number', 'percent'].includes(column.format ?? '') ? ' is-num' : '';
              return (
                <th
                  key={column.key}
                  scope="col"
                  className={`${column.hideOnMobile ? 'adm-hide-mobile' : ''}${align}`}
                  style={column.width !== undefined ? { width: column.width } : undefined}
                  aria-sort={sorted ? (sort!.ascending ? 'ascending' : 'descending') : undefined}
                >
                  {onSort && isSortable(column) ? (
                    <button type="button" className={`adm-th-sort${sorted ? ' is-sorted' : ''}`} onClick={() => toggleSort(column)}>
                      {column.label}
                      <Icon name={sorted && sort!.ascending ? 'chevron-up' : 'chevron-down'} size={13} />
                    </button>
                  ) : (
                    column.label
                  )}
                </th>
              );
            })}
            {hasActions ? (
              <th scope="col" className="adm-th-actions">
                <span className="adm-sr-only">Actions</span>
              </th>
            ) : null}
          </tr>
        </thead>
        <tbody>
          {loading
            ? Array.from({ length: 6 }, (_, i) => (
                <tr key={`skeleton-${i}`} className="adm-row-skeleton" aria-hidden="true">
                  {resource.columns.map((column) => (
                    <td key={column.key} className={column.hideOnMobile ? 'adm-hide-mobile' : ''}>
                      <div className="skeleton" style={{ height: 14, width: `${50 + ((i * 17 + column.key.length * 7) % 40)}%` }} />
                    </td>
                  ))}
                  {hasActions ? <td /> : null}
                </tr>
              ))
            : rows.map((row, index) => (
                <tr
                  key={String(row[key] ?? index)}
                  className={canEdit ? 'is-clickable' : ''}
                  onClick={canEdit ? () => onEdit?.(row) : undefined}
                  onKeyDown={(event) => onRowKey(event, row)}
                  tabIndex={canEdit ? 0 : undefined}
                >
                  {resource.columns.map((column) => {
                    const align = ['money', 'number', 'percent'].includes(column.format ?? '') ? ' is-num' : '';
                    return (
                      <td
                        key={column.key}
                        data-label={column.label}
                        className={`${column.key === titleKey ? 'adm-cell-title' : ''}${column.format === 'image' ? ' adm-cell-image' : ''}${column.hideOnMobile ? ' adm-hide-mobile' : ''}${align}`}
                      >
                        <Cell column={column} value={row[column.key]} labels={labels} />
                      </td>
                    );
                  })}
                  {hasActions ? (
                    <td className="adm-cell-actions">
                      {canEdit ? (
                        <button
                          type="button"
                          className="adm-icon-button"
                          onClick={(event) => {
                            event.stopPropagation();
                            onEdit?.(row);
                          }}
                          aria-label={`Edit ${resource.label.toLowerCase()}`}
                        >
                          <Icon name="edit" size={16} />
                        </button>
                      ) : null}
                      {canDelete ? (
                        <button
                          type="button"
                          className="adm-icon-button adm-icon-danger"
                          onClick={(event) => {
                            event.stopPropagation();
                            onDelete?.(row);
                          }}
                          aria-label={`Delete ${resource.label.toLowerCase()}`}
                        >
                          <Icon name="trash" size={16} />
                        </button>
                      ) : null}
                    </td>
                  ) : null}
                </tr>
              ))}
        </tbody>
      </table>
    </div>
  );
}

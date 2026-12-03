/**
 * FlutterGo admin kit (managed by FlutterGo: edit lib/admin/resources.ts and
 * lib/admin/nav.ts, not this file).
 *
 * Describe each table of the app once as a Resource; <ResourcePage> turns it
 * into a full page: search, filters, sorting, paging, add, edit, delete and
 * CSV export, with loading, empty and error states.
 */
import type { IconName } from '../../components/admin/Icon';

export type Row = Record<string, unknown>;

export type Tone = 'neutral' | 'accent' | 'success' | 'warning' | 'danger' | 'info';

export interface Option {
  value: string;
  label: string;
  /** Badge colour when the value is shown as a badge. */
  tone?: Tone;
}

/** A column that points at another table (an order's customer, a post's author). */
export interface Relation {
  /** The other table, e.g. 'profiles'. */
  table: string;
  /** Its key column. Default 'id'. */
  valueColumn?: string;
  /** What to show for a row of it, e.g. 'email' or 'name'. */
  labelColumn: string;
}

export type ColumnFormat =
  | 'text'
  | 'number'
  | 'money'
  | 'percent'
  | 'date'
  | 'datetime'
  | 'relative'
  | 'boolean'
  | 'badge'
  | 'image'
  | 'email'
  | 'url'
  | 'relation'
  | 'tags';

export interface Column {
  key: string;
  label: string;
  /** How to show the value. Default 'text'. */
  format?: ColumnFormat;
  /** badge: the label and tone of each value. */
  options?: Option[];
  /** money: ISO currency code. Default 'USD'. */
  currency?: string;
  /** relation: show the other row's label instead of its id. */
  relation?: Relation;
  /** Click the header to sort. Default true (false for images and tags). */
  sortable?: boolean;
  /** Hidden in the phone layout, to keep cards short. */
  hideOnMobile?: boolean;
  /** CSS width, e.g. 120 or '30%'. */
  width?: number | string;
}

export type FieldType =
  | 'text'
  | 'textarea'
  | 'number'
  | 'money'
  | 'email'
  | 'url'
  | 'phone'
  | 'select'
  | 'boolean'
  | 'date'
  | 'datetime'
  | 'image'
  | 'relation'
  | 'tags'
  | 'color';

export interface Field {
  key: string;
  label: string;
  type: FieldType;
  required?: boolean;
  placeholder?: string;
  /** One short line under the input. */
  help?: string;
  /** select: the allowed values. */
  options?: Option[];
  /** relation: pick a row of another table. */
  relation?: Relation;
  min?: number;
  max?: number;
  step?: number;
  maxLength?: number;
  /** textarea height in lines. Default 4. */
  rows?: number;
  /** money: ISO currency code. Default 'USD'. */
  currency?: string;
  /** image: upload to this PUBLIC Storage bucket (else the field takes a URL). */
  bucket?: string;
  /** image: folder inside the bucket. */
  folder?: string;
  /** Value for a new row. */
  defaultValue?: unknown;
  /** Shown on edit, never sent. */
  readOnly?: boolean;
  hideOnCreate?: boolean;
  hideOnEdit?: boolean;
  /** 2 = full width in the two-column form. */
  span?: 1 | 2;
}

export interface Filter {
  key: string;
  label: string;
  /** Fixed values (a status). */
  options?: Option[];
  /** Rows of another table (an owner). */
  relation?: Relation;
  /** A yes/no column. */
  boolean?: boolean;
}

export interface Resource {
  /** The table in the app's database. */
  table: string;
  /** One row, e.g. 'Order'. */
  label: string;
  /** Many rows, e.g. 'Orders'. */
  plural: string;
  /** One plain line under the page title. */
  description?: string;
  icon?: IconName;
  /** Default 'id'. */
  primaryKey?: string;
  /** PostgREST select. Default '*'. */
  select?: string;
  /** The column that names a row (dialogs, phone cards). Default: the first column. */
  titleColumn?: string;
  columns: Column[];
  fields: Field[];
  /** TEXT columns searched with "contains". Never list number, date or uuid columns. */
  search?: string[];
  filters?: Filter[];
  /** Default: created_at, newest first, when the table has it. */
  defaultSort?: { key: string; ascending?: boolean };
  /** Default 25. */
  pageSize?: number;
  canCreate?: boolean;
  canEdit?: boolean;
  canDelete?: boolean;
  /** Export the filtered rows (up to 5,000) as CSV. Default true. */
  exportCsv?: boolean;
}

export interface NavItem {
  href: string;
  label: string;
  icon?: IconName;
}

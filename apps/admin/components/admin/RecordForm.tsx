'use client';

/**
 * FlutterGo admin kit (managed). The add / edit form for a Resource, built
 * from its `fields`. Validates in plain words before anything is sent and
 * hands the cleaned values to onSubmit.
 */
import { useEffect, useRef, useState, type FormEvent, type ReactElement } from 'react';

import { loadOptions, uploadImage } from '../../lib/admin/data';
import { friendlyError } from '../../lib/admin/errors';
import { fromInputValue, toInputValue } from '../../lib/admin/format';
import type { Field, Option, Resource, Row } from '../../lib/admin/types';
import { Icon } from './Icon';

const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const URL_RE = /^https?:\/\/\S+$/i;

function visibleFields(resource: Resource, mode: 'create' | 'edit'): Field[] {
  return resource.fields.filter((field) => !(mode === 'create' && field.hideOnCreate) && !(mode === 'edit' && field.hideOnEdit));
}

function initialValues(fields: Field[], initial: Row | null): Record<string, string> {
  return Object.fromEntries(
    fields.map((field) => {
      const source = initial ? initial[field.key] : field.defaultValue ?? (field.type === 'boolean' ? false : '');
      return [field.key, toInputValue(field, source)];
    }),
  );
}

function validate(field: Field, raw: string): string | null {
  const value = raw.trim();
  if (field.readOnly || field.type === 'boolean') return null;
  if (!value) return field.required ? `${field.label} is required.` : null;
  if (field.type === 'email' && !EMAIL_RE.test(value)) return 'Enter an email address like name@example.com.';
  if ((field.type === 'url' || field.type === 'image') && !URL_RE.test(value)) return 'Enter a full web address starting with https://.';
  if (field.type === 'number' || field.type === 'money') {
    const n = Number(value.replace(/,/g, ''));
    if (!Number.isFinite(n)) return 'Enter a number.';
    if (field.min !== undefined && n < field.min) return `Use ${field.min} or more.`;
    if (field.max !== undefined && n > field.max) return `Use ${field.max} or less.`;
  }
  if (field.maxLength !== undefined && value.length > field.maxLength) return `Use ${field.maxLength} characters or fewer.`;
  return null;
}

export function RecordForm({
  resource,
  mode,
  initial,
  formId,
  onSubmit,
  error,
}: {
  resource: Resource;
  mode: 'create' | 'edit';
  initial: Row | null;
  /** The id the drawer's Save button points at (form="…"). */
  formId: string;
  onSubmit: (values: Row) => void | Promise<void>;
  /** A save error to show above the fields. */
  error?: string | null;
}) {
  const fields = visibleFields(resource, mode);
  const [values, setValues] = useState<Record<string, string>>(() => initialValues(fields, initial));
  const [errors, setErrors] = useState<Record<string, string>>({});
  const formRef = useRef<HTMLFormElement | null>(null);

  const set = (key: string, value: string) => {
    setValues((current) => ({ ...current, [key]: value }));
    setErrors((current) => {
      if (!current[key]) return current;
      const next = { ...current };
      delete next[key];
      return next;
    });
  };

  const submit = (event: FormEvent) => {
    event.preventDefault();
    const found: Record<string, string> = {};
    for (const field of fields) {
      const problem = validate(field, values[field.key] ?? '');
      if (problem) found[field.key] = problem;
    }
    setErrors(found);
    const firstBad = fields.find((field) => found[field.key]);
    if (firstBad) {
      formRef.current?.querySelector<HTMLElement>(`[name="${CSS.escape(firstBad.key)}"]`)?.focus();
      return;
    }
    const payload: Row = {};
    for (const field of fields) {
      if (field.readOnly) continue;
      payload[field.key] = fromInputValue(field, values[field.key] ?? '');
    }
    void onSubmit(payload);
  };

  return (
    <form id={formId} ref={formRef} className="adm-form" onSubmit={submit} noValidate>
      {error ? (
        <p className="adm-form-error adm-form-error-block shake" role="alert">
          <Icon name="alert" size={16} />
          {error}
        </p>
      ) : null}
      <div className="adm-form-grid">
        {fields.map((field) => (
          <FieldControl
            key={field.key}
            field={field}
            value={values[field.key] ?? ''}
            error={errors[field.key]}
            onChange={(value) => set(field.key, value)}
          />
        ))}
      </div>
    </form>
  );
}

function FieldControl({
  field,
  value,
  error,
  onChange,
}: {
  field: Field;
  value: string;
  error?: string;
  onChange: (value: string) => void;
}) {
  const id = `adm-field-${field.key}`;
  const describedBy = [field.help ? `${id}-help` : '', error ? `${id}-error` : ''].filter(Boolean).join(' ') || undefined;
  const wide = field.span === 2 || field.type === 'textarea' || field.type === 'image';
  const common = {
    id,
    name: field.key,
    'aria-invalid': error ? true : undefined,
    'aria-describedby': describedBy,
    disabled: field.readOnly,
  } as const;

  let control: ReactElement;
  switch (field.type) {
    case 'textarea':
      control = (
        <textarea
          {...common}
          className="adm-input adm-textarea"
          rows={field.rows ?? 4}
          value={value}
          placeholder={field.placeholder}
          maxLength={field.maxLength}
          onChange={(event) => onChange(event.target.value)}
        />
      );
      break;
    case 'select':
      control = (
        <select {...common} className="adm-input adm-select" value={value} onChange={(event) => onChange(event.target.value)}>
          <option value="">{field.required ? 'Choose…' : 'None'}</option>
          {(field.options ?? []).map((option) => (
            <option key={option.value} value={option.value}>{option.label}</option>
          ))}
        </select>
      );
      break;
    case 'relation':
      control = <RelationSelect field={field} common={common} value={value} onChange={onChange} />;
      break;
    case 'boolean':
      control = (
        <button
          type="button"
          id={id}
          name={field.key}
          role="switch"
          aria-checked={value === 'true'}
          className={`adm-switch${value === 'true' ? ' is-on' : ''}`}
          onClick={() => onChange(value === 'true' ? 'false' : 'true')}
          disabled={field.readOnly}
        >
          <span className="adm-switch-thumb" />
          <span className="adm-switch-text">{value === 'true' ? 'Yes' : 'No'}</span>
        </button>
      );
      break;
    case 'image':
      control = <ImageField field={field} common={common} value={value} onChange={onChange} />;
      break;
    case 'money':
      control = (
        <div className="adm-input-affix">
          <input
            {...common}
            className="adm-input"
            type="number"
            inputMode="decimal"
            step={field.step ?? 0.01}
            min={field.min}
            max={field.max}
            value={value}
            placeholder={field.placeholder}
            onChange={(event) => onChange(event.target.value)}
          />
          <span className="adm-affix">{field.currency ?? 'USD'}</span>
        </div>
      );
      break;
    default: {
      const type = ({
        number: 'number',
        email: 'email',
        url: 'url',
        phone: 'tel',
        date: 'date',
        datetime: 'datetime-local',
        color: 'color',
      } as Record<string, string>)[field.type] ?? 'text';
      control = (
        <input
          {...common}
          className={`adm-input${field.type === 'color' ? ' adm-input-color' : ''}`}
          type={type}
          inputMode={field.type === 'number' ? 'decimal' : undefined}
          step={field.type === 'number' ? field.step ?? 'any' : undefined}
          min={field.min}
          max={field.max}
          maxLength={field.maxLength}
          value={value}
          placeholder={field.placeholder ?? (field.type === 'tags' ? 'Separate with commas' : undefined)}
          autoComplete="off"
          onChange={(event) => onChange(event.target.value)}
        />
      );
    }
  }

  return (
    <div className={`adm-field${wide ? ' adm-field-wide' : ''}`}>
      <label className="adm-label" htmlFor={id}>
        {field.label}
        {field.required && !field.readOnly ? <span className="adm-required" aria-hidden="true">*</span> : null}
      </label>
      {control}
      {field.help ? <p id={`${id}-help`} className="adm-help">{field.help}</p> : null}
      {error ? <p id={`${id}-error`} className="adm-field-error">{error}</p> : null}
    </div>
  );
}

type CommonProps = {
  id: string;
  name: string;
  'aria-invalid': true | undefined;
  'aria-describedby': string | undefined;
  disabled: boolean | undefined;
};

function RelationSelect({ field, common, value, onChange }: { field: Field; common: CommonProps; value: string; onChange: (v: string) => void }) {
  const [options, setOptions] = useState<Option[] | null>(null);
  const [problem, setProblem] = useState<string | null>(null);
  useEffect(() => {
    if (!field.relation) return;
    let cancelled = false;
    loadOptions(field.relation).then(
      (list) => !cancelled && setOptions(list),
      (err: unknown) => !cancelled && setProblem(friendlyError(err)),
    );
    return () => {
      cancelled = true;
    };
  }, [field.relation]);
  if (problem) return <p className="adm-field-error">{problem}</p>;
  return (
    <select {...common} className="adm-input adm-select" value={value} onChange={(event) => onChange(event.target.value)} disabled={common.disabled || options === null}>
      <option value="">{options === null ? 'Loading…' : field.required ? 'Choose…' : 'None'}</option>
      {(options ?? []).map((option) => (
        <option key={option.value} value={option.value}>{option.label}</option>
      ))}
      {value && options && !options.some((o) => o.value === value) ? <option value={value}>{value}</option> : null}
    </select>
  );
}

function ImageField({ field, common, value, onChange }: { field: Field; common: CommonProps; value: string; onChange: (v: string) => void }) {
  const fileRef = useRef<HTMLInputElement | null>(null);
  const [busy, setBusy] = useState(false);
  const [problem, setProblem] = useState<string | null>(null);

  const pick = async (file: File | undefined) => {
    if (!file || !field.bucket) return;
    if (!file.type.startsWith('image/')) {
      setProblem('Choose an image file (JPG, PNG, WebP or GIF).');
      return;
    }
    if (file.size > 8 * 1024 * 1024) {
      setProblem('That image is bigger than 8 MB. Choose a smaller one.');
      return;
    }
    setBusy(true);
    setProblem(null);
    try {
      onChange(await uploadImage(field.bucket, file, field.folder));
    } catch (err) {
      setProblem(friendlyError(err));
    } finally {
      setBusy(false);
      if (fileRef.current) fileRef.current.value = '';
    }
  };

  return (
    <div className="adm-image-field">
      <div className="adm-image-preview">
        {value ? (
          // eslint-disable-next-line @next/next/no-img-element
          <img src={value} alt="" />
        ) : (
          <Icon name="image" size={26} />
        )}
      </div>
      <div className="adm-image-controls">
        <input
          {...common}
          className="adm-input"
          type="url"
          inputMode="url"
          placeholder="https://…"
          value={value}
          onChange={(event) => onChange(event.target.value)}
        />
        <div className="adm-image-buttons">
          {field.bucket ? (
            <>
              <input ref={fileRef} type="file" accept="image/*" hidden onChange={(event) => void pick(event.target.files?.[0])} />
              <button type="button" className="adm-btn adm-btn-secondary adm-btn-sm" onClick={() => fileRef.current?.click()} disabled={busy || common.disabled}>
                <Icon name="upload" size={15} />
                {busy ? 'Uploading…' : value ? 'Replace' : 'Upload'}
              </button>
            </>
          ) : null}
          {value ? (
            <button type="button" className="adm-btn adm-btn-ghost adm-btn-sm" onClick={() => onChange('')} disabled={busy || common.disabled}>
              Remove
            </button>
          ) : null}
        </div>
        {problem ? <p className="adm-field-error">{problem}</p> : null}
      </div>
    </div>
  );
}

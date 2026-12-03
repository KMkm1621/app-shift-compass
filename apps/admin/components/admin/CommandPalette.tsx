'use client';

/**
 * FlutterGo admin kit (managed). ⌘K (Ctrl+K on Windows and Linux) anywhere in
 * the panel: type a few letters to jump to any page or run an action. The
 * shell (AdminShell) opens it and fills it from lib/admin/nav.ts.
 */
import { useEffect, useId, useMemo, useRef, useState, type KeyboardEvent } from 'react';

import { Icon, type IconName } from './Icon';

export interface PaletteItem {
  id: string;
  label: string;
  /** Shown under the label, e.g. "Page" or "Action". */
  hint?: string;
  icon?: IconName;
  /** Extra words people might type, e.g. "customers clients" for Users. */
  keywords?: string;
  run: () => void;
}

function score(item: PaletteItem, query: string): number {
  if (!query) return 1;
  const label = item.label.toLowerCase();
  if (label.startsWith(query)) return 3;
  if (label.split(/\s+/).some((word) => word.startsWith(query))) return 2;
  if (label.includes(query) || (item.keywords ?? '').toLowerCase().includes(query)) return 1;
  return 0;
}

export function CommandPalette({ open, onClose, items }: { open: boolean; onClose: () => void; items: PaletteItem[] }) {
  const [query, setQuery] = useState('');
  const [active, setActive] = useState(0);
  const input = useRef<HTMLInputElement | null>(null);
  const returnFocus = useRef<HTMLElement | null>(null);
  const listId = useId();

  const results = useMemo(() => {
    const q = query.trim().toLowerCase();
    return items
      .map((item) => ({ item, s: score(item, q) }))
      .filter((r) => r.s > 0)
      .sort((a, b) => b.s - a.s)
      .map((r) => r.item);
  }, [items, query]);

  useEffect(() => {
    if (!open) return;
    returnFocus.current = document.activeElement as HTMLElement | null;
    setQuery('');
    setActive(0);
    const frame = requestAnimationFrame(() => input.current?.focus());
    return () => {
      cancelAnimationFrame(frame);
      returnFocus.current?.focus?.();
    };
  }, [open]);

  useEffect(() => setActive(0), [query]);

  if (!open) return null;

  const run = (item: PaletteItem | undefined) => {
    if (!item) return;
    onClose();
    item.run();
  };

  const onKey = (event: KeyboardEvent<HTMLDivElement>) => {
    if (event.key === 'Escape') {
      event.preventDefault();
      onClose();
    } else if (event.key === 'ArrowDown') {
      event.preventDefault();
      setActive((i) => (results.length ? (i + 1) % results.length : 0));
    } else if (event.key === 'ArrowUp') {
      event.preventDefault();
      setActive((i) => (results.length ? (i - 1 + results.length) % results.length : 0));
    } else if (event.key === 'Enter') {
      event.preventDefault();
      run(results[active]);
    } else if (event.key === 'Tab') {
      event.preventDefault();
    }
  };

  const optionId = (i: number) => `${listId}-option-${i}`;
  return (
    <div className="adm-palette-backdrop" onMouseDown={onClose}>
      <div
        className="adm-palette"
        role="dialog"
        aria-modal="true"
        aria-label="Jump to"
        onMouseDown={(event) => event.stopPropagation()}
        onKeyDown={onKey}
      >
        <div className="adm-palette-search">
          <Icon name="search" size={18} />
          <input
            ref={input}
            className="adm-palette-input"
            type="text"
            role="combobox"
            aria-expanded="true"
            aria-controls={listId}
            aria-activedescendant={results.length ? optionId(active) : undefined}
            aria-autocomplete="list"
            placeholder="Jump to a page or run an action"
            value={query}
            onChange={(event) => setQuery(event.target.value)}
            autoComplete="off"
            spellCheck={false}
          />
          <kbd className="adm-kbd">esc</kbd>
        </div>
        <ul id={listId} className="adm-palette-list" role="listbox" aria-label="Results">
          {results.length === 0 ? <li className="adm-palette-empty">Nothing matches “{query}”.</li> : null}
          {results.map((item, i) => (
            <li
              key={item.id}
              id={optionId(i)}
              role="option"
              aria-selected={i === active}
              className={`adm-palette-item${i === active ? ' is-active' : ''}`}
              onMouseMove={() => setActive(i)}
              onClick={() => run(item)}
            >
              <span className="adm-palette-icon" aria-hidden="true">
                <Icon name={item.icon ?? 'file'} size={16} />
              </span>
              <span className="adm-palette-label">{item.label}</span>
              {item.hint ? <span className="adm-palette-hint">{item.hint}</span> : null}
            </li>
          ))}
        </ul>
      </div>
    </div>
  );
}

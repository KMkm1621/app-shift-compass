'use client';

/**
 * FlutterGo admin kit (managed). <Drawer> is the side sheet that holds add
 * and edit forms; <ConfirmDialog> asks before anything is deleted. Never use
 * the browser's own confirm() or alert().
 */
import { useId, useRef, type ReactNode } from 'react';

import { Icon, type IconName } from './Icon';
import { useDialog } from './useDialog';

export function Drawer({
  open,
  title,
  description,
  onClose,
  children,
  footer,
  wide = false,
}: {
  open: boolean;
  title: string;
  description?: ReactNode;
  onClose: () => void;
  children: ReactNode;
  /** Buttons pinned to the bottom (Cancel, Save). */
  footer?: ReactNode;
  wide?: boolean;
}) {
  const panel = useRef<HTMLDivElement | null>(null);
  const titleId = useId();
  useDialog(open, onClose, panel);
  if (!open) return null;
  return (
    <div
      className="adm-overlay"
      onMouseDown={(event) => {
        if (event.target === event.currentTarget) onClose();
      }}
    >
      <div
        ref={panel}
        className={`adm-drawer${wide ? ' adm-drawer-wide' : ''}`}
        role="dialog"
        aria-modal="true"
        aria-labelledby={titleId}
        tabIndex={-1}
      >
        <header className="adm-drawer-head">
          <div className="adm-drawer-heading">
            <h2 id={titleId} className="adm-drawer-title">{title}</h2>
            {description ? <p className="adm-drawer-description">{description}</p> : null}
          </div>
          <button type="button" className="adm-icon-button" onClick={onClose} aria-label="Close">
            <Icon name="close" />
          </button>
        </header>
        <div className="adm-drawer-body">{children}</div>
        {footer ? <footer className="adm-drawer-foot">{footer}</footer> : null}
      </div>
    </div>
  );
}

export function ConfirmDialog({
  open,
  title,
  message,
  confirmLabel = 'Delete',
  danger = true,
  icon,
  busy = false,
  onConfirm,
  onCancel,
}: {
  open: boolean;
  title: string;
  message?: ReactNode;
  confirmLabel?: string;
  danger?: boolean;
  /** The picture at the top; a dangerous action shows a bin unless told otherwise. */
  icon?: IconName;
  busy?: boolean;
  onConfirm: () => void;
  onCancel: () => void;
}) {
  const panel = useRef<HTMLDivElement | null>(null);
  const titleId = useId();
  useDialog(open, busy ? () => undefined : onCancel, panel);
  if (!open) return null;
  return (
    <div
      className="adm-overlay adm-overlay-center"
      onMouseDown={(event) => {
        if (event.target === event.currentTarget && !busy) onCancel();
      }}
    >
      <div ref={panel} className="adm-dialog pop-in" role="alertdialog" aria-modal="true" aria-labelledby={titleId} tabIndex={-1}>
        {icon || danger ? (
          <span className={`adm-dialog-icon${danger ? '' : ' is-calm'}`} aria-hidden="true">
            <Icon name={icon ?? 'trash'} size={20} />
          </span>
        ) : null}
        <h2 id={titleId} className="adm-dialog-title">{title}</h2>
        {message ? <div className="adm-dialog-message">{message}</div> : null}
        <div className="adm-dialog-actions">
          <button type="button" className="adm-btn adm-btn-secondary" onClick={onCancel} disabled={busy} data-autofocus>
            Cancel
          </button>
          <button
            type="button"
            className={`adm-btn ${danger ? 'adm-btn-danger' : 'adm-btn-primary'} press`}
            onClick={onConfirm}
            disabled={busy}
          >
            {busy ? 'Working…' : confirmLabel}
          </button>
        </div>
      </div>
    </div>
  );
}

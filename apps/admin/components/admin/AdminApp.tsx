'use client';

/**
 * FlutterGo admin kit (managed). The whole panel around every page:
 * messages, the admin sign-in gate and the sidebar frame. app/layout.tsx
 * renders <AdminApp>{children}</AdminApp>.
 */
import type { ReactNode } from 'react';

import { AdminGate } from './AdminGate';
import { AdminShell } from './AdminShell';
import { ToastProvider } from './Toast';

export function AdminApp({ children }: { children: ReactNode }) {
  return (
    <ToastProvider>
      <AdminGate>
        <AdminShell>{children}</AdminShell>
      </AdminGate>
    </ToastProvider>
  );
}

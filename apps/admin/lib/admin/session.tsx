'use client';

/**
 * FlutterGo admin kit (managed). The signed-in admin, for any page inside
 * <AdminGate>: const { email, user, signOut } = useAdmin();
 */
import { createContext, useContext } from 'react';
import type { Session, User } from '@supabase/supabase-js';

export interface AdminSession {
  session: Session;
  user: User;
  email: string;
  signOut: () => Promise<void>;
}

export const AdminSessionContext = createContext<AdminSession | null>(null);

export function useAdmin(): AdminSession {
  const value = useContext(AdminSessionContext);
  if (!value) throw new Error('useAdmin() must be used inside <AdminGate>.');
  return value;
}

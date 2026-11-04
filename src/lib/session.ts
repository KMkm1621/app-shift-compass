import { supabase } from "@/integrations/supabase/client";

/** Signs out in the order that keeps protected cached data from leaking back. */
export async function signOut(queryClient: { cancelQueries: () => Promise<void>; clear: () => void }) {
  await queryClient.cancelQueries();
  queryClient.clear();
  await supabase.auth.signOut();
}

export async function resetPassword(email: string) {
  return supabase.auth.resetPasswordForEmail(email, {
    redirectTo: `${window.location.origin}/reset-password`,
  });
}

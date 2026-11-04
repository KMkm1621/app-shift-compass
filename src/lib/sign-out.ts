import type { QueryClient } from "@tanstack/react-query";

/** Shared sign-out handler: cache teardown first, then the session, then history replace. */
export function useSignOut() {
  // Implemented in AppShell so it can use the router hooks it needs.
  return null;
}

export type SignOutDeps = {
  queryClient: QueryClient;
  navigate: (opts: { to: string; replace?: boolean }) => void;
};

export async function performSignOut({ queryClient, navigate }: SignOutDeps) {
  const { signOut } = await import("@/lib/session");
  await signOut(queryClient);
  navigate({ to: "/auth", replace: true });
}

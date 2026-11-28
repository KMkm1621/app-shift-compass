import { useQuery, type QueryClient } from "@tanstack/react-query";
import { supabase } from "@/integrations/supabase/client";
import type { Database } from "@/integrations/supabase/types";
import type { AreaAccess } from "@/lib/areas";

export type Access = {
  userId: string;
  displayName: string;
  roles: Database["public"]["Enums"]["app_role"][];
  isLead: boolean;
  isDev: boolean;
  areaAccess: AreaAccess;
};

/**
 * Server-side role lookup. Roles live in public.user_roles and are read through
 * RLS, so a browser cannot grant itself a role by editing local state.
 */
export async function getAccess(): Promise<Access> {
  const {
    data: { user },
  } = await supabase.auth.getUser();
  if (!user) throw new Error("Nicht angemeldet");

  const [profileResult, rolesResult] = await Promise.all([
    supabase.from("profiles").select("display_name, area_access, active").eq("id", user.id).maybeSingle(),
    supabase.from("user_roles").select("role").eq("user_id", user.id),
  ]);
  if (profileResult.error || rolesResult.error) throw new Error("Berechtigungen konnten nicht geprüft werden.");
  const profile = profileResult.data;
  if (!profile?.active) throw new Error("Dieses Konto ist gesperrt oder nicht freigeschaltet.");
  const roles = rolesResult.data;
  const list = (roles ?? []).map((r) => r.role);
  return {
    userId: user.id,
    displayName: profile?.display_name ?? user.email ?? "",
    roles: list,
    isLead: list.includes("schichtleitung") || list.includes("abteilungsleitung") || list.includes("entwicklung"),
    isDev: list.includes("entwicklung"),
    areaAccess: (profile?.area_access ?? {}) as AreaAccess,
  };
}

export const accessOptions = {
  queryKey: ["access"],
  queryFn: getAccess,
  staleTime: 60_000,
};

export function useAccess() {
  return useQuery(accessOptions);
}

export function primeAccess(queryClient: QueryClient) {
  return queryClient.ensureQueryData(accessOptions);
}

import { getAccess } from "@/lib/access";
import { supabase } from "@/integrations/supabase/client";
import type { Database } from "@/integrations/supabase/types";

export type Role = Database["public"]["Enums"]["app_role"];
export const ROLE_LABELS: Record<Role, string> = {
  mitarbeiter: "Mitarbeiter",
  schichtleitung: "Schichtleitung",
  entwicklung: "Entwicklung",
};
export const ROLE_PERMISSIONS: Record<Role, string[]> = {
  mitarbeiter: ["Eigene Arbeitszeiten und Berichte", "Störungen melden", "Zugewiesene Maschinen bearbeiten"],
  schichtleitung: ["Schichten und Mitarbeiter verwalten", "Störungen bearbeiten", "Einstellungen und Berichte einsehen"],
  entwicklung: ["Alle Leitungsbereiche", "Rollen hinzufügen und entfernen", "Entwickler- und Datenbankverwaltung"],
};

export async function changeUserRole(input: { userId: string; role: Role; enabled: boolean }) {
  // Revalidate identity and roles for each change; database RLS remains authoritative.
  const access = await getAccess();
  if (!access.isDev) throw new Error("Nur die Entwicklung darf Rollen und Berechtigungen ändern.");
  if (!input.enabled) {
    const { data, error } = await supabase.from("user_roles").select("role").eq("user_id", input.userId).eq("role", "entwicklung");
    if (error) throw new Error("Die Berechtigungen konnten nicht geprüft werden.");
    if (data?.length) throw new Error("Einem Entwickler dürfen keine Rollen entzogen werden.");
  }
  const result = input.enabled
    ? await supabase.from("user_roles").upsert(
        { user_id: input.userId, role: input.role },
        { onConflict: "user_id,role", ignoreDuplicates: true },
      )
    : await supabase.from("user_roles").delete().eq("user_id", input.userId).eq("role", input.role);
  if (result.error) throw new Error("Die Rollenänderung wurde nicht gespeichert. Bitte erneut versuchen.");
}
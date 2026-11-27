import { getAccess } from "@/lib/access";
import { settingOptions } from "@/lib/data";
import { supabase } from "@/integrations/supabase/client";
import type { Database } from "@/integrations/supabase/types";

export type Role = Database["public"]["Enums"]["app_role"];
export const ROLE_LABELS: Record<Role, string> = {
  mitarbeiter: "Mitarbeiter",
  schichtleitung: "Schichtleitung",
  abteilungsleitung: "Abteilungsleitung",
  entwicklung: "Entwicklung",
  dvd: "DVD",
};
export const ROLE_PERMISSIONS: Record<Role, string[]> = {
  mitarbeiter: ["Eigene Arbeitszeiten und Berichte", "Störungen melden", "Zugewiesene Maschinen bearbeiten"],
  schichtleitung: ["Schichten und Mitarbeiter verwalten", "Mitarbeiter- und Schichtleitungsrollen vergeben", "Störungen bearbeiten", "Einstellungen und Berichte einsehen"],
  entwicklung: ["Alle Leitungsbereiche", "Rollen hinzufügen und entfernen", "Entwickler- und Datenbankverwaltung"],
  dvd: ["Nur die Bereiche, die die Entwicklung je Konto freigibt"],
  abteilungsleitung: ["Leitungsübersicht, Schichtplanung und Mitarbeiterverwaltung", "Wochenberichte und Nachrichten", "Mitarbeiter- und Schichtleitungsrollen vergeben"],
};

export async function changeUserRole(input: { userId: string; role: Role; enabled: boolean }) {
  // Revalidate identity and roles for each change; database RLS remains authoritative.
  const access = await getAccess();
  const leadAssignment = (access.roles.includes("schichtleitung") || access.roles.includes("abteilungsleitung")) && input.enabled && (input.role === "mitarbeiter" || input.role === "schichtleitung") && input.userId !== access.userId;
  if (!access.isDev && !leadAssignment) throw new Error("Nur die Entwicklung darf diese Rollenänderung vornehmen.");
  if (!input.enabled || !access.isDev) {
    const { data, error } = await supabase.from("user_roles").select("role").eq("user_id", input.userId).eq("role", "entwicklung");
    if (error) throw new Error("Die Berechtigungen konnten nicht geprüft werden.");
    if (data?.length) throw new Error(input.enabled ? "Schichtleiter dürfen Entwicklerkonten nicht verändern." : "Einem Entwickler dürfen keine Rollen entzogen werden.");
  }
  const result = input.enabled
    ? await supabase.from("user_roles").upsert(
        { user_id: input.userId, role: input.role },
        { onConflict: "user_id,role", ignoreDuplicates: true },
      )
    : await supabase.from("user_roles").delete().eq("user_id", input.userId).eq("role", input.role);
  if (result.error) throw new Error("Die Rollenänderung wurde nicht gespeichert. Bitte erneut versuchen.");
}
export type RoleTasks = Record<Role, string[]>;
/** Editable task descriptions per role; stored in app_settings, writable only by development (RLS). */
export const roleTasksOptions = settingOptions<RoleTasks>("rollen_aufgaben", ROLE_PERMISSIONS);

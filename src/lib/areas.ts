export const AREAS = {
  zeit: "Zeiterfassung", schichtplan: "Schichtplan", maschinen: "Maschinen", stoerung: "Störungen",
  linien: "Linienübersicht", statistik: "Statistik", nachrichten: "Nachrichten", berichte: "Berichte",
  einstellungen: "Einstellungen", leitung: "Leitung",
} as const;
export type Area = keyof typeof AREAS;
export type AreaAccess = Partial<Record<Area, boolean>>;
export function canOpenArea(access: { isDev: boolean; isLead: boolean; areaAccess: AreaAccess } | undefined, path: string) {
  if (!access) return false;
  if (access.isDev || path === "/") return true;
  if (path === "/entwicklung") return false;
  const area = path.replace(/^\//, "") as Area;
  if (area === "leitung" && !access.isLead) return false;
  return area in AREAS && access.areaAccess[area] !== false;
}
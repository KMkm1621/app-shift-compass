import { redirect } from "@tanstack/react-router";
import { getAccess } from "@/lib/access";
import { canOpenArea, type Area } from "@/lib/areas";
export async function requireArea(area: Area) {
  const access = await getAccess();
  if (!canOpenArea(access, `/${area}`)) throw redirect({ to: "/" });
}
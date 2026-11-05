import { createFileRoute, Outlet, redirect } from "@tanstack/react-router";
import { getAccess } from "@/lib/access";

/** Leitung-Bereich: Schichtleitung oder Entwickler. */
export const Route = createFileRoute("/_authenticated/_leitung")({
  beforeLoad: async () => {
    const access = await getAccess();
    if (!access.isLead) throw redirect({ to: "/" });
    return { access };
  },
  component: () => <Outlet />,
});

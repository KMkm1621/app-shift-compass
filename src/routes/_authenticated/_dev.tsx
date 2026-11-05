import { createFileRoute, Outlet, redirect } from "@tanstack/react-router";
import { getAccess } from "@/lib/access";

/** Entwickler-Bereich: nur mit Entwicklerrolle. */
export const Route = createFileRoute("/_authenticated/_dev")({
  beforeLoad: async () => {
    const access = await getAccess();
    if (!access.isDev) throw redirect({ to: "/" });
    return { access };
  },
  component: () => <Outlet />,
});

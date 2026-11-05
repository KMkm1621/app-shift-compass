import { createFileRoute, Outlet, redirect } from "@tanstack/react-router";
import { supabase } from "@/integrations/supabase/client";
import { getAccess } from "@/lib/access";

/**
 * The gate for every signed-in screen. The session lives in browser storage,
 * so this subtree is client-only: a server-side check would redirect-loop on
 * hard refresh and flash the sign-in page for people who are already signed in.
 */
export const Route = createFileRoute("/_authenticated")({
  ssr: false,
  beforeLoad: async () => {
    const {
      data: { user },
    } = await supabase.auth.getUser();
    if (!user) throw redirect({ to: "/auth" });
    const access = await getAccess();
    return { access };
  },
  component: () => <Outlet />,
});

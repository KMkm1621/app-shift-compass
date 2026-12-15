<!-- LOVABLE:BEGIN -->
> [!IMPORTANT]
> This project is connected to [Lovable](https://lovable.dev). Avoid rewriting
> published git history — force pushing, or rebasing/amending/squashing commits
> that are already pushed — as it rewrites history on Lovable's side and the
> user will likely lose their project history.
>
> Commits you push to the connected branch sync back to Lovable and show up in
> the editor, so keep the branch in a working state.
<!-- LOVABLE:END -->

- Store optional manual tax percentages with each extra surcharge in existing settings JSON; keep gross totals unchanged and label deductions as estimates, not payroll or legal tax-exemption decisions.
- Calculate extra surcharges from the union of weekday and dated local-time windows, subtracting pauses; this prevents duplicate holiday pay and supports overnight windows.
- KI-Erklärung der Zuschlagsbesteuerung läuft über eine authentifizierte Server-Funktion mit dem AI-Gateway-SDK; immer als Schätzung kennzeichnen, nie als Lohnabrechnung.
- Developer dashboard layout (order/hidden sections) is a per-device view preference in localStorage; it holds no business data.
- Developer DB editor edits rows through the normal signed-in client, so row-level security still decides what may change; never bypass it with a privileged key.
- Role changes use the signed-in client with a fresh access lookup and idempotent conflict-safe assignment; database RLS remains authoritative to prevent privilege escalation and duplicate assignments.
- Lead role delegation uses a separate INSERT-only RLS policy plus a restrictive active-membership INSERT guard on role rows (a retained role must not outlive a suspension) and the shared role mutation; it excludes developer targets and mirrors the permitted role scope in the UI.
- Individual area overrides live in protected profile JSON; route guards, navigation and restrictive RLS mirror the area restrictions without replacing role or ownership checks. Developers always retain every area.
- Invitation roles are persisted in protected invitation rows and consumed by the signup trigger, never taken from signup metadata; creation policies let leads invite only the basic employee role; higher invitation roles require an active developer, because invitations are not bound to a recipient.
- A database trigger protects every existing role of developer accounts from deletion or reassignment, including changes through the DB editor; UI and mutation guards mirror this protection.
- A profile trigger prevents developer-account deactivation, deletion and identity reassignment; this preserves administrative access through all signed-in editing paths.
- A separate profile activation trigger permits status changes only by active developers; own-row updates cannot undo an administrative suspension.
- Lead authorization requires an active membership; restrictive read policies revoke personal history access immediately on suspension, and role-check RPCs allow only self or active leadership lookups to preserve legitimate role management without public enumeration.
- Space-design look (stars, galaxy brightness, spacing) is a per-device view preference in localStorage applied as CSS variables; no business data.
- Shared presentation lives in AppShell and semantic CSS tokens; keep page-specific styling separate from access and data logic so visual updates preserve permissions and operations.
- Role task descriptions live in app_settings key rollen_aufgaben; restrictive RLS lets only development write them. They describe roles; real access stays with roles and areas.
- Selected machine, machine-assignment, time, break, message, report and fault operations require active membership through operation-specific restrictive policies; use USING for reads/deletes, WITH CHECK for inserts and both for updates, preserving existing ownership, leadership and area checks so suspension cannot be bypassed.

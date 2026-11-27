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
- A database trigger protects every existing role of developer accounts from deletion or reassignment, including changes through the DB editor; UI and mutation guards mirror this protection.
- Space-design look (stars, galaxy brightness, spacing) is a per-device view preference in localStorage applied as CSS variables; no business data.

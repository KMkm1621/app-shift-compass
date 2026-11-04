import { Link } from "@tanstack/react-router";
import { Home, Clock, Settings, FileText, MoreHorizontal, type LucideIcon } from "lucide-react";
import type { ReactNode } from "react";

const tabs = [
  { to: "/", label: "Home", icon: Home },
  { to: "/zeit", label: "Zeit", icon: Clock },
  { to: "/maschinen", label: "Maschinen", icon: Settings },
  { to: "/berichte", label: "Berichte", icon: FileText },
  { to: "/einstellungen", label: "Mehr", icon: MoreHorizontal },
] as const;

export function AppShell({ title, icon: Icon, children }: { title?: string; icon?: LucideIcon; children: ReactNode }) {
  return (
    <div className="mx-auto flex min-h-screen max-w-md flex-col">
      {title && (
        <header className="flex items-center justify-center gap-2 px-4 pb-3 pt-6">
          {Icon && <Icon className="h-7 w-7 text-primary" />}
          <h1 className="text-xl font-bold">{title}</h1>
        </header>
      )}
      <main className="flex-1 space-y-3 px-4 pb-24">{children}</main>
      <nav className="fixed inset-x-0 bottom-0 border-t bg-background/95 backdrop-blur">
        <div className="mx-auto grid max-w-md grid-cols-5">
          {tabs.map(({ to, label, icon: I }) => (
            <Link key={to} to={to} activeOptions={{ exact: to === "/" }}
              className="flex flex-col items-center gap-0.5 py-2 text-[11px] text-muted-foreground"
              activeProps={{ className: "text-primary" }}>
              <I className="h-5 w-5" />{label}
            </Link>
          ))}
        </div>
      </nav>
    </div>
  );
}

export function Card({ children, className = "" }: { children: ReactNode; className?: string }) {
  return <div className={`rounded-xl border bg-card ${className}`}>{children}</div>;
}

export function Segmented({ options, value, onChange }: { options: string[]; value: string; onChange: (v: string) => void }) {
  return (
    <div className="flex rounded-lg bg-secondary p-1">
      {options.map((o) => (
        <button key={o} onClick={() => onChange(o)}
          className={`flex-1 rounded-md py-1.5 text-sm ${value === o ? "bg-primary text-primary-foreground" : "text-foreground"}`}>
          {o}
        </button>
      ))}
    </div>
  );
}

export function meta(title: string, description: string) {
  return {
    meta: [
      { title }, { name: "description", content: description },
      { property: "og:title", content: title }, { property: "og:description", content: description },
      { property: "og:type", content: "website" }, { name: "twitter:card", content: "summary" },
    ],
  };
}

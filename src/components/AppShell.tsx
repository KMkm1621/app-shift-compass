import { Link, useNavigate } from "@tanstack/react-router";
import { useQueryClient } from "@tanstack/react-query";
import {
  Home,
  Clock,
  Settings,
  FileText,
  MoreHorizontal,
  LogOut,
  Factory,
  type LucideIcon,
} from "lucide-react";
import type { ReactNode } from "react";
import { useAccess } from "@/lib/access";
import { performSignOut } from "@/lib/sign-out";
import { useApplySpace } from "@/components/SpaceDesign";
import { Button } from "@/components/ui/button";
import { canOpenArea } from "@/lib/areas";

const tabs = [
  { to: "/", label: "Home", icon: Home },
  { to: "/zeit", label: "Zeit", icon: Clock },
  { to: "/maschinen", label: "Maschinen", icon: Settings },
  { to: "/berichte", label: "Berichte", icon: FileText },
  { to: "/einstellungen", label: "Mehr", icon: MoreHorizontal },
] as const;

export function AppShell({
  title,
  icon: Icon,
  children,
}: {
  title?: string;
  icon?: LucideIcon;
  children: ReactNode;
}) {
  const navigate = useNavigate();
  const queryClient = useQueryClient();
  const { data: access } = useAccess();
  useApplySpace();

  return (
    <div className="mx-auto flex min-h-screen max-w-2xl flex-col">
      <div className="mb-5 flex min-h-18 items-center justify-between gap-3 border-b border-border/70 px-5 text-xs text-muted-foreground sm:px-8">
        <Link to="/" className="flex shrink-0 items-center gap-2.5 text-foreground">
          <span className="flex h-9 w-9 items-center justify-center rounded-lg border border-primary/30 bg-primary/15"><Factory className="h-5 w-5 text-primary" /></span>
          <span className="text-base font-bold">SchichtZeit</span>
        </Link>
        <span className="ml-auto hidden max-w-40 truncate sm:block">{access?.displayName ?? ""}</span>
        <Button
          variant="ghost"
          size="icon"
          onClick={() => performSignOut({ queryClient, navigate })}
          aria-label="Abmelden"
          title="Abmelden"
          className="shrink-0 rounded-lg border border-border/70 text-muted-foreground"
        >
          <LogOut className="h-3.5 w-3.5" />
        </Button>
      </div>
      {title && (
        <header className="flex items-center gap-3 px-5 pb-6 pt-1 sm:px-8">
          {Icon && <span className="flex h-10 w-10 shrink-0 items-center justify-center rounded-lg bg-primary/10"><Icon className="h-5 w-5 text-primary" /></span>}
          <h1 className="min-w-0 break-words text-2xl font-bold">{title}</h1>
        </header>
      )}
      <main className="flex flex-1 flex-col gap-(--space-gap,20px) px-5 pb-28 sm:px-8">{children}</main>
      <nav aria-label="Hauptmenü" className="app-navigation fixed inset-x-0 bottom-0 z-40 border-t backdrop-blur-xl">
        <div className="mx-auto flex max-w-2xl px-2">
          {tabs.filter(({ to }) => canOpenArea(access, to)).map(({ to, label, icon: I }) => (
            <Link
              key={to}
              to={to}
              activeOptions={{ exact: to === "/" }}
              className="relative flex min-h-18 min-w-0 flex-1 flex-col items-center justify-center gap-1.5 text-[11px] font-semibold text-muted-foreground transition-colors hover:text-foreground"
              activeProps={{ className: "text-primary after:absolute after:inset-x-4 after:top-0 after:h-0.5 after:rounded-full after:bg-primary" }}
            >
              <I className="h-5 w-5" strokeWidth={1.8} />
              {label}
            </Link>
          ))}
        </div>
      </nav>
    </div>
  );
}

export function Card({ children, className = "" }: { children: ReactNode; className?: string }) {
  return <div className={`space-panel rounded-lg border ${className}`}>{children}</div>;
}

export function Segmented({
  options,
  value,
  onChange,
}: {
  options: string[];
  value: string;
  onChange: (v: string) => void;
}) {
  return (
    <div className="flex rounded-lg border bg-secondary/70 p-1">
      {options.map((o) => (
        <Button
          key={o}
          variant={value === o ? "default" : "ghost"}
          aria-pressed={value === o}
          onClick={() => onChange(o)}
          className="h-auto min-h-9 min-w-0 flex-1 whitespace-normal rounded-md px-2 py-1.5 text-sm"
        >
          {o}
        </Button>
      ))}
    </div>
  );
}

export function meta(title: string, description: string) {
  return {
    meta: [
      { title },
      { name: "description", content: description },
      { property: "og:title", content: title },
      { property: "og:description", content: description },
      { property: "og:type", content: "website" },
      { name: "twitter:card", content: "summary" },
    ],
  };
}

import { Link, useNavigate } from "@tanstack/react-router";
import { useQueryClient } from "@tanstack/react-query";
import {
  Home,
  Clock,
  Settings,
  FileText,
  MoreHorizontal,
  LogOut,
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
    <div className="mx-auto flex min-h-screen max-w-md flex-col">
      <div className="flex min-h-14 items-center justify-end gap-3 px-5 pt-2 text-xs text-muted-foreground">
        <span className="truncate">{access?.displayName ?? ""}</span>
        <Button
          variant="ghost"
          size="sm"
          onClick={() => performSignOut({ queryClient, navigate })}
          aria-label="Abmelden"
          className="gap-1.5 text-muted-foreground"
        >
          <LogOut className="h-3.5 w-3.5" />
          Abmelden
        </Button>
      </div>
      {title && (
        <header className="flex items-center gap-3 px-5 pb-5 pt-2">
          {Icon && <Icon className="h-7 w-7 text-primary" />}
          <h1 className="text-xl font-bold">{title}</h1>
        </header>
      )}
      <main className="flex flex-1 flex-col gap-(--space-gap,20px) px-5 pb-28">{children}</main>
      <nav aria-label="Hauptmenü" className="app-navigation fixed inset-x-0 bottom-0 z-40 border-t backdrop-blur-xl">
        <div className="mx-auto grid max-w-md grid-cols-5">
          {tabs.filter(({ to }) => canOpenArea(access, to)).map(({ to, label, icon: I }) => (
            <Link
              key={to}
              to={to}
              activeOptions={{ exact: to === "/" }}
              className="relative flex min-h-16 flex-col items-center justify-center gap-1 text-[11px] font-medium text-muted-foreground transition-colors hover:text-foreground"
              activeProps={{ className: "text-primary bg-primary/10 after:absolute after:inset-x-6 after:top-0 after:h-0.5 after:bg-primary" }}
            >
              <I className="h-5 w-5" />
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
    <div className="flex rounded-lg bg-secondary p-1">
      {options.map((o) => (
        <button
          key={o}
          onClick={() => onChange(o)}
          className={`flex-1 rounded-md py-1.5 text-sm ${
            value === o ? "bg-primary text-primary-foreground" : "text-foreground"
          }`}
        >
          {o}
        </button>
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

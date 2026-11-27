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
      <div className="flex items-center justify-end gap-2 px-4 pt-3 text-xs text-muted-foreground">
        <span className="truncate">{access?.displayName ?? ""}</span>
        <button
          onClick={() => performSignOut({ queryClient, navigate })}
          aria-label="Abmelden"
          className="flex items-center gap-1 rounded-full border px-2 py-1"
        >
          <LogOut className="h-3.5 w-3.5" />
          Abmelden
        </button>
      </div>
      {title && (
        <header className="flex items-center justify-center gap-2 px-4 pb-3 pt-3">
          {Icon && <Icon className="h-7 w-7 text-primary" />}
          <h1 className="text-xl font-bold">{title}</h1>
        </header>
      )}
      <main className="flex flex-1 flex-col gap-(--space-gap,20px) px-5 pb-28">{children}</main>
      <nav className="fixed inset-x-0 bottom-0 border-t bg-background/95 backdrop-blur">
        <div className="mx-auto grid max-w-md grid-cols-5">
          {tabs.map(({ to, label, icon: I }) => (
            <Link
              key={to}
              to={to}
              activeOptions={{ exact: to === "/" }}
              className="flex flex-col items-center gap-0.5 py-2 text-[11px] text-muted-foreground"
              activeProps={{ className: "text-primary" }}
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
  return <div className={`rounded-2xl border bg-card/80 backdrop-blur-md shadow-lg ${className}`}>{children}</div>;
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

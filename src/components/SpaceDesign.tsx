import { useEffect, useState } from "react";
import { Card } from "@/components/AppShell";

export type SpaceDesign = { stars: number; hue1: number; hue2: number; gap: number };
export const DEFAULT_SPACE: SpaceDesign = { stars: 100, hue1: 300, hue2: 230, gap: 20 };
const KEY = "schichtzeit-space-design";

export function loadSpace(): SpaceDesign {
  try {
    return { ...DEFAULT_SPACE, ...JSON.parse(localStorage.getItem(KEY) ?? "{}") };
  } catch {
    return DEFAULT_SPACE;
  }
}

export function applySpace(d: SpaceDesign) {
  const s = document.documentElement.style;
  s.setProperty("--stars", String(d.stars / 100));
  s.setProperty("--nebula-hue-1", String(d.hue1));
  s.setProperty("--nebula-hue-2", String(d.hue2));
  s.setProperty("--space-gap", `${d.gap}px`);
}

export function useApplySpace() {
  useEffect(() => applySpace(loadSpace()), []);
}

const swatch = (h: number) => `oklch(0.6 0.18 ${h})`;

export function SpaceDesignSettings() {
  const [d, setD] = useState<SpaceDesign>(DEFAULT_SPACE);
  useEffect(() => setD(loadSpace()), []);
  const update = (p: Partial<SpaceDesign>) => {
    const n = { ...d, ...p };
    setD(n);
    applySpace(n);
    localStorage.setItem(KEY, JSON.stringify(n));
  };
  const Slider = ({ label, value, min, max, unit, k, color }: { label: string; value: number; min: number; max: number; unit: string; k: keyof SpaceDesign; color?: string }) => (
    <label className="block text-sm">
      <span className="flex items-center justify-between">
        <span className="flex items-center gap-2">
          {color && <span className="h-4 w-4 rounded-full border" style={{ background: color }} />}
          {label}
        </span>
        <span className="text-muted-foreground">{value}{unit}</span>
      </span>
      <input aria-label={label} type="range" min={min} max={max} value={value} onChange={(e) => update({ [k]: Number(e.target.value) })} className="mt-1 w-full accent-primary" />
    </label>
  );
  return (
    <Card className="space-y-3 p-4">
      <p className="font-semibold">Weltraum-Design</p>
      {Slider({ label: "Sternenintensität", value: d.stars, min: 0, max: 100, unit: " %", k: "stars", })}
      {Slider({ label: "Nebelfarbe oben", value: d.hue1, min: 0, max: 360, unit: "°", k: "hue1", color: swatch(d.hue1), })}
      {Slider({ label: "Nebelfarbe unten", value: d.hue2, min: 0, max: 360, unit: "°", k: "hue2", color: swatch(d.hue2), })}
      {Slider({ label: "Abstände", value: d.gap, min: 8, max: 40, unit: " px", k: "gap", })}
      <div className="flex items-center justify-between text-xs text-muted-foreground">
        <span>Gilt nur auf diesem Gerät.</span>
        <button className="rounded-full border px-3 py-1" onClick={() => update(DEFAULT_SPACE)}>Zurücksetzen</button>
      </div>
    </Card>
  );
}

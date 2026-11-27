import { useEffect, useState } from "react";
import { Card } from "@/components/AppShell";
import { Button } from "@/components/ui/button";

export type SpaceDesign = { stars: number; galaxy: number; gap: number };
export const DEFAULT_SPACE: SpaceDesign = { stars: 100, galaxy: 100, gap: 20 };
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
  s.setProperty("--galaxy-opacity", String(d.galaxy / 100));
  s.setProperty("--space-gap", `${d.gap}px`);
}

export function useApplySpace() {
  useEffect(() => applySpace(loadSpace()), []);
}

export function SpaceDesignSettings() {
  const [d, setD] = useState<SpaceDesign>(DEFAULT_SPACE);
  useEffect(() => setD(loadSpace()), []);
  const update = (p: Partial<SpaceDesign>) => {
    const n = { ...d, ...p };
    setD(n);
    applySpace(n);
    localStorage.setItem(KEY, JSON.stringify(n));
  };
  const Slider = ({ label, value, min, max, unit, k }: { label: string; value: number; min: number; max: number; unit: string; k: keyof SpaceDesign }) => (
    <label className="block text-sm">
      <span className="flex items-center justify-between">
        <span className="flex items-center gap-2">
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
      {Slider({ label: "Galaxienhelligkeit", value: d.galaxy, min: 0, max: 100, unit: " %", k: "galaxy", })}
      {Slider({ label: "Abstände", value: d.gap, min: 8, max: 40, unit: " px", k: "gap", })}
      <div className="flex items-center justify-between text-xs text-muted-foreground">
        <span>Gilt nur auf diesem Gerät.</span>
        <Button variant="outline" size="sm" onClick={() => update(DEFAULT_SPACE)}>Zurücksetzen</Button>
      </div>
    </Card>
  );
}

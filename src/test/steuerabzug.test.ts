import { describe, expect, it } from "vitest";
import { summarise, DEFAULT_ZUSCHLAEGE, type Entry } from "@/lib/time";

const entry = (von: string, bis: string): Entry => ({
  id: "e1",
  user_id: "u1",
  starts_at: von,
  ends_at: bis,
  note: null,
});

const s = (steuer_pct?: number) => ({
  ...DEFAULT_ZUSCHLAEGE,
  nacht_pct: 0,
  ueberstd_pct: 0,
  stunden_lohn: 20,
  extra: [
    {
      id: "ft",
      name: "Feiertagszuschlag",
      pct: 100,
      tage: [],
      von: "00:00",
      bis: "00:00",
      daten: ["2026-12-25"],
      ...(steuer_pct === undefined ? {} : { steuer_pct }),
    },
  ],
});

describe("Manueller Steuerabzug pro Zuschlag", () => {
  it("zieht den eingetragenen Prozentsatz nur von diesem Zuschlag ab", () => {
    const sum = summarise(
      [entry("2026-12-25T06:00:00", "2026-12-25T14:00:00")],
      [],
      new Date("2026-12-26T00:00:00").getTime(),
      s(25),
    );
    const ft = sum.extras.find((x) => x.name === "Feiertagszuschlag");
    expect(ft?.euro).toBe(160);
    expect(ft?.taxPct).toBe(25);
    expect(ft?.taxEuro).toBe(40);
    expect(ft?.netEuro).toBe(120);
    expect(sum.taxEuro).toBe(40);
    expect(sum.netEuro).toBe(120);
  });

  it("rechnet ohne eingetragenen Abzug nichts ab", () => {
    const sum = summarise(
      [entry("2026-12-25T06:00:00", "2026-12-25T14:00:00")],
      [],
      new Date("2026-12-26T00:00:00").getTime(),
      s(undefined),
    );
    expect(sum.taxEuro).toBe(0);
    expect(sum.netEuro).toBe(160);
  });

  it("kürzt den Abzug nicht über 100 %", () => {
    const sum = summarise(
      [entry("2026-12-25T06:00:00", "2026-12-25T14:00:00")],
      [],
      new Date("2026-12-26T00:00:00").getTime(),
      s(150),
    );
    expect(sum.taxEuro).toBe(160);
    expect(sum.netEuro).toBe(0);
  });
});

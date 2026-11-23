import { describe, expect, it } from "vitest";
import { dateMinutes, summarise, DEFAULT_ZUSCHLAEGE, type Entry } from "@/lib/time";

const entry = (von: string, bis: string): Entry => ({
  id: "e1",
  user_id: "u1",
  starts_at: von,
  ends_at: bis,
  note: null,
});

describe("Feiertagszuschlag", () => {
  it("zählt Minuten an einem genauen Feiertag", () => {
    const min = dateMinutes(
      new Date("2026-12-25T06:00:00").getTime(),
      new Date("2026-12-25T14:00:00").getTime(),
      ["2026-12-25"],
    );
    expect(min).toBe(480);
  });

  it("zählt nichts an einem normalen Tag", () => {
    const min = dateMinutes(
      new Date("2026-12-24T06:00:00").getTime(),
      new Date("2026-12-24T14:00:00").getTime(),
      ["2026-12-25"],
    );
    expect(min).toBe(0);
  });

  it("rechnet den Feiertagszuschlag in Euro aus", () => {
    const s = {
      ...DEFAULT_ZUSCHLAEGE,
      nacht_pct: 0,
      ueberstd_pct: 0,
      stunden_lohn: 20,
      extra: [
        { id: "ft", name: "Feiertagszuschlag", pct: 100, tage: [], von: "00:00", bis: "00:00", daten: ["2026-12-25"] },
      ],
    };
    const sum = summarise(
      [entry("2026-12-25T06:00:00", "2026-12-25T14:00:00")],
      [],
      new Date("2026-12-26T00:00:00").getTime(),
      s,
    );
    const ft = sum.extras.find((x) => x.name === "Feiertagszuschlag");
    expect(ft?.minutes).toBe(480);
    expect(ft?.euro).toBe(160);
  });

  it("ignoriert einen Feiertagszuschlag ohne eingetragene Tage", () => {
    const s = {
      ...DEFAULT_ZUSCHLAEGE,
      nacht_pct: 0,
      ueberstd_pct: 0,
      extra: [
        { id: "ft", name: "Feiertagszuschlag", pct: 100, tage: [], von: "00:00", bis: "00:00", daten: [] },
      ],
    };
    const sum = summarise(
      [entry("2026-12-25T06:00:00", "2026-12-25T14:00:00")],
      [],
      new Date("2026-12-26T00:00:00").getTime(),
      s,
    );
    expect(sum.extras).toHaveLength(0);
    expect(sum.extraEuro).toBe(0);
  });
});

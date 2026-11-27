import { describe, expect, it } from "vitest";
import { canOpenArea } from "@/lib/areas";
describe("Kontobereiche", () => {
  it("Entwickler behält jeden Bereich trotz Einschränkungen", () => {
    expect(canOpenArea({ isDev: true, isLead: true, areaAccess: { zeit: false, leitung: false } }, "/zeit")).toBe(true);
    expect(canOpenArea({ isDev: true, isLead: true, areaAccess: { leitung: false } }, "/leitung")).toBe(true);
  });
  it("Bereich kann einzeln gesperrt werden", () => {
    const access = { isDev: false, isLead: false, areaAccess: { zeit: false } };
    expect(canOpenArea(access, "/zeit")).toBe(false);
    expect(canOpenArea(access, "/berichte")).toBe(true);
  });
  it("Bereichszuteilung ersetzt keine Leitungsrolle", () => {
    expect(canOpenArea({ isDev: false, isLead: false, areaAccess: { leitung: true } }, "/leitung")).toBe(false);
  });
  it("Abteilungsleitung erhält Leitungsbereich, aber keinen Entwicklerbereich", () => {
    const access = { isDev: false, isLead: true, areaAccess: {} };
    expect(canOpenArea(access, "/leitung")).toBe(true);
    expect(canOpenArea(access, "/entwicklung")).toBe(false);
  });
});
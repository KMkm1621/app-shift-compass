import { beforeEach, describe, expect, it, vi } from "vitest";

const mocks = vi.hoisted(() => ({ access: vi.fn(), upsert: vi.fn(), remove: vi.fn(), eq: vi.fn(), select: vi.fn(), readEq: vi.fn() }));
vi.mock("@/lib/access", () => ({ getAccess: mocks.access }));
vi.mock("@/integrations/supabase/client", () => ({ supabase: { from: () => ({ upsert: mocks.upsert, delete: mocks.remove, select: mocks.select }) } }));
import { changeUserRole } from "@/lib/roles";

describe("Rollenvergabe", () => {
  beforeEach(() => {
    vi.resetAllMocks();
    mocks.access.mockResolvedValue({ userId: "owner", isDev: true, roles: ["entwicklung"] });
    mocks.upsert.mockResolvedValue({ error: null });
    mocks.eq.mockReturnValue({ eq: mocks.eq, error: null });
    mocks.remove.mockReturnValue({ eq: mocks.eq });
    mocks.select.mockReturnValue({ eq: mocks.readEq });
    mocks.readEq.mockReturnValue({ eq: mocks.readEq, data: [], error: null });
  });
  it.each(["mitarbeiter", "schichtleitung", "abteilungsleitung"])("%s darf keine Entwicklerrolle hinzufügen", async (role) => {
    mocks.access.mockResolvedValue({ userId: "other", isDev: false, roles: [role] });
    await expect(changeUserRole({ userId: "other", role: "entwicklung", enabled: true })).rejects.toThrow("Nur die Entwicklung");
    expect(mocks.upsert).not.toHaveBeenCalled();
  });
  it.each(["mitarbeiter", "schichtleitung", "abteilungsleitung"])("%s darf Entwicklerrechte nicht entfernen", async (role) => {
    mocks.access.mockResolvedValue({ userId: "other", isDev: false, roles: [role] });
    await expect(changeUserRole({ userId: "owner", role: "entwicklung", enabled: false })).rejects.toThrow("Nur die Entwicklung");
    expect(mocks.remove).not.toHaveBeenCalled();
  });
  it("Entwicklung darf Rollen hinzufügen, auch bei wiederholter Zuweisung", async () => {
    const input = { userId: "other", role: "mitarbeiter" as const, enabled: true };
    await changeUserRole(input);
    await changeUserRole(input);
    expect(mocks.upsert).toHaveBeenCalledTimes(2);
    expect(mocks.upsert).toHaveBeenCalledWith({ user_id: "other", role: "mitarbeiter" }, { onConflict: "user_id,role", ignoreDuplicates: true });
  });
  it.each(["mitarbeiter", "schichtleitung", "abteilungsleitung", "entwicklung"] as const)("Entwicklerrolle schützt auch %s vor Entzug durch andere Entwickler", async (role) => {
    mocks.readEq.mockReturnValue({ eq: mocks.readEq, data: [{ role: "entwicklung" }], error: null });
    await expect(changeUserRole({ userId: "another-developer", role, enabled: false })).rejects.toThrow("keine Rollen entzogen");
    expect(mocks.remove).not.toHaveBeenCalled();
  });
  it("Entwicklung kann Rollen eines normalen Mitarbeiters entfernen", async () => {
    await changeUserRole({ userId: "worker", role: "schichtleitung", enabled: false });
    expect(mocks.remove).toHaveBeenCalledOnce();
  });
  it.each(["mitarbeiter", "schichtleitung"] as const)("Schichtleiter darf einem Mitarbeiter %s vergeben", async (role) => {
    mocks.access.mockResolvedValue({ userId: "lead", isDev: false, roles: ["schichtleitung"] });
    await changeUserRole({ userId: "worker", role, enabled: true });
    expect(mocks.upsert).toHaveBeenCalledWith({ user_id: "worker", role }, { onConflict: "user_id,role", ignoreDuplicates: true });
  });
  it("Schichtleiter darf ein Entwicklerkonto auch durch Hinzufügen nicht verändern", async () => {
    mocks.access.mockResolvedValue({ userId: "lead", isDev: false, roles: ["schichtleitung"] });
    mocks.readEq.mockReturnValue({ eq: mocks.readEq, data: [{ role: "entwicklung" }], error: null });
    await expect(changeUserRole({ userId: "owner", role: "mitarbeiter", enabled: true })).rejects.toThrow("Entwicklerkonten nicht verändern");
    expect(mocks.upsert).not.toHaveBeenCalled();
  });
  it("Mitarbeiter darf anderen keine Rollen vergeben", async () => {
    mocks.access.mockResolvedValue({ userId: "worker", isDev: false, roles: ["mitarbeiter"] });
    await expect(changeUserRole({ userId: "other", role: "mitarbeiter", enabled: true })).rejects.toThrow("Nur die Entwicklung");
    expect(mocks.upsert).not.toHaveBeenCalled();
  });
  it("Entwickler darf Abteilungsleitung vergeben", async () => {
    await changeUserRole({ userId: "worker", role: "abteilungsleitung", enabled: true });
    expect(mocks.upsert).toHaveBeenCalledWith({ user_id: "worker", role: "abteilungsleitung" }, { onConflict: "user_id,role", ignoreDuplicates: true });
  });
  it("Schichtleitung darf keine Abteilungsleitung vergeben", async () => {
    mocks.access.mockResolvedValue({ userId: "lead", isDev: false, roles: ["schichtleitung"] });
    await expect(changeUserRole({ userId: "worker", role: "abteilungsleitung", enabled: true })).rejects.toThrow();
    expect(mocks.upsert).not.toHaveBeenCalled();
  });
  it("Nur die Entwicklung darf die Rolle DVD vergeben", async () => {
    mocks.access.mockResolvedValue({ userId: "lead", isDev: false, roles: ["schichtleitung"] });
    await expect(changeUserRole({ userId: "worker", role: "dvd", enabled: true })).rejects.toThrow();
    expect(mocks.upsert).not.toHaveBeenCalled();
  });
});

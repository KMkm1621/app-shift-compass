import { beforeEach, describe, expect, it, vi } from "vitest";

const mocks = vi.hoisted(() => ({ user: vi.fn(), profile: vi.fn(), roles: vi.fn() }));
vi.mock("@/integrations/supabase/client", () => ({
  supabase: {
    auth: { getUser: mocks.user },
    from: (table: string) => ({
      select: () => ({ eq: () => table === "profiles" ? { maybeSingle: mocks.profile } : mocks.roles() }),
    }),
  },
}));
import { getAccess } from "@/lib/access";

describe("Kontosperre bei der Zugriffsprüfung", () => {
  beforeEach(() => {
    vi.resetAllMocks();
    mocks.user.mockResolvedValue({ data: { user: { id: "lead", email: "test@example.invalid" } } });
    mocks.roles.mockResolvedValue({ data: [{ role: "schichtleitung" }], error: null });
    mocks.profile.mockResolvedValue({ data: { active: true, display_name: "Test", area_access: {} }, error: null });
  });
  it("Eine gesperrte Schichtleitung bekommt trotz bestehender Rolle keinen Zugang", async () => {
    mocks.profile.mockResolvedValue({ data: { active: false, area_access: {} }, error: null });
    await expect(getAccess()).rejects.toThrow("gesperrt");
  });
  it("Ein fehlendes Profil erhält keinen Zugang", async () => {
    mocks.profile.mockResolvedValue({ data: null, error: null });
    await expect(getAccess()).rejects.toThrow("nicht freigeschaltet");
  });
  it("Aktive Entwicklung behält die Verwaltung", async () => {
    mocks.roles.mockResolvedValue({ data: [{ role: "entwicklung" }], error: null });
    await expect(getAccess()).resolves.toMatchObject({ isLead: true, isDev: true });
  });
});
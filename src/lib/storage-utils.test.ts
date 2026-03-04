import { vi } from "vitest";
import { getAssetUrl, getPublicAssetUrl } from "./storage-utils";

const { supabaseMock } = vi.hoisted(() => ({
  supabaseMock: (globalThis as any).__createSupabaseMock(),
}));

vi.mock("@/integrations/supabase/client", () => ({
  supabase: supabaseMock.supabase,
}));

describe("storage-utils", () => {
  beforeEach(() => {
    vi.clearAllMocks();
  });

  it("builds a public asset URL from bucket and path", () => {
    expect(getPublicAssetUrl("country-photos", "myanmar.jpg")).toBe(
      "https://cdn.test/country-photos/myanmar.jpg",
    );
  });

  it("returns placeholders or passthrough URLs when appropriate", () => {
    expect(getAssetUrl(null)).toBe("/placeholder.svg");
    expect(getAssetUrl("https://example.com/image.jpg")).toBe("https://example.com/image.jpg");
  });

  it("converts storage references into public URLs", () => {
    expect(getAssetUrl("city-photos/yangon.jpg")).toBe(
      "https://cdn.test/city-photos/yangon.jpg",
    );
  });
});

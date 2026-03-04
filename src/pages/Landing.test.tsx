import { vi } from "vitest";
import Landing from "./Landing";
import { renderWithRouter } from "@/test/render-helpers";
import { createSupabaseMock } from "@/test/supabase-mock";

const { navigateMock, useAuthMock, supabaseMock } = vi.hoisted(() => ({
  navigateMock: vi.fn(),
  useAuthMock: vi.fn(),
  supabaseMock: createSupabaseMock(),
}));

vi.mock("@/hooks/useAuth", () => ({
  useAuth: () => useAuthMock(),
}));

vi.mock("@/integrations/supabase/client", () => ({
  supabase: supabaseMock.supabase,
}));

vi.mock("react-router-dom", async () => {
  const actual = await vi.importActual<typeof import("react-router-dom")>("react-router-dom");
  return {
    ...actual,
    useNavigate: () => navigateMock,
  };
});

describe("Landing page", () => {
  beforeEach(() => {
    vi.clearAllMocks();
    supabaseMock.resetCalls();
    useAuthMock.mockReturnValue({ user: null, loading: false });
    supabaseMock.setQueryResolver((query) => {
      if (query.table === "countries") {
        return {
          data: [
            { id: "country-1", name: "Japan", country_image_url: "/japan.jpg", slug: "japan" },
            { id: "country-2", name: "France", country_image_url: "/france.jpg", slug: "france" },
          ],
          error: null,
        };
      }

      return { data: null, error: null };
    });
  });

  it("renders hero content, CTAs, and featured destinations", async () => {
    const view = renderWithRouter(<Landing />);

    expect(view.getByRole("heading", { name: /your adventure starts here/i })).toBeInTheDocument();
    expect(view.getByRole("link", { name: /register/i })).toHaveAttribute("href", "/register");
    expect(view.getByRole("link", { name: /log in/i })).toHaveAttribute("href", "/login");
    expect(view.getByText(/flight bookings/i)).toBeInTheDocument();
    expect(await view.findByText("Japan")).toBeInTheDocument();
    expect(view.getByText("France")).toBeInTheDocument();
  });

  it("redirects authenticated users to home", async () => {
    useAuthMock.mockReturnValue({ user: { id: "user-1" }, loading: false });

    renderWithRouter(<Landing />);

    await vi.waitFor(() => {
      expect(navigateMock).toHaveBeenCalledWith("/home");
    });
  });
});

import { render } from "@testing-library/react";
import { vi } from "vitest";
import { useRole } from "./useRole";
import { createSupabaseMock } from "@/test/supabase-mock";

const { useAuthMock, supabaseMock } = vi.hoisted(() => ({
  useAuthMock: vi.fn(),
  supabaseMock: createSupabaseMock(),
}));

vi.mock("./useAuth", () => ({
  useAuth: () => useAuthMock(),
}));

vi.mock("@/integrations/supabase/client", () => ({
  supabase: supabaseMock.supabase,
}));

const Probe = () => {
  const { role, isAdmin, loading } = useRole();
  return (
    <div>
      <span>{loading ? "loading" : "ready"}</span>
      <span>{role ?? "none"}</span>
      <span>{isAdmin ? "admin" : "not-admin"}</span>
    </div>
  );
};

describe("useRole", () => {
  beforeEach(() => {
    vi.clearAllMocks();
    supabaseMock.resetCalls();
  });

  it("returns no role when no user is signed in", async () => {
    useAuthMock.mockReturnValue({ user: null, loading: false });

    const view = render(<Probe />);

    expect(await view.findByText("ready")).toBeInTheDocument();
    expect(view.getByText("none")).toBeInTheDocument();
    expect(view.getByText("not-admin")).toBeInTheDocument();
  });

  it("loads the admin role from the profile table", async () => {
    useAuthMock.mockReturnValue({ user: { id: "user-1" }, loading: false });
    supabaseMock.setQueryResolver((query) => {
      if (query.table === "profiles" && query.operation === "select") {
        return { data: { role: "admin" }, error: null };
      }

      return { data: null, error: null };
    });

    const view = render(<Probe />);

    expect(await view.findByText("admin")).toBeInTheDocument();
  });

  it("falls back to customer when the profile row is missing", async () => {
    useAuthMock.mockReturnValue({ user: { id: "user-2" }, loading: false });
    supabaseMock.setQueryResolver(() => ({ data: null, error: null }));

    const view = render(<Probe />);

    expect(await view.findByText("customer")).toBeInTheDocument();
    expect(view.getByText("not-admin")).toBeInTheDocument();
  });
});

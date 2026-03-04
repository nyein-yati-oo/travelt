import { render } from "@testing-library/react";
import { Routes, Route } from "react-router-dom";
import { vi } from "vitest";
import ProtectedRoute from "./ProtectedRoute";
import { renderWithRouter } from "@/test/render-helpers";

const { useRoleMock } = vi.hoisted(() => ({
  useRoleMock: vi.fn(),
}));

vi.mock("@/hooks/useRole", () => ({
  useRole: () => useRoleMock(),
}));

describe("ProtectedRoute", () => {
  beforeEach(() => {
    vi.clearAllMocks();
  });

  const renderRoute = (route = "/protected") =>
    renderWithRouter(
      <Routes>
        <Route
          path="/protected"
          element={
            <ProtectedRoute requiredRole="customer">
              <div>Protected Content</div>
            </ProtectedRoute>
          }
        />
        <Route path="/home" element={<div>Home Page</div>} />
        <Route path="/admin" element={<div>Admin Page</div>} />
        <Route path="/" element={<div>Landing Page</div>} />
      </Routes>,
      { route },
    );

  it("shows a loading state while role data is pending", () => {
    useRoleMock.mockReturnValue({ user: null, role: null, loading: true });

    const view = renderRoute();

    expect(view.getByText(/loading/i)).toBeInTheDocument();
  });

  it("redirects guests to the landing page", async () => {
    useRoleMock.mockReturnValue({ user: null, role: null, loading: false });

    const view = renderRoute();

    expect(await view.findByText("Landing Page")).toBeInTheDocument();
  });

  it("redirects admins away from customer-only content", async () => {
    useRoleMock.mockReturnValue({ user: { id: "1" }, role: "admin", loading: false });

    const view = renderRoute();

    expect(await view.findByText("Admin Page")).toBeInTheDocument();
  });

  it("renders protected children for authorized customers", async () => {
    useRoleMock.mockReturnValue({ user: { id: "1" }, role: "customer", loading: false });

    const view = renderRoute();

    expect(await view.findByText("Protected Content")).toBeInTheDocument();
  });
});

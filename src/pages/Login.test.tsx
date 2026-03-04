import { render } from "@testing-library/react";
import { vi } from "vitest";
import Login from "./Login";
import { renderWithRouter } from "@/test/render-helpers";
import { createSupabaseMock } from "@/test/supabase-mock";

const {
  navigateMock,
  toastMock,
  signInMock,
  validateEmailMock,
  supabaseMock,
} = vi.hoisted(() => ({
  navigateMock: vi.fn(),
  toastMock: vi.fn(),
  signInMock: vi.fn(),
  validateEmailMock: vi.fn(),
  supabaseMock: createSupabaseMock(),
}));

const typeValue = (element: HTMLElement, value: string) => {
  const input = element as HTMLInputElement;
  input.value = value;
  input.dispatchEvent(new Event("input", { bubbles: true }));
  input.dispatchEvent(new Event("change", { bubbles: true }));
};

const clickElement = (element: HTMLElement) => {
  element.dispatchEvent(new MouseEvent("click", { bubbles: true }));
};

vi.mock("@/integrations/supabase/client", () => ({
  supabase: supabaseMock.supabase,
}));

vi.mock("@/hooks/use-toast", () => ({
  useToast: () => ({ toast: toastMock }),
}));

vi.mock("@/lib/booking-utils", () => ({
  signIn: signInMock,
  validateEmail: validateEmailMock,
}));

vi.mock("react-router-dom", async () => {
  const actual = await vi.importActual<typeof import("react-router-dom")>("react-router-dom");
  return {
    ...actual,
    useNavigate: () => navigateMock,
  };
});

describe("Login page", () => {
  beforeEach(() => {
    vi.clearAllMocks();
    supabaseMock.resetCalls();
    validateEmailMock.mockReturnValue(null);
    signInMock.mockResolvedValue({ data: null, error: null });
    supabaseMock.setQueryResolver((query) => {
      if (query.table === "profiles" && query.operation === "select") {
        return { data: { role: "customer" }, error: null };
      }

      return { data: null, error: null };
    });
  });

  const submitForm = (container: HTMLElement) => {
    typeValue(container.querySelector("#email") as HTMLElement, "jane@example.com");
    typeValue(container.querySelector("#password") as HTMLElement, "Password123!");
    clickElement(container.querySelector('button[type="submit"]') as HTMLElement);
  };

  it("shows a validation toast for invalid email", () => {
    validateEmailMock.mockReturnValue("Email format is invalid");

    const view = renderWithRouter(<Login />);
    submitForm(view.container);

    expect(signInMock).not.toHaveBeenCalled();
    expect(toastMock).toHaveBeenCalledWith(
      expect.objectContaining({
        title: "Invalid Email",
        description: "Email format is invalid",
      }),
    );
  });

  it("shows an error toast when login fails", async () => {
    signInMock.mockResolvedValue({
      data: null,
      error: { message: "Wrong credentials" },
    });

    const view = renderWithRouter(<Login />);
    submitForm(view.container);

    await vi.waitFor(() => {
      expect(toastMock).toHaveBeenCalledWith(
        expect.objectContaining({
          title: "Login Failed",
          description: "Wrong credentials",
        }),
      );
    });
  });

  it("redirects admins to the admin dashboard after login", async () => {
    signInMock.mockResolvedValue({
      data: {
        user: {
          id: "user-1",
          email: "admin@example.com",
          user_metadata: {},
        },
      },
      error: null,
    });

    supabaseMock.setQueryResolver((query) => {
      if (query.table === "profiles" && query.operation === "select") {
        return { data: { role: "admin" }, error: null };
      }

      return { data: null, error: null };
    });

    const view = renderWithRouter(<Login />);
    submitForm(view.container);

    await vi.waitFor(() => {
      expect(navigateMock).toHaveBeenCalledWith("/admin");
    });
  });

  it("creates a missing profile and redirects customers home", async () => {
    signInMock.mockResolvedValue({
      data: {
        user: {
          id: "user-2",
          email: "user@example.com",
          user_metadata: { full_name: "Jane User" },
        },
      },
      error: null,
    });

    supabaseMock.setQueryResolver((query) => {
      if (query.table === "profiles" && query.operation === "select") {
        return { data: null, error: null };
      }

      if (query.table === "profiles" && query.operation === "upsert") {
        return { data: query.payload, error: null };
      }

      return { data: null, error: null };
    });

    const view = renderWithRouter(<Login />);
    submitForm(view.container);

    await vi.waitFor(() => {
      expect(navigateMock).toHaveBeenCalledWith("/home");
    });

    expect(
      supabaseMock.getCalls().some(
        (call) => call.table === "profiles" && call.operation === "upsert",
      ),
    ).toBe(true);
  });
});

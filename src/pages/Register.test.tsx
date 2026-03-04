import { render } from "@testing-library/react";
import { vi } from "vitest";
import Register from "./Register";
import { renderWithRouter } from "@/test/render-helpers";
import { createSupabaseMock } from "@/test/supabase-mock";

const {
  navigateMock,
  toastMock,
  signUpMock,
  validateEmailMock,
  validatePasswordMock,
  supabaseMock,
} = vi.hoisted(() => ({
  navigateMock: vi.fn(),
  toastMock: vi.fn(),
  signUpMock: vi.fn(),
  validateEmailMock: vi.fn(),
  validatePasswordMock: vi.fn(),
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
  signUp: signUpMock,
  validateEmail: validateEmailMock,
  validatePassword: validatePasswordMock,
}));

vi.mock("react-router-dom", async () => {
  const actual = await vi.importActual<typeof import("react-router-dom")>("react-router-dom");
  return {
    ...actual,
    useNavigate: () => navigateMock,
  };
});

describe("Register page", () => {
  beforeEach(() => {
    vi.clearAllMocks();
    supabaseMock.resetCalls();
    validateEmailMock.mockReturnValue(null);
    validatePasswordMock.mockReturnValue(null);
    signUpMock.mockResolvedValue({ data: null, error: null });
    supabaseMock.setQueryResolver(() => ({ data: null, error: null }));
  });

  const fillBaseForm = (container: HTMLElement) => {
    typeValue(container.querySelector("#fullName") as HTMLElement, "Jane Doe");
    typeValue(container.querySelector("#email") as HTMLElement, "jane@example.com");
    typeValue(container.querySelector("#password") as HTMLElement, "StrongPass123!");
    typeValue(container.querySelector("#confirm") as HTMLElement, "StrongPass123!");
  };

  it("requires a full name", () => {
    const view = renderWithRouter(<Register />);

    typeValue(view.container.querySelector("#email") as HTMLElement, "jane@example.com");
    typeValue(view.container.querySelector("#password") as HTMLElement, "StrongPass123!");
    typeValue(view.container.querySelector("#confirm") as HTMLElement, "StrongPass123!");
    clickElement(view.container.querySelector('button[type="submit"]') as HTMLElement);

    expect(toastMock).toHaveBeenCalledWith(expect.objectContaining({ title: "Required" }));
    expect(signUpMock).not.toHaveBeenCalled();
  });

  it("shows a mismatch error when passwords differ", () => {
    const view = renderWithRouter(<Register />);
    fillBaseForm(view.container);
    typeValue(view.container.querySelector("#confirm") as HTMLElement, "Different123!");
    clickElement(view.container.querySelector('button[type="submit"]') as HTMLElement);

    expect(toastMock).toHaveBeenCalledWith(expect.objectContaining({ title: "Mismatch" }));
    expect(signUpMock).not.toHaveBeenCalled();
  });

  it("shows validator messages for weak passwords", () => {
    validatePasswordMock.mockReturnValue("Password is too weak");

    const view = renderWithRouter(<Register />);
    fillBaseForm(view.container);
    clickElement(view.container.querySelector('button[type="submit"]') as HTMLElement);

    expect(toastMock).toHaveBeenCalledWith(
      expect.objectContaining({
        title: "Weak Password",
        description: "Password is too weak",
      }),
    );
    expect(signUpMock).not.toHaveBeenCalled();
  });

  it("updates the profile name and redirects to login after successful signup", async () => {
    signUpMock.mockResolvedValue({
      data: {
        user: {
          id: "user-1",
        },
      },
      error: null,
    });

    const view = renderWithRouter(<Register />);
    fillBaseForm(view.container);
    clickElement(view.container.querySelector('button[type="submit"]') as HTMLElement);

    await vi.waitFor(() => {
      expect(navigateMock).toHaveBeenCalledWith("/login");
    });

    expect(toastMock).toHaveBeenCalledWith(expect.objectContaining({ title: "Success!" }));
    expect(
      supabaseMock.getCalls().some(
        (call) =>
          call.table === "profiles" &&
          call.operation === "update" &&
          (call.payload as { full_name?: string }).full_name === "Jane Doe",
      ),
    ).toBe(true);
  });

  it("shows an error toast when signup fails", async () => {
    signUpMock.mockResolvedValue({
      data: null,
      error: { message: "Email already exists" },
    });

    const view = renderWithRouter(<Register />);
    fillBaseForm(view.container);
    clickElement(view.container.querySelector('button[type="submit"]') as HTMLElement);

    await vi.waitFor(() => {
      expect(toastMock).toHaveBeenCalledWith(
        expect.objectContaining({
          title: "Registration Failed",
          description: "Email already exists",
        }),
      );
    });
  });
});

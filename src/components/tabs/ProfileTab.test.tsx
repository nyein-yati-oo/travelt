import { render } from "@testing-library/react";
import { vi } from "vitest";
import ProfileTab from "./ProfileTab";
import { createSupabaseMock } from "@/test/supabase-mock";

const { toastMock, supabaseMock } = vi.hoisted(() => ({
  toastMock: vi.fn(),
  supabaseMock: createSupabaseMock(),
}));

const typeValue = (element: HTMLElement, value: string) => {
  const input = element as HTMLInputElement | HTMLTextAreaElement;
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

describe("ProfileTab", () => {
  beforeEach(() => {
    vi.clearAllMocks();
    supabaseMock.resetCalls();
  });

  it("shows a loading state before profile data resolves", () => {
    supabaseMock.setQueryResolver(
      () =>
        new Promise((resolve) => {
          setTimeout(() => resolve({ data: { id: "user-1" }, error: null }), 25);
        }),
    );

    const view = render(<ProfileTab userId="user-1" />);

    expect(view.getByText(/loading profile/i)).toBeInTheDocument();
  });

  it("renders profile data and updates the user name", async () => {
    supabaseMock.setQueryResolver((query) => {
      if (query.table === "profiles" && query.operation === "select") {
        return {
          data: {
            id: "user-1",
            full_name: "Jane Doe",
            email: "jane@example.com",
          },
          error: null,
        };
      }

      if (query.table === "bookings" && query.operation === "select") {
        return { data: [], error: null };
      }

      if (query.table === "profiles" && query.operation === "update") {
        return { data: null, error: null };
      }

      return { data: null, error: null };
    });

    const view = render(<ProfileTab userId="user-1" />);

    expect(await view.findByDisplayValue("Jane Doe")).toBeInTheDocument();
    expect(view.getByDisplayValue("jane@example.com")).toBeDisabled();

    typeValue(view.getByPlaceholderText(/enter your name/i), "Jane Smith");
    clickElement(view.getByRole("button", { name: /update name/i }));

    await vi.waitFor(() => {
      expect(toastMock).toHaveBeenCalledWith(expect.objectContaining({ title: "Saved" }));
    });

    expect(
      supabaseMock.getCalls().some(
        (call) =>
          call.table === "profiles" &&
          call.operation === "update" &&
          (call.payload as { full_name?: string }).full_name === "Jane Smith",
      ),
    ).toBe(true);
  });

  it("renders an error state and retries loading", async () => {
    let attempt = 0;

    supabaseMock.setQueryResolver((query) => {
      if (query.table === "profiles" && query.operation === "select") {
        attempt += 1;
        if (attempt === 1) {
          return { data: null, error: { message: "Network down" } };
        }

        return {
          data: {
            id: "user-1",
            full_name: "Recovered User",
            email: "recover@example.com",
          },
          error: null,
        };
      }

      if (query.table === "bookings" && query.operation === "select") {
        return { data: [], error: null };
      }

      return { data: null, error: null };
    });

    const view = render(<ProfileTab userId="user-1" />);

    expect(await view.findByText(/could not load your profile/i)).toBeInTheDocument();
    expect(view.getByText("Network down")).toBeInTheDocument();

    clickElement(view.getByRole("button", { name: /retry/i }));

    expect(await view.findByDisplayValue("Recovered User")).toBeInTheDocument();
  });
});

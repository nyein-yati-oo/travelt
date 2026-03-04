import { render } from "@testing-library/react";
import { vi } from "vitest";
import AdminDashboard from "./AdminDashboard";
import { renderWithRouter } from "@/test/render-helpers";

const { navigateMock, toastMock, signOutMock, useRoleMock, supabaseMock } = vi.hoisted(() => ({
  navigateMock: vi.fn(),
  toastMock: vi.fn(),
  signOutMock: vi.fn(),
  useRoleMock: vi.fn(),
  supabaseMock: (globalThis as any).__createSupabaseMock(),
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

const dataset = {
  countries: [{ id: "country-1", name: "Myanmar", country_image_url: "/myanmar.jpg" }],
  cities: [{ id: "city-1", name: "Yangon", countries: { name: "Myanmar" }, city_image_url: "/yangon.jpg" }],
  hotels: [{ id: "hotel-1", name: "Sky Hotel", cities: { name: "Yangon" }, image_url: "/hotel.jpg", star_rating: 5, price_per_night: 150, available_rooms: 12 }],
  flights: [{ id: "flight-1", flight_code: "FL001", from_city: "Yangon", to_city: "Tokyo", airline: "AirAsia", seats_available: 18 }],
  buses: [{ id: "bus-1", bus_code: "BS001", from_city: "Yangon", to_city: "Mandalay", operator: "JJ Express", seats_available: 25 }],
  packages: [{ id: "package-1", title: "Golden Escape", package_type: "GROUP", cities: { name: "Yangon" }, min_budget: 450 }],
};

const configs = [
  { tab: "Countries", table: "countries", rowText: "Myanmar", addValue: "Thailand", editValue: "Myanmar Updated" },
  { tab: "Cities", table: "cities", rowText: "Yangon", addValue: "Osaka", editValue: "Yangon Updated" },
  { tab: "Hotels", table: "hotels", rowText: "Sky Hotel", addValue: "Ocean Hotel", editValue: "Sky Hotel Updated" },
  { tab: "Flights", table: "flights", rowText: "FL001", addValue: "FL999", editValue: "FL777" },
  { tab: "Buses", table: "buses", rowText: "BS001", addValue: "BS777", editValue: "BS999" },
  { tab: "Packages", table: "packages", rowText: "Golden Escape", addValue: "Family Saver", editValue: "Golden Escape Updated" },
] as const;

const findSaveButton = () =>
  Array.from(document.querySelectorAll("button")).find((button) => button.textContent?.includes("Save")) as HTMLElement;

const getDialogFirstInput = () => document.querySelector('[role="dialog"] input') as HTMLElement;

vi.mock("@/hooks/useRole", () => ({
  useRole: () => useRoleMock(),
}));

vi.mock("@/hooks/use-toast", () => ({
  useToast: () => ({ toast: toastMock }),
}));

vi.mock("@/lib/booking-utils", () => ({
  signOut: signOutMock,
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

describe("AdminDashboard", () => {
  beforeEach(() => {
    vi.clearAllMocks();
    supabaseMock.resetCalls();
    useRoleMock.mockReturnValue({
      user: { id: "admin-1" },
      isAdmin: true,
      loading: false,
    });

    supabaseMock.setQueryResolver((query) => {
      if (query.operation === "select") {
        return { data: dataset[query.table as keyof typeof dataset] ?? [], error: null };
      }

      return { data: query.payload ?? null, error: null };
    });
  });

  const openTab = async (view: ReturnType<typeof render>, tab: string, rowText: string) => {
    if (tab !== "Countries") {
      clickElement(view.getByRole("tab", { name: new RegExp(tab, "i") }));
    }

    expect(await view.findByText(rowText)).toBeInTheDocument();
  };

  it("renders admin data tabs and their table rows", async () => {
    const view = renderWithRouter(<AdminDashboard />);

    expect(await view.findByText("Myanmar")).toBeInTheDocument();

    clickElement(view.getByRole("tab", { name: /cities/i }));
    expect(await view.findByText("Yangon")).toBeInTheDocument();

    clickElement(view.getByRole("tab", { name: /hotels/i }));
    expect(await view.findByText("Sky Hotel")).toBeInTheDocument();

    clickElement(view.getByRole("tab", { name: /flights/i }));
    expect(await view.findByText("FL001")).toBeInTheDocument();

    clickElement(view.getByRole("tab", { name: /buses/i }));
    expect(await view.findByText("BS001")).toBeInTheDocument();

    clickElement(view.getByRole("tab", { name: /packages/i }));
    expect(await view.findByText("Golden Escape")).toBeInTheDocument();
  });

  it.each(configs)("supports basic CRUD flows for $tab", async ({ tab, table, rowText, addValue, editValue }) => {
    const view = renderWithRouter(<AdminDashboard />);
    await openTab(view, tab, rowText);

    clickElement(view.getByRole("button", { name: /add/i }));
    typeValue(getDialogFirstInput(), addValue);
    clickElement(findSaveButton());

    await vi.waitFor(() => {
      expect(supabaseMock.getCalls().some((call) => call.table === table && call.operation === "insert")).toBe(true);
    });

    const row = view.getByText(rowText).closest("tr") as HTMLTableRowElement;
    const rowButtons = row.querySelectorAll("button");

    clickElement(rowButtons[0] as HTMLElement);
    typeValue(getDialogFirstInput(), editValue);
    clickElement(findSaveButton());

    await vi.waitFor(() => {
      expect(supabaseMock.getCalls().some((call) => call.table === table && call.operation === "update")).toBe(true);
    });

    clickElement(rowButtons[1] as HTMLElement);

    await vi.waitFor(() => {
      expect(supabaseMock.getCalls().some((call) => call.table === table && call.operation === "delete")).toBe(true);
    });
  });

  it("shows an error toast when saving fails", async () => {
    supabaseMock.setQueryResolver((query) => {
      if (query.operation === "select") {
        return { data: dataset[query.table as keyof typeof dataset] ?? [], error: null };
      }

      if (query.table === "countries" && query.operation === "insert") {
        return { data: null, error: { message: "Save failed" } };
      }

      return { data: query.payload ?? null, error: null };
    });

    const view = renderWithRouter(<AdminDashboard />);
    expect(await view.findByText("Myanmar")).toBeInTheDocument();

    clickElement(view.getByRole("button", { name: /add/i }));
    typeValue(getDialogFirstInput(), "Broken Country");
    clickElement(findSaveButton());

    await vi.waitFor(() => {
      expect(toastMock).toHaveBeenCalledWith(
        expect.objectContaining({ title: "Error", description: "Save failed" }),
      );
    });
  });
});

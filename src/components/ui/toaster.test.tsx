import { render } from "@testing-library/react";
import { Toaster } from "./toaster";

vi.mock("@/hooks/use-toast", () => ({
  useToast: () => ({
    toasts: [
      {
        id: "toast-1",
        title: "Saved",
        description: "Profile updated successfully.",
        open: true,
      },
    ],
  }),
}));

describe("Toaster", () => {
  it("renders toast notifications from the toast store", () => {
    const view = render(<Toaster />);

    expect(view.getByText("Saved")).toBeInTheDocument();
    expect(view.getByText("Profile updated successfully.")).toBeInTheDocument();
  });
});

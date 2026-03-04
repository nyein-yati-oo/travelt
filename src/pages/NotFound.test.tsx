import { renderWithRouter } from "@/test/render-helpers";
import NotFound from "./NotFound";

describe("NotFound", () => {
  it("renders the 404 page and logs the missing route", () => {
    const errorSpy = vi.spyOn(console, "error").mockImplementation(() => {});

    const view = renderWithRouter(<NotFound />, { route: "/missing-page" });

    expect(view.getByText("404")).toBeInTheDocument();
    expect(view.getByRole("link", { name: /return to home/i })).toHaveAttribute("href", "/");
    expect(errorSpy).toHaveBeenCalledWith(
      "404 Error: User attempted to access non-existent route:",
      "/missing-page",
    );

    errorSpy.mockRestore();
  });
});

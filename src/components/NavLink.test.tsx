import { NavLink } from "./NavLink";
import { renderWithRouter } from "@/test/render-helpers";

describe("NavLink", () => {
  it("applies the active class when the route matches", () => {
    const view = renderWithRouter(
      <NavLink to="/" className="base-link" activeClassName="is-active">
        Dashboard
      </NavLink>,
    );

    const link = view.getByRole("link", { name: /dashboard/i });
    expect(link).toHaveClass("base-link");
    expect(link).toHaveClass("is-active");
  });
});

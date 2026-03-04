import { render } from "@testing-library/react";
import { Button } from "./button";

describe("Button", () => {
  it("renders variants and handles clicks", () => {
    const onClick = vi.fn();
    const view = render(
      <Button variant="destructive" size="sm" onClick={onClick}>
        Delete
      </Button>,
    );

    const button = view.getByRole("button", { name: /delete/i });
    button.dispatchEvent(new MouseEvent("click", { bubbles: true }));

    expect(button).toHaveClass("bg-destructive");
    expect(button).toHaveClass("h-9");
    expect(onClick).toHaveBeenCalled();
  });
});

import { render } from "@testing-library/react";
import { Input } from "./input";

describe("Input", () => {
  it("renders a disabled input with the current value", () => {
    const view = render(<Input value="Jane Doe" disabled />);
    const input = view.getByDisplayValue("Jane Doe");

    expect(input).toBeDisabled();
    expect(input).toHaveAttribute("value", "Jane Doe");
  });
});

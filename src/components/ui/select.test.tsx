import { render } from "@testing-library/react";
import { useState } from "react";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "./select";

const clickElement = (element: HTMLElement) => {
  element.dispatchEvent(new PointerEvent("pointerdown", { bubbles: true }));
  element.dispatchEvent(new MouseEvent("click", { bubbles: true }));
};

const SelectHarness = () => {
  const [value, setValue] = useState("country-1");

  return (
    <Select value={value} onValueChange={setValue}>
      <SelectTrigger>
        <SelectValue placeholder="Choose country" />
      </SelectTrigger>
      <SelectContent>
        <SelectItem value="country-1">Myanmar</SelectItem>
        <SelectItem value="country-2">Japan</SelectItem>
      </SelectContent>
    </Select>
  );
};

describe("Select", () => {
  it("opens the dropdown and updates the selected value", async () => {
    const view = render(<SelectHarness />);

    const trigger = view.getByRole("combobox");
    expect(trigger).toHaveTextContent("Myanmar");

    clickElement(trigger);
    const option = await view.findByText("Japan");
    clickElement(option);

    expect(trigger).toHaveTextContent("Japan");
  });
});

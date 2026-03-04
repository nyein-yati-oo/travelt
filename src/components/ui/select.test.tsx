import { render } from "@testing-library/react";
import { useState } from "react";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "./select";
import { clickElement } from "@/test/dom-helpers";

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

    clickElement(trigger, { pointerDown: true });
    const option = await view.findByText("Japan");
    clickElement(option, { pointerDown: true });

    expect(trigger).toHaveTextContent("Japan");
  });
});

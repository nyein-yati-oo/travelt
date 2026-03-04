import { render } from "@testing-library/react";
import { Dialog, DialogContent, DialogDescription, DialogTitle } from "./dialog";

describe("Dialog", () => {
  it("renders dialog content when open", () => {
    const view = render(
      <Dialog open>
        <DialogContent>
          <DialogTitle>Edit item</DialogTitle>
          <DialogDescription>Dialog body</DialogDescription>
        </DialogContent>
      </Dialog>,
    );

    expect(view.getByRole("dialog")).toBeInTheDocument();
    expect(view.getByText("Edit item")).toBeInTheDocument();
    expect(view.getByText("Dialog body")).toBeInTheDocument();
    expect(view.getByRole("button", { name: /close/i })).toBeInTheDocument();
  });
});

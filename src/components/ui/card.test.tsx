import { render } from "@testing-library/react";
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "./card";

describe("Card", () => {
  it("renders card content blocks", () => {
    const view = render(
      <Card>
        <CardHeader>
          <CardTitle>Profile</CardTitle>
          <CardDescription>User details</CardDescription>
        </CardHeader>
        <CardContent>Content area</CardContent>
      </Card>,
    );

    expect(view.getByText("Profile")).toBeInTheDocument();
    expect(view.getByText("User details")).toBeInTheDocument();
    expect(view.getByText("Content area")).toBeInTheDocument();
  });
});

export const typeValue = (element: HTMLElement, value: string) => {
  const input = element as HTMLInputElement | HTMLTextAreaElement;
  input.value = value;
  input.dispatchEvent(new Event("input", { bubbles: true }));
  input.dispatchEvent(new Event("change", { bubbles: true }));
};

export const clickElement = (
  element: HTMLElement,
  options: { pointerDown?: boolean } = {},
) => {
  if (options.pointerDown) {
    element.dispatchEvent(new PointerEvent("pointerdown", { bubbles: true }));
  }

  element.dispatchEvent(new MouseEvent("click", { bubbles: true }));
};

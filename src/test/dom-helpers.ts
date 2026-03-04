const getValueSetter = (element: HTMLElement) => {
  if (element instanceof HTMLTextAreaElement) {
    return Object.getOwnPropertyDescriptor(HTMLTextAreaElement.prototype, "value")?.set;
  }

  return Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, "value")?.set;
};

export const typeValue = (element: HTMLElement, value: string) => {
  if (!element) {
    throw new Error("typeValue expected an element but received null");
  }

  const setValue = getValueSetter(element);
  setValue?.call(element, value);
  element.dispatchEvent(new Event("input", { bubbles: true }));
  element.dispatchEvent(new Event("change", { bubbles: true }));
};

export const clickElement = (
  element: HTMLElement,
  options: { pointerDown?: boolean } = {},
) => {
  if (!element) {
    throw new Error("clickElement expected an element but received null");
  }

  if (options.pointerDown) {
    element.dispatchEvent(new PointerEvent("pointerdown", { bubbles: true }));
  }

  element.dispatchEvent(new MouseEvent("mousedown", { bubbles: true }));
  element.dispatchEvent(new MouseEvent("mouseup", { bubbles: true }));
  element.dispatchEvent(new MouseEvent("click", { bubbles: true }));
};

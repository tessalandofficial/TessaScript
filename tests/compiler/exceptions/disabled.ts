export function test(): void {
  try {
    throw new Error("x");
  } catch (e) {
    // nop
  }
}


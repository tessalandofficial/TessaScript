function thrower(): void { throw new Error("x"); }

export function narrowing(): i32 {
  let s: string | null = "a";
  try { s = null; thrower(); s = "b"; } catch (e) { return s.length; } // may be null
  return 0;
}

export function notAnError(): void {
  throw "message";
}

export function nullable(): void {
  let e: Error | null = null;
  throw e;
}


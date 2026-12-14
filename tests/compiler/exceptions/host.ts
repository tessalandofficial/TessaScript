// Exceptions leaving the module: the host can catch them and keep calling in.
// Exported functions restore the shadow stack pointer before an exception
// leaves them, as the throw skips the epilogues popping shadow stack frames.

export function fail(n: i32): i32 {
  const tag = "n=" + n.toString(); // managed local: a shadow stack frame
  throw new Error(tag);
}

export function failNested(n: i32): i32 {
  let s = "nested";
  return fail(n) + s.length;
}

export function hasMessage(error: Error, n: i32): bool {
  return error.message == "n=" + n.toString();
}

export function ok(): i32 {
  let s = "a" + (1).toString();
  return s.length;
}

// Throws skip the epilogues popping shadow stack frames: handlers must restore
// the stack pointer, then root the caught error.

function churn(n: i32 = 20000): void {
  for (let i = 0; i < n; i++) { let s = "zzzzzzzz" + i.toString(); }
}
// #5: shadow stack pointer restored after catch
function risky(n: i32): i32 {
  const tag = "n=" + n.toString();         // managed local -> shadow-stack frame
  if (n % 2 == 0) throw new Error(tag);
  return tag.length;
}
export function test_many_catches(): void {
  let caught = 0;
  for (let i = 0; i < 20000; i++) {
    try { risky(i); } catch (e) { caught++; }
  }
  assert(caught == 10000);
}

// #6: caught error object is rooted inside the catch body
function boom(): void { throw new Error("boom-" + (7).toString()); }
export function test_caught_error_rooted(): void {
  let ok = false;
  try { boom(); }
  catch (e) {
    churn(50000); __collect();
    ok = e.message == "boom-7";
  }
  assert(ok);
}

test_many_catches();
test_caught_error_rooted();

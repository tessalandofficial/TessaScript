// Without --fuel, nothing is instrumented and no import is needed.
export function sum(n: i32): i32 {
  let total = 0;
  for (let i = 0; i < n; i++) total += i;
  return total;
}
assert(sum(100) == 4950);

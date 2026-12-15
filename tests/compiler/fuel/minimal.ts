// Scripts compiled with --fuel can be stopped by the host (see minimal.js).
// Without exception handling, stopping traps. The minimal runtime has no shadow stack.

@external("env", "dispatch") declare function dispatch(): void;

let counter = 0;
export function spin(): void { while (true) counter++; }

function fib(n: i32): i32 { return n < 2 ? n : fib(n - 1) + fib(n - 2); }
export function slowFib(): i32 { return fib(45); } // recursion, no loops

export function sortForever(): void {
  const arr: i32[] = [3, 1, 2];
  arr.sort((a: i32, b: i32): i32 => { while (true) {} }); // called by library code
}

export function closureLoop(): void {
  let n = 0;
  const inc = (): void => { n++; };
  while (true) inc();
}

export function holding(n: i32): void {
  let s = "held-" + n.toString(); // managed local: a shadow stack frame
  while (true) { if (s.length == 0) break; }
}

export function outer(): i32 {
  let s = "outer" + (1).toString();
  dispatch(); // the host calls `holding`, which gets stopped
  return s.length;
}

export function sum(n: i32): i32 {
  let total = 0;
  for (let i = 0; i < n; i++) total += i;
  return total;
}

assert(sum(100) == 4950); // top-level code consumes fuel, too

// Scoping semantics of closures. Must match JavaScript.

// #7: same-named captured variables in sibling blocks get separate slots
export function test_sibling_blocks(): void {
  const fns: Array<() => i32> = [];
  { let v = 3; fns.push((): i32 => v); }
  { let v = 4; fns.push((): i32 => v); }
  assert(fns[0]() == 3 && fns[1]() == 4);
}
export function test_sibling_blocks_different_types(): void {
  const a: Array<() => f64> = [];
  { let v: i32 = 5; a.push((): f64 => <f64>v); }
  { let v: f64 = 0.25; a.push((): f64 => v); }
  assert(a[0]() + a[1]() == 5.25);
}

// #8: per-iteration bindings
export function test_for_header_binding(): void {
  const fns: Array<() => i32> = [];
  for (let i = 0; i < 3; i++) fns.push((): i32 => i);
  assert(fns[0]() == 0 && fns[1]() == 1 && fns[2]() == 2);
}
export function test_loop_body_binding(): void {
  const fns: Array<() => i32> = [];
  for (let i = 0; i < 3; i++) { const id = i; fns.push((): i32 => id); }
  assert(fns[0]() == 0 && fns[1]() == 1 && fns[2]() == 2);
}
export function test_while_body_binding(): void {
  const fns: Array<() => i32> = [];
  let i = 0;
  while (i < 3) { const id = i; fns.push((): i32 => id); i++; }
  assert(fns[0]() == 0 && fns[1]() == 1 && fns[2]() == 2);
}
export function test_for_header_mutation_visible_in_body(): void {
  // a closure created in the body sees that iteration's binding, including writes made in the body
  const fns: Array<() => i32> = [];
  for (let i = 0; i < 3; i++) { fns.push((): i32 => i); i += 10; }
  assert(fns.length == 1 && fns[0]() == 10);
}

test_sibling_blocks();
test_sibling_blocks_different_types();
test_for_header_binding();
test_loop_body_binding();
test_while_body_binding();
test_for_header_mutation_visible_in_body();

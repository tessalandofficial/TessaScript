// TessaScript: runtime representation of closure environments.
//
// Environment layout written by the compiler (P = sizeof<usize>()):
//
//   [0]       parent environment (managed, may be null)
//   [P]       u32 mask: bit i set => the slot at offset 2P + i*P holds a managed reference
//   [2P ...]  captured slots
//
// Instances are allocated by compiler-generated code only.

@final export abstract class ClosureEnv {

  // RT integration

  @unsafe private __visit(cookie: u32): void {
    let ptr = changetype<usize>(this);
    __visit(load<usize>(ptr), cookie); // parent (null is a nop)
    let mask = load<u32>(ptr, sizeof<usize>());
    let base = ptr + (sizeof<usize>() << 1);
    while (mask) {
      let i = <usize>ctz(mask);
      __visit(load<usize>(base + (i << alignof<usize>())), cookie);
      mask &= mask - 1;
    }
  }
}

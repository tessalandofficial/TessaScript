// Closures with `--runtime minimal`. This runtime has no shadow stack: it only
// collects from the host, while no Wasm function is running. Environments must
// survive collections while reachable through closures, and be freed afterwards.

const holders = new Array<() => string>();

export function setup(n: i32): void {
  let start = holders.length;
  for (let i = start; i < start + n; i++) {
    let label = "item-" + i.toString(); // only referenced by the environment
    holders.push((): string => label);
  }
}

export function check(n: i32): bool {
  if (holders.length != n) return false;
  for (let i = 0; i < n; i++) {
    if (holders[i]() != "item-" + i.toString()) return false;
  }
  return true;
}

// Creates garbage closures, environments and parent chains
export function churnClosures(n: i32): i32 {
  let sum = 0;
  for (let i = 0; i < n; i++) {
    let s = "x" + i.toString();
    const outer = (): () => i32 => {
      let t = s + "!";
      return (): i32 => s.length + t.length;
    };
    sum += outer()();
  }
  return sum;
}

setup(1);
assert(check(1));

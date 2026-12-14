// Closures and the incremental GC: environments are managed objects, traced and rooted.
// Collections happen while functions are running, which `--runtime minimal` does not
// support for any object (see closures/minimal.ts for that runtime).

function churn(n: i32 = 20000): void {
  for (let i = 0; i < n; i++) { let s = "zzzzzzzz" + i.toString(); }
}

class Signal {
  listeners: Array<(n: i32) => void> = [];
  connect(fn: (n: i32) => void): void { this.listeners.push(fn); }
  fire(n: i32): void { for (let i = 0; i < this.listeners.length; i++) this.listeners[i](n); }
}

// #1 #2: closure with captures stored in an array, then GC
const touched = new Signal();
function registerCounter(): () => i32 {
  let hits = 0;
  touched.connect((n: i32): void => { hits += n; });
  return (): i32 => hits;
}
export function test_listener_survives_gc(): void {
  const getHits = registerCounter();
  __collect(); churn(); __collect();
  touched.fire(1); touched.fire(2);
  churn(); __collect();
  touched.fire(3);
  assert(getHits() == 6);
}

// #2: captured managed value (string) is traced through the environment
let savedLabel: (() => string) | null = null;
export function test_captured_string_traced(): void {
  let label = "part-" + (42).toString();   // only reference lives in the env
  savedLabel = (): string => label;
  __collect(); churn(); __collect();
  assert(savedLabel!() == "part-42");
}

// #3: closure object stored in a function-typed global is visited
let savedFn: (() => i32) | null = null;
export function test_global_closure_visited(): void {
  let secret = 1234;
  savedFn = (): i32 => secret;
  __collect(); churn(); __collect();
  assert(savedFn!() == 1234);
}

// #4: environment stays rooted while its owning function is still running
let savedRoot: (() => i32) | null = null;
export function test_env_rooted_during_owner(): void {
  let hits = 7;
  churn(50000); __collect();               // GC while only $env points at the env
  hits = hits + 1;
  savedRoot = (): i32 => hits;
  churn(); __collect();
  assert(savedRoot!() == 8);
}

// #2: captured `this` keeps the object alive
class Npc {
  health: i32 = 100;
  onHit: Signal = new Signal();
  constructor() { this.onHit.connect((dmg: i32): void => { this.health -= dmg; }); }
}
let npcSignal: Signal | null = null;
let npcHealth: (() => i32) | null = null;
function spawnNpc(): void {
  const npc = new Npc();
  npcSignal = npc.onHit;                   // after return, only closure envs reference `npc`
  npcHealth = (): i32 => npc.health;
}
export function test_this_capture_traced(): void {
  spawnNpc();
  __collect(); churn(); __collect();
  npcSignal!.fire(30);
  __collect();
  npcSignal!.fire(15);
  assert(npcHealth!() == 55);
}

// #2: nested closures walk the parent chain; parents must be traced
let nested: (() => i32) | null = null;
function outer(): void {
  let a = 1;
  const mid = (): (() => i32) => {
    let b = 20;
    return (): i32 => a + b + 300;
  };
  nested = mid();
}
export function test_nested_parent_chain_traced(): void {
  outer();
  __collect(); churn(); __collect();
  assert(nested!() == 321);
}

test_listener_survives_gc();
test_captured_string_traced();
test_global_closure_visited();
test_env_rooted_during_owner();
test_this_capture_traced();
test_nested_parent_chain_traced();

// Host-driven collections, as with `--runtime minimal` (see closures/gc.js)
const holders = new Array<() => string>();
export function setup(n: i32): void {
  let start = holders.length;
  for (let i = start; i < start + n; i++) {
    let label = "item-" + i.toString();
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

// try/catch/finally semantics. Must match JavaScript.

function churn(n: i32 = 20000): void {
  for (let i = 0; i < n; i++) { let s = "zzzzzzzz" + i.toString(); }
}

let log = "";

class MyError extends Error {
  constructor(message: string, public code: i32) { super(message); }
}

function thrower(msg: string): i32 { throw new Error(msg); }

// basic catch, message, subclass
export function test_catch_basic(): void {
  let m = "";
  try { thrower("x" + (1).toString()); m = "no"; } catch (e) { m = e.message; }
  assert(m == "x1");
  let code = 0;
  try { throw new MyError("my", 42); } catch (e) { code = (<MyError>e).code; assert(e instanceof MyError); }
  assert(code == 42);
}

// finally runs on normal completion, catch and return
function retFinally(): i32 {
  try { log += "t"; return 1; } finally { log += "f"; }
}
function retOverride(): i32 {
  try { return 1; } finally { return 2; }
}
function retFromCatch(): string {
  try { thrower("a"); return "no"; } catch (e) { return "c:" + e.message; } finally { log += "F"; churn(); __collect(); }
}
export function test_finally_return(): void {
  log = "";
  assert(retFinally() == 1);
  assert(log == "tf");
  assert(retOverride() == 2);
  log = "";
  assert(retFromCatch() == "c:a"); // managed pending return value survives GC in finally
  assert(log == "F");
}

// finally runs when the exception is not caught here, then propagates
function inner(): void {
  try { log += "i"; thrower("deep"); log += "X"; } finally { log += "f"; }
}
export function test_finally_uncaught(): void {
  log = "";
  let msg = "";
  try { inner(); } catch (e) { msg = e.message; }
  assert(msg == "deep");
  assert(log == "if");
}

// break and continue through finally
export function test_finally_break_continue(): void {
  log = "";
  let n = 0;
  for (let i = 0; i < 5; i++) {
    try {
      if (i == 1) continue;
      if (i == 3) break;
      n += 10;
    } finally {
      log += i.toString();
    }
  }
  assert(n == 20);
  assert(log == "0123");
  // break inside a loop nested in try does not trigger the finally dispatch
  log = "";
  try {
    for (let j = 0; j < 3; j++) { if (j == 1) break; log += "j"; }
    log += "a";
  } finally { log += "f"; }
  assert(log == "jaf");
}

// nested finally: return passes through both, in order
function nested(): i32 {
  try {
    try { return 7; } finally { log += "1"; }
  } finally { log += "2"; }
}
// break out of nested try/finally in a loop
function nestedBreak(): i32 {
  let k = 0;
  while (true) {
    try {
      try { k++; break; } finally { log += "a"; }
    } finally { log += "b"; }
  }
  return k;
}
export function test_nested_finally(): void {
  log = "";
  assert(nested() == 7);
  assert(log == "12");
  log = "";
  assert(nestedBreak() == 1);
  assert(log == "ab");
}

// rethrow from catch and throw from finally
export function test_rethrow(): void {
  let m = "";
  try {
    try { thrower("one"); } catch (e) { throw new Error(e.message + "+two"); }
  } catch (e) { m = e.message; }
  assert(m == "one+two");
  m = "";
  try {
    try { thrower("lost"); } finally { throw new Error("finally wins"); }
  } catch (e) { m = e.message; }
  assert(m == "finally wins");
}

// switch inside try/finally: break targets the switch
export function test_switch_in_try(): void {
  log = "";
  for (let i = 0; i < 2; i++) {
    try {
      switch (i) {
        case 0: log += "z"; break;
        default: log += "d"; continue;
      }
      log += "after";
    } finally { log += "f"; }
  }
  assert(log == "zafterfdf");
}

// closures capturing the catch variable, one environment per catch
let handlers: Array<() => string> = [];
export function test_capture_catch_var(): void {
  handlers = [];
  for (let i = 0; i < 3; i++) {
    try { thrower("e" + i.toString()); }
    catch (e) { handlers.push((): string => e.message); }
  }
  churn(); __collect();
  assert(handlers[0]() == "e0");
  assert(handlers[1]() == "e1");
  assert(handlers[2]() == "e2");
}

// closure created in try and finally, capturing outer variables
export function test_closures_in_try(): void {
  let counter = 0;
  let inc = (): void => { counter++; };
  try { inc(); thrower("x"); } catch (e) { inc(); } finally { inc(); }
  assert(counter == 3);
}

// many uncaught-in-function, caught-outside cycles with finally (shadow stack restore in finally paths)
function withFinally(n: i32): i32 {
  let s = "v" + n.toString();
  try { if (n & 1) thrower(s); return s.length; } finally { let t = s + "!"; }
}
export function test_many_finally_cycles(): void {
  let caught = 0;
  for (let i = 0; i < 100000; i++) {
    try { withFinally(i); } catch (e) { caught++; }
  }
  assert(caught == 50000);
}

// variable state after try/catch
export function test_flow_after(): void {
  let x: i32;
  try { x = 1; } catch (e) { x = 2; }
  assert(x == 1);
  let s: string | null = null;
  try { s = "a"; thrower("q"); } catch (e) { s = "b"; }
  assert(s == "b");
}

// try in a constructor and a method using `this`
class Holder {
  value: i32 = 0;
  constructor() {
    try { thrower("c"); } catch (e) { this.value = 5; }
  }
  run(): i32 {
    try { return this.value; } finally { this.value++; }
  }
}
export function test_this(): void {
  let h = new Holder();
  assert(h.value == 5);
  assert(h.run() == 5);
  assert(h.value == 6);
}

// void function returning a void call inside try/finally
function voidRet(): void {
  try { return churn(1); } finally { log += "v"; }
}
export function test_void_return(): void {
  log = "";
  voidRet();
  assert(log == "v");
}

test_catch_basic();
test_finally_return();
test_finally_uncaught();
test_finally_break_continue();
test_nested_finally();
test_rethrow();
test_switch_in_try();
test_capture_catch_var();
test_closures_in_try();
test_many_finally_cycles();
test_flow_after();
test_this();
test_void_return();

TessaScript
===========

TessaScript is a fork of [AssemblyScript](https://github.com/AssemblyScript/assemblyscript)
that adds three opt-in features:

| Flag | Feature |
|---|---|
| `--enable closures` | Function expressions can capture variables (and `this`) of enclosing functions |
| `--enable exception-handling` | `throw`, `try`, `catch` and `finally` work like in JavaScript |
| `--fuel` | The host can stop scripts that run too long, such as infinite loops |

With none of these flags the compiler produces the same output as upstream AssemblyScript.
Its whole test suite passes unchanged.

The closure work uses [btc-vision/assemblyscript](https://github.com/btc-vision/assemblyscript)
as a guide but is a new implementation. Closure environments are managed by the
garbage collector, and captured variables are identified by their declaration,
not by their name. Loops get a new binding per iteration, and the shadow stack
is restored after exceptions.

Closures
--------

```ts
function makeCounter(): () => i32 {
  let count = 0;
  return (): i32 => ++count;
}
```

* Captured variables live in a heap-allocated environment, so a closure and its
  enclosing function share the binding, like in JavaScript.
* Each block declaring a captured `let`/`const` gets its own environment each
  time it is entered. So does each loop iteration, including `for (let ...)`
  header bindings, which are copied before each increment. Closures created in
  a loop see that iteration's values.
* Shadowing works: same-named variables in different blocks are different bindings.
* Arrow functions capture `this`. Nested functions can call themselves.
* Environments are `ClosureEnv` objects (`std/assembly/closure.ts`) that the GC
  traces: the parent environment and every captured managed value. Stores have
  write barriers, environments are rooted while their function runs, and
  closures held in globals are visited.

Limitations:

* At most 32 captured managed values (strings, objects, functions) per scope.
* An arrow function in a class field initializer cannot use `this`. Assign it
  in the constructor instead. Upstream reports the same error.
* Captured nullable variables are not narrowed by `if (x != null)` checks
  inside the closure. Use `x!`.

Exception handling
------------------

```ts
try {
  risky();
} catch (e) {          // e: Error
  log(e.message);
} finally {
  cleanup();
}
```

* Only `Error` and its subclasses can be thrown. The catch variable is typed `Error`.
* `return`, `break` and `continue` inside `try` or `catch` run the `finally`
  block first. A `return` inside `finally` overrides them, as in JavaScript.
* Exceptions thrown by the standard library (for example the `RangeError` of an
  out-of-bounds array access) can be caught.
* `abort()`, failed `assert()`s and other runtime aborts remain fatal and cannot
  be caught, as in upstream. (btc-vision turned `abort()` into a throw; TessaScript
  does not.)
* WebAssembly `throw` skips the function epilogues that pop shadow stack frames.
  Every handler restores the stack pointer, and exported functions do the same
  before an exception leaves them. So the host can catch exceptions and keep
  calling into the module.
* Uses the WebAssembly exception handling proposal (`try`/`catch`/`rethrow`).
  Browsers and Node.js support it.

Time limits (`--fuel`)
---------------------

WebAssembly cannot be interrupted from outside, so a `while (true) {}` in a
script would freeze the engine. With `--fuel`, scripts consume fuel as they run,
and the module asks the host for more when it runs out, by calling the import
`env.refuel(): i32`. The host returns more fuel to let the script continue, or
0 to stop it. This is the same model as Luau's interrupt callback.

Enforcing a time limit per call:

```js
const SLICE = 10000;     // fuel handed out at once: about 10,000 loop iterations
let deadline = Infinity; // top-level code runs during instantiation and needs fuel, too

const { instance } = await WebAssembly.instantiate(bytes, {
  env: {
    refuel() { return performance.now() < deadline ? SLICE : 0; },
  },
});
const exports = instance.exports;

function callScript(fn, ...args) {
  deadline = performance.now() + 5; // 5 ms
  try {
    return fn(...args);
  } catch (e) {
    if (e instanceof WebAssembly.Exception && e.is(exports.__timeout_tag)) {
      console.warn("script stopped: took too long");
    } else throw e;
  }
}
```

* Loops consume fuel per iteration, and calls consume fuel only if the called
  function can recurse. Other code always finishes on its own.
* A stopped script cannot catch the stop: `catch` clauses don't see it and
  `finally` clauses don't run, so the script can't keep itself alive.
* The module keeps working after a stop. Other exports, closures and event
  handlers can be called as before.
* With `--enable exception-handling`, stopping throws an exception with the tag
  exported as `__timeout_tag` (with `--exportRuntime`). Without it, stopping
  traps (`RuntimeError: unreachable`). The host knows which call it stopped,
  because its `refuel` returned 0.
* Library code (the standard library and the runtime) is not instrumented, so a
  script is never stopped in the middle of, say, a garbage collection. A single
  library call cannot be interrupted, though. For example, sorting a huge array
  with the default comparator runs to completion. A comparator written by the
  script can be interrupted.
* Fuel left over at the end of a call carries over to the next. That's at most
  one slice, so keep slices small.

Measured cost at `-O3`: 0–20% for loops, about 3% for code calling small
helpers or closures, and up to 80% for deeply recursive code such as a naive
Fibonacci. The `refuel` import is called once per slice.

Integrating with an engine
--------------------------

1. **Call closures through a compiled trampoline, never through their table
   entry.** The environment is passed through the internal global
   `~lib/__closure_env`, which only compiled indirect calls set. Export one
   trampoline per callback signature:

   ```ts
   export function __cb_void(fn: usize): void { changetype<() => void>(fn)(); }
   export function __cb_void_i32(fn: usize, a: i32): void { changetype<(a: i32) => void>(fn)(a); }
   ```

2. **Pin what the engine holds between calls.** If the host keeps a pointer to a
   closure or other object across calls, `__pin` it and `__unpin` it when done.
   The GC cannot see pointers held by the host.

3. **Build with `--exportRuntime`** so that `__pin`, `__unpin`, `__new` and
   `__collect` are available to the host. With exception handling enabled, this
   also exports the tag of thrown errors as `__error_tag`:

   ```js
   try {
     exports.update();
   } catch (e) {
     if (e instanceof WebAssembly.Exception && e.is(exports.__error_tag)) {
       const errorPtr = e.getArg(exports.__error_tag, 0); // pointer to the Error
     } else throw e;
   }
   ```

4. **With `--runtime minimal`, collect only from the host**, while no Wasm
   function is running. That runtime has no shadow stack, so it cannot see
   references held in locals. This applies to all objects, not only closures.
   The default incremental runtime has no such restriction.

5. **Exceptions need engine support** for the WebAssembly exception handling
   proposal. Check this before relying on them in an embedded runtime.

6. **Compile scripts with `--fuel`** and provide `env.refuel` (see above), so
   that a script with an endless loop can't freeze the engine.

Where the changes are
---------------------

The changes are kept small and localized so that upstream changes merge cleanly:

| File | Contents |
|---|---|
| `src/closures.ts` | Capture analysis, environments, closure creation and calls |
| `src/exceptions.ts` | `throw`, `try`/`catch`/`finally`, stack pointer restoration |
| `src/fuel.ts` | Fuel checks in loops and recursive functions, stopping scripts |
| `std/assembly/closure.ts` | `ClosureEnv`, the GC-traced environment class |
| `src/compiler.ts`, `flow.ts`, `program.ts`, `resolver.ts`, `builtins.ts` | Small hooks, each marked with a `TessaScript` comment |
| `std/assembly/shared/feature.ts`, `src/common.ts`, `src/index-wasm.ts`, `cli/options.json`, `std/assembly/index.d.ts` | Feature flag `closures` and constant `ASC_FEATURE_CLOSURES` |
| `cli/options.json`, `cli/index.js`, `cli/index.d.ts`, `src/index-wasm.ts` | Option `--fuel` |
| `tests/compiler/closures/`, `tests/compiler/exceptions/`, `tests/compiler/fuel/` | Tests |

Run the tests:

```sh
npm run build
npm run test:compiler -- closures/scope closures/gc closures/minimal closures/semantics closures/basic closures/class closures/complex closures/stress exceptions/semantics exceptions/shadow-stack exceptions/host exceptions/errors exceptions/disabled exceptions/basic fuel/exceptions fuel/trap fuel/minimal fuel/disabled
```

`closures/basic`, `class`, `complex`, `stress` and `exceptions/basic` are
ported from btc-vision's tests.

Keeping up with upstream
------------------------

`main` mirrors upstream AssemblyScript and gets no TessaScript changes. The
TessaScript branch holds the changes on top of it. To take in new upstream
changes:

```sh
git remote add upstream https://github.com/AssemblyScript/assemblyscript.git   # once
git fetch upstream
git checkout main && git merge --ff-only upstream/main && git push origin main
git checkout <tessascript-branch> && git merge main
npm install && npm run build
npm run test:compiler -- --parallel      # fixtures of upstream tests must not change
```

Use merges rather than rebases, so the branch history stays stable for everyone
using it. Conflicts usually show up only at the `TessaScript` hooks. Watch for
upstream changes to:

* `Compiler#compileFunctionBody`, `compileStatements`, `compileForStatement`,
  `compileSwitchStatement`, `compileVariableStatement`, `compileFunctionExpression`,
  `makeCallIndirect` and `ensureVarargsStub`, which call into `src/closures.ts`.
* `Compiler#compileReturnStatement`, `compileBreakStatement`,
  `compileContinueStatement`, `compileThrowStatement` and `compileTryStatement`,
  which call into `src/exceptions.ts`.
* `Compiler#compileFunction`, `compileFile` and `compile`, which call into
  `src/fuel.ts` after a function is compiled and at the end.
* `Flow#fork`, which copies `envScope` and `finallyContext`.
* `Feature` in `std/assembly/shared/feature.ts`. `Closures` takes the next free
  bit. If upstream claims that bit for a new feature, move `Closures` to the
  bit after it.

If a fixture changes after a merge, check whether the upstream change explains
it. Then regenerate with `npm run test:compiler -- <test> --create`.

TessaScript
===========

TessaScript is a fork of [AssemblyScript](https://github.com/AssemblyScript/assemblyscript)
that adds two opt-in features:

| Flag | Feature |
|---|---|
| `--enable closures` | Function expressions can capture variables (and `this`) of enclosing functions |
| `--enable exception-handling` | `throw`, `try`, `catch` and `finally` work like in JavaScript |

With neither flag the compiler produces the same output as upstream AssemblyScript.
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

Where the changes are
---------------------

The changes are kept small and localized so that upstream changes merge cleanly:

| File | Contents |
|---|---|
| `src/closures.ts` | Capture analysis, environments, closure creation and calls |
| `src/exceptions.ts` | `throw`, `try`/`catch`/`finally`, stack pointer restoration |
| `std/assembly/closure.ts` | `ClosureEnv`, the GC-traced environment class |
| `src/compiler.ts`, `flow.ts`, `program.ts`, `resolver.ts`, `builtins.ts` | Small hooks, each marked with a `TessaScript` comment |
| `std/assembly/shared/feature.ts`, `src/common.ts`, `src/index-wasm.ts`, `cli/options.json`, `std/assembly/index.d.ts` | Feature flag `closures` and constant `ASC_FEATURE_CLOSURES` |
| `tests/compiler/closures/`, `tests/compiler/exceptions/` | Tests |

Run the tests:

```sh
npm run build
npm run test:compiler -- closures/scope closures/gc closures/minimal closures/semantics closures/basic closures/class closures/complex closures/stress exceptions/semantics exceptions/shadow-stack exceptions/host exceptions/errors exceptions/disabled exceptions/basic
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
* `Flow#fork`, which copies `envScope` and `finallyContext`.
* `Feature` in `std/assembly/shared/feature.ts`. `Closures` takes the next free
  bit. If upstream claims that bit for a new feature, move `Closures` to the
  bit after it.

If a fixture changes after a merge, check whether the upstream change explains
it. Then regenerate with `npm run test:compiler -- <test> --create`.

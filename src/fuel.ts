/**
 * @fileoverview Fuel, making scripts interruptible (TessaScript).
 *
 * With `--fuel`, the compiler inserts checks into non-library code. Calls of
 * functions that can recurse, i.e. are part of a cycle in the call graph,
 * consume one unit of fuel each:
 *
 *   if (--fuel < 0) refuel()
 *
 * Other calls cannot run forever without looping or recursing, and are free.
 * Indirect calls are assumed to call any function in the table.
 *
 * Loops consume fuel in steps of {@link LOOP_STEP} iterations, counted in a
 * local, which is much cheaper than updating the global every iteration. The
 * slow path is moved out of the loop, as engines optimize loops containing
 * calls less well:
 *
 *   retry: loop
 *     slow: block
 *       loop                        ; the original loop
 *         br_if slow (--tick < 0)
 *         ...
 *       end
 *       br done
 *     end
 *     tick = LOOP_STEP - 1; fuel -= LOOP_STEP; if (fuel < 0) refuel()
 *     br retry                      ; re-enters the loop at the same iteration
 *   end
 *
 * The local starts at zero, so a function's first loop iteration consumes a
 * full step: fuel is charged in advance, never after the fact.
 *
 * `refuel` asks the host for more fuel through the import `env.refuel(): i32`.
 * A positive result continues with that much fuel. Zero or less stops the
 * script: with exception handling enabled, by throwing an exception with a
 * tag of its own, which `catch` and `finally` clauses do not handle, so that
 * scripts can neither catch nor swallow it. Exported functions restore the
 * shadow stack pointer when it leaves them, so the module remains usable.
 * Without exception handling, the script traps instead, after restoring the
 * shadow stack pointer to its value when the host called into the module.
 *
 * Fuel counts loop iterations and calls, not time. A host enforcing a time
 * limit checks the clock in `refuel`, and hands out small amounts so that it
 * is asked often enough. Library code is not instrumented and always runs to
 * completion, so a script never stops in the middle of an operation of the
 * standard library or the runtime.
 *
 * @license Apache-2.0
 */

import {
  Compiler
} from "./compiler";

import {
  Source
} from "./ast";

import {
  Module,
  ExpressionRef,
  FunctionRef,
  TypeRef,
  BinaryOp,
  ExternalKind,
  expandType
} from "./module";

import {
  BuiltinNames
} from "./builtins";

import {
  Pass
} from "./passes/pass";

import {
  Feature
} from "./common";

import * as binaryen from "./glue/binaryen";

/** Name of the global holding the remaining fuel. */
const FUEL_GLOBAL = "~lib/fuel/fuel";
/** Name of the function asking the host for more fuel. */
const REFUEL_FUNCTION = "~lib/fuel/refuel";
/** Internal name of the host import providing more fuel. */
const REFUEL_IMPORT = "~lib/fuel/refuel/import";
/** Module and base name of the host import providing more fuel. */
const REFUEL_IMPORT_MODULE = "env";
const REFUEL_IMPORT_BASE = "refuel";
/** Name of the global holding the stack pointer when the host called into the module, without exception handling. */
const ENTRY_SP_GLOBAL = "~lib/fuel/entrySp";
/** Suffix of the exported wrappers maintaining {@link ENTRY_SP_GLOBAL}. */
const ENTRY_WRAPPER_SUFFIX = "|fuel-entry";
/** Loop iterations per unit of fuel consumed at once. */
const LOOP_STEP = 128;
/** Name of the tag of the exception stopping a script. */
const TIMEOUT_TAG = "~lib/timeout";
/** Name of the export of {@link TIMEOUT_TAG}, if the runtime is exported. */
const TIMEOUT_TAG_EXPORT = "__timeout_tag";

/** Inserts fuel checks into loops. */
class LoopInstrumenter extends Pass {
  constructor(public fuel: Fuel) {
    super(fuel.compiler.module);
  }

  /** Local counting loop iterations in the function being walked, if added yet. */
  tickLocal: i32 = -1;

  visitLoop(expr: ExpressionRef): void {
    let tickLocal = this.tickLocal;
    if (tickLocal < 0) {
      this.tickLocal = tickLocal = binaryen._BinaryenFunctionAddVar(this.currentFunction, TypeRef.I32);
    }
    let module = this.module;
    let id = this.fuel.nextLabelId++;
    let doneLabel = `fuel-done|${id}`;
    let retryLabel = `fuel-retry|${id}`;
    let slowLabel = `fuel-slow|${id}`;

    // Leave the loop to the slow path when the step is used up
    let body = binaryen._BinaryenLoopGetBody(expr);
    let bodyType = binaryen._BinaryenExpressionGetType(body);
    if (bodyType == TypeRef.Unreachable) bodyType = TypeRef.None;
    binaryen._BinaryenLoopSetBody(expr,
      module.block(null, [
        module.br(slowLabel,
          module.binary(BinaryOp.LtI32,
            module.local_tee(tickLocal,
              module.binary(BinaryOp.SubI32,
                module.local_get(tickLocal, TypeRef.I32),
                module.i32(1)
              ),
              false
            ),
            module.i32(0)
          )
        ),
        body
      ], bodyType)
    );
    binaryen._BinaryenExpressionFinalize(expr);

    // Run the slow path outside of the loop, then re-enter it
    let loopType = binaryen._BinaryenExpressionGetType(expr);
    let hasValue = loopType != TypeRef.None && loopType != TypeRef.Unreachable;
    let slowBlock = hasValue
      ? module.block(slowLabel, [ module.br(doneLabel, 0, expr) ])
      : module.block(slowLabel, [ expr, module.br(doneLabel) ]);
    this.replaceCurrent(
      module.block(doneLabel, [
        module.loop(retryLabel,
          module.block(null, [
            slowBlock,
            module.local_set(tickLocal, module.i32(LOOP_STEP - 1), false),
            this.fuel.makeCheck(LOOP_STEP),
            module.br(retryLabel)
          ])
        )
      ], hasValue ? loopType : TypeRef.None)
    );
  }
}

/** Collects the calls of a function. */
class CallCollector extends Pass {
  constructor(module: Module, public indexByName: Map<string,i32>, public tableNode: i32) {
    super(module);
  }

  /** Callees of the function being walked. */
  callees: i32[] = [];

  visitCall(expr: ExpressionRef): void {
    let target = this.module.readStringCached(binaryen._BinaryenCallGetTarget(expr));
    if (target && this.indexByName.has(target)) this.callees.push(<i32>this.indexByName.get(target));
  }

  visitCallIndirect(expr: ExpressionRef): void {
    this.callees.push(this.tableNode);
  }
}

/** Finds the nodes of a graph that are part of a cycle, using Tarjan's algorithm. */
function findCyclicNodes(edges: i32[][]): bool[] {
  let numNodes = edges.length;
  let index = new Array<i32>(numNodes);
  let lowLink = new Array<i32>(numNodes);
  let onStack = new Array<bool>(numNodes);
  let cyclic = new Array<bool>(numNodes);
  for (let i = 0; i < numNodes; ++i) {
    index[i] = -1;
    lowLink[i] = 0;
    onStack[i] = false;
    cyclic[i] = false;
  }
  let nextIndex = 0;
  let stack = new Array<i32>();
  let walkNodes = new Array<i32>(); // explicit recursion stack
  let walkEdges = new Array<i32>();
  for (let root = 0; root < numNodes; ++root) {
    if (index[root] >= 0) continue;
    index[root] = lowLink[root] = nextIndex++;
    stack.push(root);
    onStack[root] = true;
    walkNodes.push(root);
    walkEdges.push(0);
    while (walkNodes.length) {
      let top = walkNodes.length - 1;
      let node = walkNodes[top];
      let successors = edges[node];
      let edge = walkEdges[top];
      if (edge < successors.length) {
        walkEdges[top] = edge + 1;
        let successor = successors[edge];
        if (successor == node) {
          cyclic[node] = true; // calls itself
        } else if (index[successor] < 0) {
          index[successor] = lowLink[successor] = nextIndex++;
          stack.push(successor);
          onStack[successor] = true;
          walkNodes.push(successor);
          walkEdges.push(0);
        } else if (onStack[successor]) {
          lowLink[node] = min(lowLink[node], index[successor]);
        }
        continue;
      }
      walkNodes.pop();
      walkEdges.pop();
      if (walkNodes.length) {
        let parent = walkNodes[walkNodes.length - 1];
        lowLink[parent] = min(lowLink[parent], lowLink[node]);
      }
      if (lowLink[node] == index[node]) {
        // node is the root of a strongly connected component
        let member = <i32>stack.pop();
        onStack[member] = false;
        if (member != node) {
          cyclic[member] = true;
          do {
            member = <i32>stack.pop();
            onStack[member] = false;
            cyclic[member] = true;
          } while (member != node);
        }
      }
    }
  }
  return cyclic;
}

/** Compiles fuel checks. */
export class Fuel {

  constructor(
    /** Compiler reference. */
    public compiler: Compiler
  ) {}

  /** Whether fuel checks are enabled. */
  get enabled(): bool {
    return this.compiler.options.fuel;
  }

  /** Whether running out of fuel throws, rather than traps. */
  get throws(): bool {
    return this.compiler.options.hasFeature(Feature.ExceptionHandling);
  }

  /** Whether the shadow stack is in use. */
  private get hasShadowStack(): bool {
    return this.compiler.options.stackSize > 0;
  }

  private initialized: bool = false;
  /** Next unique id of labels of instrumented loops. */
  nextLabelId: i32 = 0;
  private loopInstrumenter: LoopInstrumenter | null = null;

  /** Gets the tag of the exception stopping a script, if fuel is enabled and it throws. */
  get timeoutTag(): string | null {
    if (!this.enabled || !this.throws) return null;
    this.initialize();
    return TIMEOUT_TAG;
  }

  /** Adds the fuel global, the host import and the refuel function. */
  private initialize(): void {
    if (this.initialized) return;
    this.initialized = true;
    let compiler = this.compiler;
    let module = compiler.module;
    // Starts out empty, so the host is asked for fuel at the first check
    module.addGlobal(FUEL_GLOBAL, TypeRef.I32, true, module.i32(0));
    module.addFunctionImport(REFUEL_IMPORT, REFUEL_IMPORT_MODULE, REFUEL_IMPORT_BASE, TypeRef.None, TypeRef.I32);
    let stop: ExpressionRef;
    if (this.throws) {
      module.addTag(TIMEOUT_TAG, TypeRef.None, TypeRef.None);
      if (compiler.options.exportRuntime) module.addTagExport(TIMEOUT_TAG, TIMEOUT_TAG_EXPORT);
      stop = module.throw(TIMEOUT_TAG, []);
    } else if (this.hasShadowStack) {
      // A trap skips the epilogues popping shadow stack frames
      let options = compiler.options;
      let sizeTypeRef = options.sizeTypeRef;
      module.addGlobal(ENTRY_SP_GLOBAL, sizeTypeRef, true, compiler.makeZero(options.usizeType));
      stop = module.block(null, [
        module.if(
          module.global_get(ENTRY_SP_GLOBAL, sizeTypeRef),
          module.global_set(BuiltinNames.stack_pointer, module.global_get(ENTRY_SP_GLOBAL, sizeTypeRef))
        ),
        module.unreachable()
      ]);
    } else {
      stop = module.unreachable();
    }
    module.addFunction(REFUEL_FUNCTION, TypeRef.None, TypeRef.None, null,
      module.block(null, [
        module.global_set(FUEL_GLOBAL, module.call(REFUEL_IMPORT, null, TypeRef.I32)),
        module.if(
          module.binary(BinaryOp.LeI32,
            module.global_get(FUEL_GLOBAL, TypeRef.I32),
            module.i32(0)
          ),
          stop
        )
      ])
    );
  }

  /**
   * Without exception handling, makes exported functions remember the stack
   * pointer when the host calls them, for stopping a script to restore it.
   * Must run after the shadow stack pass.
   */
  instrumentExports(): void {
    if (!this.initialized || this.throws || !this.hasShadowStack) return;
    let compiler = this.compiler;
    let module = compiler.module;
    let moduleRef = module.ref;
    let sizeTypeRef = compiler.options.sizeTypeRef;
    let externalNames = new Array<string>();
    let internalNames = new Array<string>();
    for (let i: i32 = 0, k = <i32>binaryen._BinaryenGetNumExports(moduleRef); i < k; ++i) {
      let exportRef = binaryen._BinaryenGetExportByIndex(moduleRef, i);
      if (binaryen._BinaryenExportGetKind(exportRef) != ExternalKind.Function) continue;
      let internalName = module.readStringCached(binaryen._BinaryenExportGetValue(exportRef));
      // Skip runtime and other internal functions, which do not run scripts
      if (!internalName || internalName.startsWith("~")) continue;
      externalNames.push(assert(module.readStringCached(binaryen._BinaryenExportGetName(exportRef))));
      internalNames.push(internalName);
    }
    for (let i = 0, k = externalNames.length; i < k; ++i) {
      let internalName = internalNames[i];
      let wrapperName = internalName + ENTRY_WRAPPER_SUFFIX;
      if (!module.getFunction(wrapperName)) {
        let funcRef = module.getFunction(internalName);
        let params = binaryen._BinaryenFunctionGetParams(funcRef);
        let results = binaryen._BinaryenFunctionGetResults(funcRef);
        let paramTypes = expandType(params);
        let numParams = paramTypes.length;
        let operands = new Array<ExpressionRef>(numParams);
        for (let j = 0; j < numParams; ++j) operands[j] = module.local_get(j, paramTypes[j]);
        let savedIndex = numParams;
        let resultIndex = numParams + 1;
        let varTypes = [ sizeTypeRef ];
        let call = module.call(internalName, operands, results);
        let stmts = [
          module.local_set(savedIndex, module.global_get(ENTRY_SP_GLOBAL, sizeTypeRef), false),
          module.global_set(ENTRY_SP_GLOBAL, module.global_get(BuiltinNames.stack_pointer, sizeTypeRef))
        ];
        if (results == TypeRef.None) {
          stmts.push(call);
        } else {
          varTypes.push(results);
          stmts.push(module.local_set(resultIndex, call, false));
        }
        stmts.push(module.global_set(ENTRY_SP_GLOBAL, module.local_get(savedIndex, sizeTypeRef)));
        if (results != TypeRef.None) stmts.push(module.local_get(resultIndex, results));
        module.addFunction(wrapperName, params, results, varTypes, module.block(null, stmts, results));
      }
      let externalName = externalNames[i];
      module.removeExport(externalName);
      module.addFunctionExport(wrapperName, externalName);
    }
  }

  /** Makes code consuming the specified amount of fuel. */
  makeCheck(amount: i32 = 1): ExpressionRef {
    let module = this.compiler.module;
    return module.block(null, [
      module.global_set(FUEL_GLOBAL,
        module.binary(BinaryOp.SubI32,
          module.global_get(FUEL_GLOBAL, TypeRef.I32),
          module.i32(amount)
        )
      ),
      module.if(
        module.binary(BinaryOp.LtI32,
          module.global_get(FUEL_GLOBAL, TypeRef.I32),
          module.i32(0)
        ),
        module.call(REFUEL_FUNCTION, null, TypeRef.None)
      )
    ]);
  }


  /** Functions of non-library code, which get fuel checks if they can recurse. */
  private instrumentedFunctions: FunctionRef[] = [];

  /** Inserts fuel checks into the loops of a compiled function, unless it is library code. */
  instrumentFunction(funcRef: FunctionRef, source: Source): void {
    if (!this.enabled || source.isLibrary) return;
    if (!binaryen._BinaryenFunctionGetBody(funcRef)) return;
    this.initialize();
    let loopInstrumenter = this.loopInstrumenter;
    if (!loopInstrumenter) this.loopInstrumenter = loopInstrumenter = new LoopInstrumenter(this);
    loopInstrumenter.tickLocal = -1;
    loopInstrumenter.walkFunction(funcRef);
    this.instrumentedFunctions.push(funcRef);
  }

  /**
   * Inserts fuel checks at the entry of instrumented functions that can recurse.
   * Must run when all functions have been compiled.
   */
  instrumentRecursion(): void {
    let instrumentedFunctions = this.instrumentedFunctions;
    if (!instrumentedFunctions.length) return;
    let compiler = this.compiler;
    let module = compiler.module;
    let moduleRef = module.ref;

    // Build the call graph, with a node standing for any function in the table
    let numFunctions = <i32>binaryen._BinaryenGetNumFunctions(moduleRef);
    let indexByName = new Map<string,i32>();
    for (let i = 0; i < numFunctions; ++i) {
      let funcRef = binaryen._BinaryenGetFunctionByIndex(moduleRef, i);
      indexByName.set(assert(module.readStringCached(binaryen._BinaryenFunctionGetName(funcRef))), i);
    }
    let tableNode = numFunctions;
    let edges = new Array<i32[]>(numFunctions + 1);
    let collector = new CallCollector(module, indexByName, tableNode);
    for (let i = 0; i < numFunctions; ++i) {
      collector.callees = [];
      collector.walkFunction(binaryen._BinaryenGetFunctionByIndex(moduleRef, i));
      edges[i] = collector.callees;
    }
    let tableEdges = new Array<i32>();
    let functionTable = compiler.functionTable;
    for (let i = 0, k = functionTable.length; i < k; ++i) {
      let name = functionTable[i].internalName;
      if (indexByName.has(name)) tableEdges.push(<i32>indexByName.get(name));
    }
    edges[tableNode] = tableEdges;

    let cyclic = findCyclicNodes(edges);
    for (let i = 0, k = instrumentedFunctions.length; i < k; ++i) {
      let funcRef = instrumentedFunctions[i];
      let name = assert(module.readStringCached(binaryen._BinaryenFunctionGetName(funcRef)));
      if (!cyclic[<i32>indexByName.get(name)]) continue;
      binaryen._BinaryenFunctionSetBody(funcRef,
        module.block(null, [
          this.makeCheck(),
          binaryen._BinaryenFunctionGetBody(funcRef)
        ], binaryen._BinaryenFunctionGetResults(funcRef))
      );
    }
  }
}

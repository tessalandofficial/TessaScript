/**
 * @fileoverview Exception handling support (TessaScript).
 *
 * With `--enable exception-handling`, `throw` raises a WebAssembly exception
 * carrying a pointer to the thrown `Error` and `try`/`catch`/`finally` map to
 * WebAssembly `try` blocks:
 *
 *   try { T } catch (e) { C } finally { F }
 *
 * compiles to (the `finally` parts only if present)
 *
 *   sp = __stack_pointer                  ; with a shadow stack
 *   action = 0
 *   block $finally
 *     try $outer
 *       try T                             ; return/break/continue leaving T or C:
 *       catch $error                      ;   action = N, br $finally
 *         e = pop; __stack_pointer = sp; root e
 *         C
 *       end
 *     catch $error                        ; uncaught error: run F, then throw again
 *       exn = pop; __stack_pointer = sp; root exn
 *       action = 2
 *     catch_all                           ; foreign exception: run F, then rethrow
 *       __stack_pointer = sp
 *       F
 *       rethrow $outer
 *     end
 *   end
 *   F
 *   if (action == 1) return value         ; continue what was interrupted
 *   if (action == 2) throw $error(exn)
 *   if (action == N) br target
 *
 * A throw skips the epilogues that pop shadow stack frames, so the stack
 * pointer is restored in every handler. Only then are the caught values
 * rooted, so that their shadow stack slots are not in the leaked area.
 * Exported functions restore it as well before an exception leaves them,
 * so that a host can catch exceptions and keep calling into the module.
 *
 * @license Apache-2.0
 */

import {
  Compiler,
  Constraints
} from "./compiler";

import {
  Statement,
  TryStatement,
  ThrowStatement
} from "./ast";

import {
  Flow,
  FlowFlags,
  LocalFlags
} from "./flow";

import {
  Class
} from "./program";

import {
  Type
} from "./types";

import {
  ExpressionRef,
  TypeRef,
  BinaryOp,
  ExternalKind
} from "./module";

import {
  BuiltinNames
} from "./builtins";

import {
  CommonNames,
  Feature
} from "./common";

import {
  DiagnosticCode
} from "./diagnostics";

import * as binaryen from "./glue/binaryen";

/** Name of the tag carrying thrown `Error`s. */
const ERROR_TAG = "~lib/error";
/** Name of the export of {@link ERROR_TAG}, if the runtime is exported. */
const ERROR_TAG_EXPORT = "__error_tag";

/** Pending action: completed normally. */
const ACTION_NONE = 0;
/** Pending action: `return`, with the value in {@link FinallyContext#valueLocal}. */
const ACTION_RETURN = 1;
/** Pending action: rethrow the error in {@link FinallyContext#errorLocal}. */
const ACTION_THROW = 2;
/** First pending action code of `break` and `continue` targets. */
const ACTION_JUMP = 3;

/** The `finally` clause a `return`, `break` or `continue` has to run before leaving. */
export class FinallyContext {
  constructor(
    /** Enclosing context in the same function, if any. */
    public parent: FinallyContext | null,
    /** Label a `break` leaving the `try` statement targets. */
    public breakLabel: string | null,
    /** Label a `continue` leaving the `try` statement targets. */
    public continueLabel: string | null,
    /** Label of the block running the `finally` clause. */
    public dispatchLabel: string,
    /** Local holding the pending action. */
    public actionLocal: i32
  ) {}

  /** Local holding a pending return value, if any. */
  valueLocal: i32 = -1;
  /** Labels targeted by pending jumps. Action code is `ACTION_JUMP + index`. */
  jumpLabels: string[] = [];
  /** Whether a `return` is pending at some point. */
  hasReturn: bool = false;

  /** Gets the action code of a jump to the specified label. */
  jumpCode(label: string): i32 {
    let labels = this.jumpLabels;
    let index = labels.indexOf(label);
    if (index < 0) {
      index = labels.length;
      labels.push(label);
    }
    return ACTION_JUMP + index;
  }
}

/** Compiles exceptions. */
export class Exceptions {

  constructor(
    /** Compiler reference. */
    public compiler: Compiler
  ) {}

  /** Whether exception handling is enabled. */
  get enabled(): bool {
    return this.compiler.options.hasFeature(Feature.ExceptionHandling);
  }

  private errorClass: Class | null = null;
  private hasTag: bool = false;

  /** Gets the `Error` class. */
  get errorInstance(): Class {
    let cached = this.errorClass;
    if (!cached) this.errorClass = cached = this.compiler.program.requireClass(CommonNames.Error);
    return cached;
  }

  /** Ensures that the tag of thrown errors exists. */
  ensureErrorTag(): string {
    if (!this.hasTag) {
      this.hasTag = true;
      let compiler = this.compiler;
      let module = compiler.module;
      module.addTag(ERROR_TAG, compiler.options.sizeTypeRef, TypeRef.None);
      if (compiler.options.exportRuntime) module.addTagExport(ERROR_TAG, ERROR_TAG_EXPORT);
    }
    return ERROR_TAG;
  }

  /** Whether the stack pointer has to be restored when catching. */
  private get hasShadowStack(): bool {
    return this.compiler.options.stackSize > 0;
  }

  /**
   * Makes exported functions restore the stack pointer when an exception
   * leaves them. Must run after the shadow stack pass.
   */
  instrumentExports(): void {
    if (!(this.hasTag || this.compiler.fuel.timeoutTag) || !this.hasShadowStack) return;
    let compiler = this.compiler;
    let module = compiler.module;
    let moduleRef = module.ref;
    let sizeTypeRef = compiler.options.sizeTypeRef;
    let seen = new Set<string>();
    for (let i: i32 = 0, k = <i32>binaryen._BinaryenGetNumExports(moduleRef); i < k; ++i) {
      let exportRef = binaryen._BinaryenGetExportByIndex(moduleRef, i);
      if (binaryen._BinaryenExportGetKind(exportRef) != ExternalKind.Function) continue;
      let name = module.readStringCached(binaryen._BinaryenExportGetValue(exportRef));
      // Skip runtime and other internal functions, which do not throw
      if (!name || name.startsWith("~") || seen.has(name)) continue;
      seen.add(name);
      let funcRef = module.getFunction(name);
      let body = binaryen._BinaryenFunctionGetBody(funcRef);
      if (!body) continue; // imported
      let spLocal = binaryen._BinaryenFunctionAddVar(funcRef, sizeTypeRef);
      let label = "~exception-guard";
      binaryen._BinaryenFunctionSetBody(funcRef,
        module.block(null, [
          module.local_set(spLocal, module.global_get(BuiltinNames.stack_pointer, sizeTypeRef), false),
          module.try(label, body, [], [
            module.block(null, [
              this.makeStackPointerRestore(spLocal),
              module.rethrow(label)
            ])
          ])
        ], binaryen._BinaryenFunctionGetResults(funcRef))
      );
    }
  }

  /** Compiles a `throw` statement. */
  compileThrow(statement: ThrowStatement): ExpressionRef {
    let compiler = this.compiler;
    let module = compiler.module;
    let flow = compiler.currentFlow;
    let valueExpr = compiler.compileExpression(statement.value, this.errorInstance.type, Constraints.ConvImplicit);
    flow.set(FlowFlags.Throws | FlowFlags.Terminates);
    return module.throw(this.ensureErrorTag(), [ valueExpr ]);
  }

  /** Compiles a `try` statement. */
  compileTry(statement: TryStatement): ExpressionRef {
    let compiler = this.compiler;
    let module = compiler.module;
    let options = compiler.options;
    let outerFlow = compiler.currentFlow;
    if (!this.enabled) {
      compiler.error(
        DiagnosticCode.Feature_0_is_not_enabled,
        statement.range, "exception-handling"
      );
      return module.unreachable();
    }
    let tag = this.ensureErrorTag();
    let targetFunction = outerFlow.targetFunction;
    let sizeType = options.usizeType;
    let sizeTypeRef = options.sizeTypeRef;
    let stmts = new Array<ExpressionRef>();

    // Remember the stack pointer, so handlers can pop the frames a throw skipped
    let spLocal = -1;
    if (this.hasShadowStack) {
      spLocal = targetFunction.addLocal(sizeType).index;
      stmts.push(
        module.local_set(spLocal, module.global_get(BuiltinNames.stack_pointer, sizeTypeRef), false)
      );
    }

    let label = outerFlow.pushControlFlowLabel();
    let finallyStatements = statement.finallyStatements;
    let context: FinallyContext | null = null;
    if (finallyStatements) {
      let actionLocal = targetFunction.addLocal(Type.i32).index;
      context = new FinallyContext(
        outerFlow.finallyContext,
        outerFlow.breakLabel,
        outerFlow.continueLabel,
        `finally|${label}`,
        actionLocal
      );
      stmts.push(module.local_set(actionLocal, module.i32(ACTION_NONE), false));
    }

    // try { ... }
    let tryFlow = outerFlow.fork();
    if (context) tryFlow.finallyContext = context;
    compiler.currentFlow = tryFlow;
    let tryExpr = module.flatten(compiler.compileStatements(statement.bodyStatements));

    // catch (e) { ... }
    let catchFlow: Flow | null = null;
    let catchStatements = statement.catchStatements;
    if (catchStatements) {
      catchFlow = this.forkHandlerFlow(outerFlow);
      if (context) catchFlow.finallyContext = context;
      compiler.currentFlow = catchFlow;
      let errorType = this.errorInstance.type;
      let catchVariable = statement.catchVariable;
      let errorLocal = catchVariable
        ? catchFlow.addScopedLocal(catchVariable.text, errorType)
        : catchFlow.getTempLocal(errorType);
      let errorIndex = errorLocal.index;
      let catchStmts = new Array<ExpressionRef>();
      this.makeCatchPrologue(errorIndex, spLocal, catchStmts);
      catchFlow.setLocalFlag(errorIndex, LocalFlags.Initialized | LocalFlags.NonNull);
      let closures = compiler.closures;
      let envScope = closures.enterBlock(catchStatements, catchFlow);
      if (envScope) catchStmts.push(envScope.allocExpr);
      if (catchVariable && closures.isCaptured(catchVariable) && closures.bindLocal(errorLocal, catchVariable, false, catchFlow)) {
        catchStmts.push(
          closures.makeStore(errorLocal, module.local_get(errorIndex, sizeTypeRef), errorType, false, catchFlow)
        );
      }
      compiler.compileStatements(catchStatements, catchStmts);
      closures.finalizeScope(envScope);
      tryExpr = module.try(null, tryExpr, [ tag ], [ module.block(null, catchStmts) ]);
    }

    if (!context) {
      outerFlow.popControlFlowLabel(label);
      compiler.currentFlow = outerFlow;
      if (catchFlow) {
        outerFlow.inheritAlternatives(tryFlow, catchFlow);
      } else {
        outerFlow.inherit(tryFlow); // `try` without `catch` or `finally` is a syntax error
      }
      stmts.push(tryExpr);
      return module.flatten(stmts);
    }

    // finally { ... }, on the exception paths
    let outerTryLabel = `try|${label}`;
    let finallyExpr = this.compileFinally(finallyStatements!, outerFlow);
    let errorLocal = targetFunction.addLocal(this.errorInstance.type).index;
    let errorStmts = new Array<ExpressionRef>();
    this.makeCatchPrologue(errorLocal, spLocal, errorStmts);
    errorStmts.push(module.local_set(context.actionLocal, module.i32(ACTION_THROW), false));
    let foreignStmts = new Array<ExpressionRef>();
    if (spLocal >= 0) foreignStmts.push(this.makeStackPointerRestore(spLocal));
    foreignStmts.push(finallyExpr);
    foreignStmts.push(module.rethrow(outerTryLabel));
    let catchTags = [ tag ];
    let catchBodies = [ module.block(null, errorStmts) ];
    // A stopped script runs no more code, not even `finally` clauses
    let timeoutTag = compiler.fuel.timeoutTag;
    if (timeoutTag) {
      catchTags.push(timeoutTag);
      catchBodies.push(module.rethrow(outerTryLabel));
    }
    catchBodies.push(module.block(null, foreignStmts));
    tryExpr = module.try(outerTryLabel, tryExpr, catchTags, catchBodies);
    stmts.push(module.block(context.dispatchLabel, [ tryExpr ]));

    // finally { ... }, on the normal path, then continue what was interrupted
    let finallyFlow = this.forkHandlerFlow(outerFlow);
    compiler.currentFlow = finallyFlow;
    stmts.push(module.flatten(compiler.compileStatements(finallyStatements!)));
    outerFlow.popControlFlowLabel(label);
    compiler.currentFlow = outerFlow;
    let actionLocal = context.actionLocal;
    let finallyTerminates = finallyFlow.isAny(FlowFlags.Terminates);
    if (!finallyTerminates) {
      let parentContext = context.parent;
      if (context.hasReturn) {
        let returnType = outerFlow.returnType;
        stmts.push(
          module.if(
            this.makeActionIs(actionLocal, ACTION_RETURN),
            this.makeReturn(
              parentContext,
              returnType == Type.void ? 0 : module.local_get(context.valueLocal, returnType.toRef()),
              outerFlow
            )
          )
        );
      }
      stmts.push(
        module.if(
          this.makeActionIs(actionLocal, ACTION_THROW),
          module.throw(tag, [ module.local_get(errorLocal, sizeTypeRef) ])
        )
      );
      let jumpLabels = context.jumpLabels;
      for (let i = 0, k = jumpLabels.length; i < k; ++i) {
        stmts.push(
          module.if(
            this.makeActionIs(actionLocal, ACTION_JUMP + i),
            this.makeJump(parentContext, jumpLabels[i])
          )
        );
      }
    }

    // Flow continues only if the `try` or `catch` block and the `finally` block complete
    let joinedFlow = outerFlow.fork();
    if (catchFlow) {
      joinedFlow.inheritAlternatives(tryFlow, catchFlow);
    } else {
      joinedFlow.inherit(tryFlow);
    }
    let joinedLocalFlags = joinedFlow.localFlags;
    outerFlow.inherit(joinedFlow);
    outerFlow.inherit(finallyFlow);
    let localFlags = outerFlow.localFlags;
    for (let i = 0, k = min(localFlags.length, joinedLocalFlags.length); i < k; ++i) {
      localFlags[i] |= joinedLocalFlags[i] & LocalFlags.Initialized;
    }
    if (!finallyTerminates && joinedFlow.isAny(FlowFlags.Terminates)) {
      stmts.push(module.unreachable());
    }
    return module.flatten(stmts);
  }

  /** Compiles a `finally` clause on a path that does not continue after it. */
  private compileFinally(statements: Statement[], outerFlow: Flow): ExpressionRef {
    let compiler = this.compiler;
    let flow = this.forkHandlerFlow(outerFlow);
    compiler.currentFlow = flow;
    let expr = compiler.module.flatten(compiler.compileStatements(statements));
    compiler.currentFlow = outerFlow;
    return expr;
  }

  /** Forks the flow of a handler, which may start at any point of the `try` block. */
  private forkHandlerFlow(outerFlow: Flow): Flow {
    let flow = outerFlow.fork();
    // Locals may have been assigned anything before the throw, but cannot become uninitialized
    let localFlags = flow.localFlags;
    for (let i = 0, k = localFlags.length; i < k; ++i) {
      let flags = localFlags[i];
      if (!(flags & LocalFlags.Constant)) {
        localFlags[i] = flags & ~(LocalFlags.NonNull | LocalFlags.Wrapped);
      }
    }
    return flow;
  }

  /** Makes the start of a handler, popping the error into the specified local. */
  private makeCatchPrologue(errorLocal: i32, spLocal: i32, stmts: ExpressionRef[]): void {
    let module = this.compiler.module;
    let sizeTypeRef = this.compiler.options.sizeTypeRef;
    // `pop` must come first, so the error is not rooted yet
    stmts.push(binaryen._BinaryenLocalSet(module.ref, errorLocal, module.pop(sizeTypeRef)));
    if (spLocal >= 0) {
      stmts.push(this.makeStackPointerRestore(spLocal));
      // Rooting spills the error to a slot of this function's frame
      stmts.push(module.local_set(errorLocal, module.local_get(errorLocal, sizeTypeRef), true));
    }
  }

  /** Makes code restoring the stack pointer saved in the specified local. */
  private makeStackPointerRestore(spLocal: i32): ExpressionRef {
    let module = this.compiler.module;
    return module.global_set(BuiltinNames.stack_pointer,
      module.local_get(spLocal, this.compiler.options.sizeTypeRef)
    );
  }

  /** Makes a check that the pending action is the specified one. */
  private makeActionIs(actionLocal: i32, action: i32): ExpressionRef {
    let module = this.compiler.module;
    return module.binary(BinaryOp.EqI32,
      module.local_get(actionLocal, TypeRef.I32),
      module.i32(action)
    );
  }

  /**
   * Makes a `return` of a value of the flow's return type, running the
   * `finally` clauses of the specified context first.
   */
  makeReturn(context: FinallyContext | null, valueExpr: ExpressionRef, flow: Flow): ExpressionRef {
    let module = this.compiler.module;
    let returnType = flow.returnType;
    if (context) {
      context.hasReturn = true;
      let stmts = new Array<ExpressionRef>();
      if (valueExpr) {
        if (returnType == Type.void) {
          stmts.push(valueExpr); // void-typed expression in a void function
        } else {
          let valueLocal = context.valueLocal;
          if (valueLocal < 0) context.valueLocal = valueLocal = flow.targetFunction.addLocal(returnType).index;
          stmts.push(module.local_set(valueLocal, valueExpr, returnType.isManaged));
        }
      }
      stmts.push(module.local_set(context.actionLocal, module.i32(ACTION_RETURN), false));
      stmts.push(module.br(context.dispatchLabel));
      return module.flatten(stmts);
    }
    let isVoid = returnType == Type.void;
    if (flow.isInline) {
      let inlineReturnLabel = assert(flow.inlineReturnLabel);
      return valueExpr
        ? isVoid
          ? module.block(null, [ valueExpr, module.br(inlineReturnLabel) ])
          : module.br(inlineReturnLabel, 0, valueExpr)
        : module.br(inlineReturnLabel);
    }
    return valueExpr
      ? isVoid
        ? module.block(null, [ valueExpr, module.return() ])
        : module.return(valueExpr)
      : module.return();
  }

  /** Makes a branch to the specified label, running `finally` clauses it leaves first. */
  makeJump(context: FinallyContext | null, label: string): ExpressionRef {
    let module = this.compiler.module;
    if (context && (label == context.breakLabel || label == context.continueLabel)) {
      return module.block(null, [
        module.local_set(context.actionLocal, module.i32(context.jumpCode(label)), false),
        module.br(context.dispatchLabel)
      ]);
    }
    return module.br(label);
  }
}

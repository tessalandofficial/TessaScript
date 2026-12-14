/**
 * @fileoverview Closure support (TessaScript).
 *
 * Function expressions may reference variables (and `this`) of enclosing
 * functions. Such variables are "captured" and live in heap-allocated,
 * garbage-collected environment objects instead of WebAssembly locals, so
 * closures see and modify the same binding as the enclosing function, like
 * in JavaScript.
 *
 * Capture analysis is purely syntactic and runs once per outermost function
 * body before it is compiled. It identifies captured bindings by their
 * declaration node (never by name), so same-named variables in sibling
 * blocks or shadowing declarations get separate slots.
 *
 * Every lexical scope declaring a captured binding gets its own environment,
 * allocated each time the scope is entered. Loop bodies thus get a fresh
 * environment per iteration, and `for (let ...)` header bindings are copied
 * into a new environment before each increment, matching JavaScript's
 * CreatePerIterationEnvironment semantics.
 *
 * Environment layout (P = pointer size):
 *
 *   Offset | Contents
 *   -------|----------------------------------------------------------------
 *      0   | parent environment (managed, may be null)
 *      P   | u32 mask: bit i set means the slot at 2P + i*P is managed
 *     2P   | captured slots
 *
 * Environments are instances of the library class `ClosureEnv`, whose
 * visitor traces the parent and all managed slots. Stores into environments
 * emit write barriers and locals holding environments are spilled to the
 * shadow stack, so environments are precise GC roots like any other object.
 *
 * A closure value is a heap-allocated `Function` object whose `_env` field
 * points at the environment in scope at its creation. Indirect calls hand
 * `_env` to the callee through the `~lib/__closure_env` global, which the
 * callee caches in a local on entry. Hosts must therefore not call a
 * closure's table entry directly, but use a compiled trampoline.
 *
 * @license Apache-2.0
 */

import {
  Compiler
} from "./compiler";

import {
  Node,
  NodeKind,
  Statement,
  Expression,
  BlockStatement,
  ExpressionStatement,
  VariableStatement,
  ReturnStatement,
  ThrowStatement,
  IfStatement,
  WhileStatement,
  DoStatement,
  ForStatement,
  SwitchStatement,
  TryStatement,
  VoidStatement,
  ParameterNode,
  FunctionExpression,
  IdentifierExpression,
  AssertionExpression,
  BinaryExpression,
  CallExpression,
  CommaExpression,
  ElementAccessExpression,
  InstanceOfExpression,
  LiteralExpression,
  LiteralKind,
  ArrayLiteralExpression,
  ObjectLiteralExpression,
  TemplateLiteralExpression,
  NewExpression,
  ParenthesizedExpression,
  PropertyAccessExpression,
  TernaryExpression,
  UnaryPostfixExpression,
  UnaryPrefixExpression,
  ArrowKind
} from "./ast";

import {
  Function,
  Local,
  Class
} from "./program";

import {
  Flow,
  FlowFlags,
  LocalFlags
} from "./flow";

import {
  Type,
  TypeFlags
} from "./types";

import {
  ExpressionRef,
  TypeRef,
  ExpressionId,
  getExpressionId,
  getLocalGetIndex
} from "./module";

import {
  CommonFlags,
  CommonNames
} from "./common";

import {
  DiagnosticCode
} from "./diagnostics";

import {
  Feature
} from "../std/assembly/shared/feature";

import {
  Runtime
} from "../std/assembly/shared/runtime";

import * as binaryen from "./glue/binaryen";

/** Name of the global handing the environment of a called closure to the callee. */
export const CLOSURE_ENV_GLOBAL = "~lib/__closure_env";

/** Name of the library class backing closure environments. */
const CLOSURE_ENV_CLASS = "ClosureEnv";

/** Maximum number of managed slots per environment (bits of the mask). */
const MAX_MANAGED_SLOTS = 32;

// === Capture analysis ===========================================================================

/** A function as seen by capture analysis. */
export class CaptureFunction {
  constructor(
    /** Enclosing function, if any. */
    public parent: CaptureFunction | null,
    /** Whether this is an arrow function, sharing `this` with its parent. */
    public isArrow: bool,
    /** Whether this function provides `this`, i.e. is a method, accessor or constructor. */
    public hasThis: bool
  ) {}
  /** Whether this function references bindings of enclosing functions, incl. transitively. */
  needsEnv: bool = false;
  /** Whether this function references `this` of an enclosing function, incl. transitively. */
  usesThis: bool = false;
  /** Function-level scope holding parameters, `var`s and top-level declarations. */
  scope: CaptureScope | null = null;
}

/** A lexical scope as seen by capture analysis. */
export class CaptureScope {
  constructor(
    /** Enclosing scope, if any. */
    public parent: CaptureScope | null,
    /** Function this scope belongs to. */
    public fn: CaptureFunction,
    /** Whether this is the function-level scope. */
    public isFunctionScope: bool
  ) {}
  /** Declarations by name. */
  names: Map<string,Node> = new Map();
  /** Whether a binding of this scope is captured, so the scope needs an environment. */
  needsEnv: bool = false;
  /** Whether `this` is captured by an arrow function. Function-level scopes only. */
  capturesThis: bool = false;
}

// === Code generation ============================================================================

/** A closure environment of a scope, as being compiled. */
export class EnvScope {
  constructor(
    /** Syntactic scope. */
    public syntax: CaptureScope,
    /** Function the environment is allocated in and whose local holds it. */
    public owner: Function,
    /** Enclosing environment, possibly of an enclosing function. */
    public parent: EnvScope | null,
    /** Local of `owner` holding the environment. */
    public local: Local,
    /** Offset of the first slot. */
    firstSlotOffset: i32
  ) {
    this.nextOffset = firstSlotOffset;
  }
  /** Offset of the next slot. */
  nextOffset: i32;
  /** Mask of managed slots. */
  mask: i32 = 0;
  /** Size constant within the allocation, patched when finalized. */
  sizeExpr: ExpressionRef = 0;
  /** Mask constant within the allocation, patched when finalized. */
  maskExpr: ExpressionRef = 0;
  /** Code allocating the environment upon entering the scope. */
  allocExpr: ExpressionRef = 0;
  /** Offset of the `this` slot, if any. */
  thisOffset: i32 = -1;
  /** Type of `this`, if captured. */
  thisType: Type | null = null;
  /** Slot offsets, in order of allocation. */
  slotOffsets: i32[] = [];
  /** Slot types, in order of allocation. */
  slotTypes: Type[] = [];
}

/** Implements closures on behalf of the compiler. */
export class Closures {

  constructor(
    /** Compiler instance. */
    public compiler: Compiler
  ) {
    this.enabled = compiler.options.hasFeature(Feature.Closures);
  }

  /** Whether closures are enabled. */
  enabled: bool;
  /** Analyzed functions by body node. */
  functions: Map<Node,CaptureFunction> = new Map();
  /** Function-level and `for` header scopes by node. */
  nodeScopes: Map<Node,CaptureScope> = new Map();
  /** Block scopes by statements. */
  blockScopes: Map<Statement[],CaptureScope> = new Map();
  /** Captured declarations and their scope. */
  captured: Map<Node,CaptureScope> = new Map();
  /** Cached environment class. */
  private envClass: Class | null = null;

  // --- Analysis ---------------------------------------------------------------------------------

  /** Analyzes the specified function body, unless already analyzed as part of an outer function. */
  analyzeFunction(body: Node, parameters: ParameterNode[], hasThis: bool): void {
    if (this.functions.has(body)) return;
    let fn = new CaptureFunction(null, false, hasThis);
    this.analyzeFunctionLike(fn, body, parameters, null);
  }

  /** Analyzes a top-level statement being compiled into the start function. */
  analyzeTopLevelStatement(statement: Statement): void {
    if (this.nodeScopes.has(statement)) return;
    let fn = new CaptureFunction(null, false, false);
    let scope = new CaptureScope(null, fn, true);
    fn.scope = scope;
    this.nodeScopes.set(statement, scope);
    this.walkStatement(statement, scope);
  }

  private analyzeFunctionLike(
    fn: CaptureFunction,
    body: Node,
    parameters: ParameterNode[],
    parentScope: CaptureScope | null
  ): void {
    this.functions.set(body, fn);
    let scope = new CaptureScope(parentScope, fn, true);
    fn.scope = scope;
    this.nodeScopes.set(body, scope);
    let names = scope.names;
    for (let i = 0, k = parameters.length; i < k; ++i) {
      let parameter = parameters[i];
      names.set(parameter.name.text, parameter);
    }
    // Initializers of optional parameters are evaluated within the function
    for (let i = 0, k = parameters.length; i < k; ++i) {
      let initializer = parameters[i].initializer;
      if (initializer) this.walkExpression(initializer, scope);
    }
    if (body.kind == NodeKind.Block) {
      this.walkStatements((<BlockStatement>body).statements, scope);
    } else {
      this.walkStatement(<Statement>body, scope);
    }
  }

  private walkBlock(statements: Statement[], parentScope: CaptureScope): CaptureScope {
    let scope = new CaptureScope(parentScope, parentScope.fn, false);
    this.blockScopes.set(statements, scope);
    this.walkStatements(statements, scope);
    return scope;
  }

  /** Walks a statement that may be a block, e.g. the body of an `if`, as AssemblyScript scopes it. */
  private walkBody(statement: Statement, scope: CaptureScope): void {
    if (statement.kind == NodeKind.Block) {
      this.walkBlock((<BlockStatement>statement).statements, scope);
    } else {
      this.walkStatement(statement, scope);
    }
  }

  private walkStatements(statements: Statement[], scope: CaptureScope): void {
    for (let i = 0, k = statements.length; i < k; ++i) {
      this.walkStatement(statements[i], scope);
    }
  }

  private walkStatement(statement: Statement, scope: CaptureScope): void {
    switch (statement.kind) {
      case NodeKind.Block: {
        this.walkBlock((<BlockStatement>statement).statements, scope);
        break;
      }
      case NodeKind.Expression: {
        let expression = (<ExpressionStatement>statement).expression;
        // A named function expression in statement position declares a local,
        // which is in scope in its own body, so it can call itself
        if (expression.kind == NodeKind.Function) {
          let name = (<FunctionExpression>expression).declaration.name.text;
          if (name.length) scope.names.set(name, expression);
        }
        this.walkExpression(expression, scope);
        break;
      }
      case NodeKind.Variable: {
        let declarations = (<VariableStatement>statement).declarations;
        for (let i = 0, k = declarations.length; i < k; ++i) {
          let declaration = declarations[i];
          let target = scope;
          if (!declaration.isAny(CommonFlags.Let | CommonFlags.Const)) {
            // `var` is function-scoped
            target = assert(scope.fn.scope);
          }
          target.names.set(declaration.name.text, declaration);
          let initializer = declaration.initializer;
          if (initializer) this.walkExpression(initializer, scope);
        }
        break;
      }
      case NodeKind.Return: {
        let value = (<ReturnStatement>statement).value;
        if (value) this.walkExpression(value, scope);
        break;
      }
      case NodeKind.Throw: {
        this.walkExpression((<ThrowStatement>statement).value, scope);
        break;
      }
      case NodeKind.Void: {
        this.walkExpression((<VoidStatement>statement).expression, scope);
        break;
      }
      case NodeKind.If: {
        let ifStatement = <IfStatement>statement;
        this.walkExpression(ifStatement.condition, scope);
        this.walkBody(ifStatement.ifTrue, scope);
        let ifFalse = ifStatement.ifFalse;
        if (ifFalse) this.walkBody(ifFalse, scope);
        break;
      }
      case NodeKind.While: {
        let whileStatement = <WhileStatement>statement;
        this.walkExpression(whileStatement.condition, scope);
        this.walkBody(whileStatement.body, scope);
        break;
      }
      case NodeKind.Do: {
        // The condition is compiled within the scope of the body
        let doStatement = <DoStatement>statement;
        let body = doStatement.body;
        if (body.kind == NodeKind.Block) {
          let bodyScope = this.walkBlock((<BlockStatement>body).statements, scope);
          this.walkExpression(doStatement.condition, bodyScope);
        } else {
          this.walkStatement(body, scope);
          this.walkExpression(doStatement.condition, scope);
        }
        break;
      }
      case NodeKind.For: {
        let forStatement = <ForStatement>statement;
        let headerScope = new CaptureScope(scope, scope.fn, false);
        this.nodeScopes.set(forStatement, headerScope);
        let initializer = forStatement.initializer;
        if (initializer) this.walkStatement(initializer, headerScope);
        let condition = forStatement.condition;
        if (condition) this.walkExpression(condition, headerScope);
        this.walkBody(forStatement.body, headerScope);
        let incrementor = forStatement.incrementor;
        if (incrementor) this.walkExpression(incrementor, headerScope);
        break;
      }
      case NodeKind.Switch: {
        let switchStatement = <SwitchStatement>statement;
        this.walkExpression(switchStatement.condition, scope);
        let cases = switchStatement.cases;
        for (let i = 0, k = cases.length; i < k; ++i) {
          let case_ = cases[i];
          let label = case_.label;
          if (label) this.walkExpression(label, scope);
          this.walkBlock(case_.statements, scope);
        }
        break;
      }
      case NodeKind.Try: {
        let tryStatement = <TryStatement>statement;
        this.walkBlock(tryStatement.bodyStatements, scope);
        let catchStatements = tryStatement.catchStatements;
        if (catchStatements) {
          let catchScope = new CaptureScope(scope, scope.fn, false);
          this.blockScopes.set(catchStatements, catchScope);
          let catchVariable = tryStatement.catchVariable;
          if (catchVariable) catchScope.names.set(catchVariable.text, catchVariable);
          this.walkStatements(catchStatements, catchScope);
        }
        let finallyStatements = tryStatement.finallyStatements;
        if (finallyStatements) this.walkBlock(finallyStatements, scope);
        break;
      }
      // other statements neither declare bindings nor contain expressions
    }
  }

  private walkExpression(expression: Expression, scope: CaptureScope): void {
    switch (expression.kind) {
      case NodeKind.Identifier: {
        this.resolveIdentifier((<IdentifierExpression>expression).text, scope);
        break;
      }
      case NodeKind.This: {
        this.resolveThis(scope);
        break;
      }
      case NodeKind.Function: {
        let declaration = (<FunctionExpression>expression).declaration;
        let body = declaration.body;
        if (body && !this.functions.has(body)) {
          let fn = new CaptureFunction(scope.fn, declaration.arrowKind != ArrowKind.None, false);
          this.analyzeFunctionLike(fn, body, declaration.signature.parameters, scope);
        }
        break;
      }
      case NodeKind.Assertion: {
        this.walkExpression((<AssertionExpression>expression).expression, scope);
        break;
      }
      case NodeKind.Binary: {
        let binary = <BinaryExpression>expression;
        this.walkExpression(binary.left, scope);
        this.walkExpression(binary.right, scope);
        break;
      }
      case NodeKind.Call: {
        let call = <CallExpression>expression;
        this.walkExpression(call.expression, scope);
        this.walkExpressions(call.args, scope);
        break;
      }
      case NodeKind.Comma: {
        this.walkExpressions((<CommaExpression>expression).expressions, scope);
        break;
      }
      case NodeKind.ElementAccess: {
        let access = <ElementAccessExpression>expression;
        this.walkExpression(access.expression, scope);
        this.walkExpression(access.elementExpression, scope);
        break;
      }
      case NodeKind.InstanceOf: {
        this.walkExpression((<InstanceOfExpression>expression).expression, scope);
        break;
      }
      case NodeKind.Literal: {
        let literal = <LiteralExpression>expression;
        switch (literal.literalKind) {
          case LiteralKind.Array: {
            let elements = (<ArrayLiteralExpression>literal).elementExpressions;
            this.walkExpressions(elements, scope);
            break;
          }
          case LiteralKind.Object: {
            this.walkExpressions((<ObjectLiteralExpression>literal).values, scope);
            break;
          }
          case LiteralKind.Template: {
            let template = <TemplateLiteralExpression>literal;
            let tag = template.tag;
            if (tag) this.walkExpression(tag, scope);
            this.walkExpressions(template.expressions, scope);
            break;
          }
        }
        break;
      }
      case NodeKind.New: {
        this.walkExpressions((<NewExpression>expression).args, scope);
        break;
      }
      case NodeKind.Parenthesized: {
        this.walkExpression((<ParenthesizedExpression>expression).expression, scope);
        break;
      }
      case NodeKind.PropertyAccess: {
        this.walkExpression((<PropertyAccessExpression>expression).expression, scope);
        break;
      }
      case NodeKind.Ternary: {
        let ternary = <TernaryExpression>expression;
        this.walkExpression(ternary.condition, scope);
        this.walkExpression(ternary.ifThen, scope);
        this.walkExpression(ternary.ifElse, scope);
        break;
      }
      case NodeKind.UnaryPostfix: {
        this.walkExpression((<UnaryPostfixExpression>expression).operand, scope);
        break;
      }
      case NodeKind.UnaryPrefix: {
        this.walkExpression((<UnaryPrefixExpression>expression).operand, scope);
        break;
      }
      // other expressions don't reference bindings
    }
  }

  private walkExpressions(expressions: Expression[], scope: CaptureScope): void {
    for (let i = 0, k = expressions.length; i < k; ++i) {
      let expression = expressions[i];
      // array literals may contain omitted expressions represented as `null`
      if (expression) this.walkExpression(expression, scope);
    }
  }

  private resolveIdentifier(name: string, scope: CaptureScope): void {
    let current: CaptureScope | null = scope;
    while (current) {
      let names = current.names;
      if (names.has(name)) {
        let declaringScope = current;
        let declaringFn = declaringScope.fn;
        let fn = scope.fn;
        if (fn != declaringFn) {
          this.captured.set(assert(names.get(name)), declaringScope);
          declaringScope.needsEnv = true;
          let inner: CaptureFunction | null = fn;
          while (inner && inner != declaringFn) {
            inner.needsEnv = true;
            inner = inner.parent;
          }
        }
        return;
      }
      current = current.parent;
    }
    // not a local binding, i.e. a global, function, class etc.
  }

  private resolveThis(scope: CaptureScope): void {
    let fn = scope.fn;
    let provider = fn;
    while (provider.isArrow) {
      let parent = provider.parent;
      if (!parent) return; // reported during compilation
      provider = parent;
    }
    if (provider == fn || !provider.hasThis) return; // own `this`, or reported
    let providerScope = assert(provider.scope);
    providerScope.capturesThis = true;
    providerScope.needsEnv = true;
    let inner: CaptureFunction | null = fn;
    while (inner && inner != provider) {
      inner.needsEnv = true;
      inner.usesThis = true;
      inner = inner.parent;
    }
  }

  /** Tests if the specified declaration's binding is captured by a closure. */
  isCaptured(declaration: Node): bool {
    return this.enabled && this.captured.has(declaration);
  }

  // --- Environments -----------------------------------------------------------------------------

  /** Gets the library class backing environments. */
  get envClassInstance(): Class {
    let cached = this.envClass;
    if (!cached) this.envClass = cached = this.compiler.program.requireClass(CLOSURE_ENV_CLASS);
    return cached;
  }

  /** Ensures the global handing environments to called closures. */
  ensureEnvGlobal(): string {
    let compiler = this.compiler;
    let module = compiler.module;
    if (!module.getGlobal(CLOSURE_ENV_GLOBAL)) {
      let options = compiler.options;
      module.addGlobal(CLOSURE_ENV_GLOBAL, options.sizeTypeRef, true, compiler.makeZero(options.usizeType));
    }
    return CLOSURE_ENV_GLOBAL;
  }

  /** Makes a call to the GC's write barrier, `__link(parent, child, false)`. */
  makeLink(parentExpr: ExpressionRef, childExpr: ExpressionRef): ExpressionRef {
    let compiler = this.compiler;
    let linkInstance = compiler.program.linkInstance;
    compiler.compileFunction(linkInstance);
    return compiler.module.call(linkInstance.internalName, [
      parentExpr,
      childExpr,
      compiler.module.i32(0)
    ], TypeRef.None);
  }

  /** Makes an expression evaluating to the environment of `target` from within `flow`. */
  makeEnvPointer(target: EnvScope, flow: Flow): ExpressionRef {
    let compiler = this.compiler;
    let module = compiler.module;
    let options = compiler.options;
    let sizeTypeRef = options.sizeTypeRef;
    let fn = flow.targetFunction;
    if (target.owner == fn) {
      return module.local_get(target.local.index, sizeTypeRef);
    }
    let current = fn.closureBase;
    let envLocal = fn.closureEnvLocal;
    if (!current || !envLocal) {
      return module.unreachable(); // reported when binding
    }
    let expr = module.local_get(envLocal.index, sizeTypeRef);
    while (current != target) {
      current = current.parent;
      if (!current) return module.unreachable(); // reported when binding
      expr = module.load(options.usizeType.byteSize, false, expr, sizeTypeRef, 0);
    }
    return expr;
  }

  /** Makes a copy of a simple pointer expression, or caches it in a temp. */
  private makeReusable(expr: ExpressionRef, flow: Flow, stmts: ExpressionRef[]): i32 {
    let compiler = this.compiler;
    let module = compiler.module;
    if (getExpressionId(expr) == ExpressionId.LocalGet) {
      return <i32>getLocalGetIndex(expr);
    }
    let temp = flow.getTempLocal(compiler.options.usizeType);
    stmts.push(module.local_set(temp.index, expr, false));
    return temp.index;
  }

  /** Creates the environment of a scope upon entering it. Sets `flow.envScope`. */
  private createScope(syntax: CaptureScope, flow: Flow): EnvScope {
    let compiler = this.compiler;
    let module = compiler.module;
    let program = compiler.program;
    let options = compiler.options;
    let usizeType = options.usizeType;
    let sizeTypeRef = options.sizeTypeRef;
    let ptrSize = usizeType.byteSize;
    let local = flow.getTempLocal(usizeType);
    let parent = flow.envScope;
    let scope = new EnvScope(syntax, flow.targetFunction, parent, local, ptrSize << 1);

    let newInstance = program.newInstance;
    compiler.compileFunction(newInstance);
    let sizeExpr = options.isWasm64 ? module.i64(0) : module.i32(0);
    let maskExpr = module.i32(0);
    scope.sizeExpr = sizeExpr;
    scope.maskExpr = maskExpr;
    let stmts = new Array<ExpressionRef>();
    // env = __new(size, ClosureEnv.id), rooted
    stmts.push(
      module.local_set(local.index,
        module.call(newInstance.internalName, [
          sizeExpr,
          module.i32(this.envClassInstance.id)
        ], sizeTypeRef),
        true
      )
    );
    // env.mask = mask
    stmts.push(
      module.store(4, module.local_get(local.index, sizeTypeRef), maskExpr, TypeRef.I32, ptrSize)
    );
    // env.parent = parent
    if (!parent) {
      if (!this.newZeroesMemory) {
        stmts.push(
          module.store(ptrSize,
            module.local_get(local.index, sizeTypeRef),
            compiler.makeZero(usizeType),
            sizeTypeRef, 0
          )
        );
      }
    } else {
      stmts.push(
        module.store(ptrSize,
          module.local_get(local.index, sizeTypeRef),
          this.makeEnvPointer(parent, flow),
          sizeTypeRef, 0
        )
      );
      stmts.push(
        this.makeLink(
          module.local_get(local.index, sizeTypeRef),
          this.makeEnvPointer(parent, flow)
        )
      );
    }
    scope.allocExpr = module.flatten(stmts, TypeRef.None);
    flow.envScope = scope;
    return scope;
  }

  /** Whether `__new` zeroes memory. Otherwise environments must be zeroed where they are visited. */
  private get newZeroesMemory(): bool {
    return this.compiler.options.runtime == Runtime.Incremental;
  }

  /** Allocates a slot of the specified type. Returns its offset, or `-1` if not possible. */
  private allocSlot(scope: EnvScope, type: Type, reportNode: Node): i32 {
    let compiler = this.compiler;
    let ptrSize = compiler.options.usizeType.byteSize;
    if (type.isExternalReference || type == Type.void) {
      compiler.error(
        DiagnosticCode.Not_implemented_0,
        reportNode.range, "Capturing values of type '" + type.toString() + "'"
      );
      return -1;
    }
    let size = type.byteSize;
    let align = size < 1 ? 1 : size;
    if (type.isManaged && align < ptrSize) align = ptrSize;
    let offset = (scope.nextOffset + align - 1) & ~(align - 1);
    if (type.isManaged) {
      let bit = (offset - (ptrSize << 1)) / ptrSize;
      if (bit >= MAX_MANAGED_SLOTS) {
        compiler.error(
          DiagnosticCode.Not_implemented_0,
          reportNode.range, "More than " + MAX_MANAGED_SLOTS.toString() + " captured references in one scope"
        );
        return -1;
      }
      scope.mask |= 1 << bit;
    }
    scope.nextOffset = offset + size;
    scope.slotOffsets.push(offset);
    scope.slotTypes.push(type);
    return offset;
  }

  /** Finalizes the environment of a scope once all of its declarations have been compiled. */
  finalizeScope(scope: EnvScope | null): void {
    if (!scope) return;
    let compiler = this.compiler;
    let module = compiler.module;
    let options = compiler.options;
    let ptrSize = options.usizeType.byteSize;
    let mask = scope.mask;
    if (mask && !this.newZeroesMemory) {
      // Managed slots are visited even if the binding was never assigned
      let sizeTypeRef = options.sizeTypeRef;
      let envIndex = scope.local.index;
      while (mask) {
        let bit = ctz(mask);
        binaryen._BinaryenBlockAppendChild(scope.allocExpr,
          module.store(ptrSize,
            module.local_get(envIndex, sizeTypeRef),
            compiler.makeZero(options.usizeType),
            sizeTypeRef, (2 + bit) * ptrSize
          )
        );
        mask &= mask - 1;
      }
    }
    let size = (scope.nextOffset + ptrSize - 1) & ~(ptrSize - 1);
    if (options.isWasm64) {
      binaryen._BinaryenConstSetValueI64(scope.sizeExpr, i64_new(size));
    } else {
      binaryen._BinaryenConstSetValueI32(scope.sizeExpr, size);
    }
    binaryen._BinaryenConstSetValueI32(scope.maskExpr, scope.mask);
  }

  /** Finds the environment of the specified syntactic scope within the current function. */
  private findScope(syntax: CaptureScope, flow: Flow): EnvScope | null {
    let current = flow.envScope;
    let fn = flow.targetFunction;
    while (current && current.owner == fn) {
      if (current.syntax == syntax) return current;
      current = current.parent;
    }
    return null;
  }

  /** Binds a local to its slot in the environment of its declaring scope. */
  bindLocal(local: Local, declaration: Node, isConst: bool, flow: Flow): bool {
    let syntax = assert(this.captured.get(declaration));
    let scope = this.findScope(syntax, flow);
    if (!scope) {
      this.compiler.error(
        DiagnosticCode.Not_implemented_0,
        declaration.range, "Closures capturing this declaration"
      );
      return false;
    }
    let offset = this.allocSlot(scope, local.type, declaration);
    if (offset < 0) return false;
    local.envScope = scope;
    local.envOffset = offset;
    local.envConst = isConst;
    return true;
  }

  /**
   * Declares the binding of a captured function declaration before its body
   * compiles, so that it can call itself. Returns the bound local, if any.
   */
  bindFunctionDeclaration(instance: Function, expression: FunctionExpression, flow: Flow): Local | null {
    if (!this.isCaptured(expression)) return null;
    let name = instance.name;
    if (flow.getScopedLocal(name)) return null; // duplicate, reported by the caller
    let type = instance.type;
    let local = flow.addScopedLocal(name, type);
    flow.setLocalFlag(local.index, LocalFlags.Constant | LocalFlags.Initialized);
    this.bindLocal(local, expression, true, flow); // reports
    return local;
  }

  /** Enters a function body, setting up its closure environments. Returns its own environment, if any. */
  enterFunction(instance: Function, flow: Flow, stmts: ExpressionRef[]): EnvScope | null {
    if (!this.enabled) return null;
    let compiler = this.compiler;
    let module = compiler.module;
    let options = compiler.options;
    let prototype = instance.prototype;
    let body = assert(prototype.bodyNode);
    let parameters = prototype.functionTypeNode.parameters;
    let thisType = instance.signature.thisType;
    this.analyzeFunction(body, parameters, thisType != null);

    // Closures cache their environment, handed over by the caller, on entry
    let base = instance.closureBase;
    flow.envScope = base;
    if (base) {
      let envLocal = flow.getTempLocal(options.usizeType);
      instance.closureEnvLocal = envLocal;
      stmts.push(
        module.local_set(envLocal.index,
          module.global_get(this.ensureEnvGlobal(), options.sizeTypeRef),
          true // keeps the environment alive even if the closure object dies
        )
      );
    }

    // Set up the function-level environment if any of its bindings is captured
    let syntax = assert(this.nodeScopes.get(body));
    if (!syntax.needsEnv) return null;
    let scope = this.createScope(syntax, flow);
    stmts.push(scope.allocExpr);
    if (syntax.capturesThis && thisType) {
      scope.thisOffset = this.allocSlot(scope, thisType, body);
      scope.thisType = thisType;
    }
    for (let i = 0, k = parameters.length; i < k; ++i) {
      let parameter = parameters[i];
      if (!this.captured.has(parameter)) continue;
      let local = flow.lookupLocal(parameter.name.text);
      if (!local || local.index < 0) continue;
      let index = local.index;
      if (!this.bindLocal(local, parameter, false, flow)) continue;
      stmts.push(
        this.makeStore(local, module.local_get(index, local.type.toRef()), local.type, false, flow)
      );
    }
    return scope;
  }

  /** Enters a block, creating its environment if any of its bindings is captured. */
  enterBlock(statements: Statement[], flow: Flow): EnvScope | null {
    if (!this.enabled || !this.blockScopes.has(statements)) return null;
    let syntax = assert(this.blockScopes.get(statements));
    if (!syntax.needsEnv) return null;
    let existing = flow.envScope;
    if (existing && existing.syntax == syntax && existing.owner == flow.targetFunction) return null; // already entered
    return this.createScope(syntax, flow);
  }

  /** Enters a scope identified by a node, i.e. a `for` statement's header. */
  enterNode(node: Node, flow: Flow): EnvScope | null {
    if (!this.enabled || !this.nodeScopes.has(node)) return null;
    let syntax = assert(this.nodeScopes.get(node));
    if (!syntax.needsEnv) return null;
    return this.createScope(syntax, flow);
  }

  /** Makes code copying a `for` header's environment before the next iteration. */
  makeIterationCopy(scope: EnvScope, flow: Flow): ExpressionRef {
    let compiler = this.compiler;
    let module = compiler.module;
    let program = compiler.program;
    let options = compiler.options;
    let usizeType = options.usizeType;
    let sizeTypeRef = options.sizeTypeRef;
    let ptrSize = usizeType.byteSize;
    let size = (scope.nextOffset + ptrSize - 1) & ~(ptrSize - 1);
    let oldIndex = scope.local.index;
    let temp = flow.getTempLocal(usizeType);
    let newIndex = temp.index;
    let newInstance = program.newInstance;
    compiler.compileFunction(newInstance);
    let stmts = new Array<ExpressionRef>();
    stmts.push(
      module.local_set(newIndex,
        module.call(newInstance.internalName, [
          options.isWasm64 ? module.i64(size) : module.i32(size),
          module.i32(this.envClassInstance.id)
        ], sizeTypeRef),
        false // no allocations until assigned to the rooted environment local
      )
    );
    stmts.push(
      module.store(4, module.local_get(newIndex, sizeTypeRef), module.i32(scope.mask), TypeRef.I32, ptrSize)
    );
    let parent = scope.parent;
    if (parent) {
      stmts.push(
        module.store(ptrSize,
          module.local_get(newIndex, sizeTypeRef),
          this.makeEnvPointer(parent, flow),
          sizeTypeRef, 0
        )
      );
      stmts.push(
        this.makeLink(module.local_get(newIndex, sizeTypeRef), this.makeEnvPointer(parent, flow))
      );
    }
    let slotOffsets = scope.slotOffsets;
    let slotTypes = scope.slotTypes;
    for (let i = 0, k = slotOffsets.length; i < k; ++i) {
      let offset = slotOffsets[i];
      let type = slotTypes[i];
      let typeRef = type.toRef();
      let byteSize = type.byteSize;
      let load = module.load(byteSize, false, module.local_get(oldIndex, sizeTypeRef), typeRef, offset);
      if (type.isManaged) {
        let valueTemp = flow.getTempLocal(type);
        stmts.push(module.local_set(valueTemp.index, load, false));
        stmts.push(
          module.store(byteSize, module.local_get(newIndex, sizeTypeRef), module.local_get(valueTemp.index, typeRef), typeRef, offset)
        );
        stmts.push(
          this.makeLink(module.local_get(newIndex, sizeTypeRef), module.local_get(valueTemp.index, typeRef))
        );
      } else {
        stmts.push(
          module.store(byteSize, module.local_get(newIndex, sizeTypeRef), load, typeRef, offset)
        );
      }
    }
    stmts.push(
      module.local_set(oldIndex, module.local_get(newIndex, sizeTypeRef), true)
    );
    return module.flatten(stmts, TypeRef.None);
  }

  // --- Loads and stores -------------------------------------------------------------------------

  /** Makes a load of a captured local. */
  makeLoad(local: Local, flow: Flow): ExpressionRef {
    let compiler = this.compiler;
    let type = local.type;
    let ptr = this.makeEnvPointer(assert(local.envScope), flow);
    compiler.currentType = type;
    return compiler.module.load(type.byteSize, type.is(TypeFlags.Signed | TypeFlags.Integer), ptr, type.toRef(), local.envOffset);
  }

  /** Makes a store to a captured local, optionally returning the value. */
  makeStore(local: Local, valueExpr: ExpressionRef, valueType: Type, tee: bool, flow: Flow): ExpressionRef {
    let compiler = this.compiler;
    let module = compiler.module;
    let type = local.type;
    let typeRef = type.toRef();
    let byteSize = type.byteSize;
    let offset = local.envOffset;
    let ptr = this.makeEnvPointer(assert(local.envScope), flow);
    if (!type.isManaged && !tee) {
      compiler.currentType = Type.void;
      return module.store(byteSize, ptr, valueExpr, typeRef, offset);
    }
    let stmts = new Array<ExpressionRef>();
    // The value is not rooted on purpose: nothing allocates until it has been stored
    let valueTemp = flow.getTempLocal(type);
    stmts.push(module.local_set(valueTemp.index, valueExpr, false));
    let ptrIndex = this.makeReusable(ptr, flow, stmts);
    let sizeTypeRef = compiler.options.sizeTypeRef;
    stmts.push(
      module.store(byteSize, module.local_get(ptrIndex, sizeTypeRef), module.local_get(valueTemp.index, typeRef), typeRef, offset)
    );
    if (type.isManaged) {
      stmts.push(
        this.makeLink(module.local_get(ptrIndex, sizeTypeRef), module.local_get(valueTemp.index, typeRef))
      );
    }
    if (tee) {
      stmts.push(module.local_get(valueTemp.index, typeRef));
      compiler.currentType = type;
      return module.flatten(stmts, typeRef);
    }
    compiler.currentType = Type.void;
    return module.flatten(stmts, TypeRef.None);
  }

  // --- Closures ---------------------------------------------------------------------------------

  /** Prepares compilation of a function expression. Returns `false` if an error was reported. */
  prepareClosure(instance: Function, body: Node | null, flow: Flow, reportNode: Node): bool {
    if (!this.enabled || !body || !this.functions.has(body)) return true;
    let fn = assert(this.functions.get(body));
    if (!fn.needsEnv) return true;
    let base = flow.envScope;
    if (!base) {
      this.compiler.error(
        DiagnosticCode.Not_implemented_0,
        reportNode.range, "Closures in this context"
      );
      return false;
    }
    instance.closureBase = base;
    return true;
  }

  /** Makes code creating a closure object for the specified compiled function expression. */
  makeClosure(instance: Function, flow: Flow): ExpressionRef {
    let compiler = this.compiler;
    let module = compiler.module;
    let program = compiler.program;
    let options = compiler.options;
    let usizeType = options.usizeType;
    let sizeTypeRef = options.sizeTypeRef;
    let ptrSize = usizeType.byteSize;
    let stmts = new Array<ExpressionRef>();

    // Store `this` into the providing function's environment if not yet done
    let body = instance.prototype.bodyNode;
    if (body && this.functions.has(body) && assert(this.functions.get(body)).usesThis) {
      let current = flow.envScope;
      let fn = flow.targetFunction;
      while (current && current.owner == fn) {
        let thisOffset = current.thisOffset;
        if (thisOffset >= 0) {
          let thisLocal = flow.lookupLocal(CommonNames.this_);
          if (thisLocal) {
            let thisType = assert(current.thisType);
            stmts.push(
              module.store(ptrSize, module.local_get(current.local.index, sizeTypeRef), module.local_get(thisLocal.index, thisType.toRef()), sizeTypeRef, thisOffset)
            );
            stmts.push(
              this.makeLink(module.local_get(current.local.index, sizeTypeRef), module.local_get(thisLocal.index, thisType.toRef()))
            );
            flow.set(FlowFlags.AccessesThis);
          }
          break;
        }
        current = current.parent;
      }
    }

    // fn = __new(sizeof<Function<T>>, Function<T>.id)
    let rtInstance = assert(compiler.resolver.resolveClass(program.functionPrototype, [ instance.type ]));
    let newInstance = program.newInstance;
    compiler.compileFunction(newInstance);
    let temp = flow.getTempLocal(usizeType);
    let tempIndex = temp.index;
    stmts.push(
      module.local_set(tempIndex,
        module.call(newInstance.internalName, [
          options.isWasm64 ? module.i64(rtInstance.nextMemoryOffset) : module.i32(rtInstance.nextMemoryOffset),
          module.i32(rtInstance.id)
        ], sizeTypeRef),
        false // no allocations until returned
      )
    );
    // fn._index = index
    stmts.push(
      module.store(4, module.local_get(tempIndex, sizeTypeRef), module.i32(this.ensureTableIndex(instance)), TypeRef.I32, rtInstance.offsetof("_index"))
    );
    // fn._env = env
    let base = assert(instance.closureBase);
    stmts.push(
      module.store(ptrSize, module.local_get(tempIndex, sizeTypeRef), this.makeEnvPointer(base, flow), sizeTypeRef, rtInstance.offsetof("_env"))
    );
    stmts.push(
      this.makeLink(module.local_get(tempIndex, sizeTypeRef), this.makeEnvPointer(base, flow))
    );
    stmts.push(
      module.local_get(tempIndex, sizeTypeRef)
    );
    compiler.currentType = instance.type;
    return module.flatten(stmts, sizeTypeRef);
  }

  /** Ensures that the specified function is in the function table and returns its index. */
  ensureTableIndex(instance: Function): i32 {
    let compiler = this.compiler;
    let options = compiler.options;
    if (!options.importTable) {
      compiler.module.ensureFunctionTable(CommonNames.DefaultTable);
    }
    let functionTable = compiler.functionTable;
    let tableBase = options.tableBase;
    if (!tableBase) tableBase = 1; // leave first elem blank
    let index = functionTable.indexOf(instance);
    if (index < 0) {
      index = functionTable.length;
      functionTable.push(instance);
    }
    return tableBase + index;
  }

  /** Makes a load of `this` from within a closure, or returns `0` if not applicable. */
  makeThisLoad(flow: Flow): ExpressionRef {
    if (!this.enabled) return 0;
    let fn = flow.targetFunction;
    if (flow.isInline || !fn.closureBase) return 0;
    let body = fn.prototype.bodyNode;
    if (!body || !this.functions.has(body) || !assert(this.functions.get(body)).usesThis) return 0;
    let current: EnvScope | null = fn.closureBase;
    while (current) {
      if (current.thisOffset >= 0) {
        let thisType = assert(current.thisType);
        let ptr = this.makeEnvPointer(current, flow);
        this.compiler.currentType = thisType;
        return this.compiler.module.load(thisType.byteSize, false, ptr, thisType.toRef(), current.thisOffset);
      }
      current = current.parent;
    }
    return 0;
  }

  // --- Calls ------------------------------------------------------------------------------------

  /** Sets up the varargs stub of a closure, receiving its environment. Returns the caching local. */
  enterVarargsStub(original: Function, stub: Function, stmts: ExpressionRef[]): Local | null {
    let base = original.closureBase;
    if (!base) return null;
    let compiler = this.compiler;
    let module = compiler.module;
    let options = compiler.options;
    let flow = stub.flow;
    stub.closureBase = base;
    flow.outer = original.flow.outer;
    flow.envScope = base;
    let envLocal = flow.getTempLocal(options.usizeType);
    stub.closureEnvLocal = envLocal;
    stmts.push(
      module.local_set(envLocal.index,
        module.global_get(this.ensureEnvGlobal(), options.sizeTypeRef),
        true
      )
    );
    return envLocal;
  }

  /** Makes code handing the environment cached in `envLocal` to a directly called closure. */
  makeEnvRestore(envLocal: Local): ExpressionRef {
    let compiler = this.compiler;
    let module = compiler.module;
    return module.global_set(this.ensureEnvGlobal(),
      module.local_get(envLocal.index, compiler.options.sizeTypeRef)
    );
  }

  /** Wraps the function argument of an indirect call so that it also hands over the environment. */
  makeIndirectCallIndex(functionArg: ExpressionRef, signatureType: Type, flow: Flow, stmts: ExpressionRef[]): ExpressionRef {
    let compiler = this.compiler;
    let module = compiler.module;
    let program = compiler.program;
    let options = compiler.options;
    let sizeTypeRef = options.sizeTypeRef;
    let rtInstance = assert(compiler.resolver.resolveClass(program.functionPrototype, [ signatureType.nonNullableType ]));
    let index = this.makeReusable(functionArg, flow, stmts);
    return module.block(null, [
      module.global_set(this.ensureEnvGlobal(),
        module.load(options.usizeType.byteSize, false,
          module.local_get(index, sizeTypeRef),
          sizeTypeRef, rtInstance.offsetof("_env")
        )
      ),
      module.load(4, false, module.local_get(index, sizeTypeRef), TypeRef.I32, rtInstance.offsetof("_index"))
    ], TypeRef.I32);
  }
}

# Roblox Studio Luau API — Knowledge Base

A reference for the scripting API that Roblox Studio and the Roblox engine give to
Luau code: the language, the built-in globals and libraries, the engine data
types, the `Instance` class tree, the services, and the Studio plugin API.

> **Snapshot.** Built from the engine API dump for client version
> **0.751.0.7511587** (978 classes, 682 enums) and the official
> [Roblox creator-docs](https://github.com/Roblox/creator-docs) reference YAML,
> both taken in **December 2026**. Roblox ships weekly, so members get added
> and deprecated over time. [Appendix E](#appendix-e--sources-and-how-to-refresh)
> explains how to refresh this file.

**Notation used throughout**

| Notation | Meaning |
|---|---|
| `Foo.new(...)` | Static function or constructor (called with `.`) |
| `obj:Method(...)` | Method (called with `:`, passes `obj` as `self`) |
| `obj.Prop` | Property |
| `obj.Event` | Event (`RBXScriptSignal`): `obj.Event:Connect(fn)` |
| *(yields)* | Can suspend the calling thread. Most such methods end in `Async`. |
| *(server)* / *(client)* | Works only on that side of the network |
| *(plugin)* | Needs `PluginSecurity`: plugins and the Studio command bar only |
| ~~Name~~ | Deprecated. [§16](#16-deprecated-apis-and-their-replacements) lists the replacements. |

---

## Contents

1. [Runtime model](#1-runtime-model)
2. [Luau language essentials](#2-luau-language-essentials)
3. [Global functions and variables](#3-global-functions-and-variables)
4. [Standard libraries](#4-standard-libraries)
5. [Engine data types](#5-engine-data-types)
6. [The Instance base class](#6-the-instance-base-class)
7. [Class hierarchy overview](#7-class-hierarchy-overview)
8. [Core services](#8-core-services)
9. [Parts, models, physics and the world](#9-parts-models-physics-and-the-world)
10. [Characters, humanoids and animation](#10-characters-humanoids-and-animation)
11. [Input, camera and UI](#11-input-camera-and-ui)
12. [Networking: remotes and bindables](#12-networking-remotes-and-bindables)
13. [Data, persistence and cross-server APIs](#13-data-persistence-and-cross-server-apis)
14. [Parallel Luau](#14-parallel-luau)
15. [Studio plugin API](#15-studio-plugin-api)
16. [Deprecated APIs and their replacements](#16-deprecated-apis-and-their-replacements)
17. [Common patterns and recipes](#17-common-patterns-and-recipes)
18. [Gotchas and limits](#18-gotchas-and-limits)
- [Appendix A: Services index](#appendix-a--services-index)
- [Appendix B: Creatable classes by branch](#appendix-b--creatable-classes-by-branch)
- [Appendix C: Enum index](#appendix-c--enum-index)
- [Appendix D: Commonly used enums with items](#appendix-d--commonly-used-enums-with-items)
- [Appendix E: Sources and how to refresh](#appendix-e--sources-and-how-to-refresh)

---

## 1. Runtime model

### 1.1 The DataModel tree

Everything in a place is an `Instance` in one tree. The root is the
`DataModel`, which scripts reach through the global `game`. Its direct
children are **services**, which you get with `game:GetService("Name")`.

```
game (DataModel)
├── Workspace            -- the 3D world; also available as the global `workspace`
├── Players              -- one Player object per connected user
├── Lighting
├── ReplicatedFirst      -- replicated to clients before anything else
├── ReplicatedStorage    -- replicated to server and clients; shared modules and remotes
├── ServerScriptService  -- server-only scripts (never replicated)
├── ServerStorage        -- server-only assets (never replicated)
├── StarterGui           -- copied into each Player.PlayerGui
├── StarterPack          -- copied into each Player.Backpack
├── StarterPlayer
│   ├── StarterPlayerScripts     -- copied into Player.PlayerScripts
│   └── StarterCharacterScripts  -- copied into every spawned character
├── Teams, SoundService, TextChatService, ...
```

### 1.2 Script types and `RunContext`

| Class | Runs on | Notes |
|---|---|---|
| `Script` | Server, or client per `RunContext` | `BaseScript.RunContext` is one of `Legacy`, `Server`, `Client`, `Plugin` |
| `LocalScript` | Client | A subclass of `Script` in the current class tree. Runs only in client containers (below). |
| `ModuleScript` | Whoever `require`s it | Runs once per Luau VM (once on the server, once per client) and caches its return value |

Where a script runs depends on its container:

| Container | Replicated to clients | `Script` (Legacy) runs | `LocalScript` runs |
|---|---|---|---|
| `Workspace` | yes | yes | only inside the local player's `Character` |
| `ServerScriptService` | no | yes | — |
| `ServerStorage` | no | no | — |
| `ReplicatedStorage` | yes | no | no |
| `ReplicatedFirst` | yes, first | no | yes |
| `StarterPlayerScripts` → `PlayerScripts` | yes | no | yes |
| `StarterCharacterScripts` → character | yes | yes | yes |
| `StarterGui` → `PlayerGui` | yes | no | yes |
| `StarterPack` → `Backpack` / tools | yes | yes | yes |

A `Script` whose `RunContext` is `Server` or `Client` (anything but `Legacy`)
runs wherever it exists on that side, including `ReplicatedStorage` and
`Workspace`. Set `Enabled = false` to stop it.

### 1.3 Client–server model

- The server is authoritative. Changes a client makes to instances do **not**
  replicate to the server or to other clients. There is one exception:
  physics of parts whose network owner is that client, which includes the
  player's own character.
- Clients and server talk through `RemoteEvent`, `UnreliableRemoteEvent` and
  `RemoteFunction` ([§12](#12-networking-remotes-and-bindables)).
- Some APIs are server-only: `DataStoreService`, `HttpService` requests,
  `MessagingService`, `MemoryStoreService`, `TeleportService:TeleportAsync`,
  `BadgeService:AwardBadgeAsync`, `Player:Kick` on other players, and
  `Player:LoadCharacterAsync`.
- Some are client-only: `Players.LocalPlayer`, `UserInputService` input,
  `ContextActionService`, `Camera` control, `Player:GetMouse()`, and the
  `GuiService` menus.
- `RunService:IsServer()`, `RunService:IsClient()` and `RunService:IsStudio()`
  tell you where you are.
- With **instance streaming** on (`Workspace.StreamingEnabled`), clients only
  have the parts of the world near them. Client code should use
  `WaitForChild` or `ChildAdded` and should not assume a part exists.

### 1.4 Security levels and capabilities

Each API member has a security level. The API dump in this snapshot has these:

| Level | Who can call it |
|---|---|
| `None` | Any script. This is the normal game API. |
| `PluginSecurity` | Studio plugins and the command bar |
| `LocalUserSecurity`, `RobloxScriptSecurity`, `RobloxSecurity`, `NotAccessibleSecurity` | Roblox internal code only. Not available to you. |

Sandboxing: `Instance.Sandboxed` plus `Instance.Capabilities` (a
`SecurityCapabilities` value) limit what scripts under that instance can do.
The capability names include `Basic`, `CreateInstances`, `DataStore`,
`Network`, `Physics`, `Players`, `RemoteEvent`, `UI`, `Input`, `Animation`,
`Audio`, `Chat`, `Monetization`, `Teleport`, `Groups`, `Social`,
`AssetRead`, `LoadOwnedAsset`, `LoadUnownedAsset`, `CSG`, `Environment`,
`Material`, `AvatarAppearance` and others. Build a set with
`SecurityCapabilities.new(Enum.SecurityCapability.X, ...)`.

### 1.5 Thread safety

Every member in the API dump has a thread-safety tag. Parallel code
([§14](#14-parallel-luau)) may only call `Safe` and `ReadSafe` members.

| Tag | Meaning | Member count (this snapshot) |
|---|---|---|
| `Safe` | Callable from parallel (desynchronized) code | ~190 |
| `ReadSafe` | Readable in parallel, writable only in serial | ~3,900 |
| `Unsafe` | Serial phase only | ~4,400 |

---

## 2. Luau language essentials

Roblox scripts are written in **Luau**, Roblox's language derived from Lua 5.1.
It has gradual typing and is sandboxed.

### 2.1 Types

`nil`, `boolean`, `number` (an IEEE-754 double), `string` (immutable bytes),
`table`, `function`, `thread` (a coroutine), `userdata` (engine objects),
`buffer` (a mutable block of bytes), and `vector` (a native 3-component float
vector; on Roblox, `Vector3` values use this type).

`type(v)` returns the Luau base type. `typeof(v)` also knows engine types and
returns names such as `"Instance"`, `"Vector3"`, `"CFrame"` or `"EnumItem"`.

### 2.2 Syntax beyond Lua 5.1

```lua
-- compound assignment
x += 1; x -= 1; x *= 2; x /= 2; x //= 2; x %= 3; x ^= 2; s ..= "!"

-- floor division
local q = 7 // 2              -- 3

-- continue inside loops
for i = 1, 10 do
    if i % 2 == 0 then continue end
end

-- if-expressions
local label = if hp > 0 then "alive" else "dead"

-- string interpolation (backticks)
print(`Player {player.Name} has {hp} HP`)

-- generalized iteration (no pairs/ipairs needed; __iter metamethod supported)
for key, value in someTable do end

-- type annotations, generics, casts
local function sum(list: {number}): number
    local total = 0
    for _, n in list do total += n end
    return total
end
type Point = { x: number, y: number }
export type Result<T> = { ok: boolean, value: T? }
local part = workspace:FindFirstChild("Door") :: BasePart

-- attributes on functions
@native
local function hot(x: number): number return x * x end
```

### 2.3 Script directives (first lines of a script)

| Directive | Effect |
|---|---|
| `--!strict` | Strict type checking |
| `--!nonstrict` | The default lenient checking |
| `--!nocheck` | No type checking |
| `--!native` | Compile the whole script to native code where possible |
| `--!optimize 0/1/2` | Bytecode optimization level |

`Workspace.LuauTypeCheckMode` sets the default mode for the place.

### 2.4 Type system

- The type system has unions `A | B`, intersections `A & B`, optionals `T?`,
  singleton types (`"left" | "right"`), table and array types (`{T}`,
  `{[K]: V}`), function types `(a: number) -> string`, variadics `...T`,
  generic functions `<T>(x: T) -> T`, and `typeof(expr)` in type position.
- Engine classes are types by name, for example `Part`, `Player`,
  `RBXScriptSignal`, `Vector3` or `Enum.KeyCode`.
- The newer type solver adds `read`/`write` property modifiers and
  user-defined `type function`s.

### 2.5 What is removed or sandboxed compared with Lua 5.1

- `io`, `package`, `dofile`, `loadfile` and `string.dump` do not exist. `os`
  has only time functions. There is no `goto`.
- `loadstring` is **disabled by default**. On the server it is enabled by
  `ServerScriptService.LoadStringEnabled`. It cannot load bytecode.
- `getfenv`/`setfenv` work but are deprecated, and they turn off Luau
  optimizations for the script.
- `collectgarbage` only supports `"count"`. `gcinfo()` returns the heap size
  in KB.
- Script timeouts stop scripts that run too long without yielding.

---

## 3. Global functions and variables

### 3.1 Luau globals

| Global | Signature | Description |
|---|---|---|
| `_G` | table | Table shared by all scripts in the same context (server or client) |
| `_VERSION` | string | Interpreter version string |
| `assert` | `(v, msg = "assertion failed!") -> v` | Throws if `v` is `false` or `nil` |
| `error` | `(message, level = 1)` | Throws an error. `level` picks the stack frame for position info. |
| `gcinfo` | `() -> number` | Heap size in KB |
| `getmetatable` | `(t) -> table?` | Respects `__metatable` |
| `setmetatable` | `(t, mt) -> t` | Sets the metatable |
| `ipairs` | `(array) -> iter, array, 0` | Array iteration |
| `pairs` | `(t) -> next, t, nil` | Table iteration |
| `next` | `(t, key?) -> key, value` | Raw iterator |
| `select` | `(index \| "#", ...) -> ...` | Picks varargs or counts them |
| `pcall` | `(f, ...) -> ok, ...` | Protected call |
| `xpcall` | `(f, handler, ...) -> ok, ...` | Protected call with an error handler, for example `debug.traceback` |
| `print` | `(...)` | Writes to the Output window |
| `warn` | `(...)` | Writes a yellow warning to the Output window |
| `rawequal` / `rawget` / `rawset` / `rawlen` | | Skip metamethods |
| `require` | `(ModuleScript \| string \| number) -> any` | Loads a module ([§3.3](#33-require)) |
| `tonumber` | `(v, base = 10) -> number?` | Converts to a number |
| `tostring` | `(v) -> string` | Converts to a string. Uses `__tostring`. |
| `type` | `(v) -> string` | Luau base type |
| `unpack` | `(t, i = 1, j = #t) -> ...` | Same as `table.unpack` |
| `newproxy` | `(addMetatable = false) -> userdata` | Creates a blank userdata |
| `loadstring` | `(src, chunkname?) -> fn?, err?` | Off by default (see §2.5) |
| `collectgarbage` | `("count") -> number` | Only `"count"` is allowed |
| ~~`getfenv`~~ / ~~`setfenv`~~ | | Deprecated |

### 3.2 Roblox globals

| Global | Type / signature | Description |
|---|---|---|
| `game` | `DataModel` | Root of the place |
| `workspace` | `Workspace` | Same as `game:GetService("Workspace")` |
| `script` | `LuaSourceContainer` | The running `Script`, `LocalScript` or `ModuleScript` |
| `plugin` | `Plugin` | The running plugin. Only set in plugin scripts. |
| `shared` | table | Same idea as `_G`: shared within one context |
| `Enum` | `Enums` | All enums, for example `Enum.KeyCode.E` |
| `typeof` | `(v) -> string` | Like `type`, but also knows engine types |
| `tick` | `() -> number` | Unix time from the local clock. Prefer `os.clock()`, `os.time()`, `DateTime.now()` or `workspace:GetServerTimeNow()`. |
| `time` | `() -> number` | Seconds since this game instance started running |
| `settings` | `() -> GlobalSettings` | Studio/engine settings objects |
| `UserSettings` | `() -> UserSettings` | User game settings (client) |
| `PluginManager` | `() -> PluginManager` | Legacy |
| ~~`wait`~~ | `(s = 0.03) -> elapsed, now` | Use `task.wait` |
| ~~`spawn`~~ | `(fn)` | Use `task.spawn` or `task.defer` |
| ~~`delay`~~ | `(s, fn)` | Use `task.delay` |
| ~~`elapsedTime`~~, ~~`version`~~, ~~`printidentity`~~, ~~`stats`~~, ~~`ypcall`~~, ~~`DebuggerManager`~~ | | Legacy |

### 3.3 `require`

```lua
local Util  = require(game.ReplicatedStorage.Shared.Util)   -- by instance
local Util2 = require("./Util")            -- path from script.Parent
local Up    = require("../Shared/Util")    -- path from script.Parent.Parent
local Child = require("@self/Child")       -- path from script itself
local Abs   = require("@game/ReplicatedStorage/Shared/Util") -- path from game
local Pkg   = require(1234567890)          -- published module by asset ID (server only)
```

- A module runs once per VM. Later `require` calls return the **same** cached
  value.
- Require-by-string does **not** wait for the module to exist. Use
  `WaitForChild` and the instance form when replication timing matters.
- A module must return exactly one value.

---

## 4. Standard libraries

### 4.1 `math`

Constants: `math.pi`, `math.tau` (2π), `math.huge` (∞), `math.nan`, `math.e`,
`math.phi` (golden ratio), `math.sqrt2`.

| Function | Notes |
|---|---|
| `abs, ceil, floor, sqrt, exp, log(x, base = e), log10, pow(x, y)` | Basics |
| `sin, cos, tan, asin, acos, atan, atan2(y, x), sinh, cosh, tanh` | Trigonometry, in radians |
| `deg(rad), rad(deg)` | Angle conversion |
| `fmod(x, y), modf(x) -> int, frac, frexp(x) -> m, e, ldexp(m, e)` | Float manipulation |
| `min(...), max(...)` | Variadic |
| `clamp(x, min, max)` | Errors if `min > max` |
| `round(x)` | Rounds half away from zero |
| `sign(x)` | Returns -1, 0 or 1 |
| `lerp(a, b, t)` | Linear interpolation |
| `map(x, inMin, inMax, outMin, outMax)` | Maps `x` from one range to another |
| `isnan(x), isinf(x), isfinite(x)` | Float classification |
| `noise(x, y = 0, z = 0)` | Perlin noise, roughly in [-1, 1] |
| `random([m [, n]])` | `()` gives a float in [0, 1). `(n)` gives an int in [1, n]. `(m, n)` gives an int in [m, n]. |
| `randomseed(x)` | Seeds `math.random`. Use `Random.new()` for separate streams. |

### 4.2 `string`

Strings are 1-indexed. Negative indices count from the end. All functions
also work as methods: `s:upper()`.

| Function | Notes |
|---|---|
| `len(s)`, `#s` | Length in bytes. Use `utf8.len` for codepoints. |
| `sub(s, i = 1, j = -1)` | Substring |
| `upper, lower, reverse, rep(s, n)` | |
| `byte(s, i = 1, j = i) -> ...ints`, `char(...ints)` | Byte conversion |
| `find(s, pattern, init = 1, plain = false) -> start, end, ...captures` | Pass `plain = true` for a literal search |
| `match(s, pattern, init = 1) -> ...captures` | |
| `gmatch(s, pattern) -> iterator` | |
| `gsub(s, pattern, repl, n?) -> string, count` | `repl` can be a string (`%1`), a table or a function |
| `format(fmt, ...)` | `%d %i %u %c %x %X %o %e %E %f %g %G %q %s %%`, plus `%*` (formats with `tostring`) |
| `split(s, sep = ",") -> {string}` | Plain separator, not a pattern |
| `pack(fmt, ...) -> string`, `unpack(fmt, s, pos = 1) -> ...`, `packsize(fmt)` | Binary packing. `buffer` is usually better. |

Patterns are **Lua patterns, not regex**. Classes: `%a %d %l %u %s %w %x %p
%c %g`. Quantifiers: `* + - ?`. Anchors: `^ $`. Sets: `[...]`. Also `%b()`,
`%f[set]`, captures `( )` and position captures `()`.

### 4.3 `table`

| Function | Notes |
|---|---|
| `insert(t, [pos,] value)`, `remove(t, pos = #t) -> value` | Arrays |
| `concat(t, sep = "", i = 1, j = #t)` | Strings and numbers only |
| `sort(t, comp?)` | Not stable. `comp(a, b)` must return a strict "less than". |
| `find(t, value, init = 1) -> index?` | Linear search in an array |
| `create(n, value?)` | Preallocates an array of `n` items |
| `clear(t)` | Removes all keys but keeps capacity |
| `clone(t)` | Shallow copy. Keeps the metatable. Does not copy the frozen state. |
| `freeze(t) -> t`, `isfrozen(t)` | Shallow read-only |
| `move(src, a, b, destIndex, dest = src) -> dest` | Copies a range |
| `pack(...) -> {n = count, ...}`, `unpack(t, i = 1, j = #t)` | Varargs ↔ table |
| `maxn(t)` | Largest positive numeric key |
| ~~`foreach`~~, ~~`foreachi`~~, ~~`getn`~~ | Deprecated |

### 4.4 `task` (the engine scheduler)

| Function | Notes |
|---|---|
| `task.wait(dt = 0) -> elapsed` | Yields until at least the next Heartbeat. No throttling. |
| `task.spawn(fnOrThread, ...) -> thread` | Runs now, in the same frame |
| `task.defer(fnOrThread, ...) -> thread` | Runs at the end of the current resumption cycle |
| `task.delay(seconds, fnOrThread, ...) -> thread` | Runs after a delay |
| `task.cancel(thread)` | Stops a scheduled or suspended thread |
| `task.desynchronize()`, `task.synchronize()` | Switches between the parallel and serial phases (Actors only) |

### 4.5 `coroutine`

`create(f)`, `resume(co, ...) -> ok, ...`, `yield(...)`, `status(co)` (returns
`"running"`, `"suspended"`, `"normal"` or `"dead"`), `wrap(f)`, `running()`,
`isyieldable()`, `close(co) -> ok, err?`, and
`finally(co, callback)`. The `finally` callback runs when the coroutine
finishes, errors or is cancelled, and gets
`("finished", ...)`, `("error", err)` or `("cancelled")`.

When you work with engine yields, use `task.spawn` or `task.defer` rather than
bare `coroutine.resume`. The scheduler-aware functions report errors properly.

### 4.6 `bit32`

`band, bor, bxor, bnot, btest` (variadic), `lshift, rshift, arshift,
lrotate, rrotate`, `extract(n, field, width = 1)`,
`replace(n, v, field, width = 1)`, `countlz, countrz`, `byteswap`. They work
on 32-bit unsigned integers.

### 4.7 `buffer`

Fixed-size, mutable, **little-endian** binary storage. Offsets start at 0.
Reading or writing out of bounds throws an error. Buffers can be sent through
remotes and saved in DataStores. The receiver gets a copy.

| Group | Functions |
|---|---|
| Create and convert | `create(size)`, `fromstring(s)`, `tostring(b)`, `len(b)` |
| Integers | `readi8/u8/i16/u16/i32/u32(b, off)`, `writei8/u8/i16/u16/i32/u32(b, off, v)` |
| Floats | `readf32/f64`, `writef32/f64` |
| Vectors | `readvectorf32x2/x3`, `writevectorf32x2/x3` |
| Bits | `readbits(b, bitOffset, bitCount)`, `writebits(b, bitOffset, bitCount, v)` (0–32 bits) |
| Strings | `readstring(b, off, count)`, `writestring(b, off, s, count?)` |
| Bulk | `copy(target, tOff, source, sOff = 0, count?)`, `fill(b, off, value, count?)` |

### 4.8 `vector`

These work on the native `vector` type (that is, `Vector3` values):
`vector.create(x, y, z)`, `vector.zero`, `vector.one`, `magnitude`,
`normalize`, `cross`, `dot`, `angle(a, b, axis?)`, `floor`, `ceil`, `abs`,
`sign`, `clamp`, `lerp(a, b, t)`, `max(...)`, `min(...)`. Components are
`x/X`, `y/Y` and `z/Z`, and they are read-only.

### 4.9 `utf8`

`char(...codepoints)`, `codes(s)` (an iterator of `pos, codepoint`),
`codepoint(s, i = 1, j = i)`, `len(s, i = 1, j = -1)`, `offset(s, n, i?)`,
`graphemes(s, i?, j?)` (an iterator of grapheme clusters),
`nfcnormalize(s)`, `nfdnormalize(s)`, and the constant `utf8.charpattern`.

### 4.10 `os` (sandboxed)

| Function | Notes |
|---|---|
| `os.time(t?) -> int` | Unix seconds. Builds a time from a date table when one is given. |
| `os.clock() -> number` | High-resolution time for benchmarking |
| `os.date(fmt = "%c", t?)` | `"*t"` / `"!*t"` return a table. Prefer `DateTime` for new code. |
| `os.difftime(t2, t1)` | Difference in seconds |

### 4.11 `debug`

| Function | Notes |
|---|---|
| `traceback([thread,] msg?, level = 1)` | Stack trace string |
| `info([thread,] level \| fn, options)` | Options string uses `s` (source), `l` (line), `n` (name), `a` (arity, variadic), `f` (function) |
| `profilebegin(label)`, `profileend()` | MicroProfiler labels |
| `setmemorycategory(tag)`, `resetmemorycategory()`, `getmemorycategory()` | Memory tagging for the Developer Console |
| `dumpcodesize()` | Native code size report |

---

## 5. Engine data types

Engine data types are **immutable values**, unlike `Instance`s, which are
references. To change one, build a new value:
`part.Position = part.Position + Vector3.new(0, 1, 0)`.

### 5.1 Geometry

**`Vector3`**: a 3D vector

| Kind | Members |
|---|---|
| Constructors | `Vector3.new(x = 0, y = 0, z = 0)`, `Vector3.FromNormalId(Enum.NormalId)`, `Vector3.FromAxis(Enum.Axis)` |
| Constants | `Vector3.zero`, `Vector3.one`, `Vector3.xAxis`, `Vector3.yAxis`, `Vector3.zAxis` |
| Properties | `X, Y, Z, Magnitude, Unit` |
| Methods | `:Dot(v)`, `:Cross(v)`, `:Angle(v, axis?)`, `:Lerp(goal, alpha)`, `:FuzzyEq(v, eps = 1e-5)`, `:Abs()`, `:Ceil()`, `:Floor()`, `:Sign()`, `:Max(...)`, `:Min(...)` |
| Operators | `+ - * /` and `//` with another `Vector3` or a number, unary `-`, `==` |

**`Vector2`**: `Vector2.new(x, y)`. Constants `zero`, `one`, `xAxis`, `yAxis`.
Properties `X, Y, Magnitude, Unit`. Methods `:Dot`, `:Cross(v) -> number`,
`:Angle(v, isSigned = false)`, `:Lerp`, `:FuzzyEq`, `:Abs`, `:Ceil`, `:Floor`,
`:Sign`, `:Max`, `:Min`. Same operators as `Vector3`.

**`Vector3int16`**, **`Vector2int16`**: integer vectors in the signed 16-bit
range, with `+ - * /`.

**`CFrame`**: a coordinate frame (position plus rotation)

| Kind | Members |
|---|---|
| Constructors | `CFrame.new()`, `CFrame.new(pos)`, `CFrame.new(x, y, z)`, `CFrame.new(x, y, z, qX, qY, qZ, qW)`, `CFrame.new(x, y, z, R00…R22)`, `CFrame.lookAt(at, target, up = yAxis)`, `CFrame.lookAlong(at, direction, up = yAxis)`, `CFrame.fromRotationBetweenVectors(from, to)`, `CFrame.Angles(rx, ry, rz)` (same as `fromEulerAnglesXYZ`), `CFrame.fromEulerAngles(rx, ry, rz, order = XYZ)`, `CFrame.fromEulerAnglesYXZ`, `CFrame.fromOrientation(rx, ry, rz)` (YXZ), `CFrame.fromAxisAngle(axis, r)`, `CFrame.fromMatrix(pos, vX, vY, vZ?)` |
| Constant | `CFrame.identity` |
| Properties | `Position, Rotation, X, Y, Z, LookVector, RightVector, UpVector, XVector, YVector, ZVector` |
| Methods | `:Inverse()`, `:Lerp(goal, alpha)`, `:Orthonormalize()`, `:ToWorldSpace(cf...)`, `:ToObjectSpace(cf...)`, `:PointToWorldSpace(v...)`, `:PointToObjectSpace(v...)`, `:VectorToWorldSpace(v...)`, `:VectorToObjectSpace(v...)`, `:GetComponents()`, `:ToEulerAngles(order?)`, `:ToEulerAnglesXYZ()`, `:ToEulerAnglesYXZ()`, `:ToOrientation()`, `:ToAxisAngle()`, `:FuzzyEq(cf, eps)`, `:AngleBetween(cf)` |
| Operators | `CFrame * CFrame -> CFrame` (composition), `CFrame * Vector3 -> Vector3` (transforms a point), `CFrame ± Vector3 -> CFrame` (translation) |

Angles are in **radians**. Convert with `math.rad(degrees)`.

**`Ray`**: `Ray.new(origin, direction)`. Properties `Origin, Direction, Unit`.
Methods `:ClosestPoint(p)`, `:Distance(p)`.

**`Region3`**: `Region3.new(min, max)`. Properties `CFrame, Size`.
Method `:ExpandToGrid(res)`. **`Region3int16`**: `Min, Max`. Mostly used by
Terrain APIs.

**`Rect`**: `Rect.new(min, max)` or `Rect.new(minX, minY, maxX, maxY)`.
Properties `Min, Max, Width, Height`.

### 5.2 Spatial query types

**`RaycastParams`** (`RaycastParams.new()`)

| Property | Notes |
|---|---|
| `FilterDescendantsInstances: {Instance}` + `FilterType: Enum.RaycastFilterType` (`Exclude` / `Include`) | Classic filter. `:AddToFilter(inst \| {inst})` appends. |
| `ExcludeInstances: {Instance}?`, `IncludeInstances: {Instance}?` | Newer, separate include and exclude lists |
| `IgnoreWater`, `CollisionGroup`, `RespectCanCollide`, `BruteForceAllSlow` | |
| `Margin`, `SizeGradient` | For shape casts: grows or tapers the swept shape |

**`RaycastResult`**: `Instance` (a `BasePart` or `Terrain`), `Position`,
`Normal`, `Distance`, `Material`.

**`OverlapParams`**: the same filtering fields, plus `MaxParts`, `Tolerance`,
`CollisionGroup`, `RespectCanCollide` and `BruteForceAllSlow`.

### 5.3 Color

| Type | Members |
|---|---|
| `Color3` | `Color3.new(r, g, b)` (0–1), `Color3.fromRGB(0–255…)`, `Color3.fromHSV(h, s, v)`, `Color3.fromHex("#rrggbb")`. Properties `R, G, B`. Methods `:Lerp`, `:ToHSV()`, `:ToHex()`, `:GetLuminance()`, `:GetContrastRatio(c)`, `:GetContrastingColor(...)` |
| `BrickColor` | `BrickColor.new(number \| name \| r, g, b \| Color3)`, `BrickColor.palette(i)`, `BrickColor.random()`, plus named shortcuts (`BrickColor.Red()`, …). Properties `Number, Name, Color, r, g, b` |
| `ColorSequence` | `ColorSequence.new(c)`, `ColorSequence.new(c0, c1)`, `ColorSequence.new({ColorSequenceKeypoint})`. Property `Keypoints` |
| `ColorSequenceKeypoint` | `.new(time, color)`. Properties `Time, Value` |

### 5.4 Numeric ranges and sequences

`NumberRange.new(min, max?)` has `Min, Max`. `NumberSequence.new(n)`,
`NumberSequence.new(n0, n1)` or `NumberSequence.new({keypoints})` has
`Keypoints`. `NumberSequenceKeypoint.new(time, value, envelope?)` has
`Time, Value, Envelope`. Particles, beams and trails use these.

### 5.5 UI layout types

| Type | Members |
|---|---|
| `UDim` | `UDim.new(scale, offset)`. Properties `Scale, Offset`. Operators `+ -` |
| `UDim2` | `UDim2.new(xS, xO, yS, yO)`, `UDim2.new(UDim, UDim)`, `UDim2.fromScale(x, y)`, `UDim2.fromOffset(x, y)`. Properties `X, Y, Width, Height`. Method `:Lerp`. Operators `+ -` |
| `Font` | `Font.new(familyContent, weight?, style?)`, `Font.fromEnum(Enum.Font.X)`, `Font.fromName("GothamSSm", weight?, style?)`, `Font.fromId(id, ...)`. Properties `Family, Weight, Style, Bold` |
| `Path2DControlPoint` | `.new(pos: UDim2, leftTangent?, rightTangent?)` |

### 5.6 Time and randomness

**`DateTime`** (always use this for wall-clock time)

| Kind | Members |
|---|---|
| Constructors | `DateTime.now()`, `fromUnixTimestamp(s)`, `fromUnixTimestampMillis(ms)`, `fromUniversalTime(y, mo, d, h, mi, s, ms)`, `fromLocalTime(...)`, `fromIsoDate("2026-12-15T10:00:00Z")` |
| Properties | `UnixTimestamp`, `UnixTimestampMillis` |
| Methods | `:ToUniversalTime()`, `:ToLocalTime()` (both return a table of `Year, Month, Day, Hour, Minute, Second, Millisecond`), `:ToIsoDate()`, `:FormatUniversalTime(fmt, locale)`, `:FormatLocalTime(fmt, locale)` (moment.js-style tokens such as `"LLL"`) |

**`Random`**: `Random.new(seed?)`. Methods `:NextInteger(min, max)`,
`:NextNumber([min, max])`, `:NextUnitVector()`, `:Shuffle(t)`, `:Clone()`.

### 5.7 Animation and tweening values

- `TweenInfo.new(time = 1, easingStyle = Quad, easingDirection = Out,
  repeatCount = 0, reverses = false, delayTime = 0)`. Set `repeatCount = -1`
  to loop forever.
- `FloatCurveKey.new(time, value, interp?)` and
  `ValueCurveKey.new(time, value, interp?)` hold keys for `FloatCurve` and
  `ValueCurve` instances.

### 5.8 Signals

**`RBXScriptSignal`** (events)

| Method | Notes |
|---|---|
| `:Connect(fn) -> RBXScriptConnection` | Calls `fn` on every fire |
| `:Once(fn) -> RBXScriptConnection` | Calls `fn` on the next fire, then disconnects |
| `:Wait() -> ...args` | Yields until the next fire |
| `:ConnectParallel(fn)` | Runs `fn` in the parallel phase (Actors only) |

**`RBXScriptConnection`**: `.Connected` and `:Disconnect()`. Connections to an
instance's events are cleaned up when the instance is `Destroy()`ed.

### 5.9 Misc value types

| Type | Purpose |
|---|---|
| `Enum`, `EnumItem`, `Enums` | `Enum.Material:GetEnumItems()`, `Enum.KeyCode:FromName("E")`, `Enum.KeyCode:FromValue(101)`. An item has `.Name`, `.Value` and `.EnumType`. `Enum:GetEnums()` lists them all. |
| `Content` | Reference to an asset or object: `Content.fromUri("rbxassetid://123")`, `Content.fromAssetId(123)`, `Content.fromObject(editableImage)`, `Content.none`. Properties `SourceType`, `Uri`, `Object`. Used by the newer `*Content` properties. |
| `PhysicalProperties` | `.new(Enum.Material)` or `.new(density, friction, elasticity, frictionWeight?, elasticityWeight?, acousticAbsorption?)` |
| `Faces`, `Axes` | Sets of faces and axes (`Faces.new(Enum.NormalId.Top, ...)`) |
| `PathWaypoint` | `Position`, `Action` (`Walk`, `Jump`, `Custom`), `Label` |
| `SharedTable` | Table-like value that can be shared between Actors ([§14](#14-parallel-luau)) |
| `SecurityCapabilities` | Capability sets ([§1.4](#14-security-levels-and-capabilities)) |
| `CatalogSearchParams` | Input to `AvatarEditorService:SearchCatalogAsync` |
| `DockWidgetPluginGuiInfo` | Plugin dock-widget setup ([§15](#15-studio-plugin-api)) |
| `Instance` (the constructor table) | `Instance.new(className, parent?)`, `Instance.fromExisting(inst)` |

Other value types you will meet in properties: `ContentId` (an asset-URL
string such as `"rbxassetid://123"`), `ProtectedString` (script source),
`OptionalCoordinateFrame`, `User` (the newer user-ID value type that
`userId` parameters accept), and `Secret` (from `HttpService:GetSecret`).

---

## 6. The Instance base class

Every engine object derives from `Instance`. `Instance` derives from `Object`,
which provides `ClassName`, `:IsA(className)`, `.Changed` and
`:GetPropertyChangedSignal(prop)`.

**Creating and destroying**

```lua
local part = Instance.new("Part")      -- set properties first, then Parent (faster)
part.Name = "Platform"
part.Parent = workspace
local copy = part:Clone()              -- deep copy of Archivable descendants
part:Destroy()                         -- sets Parent to nil, locks Parent, disconnects events
```

| Member | Notes |
|---|---|
| **Properties** | |
| `Name: string` | Not unique. Siblings can share a name. |
| `Parent: Instance?` | Setting it moves the instance. Setting it to `nil` removes it from the tree but keeps it alive. |
| `Archivable: bool` | If false, `Clone()` and place saving skip the instance |
| `ClassName: string` (read-only) | Exact class name |
| `Capabilities: SecurityCapabilities`, `Sandboxed: bool` | Script sandboxing |
| **Hierarchy** | |
| `:GetChildren() -> {Instance}` | Direct children |
| `:GetDescendants() -> {Instance}` | All descendants |
| `:FindFirstChild(name, recursive = false)` | Returns `nil` if not found |
| `:FindFirstChildOfClass(className)` | Exact class match |
| `:FindFirstChildWhichIsA(className, recursive = false)` | Respects inheritance (`IsA`) |
| `:FindFirstAncestor(name)`, `:FindFirstAncestorOfClass(c)`, `:FindFirstAncestorWhichIsA(c)` | Walks up the tree |
| `:FindFirstDescendant(name)` | Depth-first search by name |
| `:WaitForChild(name, timeout?) -> Instance?` | *(yields)* Waits until the child exists. Warns after 5 s if there is no timeout. Returns `nil` on timeout. |
| `:QueryDescendants(selector) -> {Instance}` | Finds descendants matching a selector string, using the `StyleRule` grammar: `ClassName`, `.Tag`, `#Name`, `[Property = value]`, `[$Attribute = value]`, plus combinators such as `>` |
| `:IsAncestorOf(inst)`, `:IsDescendantOf(inst)` | Tree tests |
| `:GetFullName()` | For example `"Workspace.Model.Part"` |
| `:ClearAllChildren()` | `Destroy()` on every child |
| `:GetActor() -> Actor?` | The nearest `Actor` ancestor |
| **Attributes** (custom key/value data that replicates; names are up to 100 alphanumeric/`._-/` characters and must not start with `RBX`) | |
| `:SetAttribute(name, value)` | `value` can be `nil`, a boolean, number, string, `UDim`, `UDim2`, `BrickColor`, `Color3`, `Vector2`, `Vector3`, `CFrame`, `NumberSequence`, `ColorSequence`, `NumberRange`, `Rect` or `Font`. Setting `nil` removes the attribute. |
| `:GetAttribute(name)`, `:GetAttributes() -> {[string]: any}` | |
| `:GetAttributeChangedSignal(name)`, `.AttributeChanged(name)` | |
| **Tags** (same as `CollectionService`) | |
| `:AddTag(tag)`, `:RemoveTag(tag)`, `:HasTag(tag)`, `:GetTags()` | |
| **Styling** | |
| `:GetStyled(prop, selector?)`, `:GetStyledPropertyChangedSignal(prop)`, `.StyledPropertiesChanged` | Values resolved through `StyleSheet` / `StyleRule` |
| **Other** | |
| `:IsPropertyModified(prop)`, `:ResetPropertyToDefault(prop)` | |
| `:GetDebugId(scope = 4)` | *(plugin)* |
| **Events** | |
| `.ChildAdded(child)`, `.ChildRemoved(child)` | |
| `.DescendantAdded(desc)`, `.DescendantRemoving(desc)` | |
| `.AncestryChanged(child, parent)` | |
| `.Destroying()` | Fires before the instance is destroyed |
| `.Changed(prop)` | On most classes, fires with the property name. On `ValueBase` objects it fires with the new value. |

**Accessing children by name.** `parent.ChildName` works, but properties take
precedence over children, so a child named `Name` is not reachable this way.
Use `parent:FindFirstChild("X")` when the child might be missing, and
`WaitForChild` across replication boundaries.

---

## 7. Class hierarchy overview

These are the main branches. Abstract classes (marked *) cannot be created
with `Instance.new`. [Appendix B](#appendix-b--creatable-classes-by-branch)
lists every creatable class.

```
Object*
└── Instance*
    ├── ServiceProvider* ─ DataModel (game)
    ├── PVInstance*                         -- has GetPivot / PivotTo
    │   ├── BasePart*
    │   │   ├── FormFactorPart* ─ Part (─ Seat, SpawnLocation), WedgePart, CornerWedgePart, TrussPart
    │   │   ├── TriangleMeshPart* ─ MeshPart, PartOperation (─ UnionOperation, IntersectOperation, NegateOperation)
    │   │   ├── Terrain
    │   │   └── VehicleSeat, ...
    │   ├── Model
    │   │   ├── WorldRoot* ─ Workspace, WorldModel
    │   │   ├── Actor
    │   │   └── BackpackItem* ─ Tool
    │   └── Camera
    ├── LuaSourceContainer* ─ BaseScript* ─ Script ─ LocalScript;  ModuleScript
    ├── GuiBase* ─ GuiBase2d* ─ GuiObject* ─ Frame, ScrollingFrame, CanvasGroup, TextLabel, TextButton,
    │                                        TextBox, ImageLabel, ImageButton, ViewportFrame, VideoFrame
    │                         ─ LayerCollector* ─ ScreenGui, BillboardGui, SurfaceGui
    ├── UIBase* ─ UIComponent* ─ UICorner, UIStroke, UIGradient, UIPadding, UIScale, UIListLayout,
    │                            UIGridLayout, UIPageLayout, UITableLayout, UIFlexItem, UISizeConstraint, ...
    ├── Constraint* ─ AlignPosition, AlignOrientation, LinearVelocity, AngularVelocity, VectorForce, Torque,
    │                 HingeConstraint, BallSocketConstraint, RopeConstraint, RodConstraint, SpringConstraint,
    │                 PrismaticConstraint, CylindricalConstraint, RigidConstraint, PlaneConstraint, ...
    ├── JointInstance* ─ Weld, Motor (─ Motor6D);  WeldConstraint, NoCollisionConstraint
    ├── Attachment (─ Bone)
    ├── BaseRemoteEvent* ─ RemoteEvent, UnreliableRemoteEvent;  RemoteFunction, BindableEvent, BindableFunction
    ├── ValueBase* ─ BoolValue, IntValue, NumberValue, StringValue, ObjectValue, Vector3Value, CFrameValue, ...
    ├── Humanoid, HumanoidDescription, Animator, Animation, AnimationController, AnimationTrack*
    ├── Sound, SoundGroup, SoundEffect* ─ ...;  Audio* graph (AudioPlayer, AudioEmitter, AudioListener, Wire, ...)
    ├── Light* ─ PointLight, SpotLight, SurfaceLight;  PostEffect* ─ BloomEffect, BlurEffect, ColorCorrectionEffect, ...
    ├── ParticleEmitter, Beam, Trail, Fire, Smoke, Sparkles, Explosion, Highlight
    ├── FaceInstance* ─ Decal, Texture;  SurfaceAppearance;  DataModelMesh* ─ SpecialMesh, BlockMesh
    ├── ProximityPrompt, ClickDetector (─ DragDetector), Dialog, DialogChoice
    ├── InputAction, InputBinding, InputContext   -- the newer Input Action System
    ├── Folder, Configuration, Team, Player, Backpack, PlayerGui, PlayerScripts
    └── <services: Players, Lighting, ReplicatedStorage, ...>
```

---

## 8. Core services

Always get services with `game:GetService("ClassName")`. It creates the
service if needed and does not depend on the instance's `Name`.

### 8.1 `Players`

| Member | Notes |
|---|---|
| `LocalPlayer: Player` | *(client)* The local player. `nil` on the server. |
| `MaxPlayers`, `PreferredPlayers`, `RespawnTime`, `CharacterAutoLoads`, `BanningEnabled` | |
| `:GetPlayers() -> {Player}` | |
| `:GetPlayerByUserId(id)`, `:GetPlayerFromCharacter(model)` | |
| `:GetNameFromUserIdAsync(id)`, `:GetUserIdFromNameAsync(name)` | *(yields)* |
| `:GetUserThumbnailAsync(id, ThumbnailType, ThumbnailSize) -> url, isReady` | *(yields)* |
| `:GetFriendsAsync(id) -> FriendPages` | *(yields)* |
| `:GetHumanoidDescriptionFromUserIdAsync(id)`, `:GetHumanoidDescriptionFromOutfitIdAsync(id)` | *(yields)* |
| `:CreateHumanoidModelFromDescriptionAsync(desc, rigType)`, `:CreateHumanoidModelFromUserIdAsync(id)` | *(yields)* |
| `:BanAsync(config)`, `:UnbanAsync(config)`, `:GetBanHistoryAsync(id)` | *(server, yields)* Ban API. `config` holds `UserIds`, `Duration`, `DisplayReason`, `PrivateReason`, `ExcludeAltAccounts` and `ApplyToUniverse`. |
| `.PlayerAdded(player)` | Also handle players who joined before you connected |
| `.PlayerRemoving(player, reason: Enum.PlayerExitReason)` | Save data here (and in `BindToClose`) |
| `.PlayerMembershipChanged(player)`, `.UserSubscriptionStatusChanged(player, subId)` | |

### 8.2 `Player`

| Member | Notes |
|---|---|
| `UserId`, `Name`, `DisplayName`, `AccountAge`, `HasVerifiedBadge`, `HasRobloxSubscription` | Identity |
| `Character: Model?`, `RespawnLocation`, `Team`, `TeamColor`, `Neutral` | |
| `CameraMode`, `CameraMinZoomDistance`, `CameraMaxZoomDistance`, `DevComputerMovementMode`, `DevTouchMovementMode`, `DevEnableMouseLock`, `AutoJumpEnabled` | Camera and control settings |
| `ReplicationFocus`, `:AddReplicationFocus(part)`, `:RequestStreamAroundAsync(pos, timeout?)` | Streaming |
| `:LoadCharacterAsync()`, `:LoadCharacterWithHumanoidDescriptionAsync(desc)` | *(server, yields)* Spawns the character |
| `:Kick(message?)` | Removes the player |
| `:GetMouse() -> Mouse` | *(client)* Legacy mouse API |
| `:GetNetworkPing() -> seconds` | |
| `:GetJoinData() -> table` | Teleport/launch data: `SourcePlaceId`, `TeleportData`, `LaunchData`, ... |
| `:IsInGroupAsync(groupId)`, `:IsFriendsWithAsync(userId)`, `:GetFriendsOnlineAsync(max = 200)` | *(yields)* For group ranks and roles, use `GroupService:GetRolesInGroupAsync`. |
| `:IsVerified(level?)`, `:DistanceFromCharacter(point)`, `:Move(dir, relativeToCamera?)` | |
| Children | `Backpack`, `PlayerGui` *(client)*, `PlayerScripts` *(client)*, `StarterGear` |
| `.CharacterAdded(model)`, `.CharacterRemoving(model)`, `.CharacterAppearanceLoaded(model)` | |
| `.Chatted(message, recipient)`, `.Idled(seconds)`, `.OnTeleport(state, placeId, spawnName)` | |

### 8.3 `RunService`

| Member | Notes |
|---|---|
| `:IsServer()`, `:IsClient()`, `:IsStudio()`, `:IsRunning()`, `:IsRunMode()`, `:IsEdit()` | Where and how the code is running |
| `FrameNumber` | Frame counter |
| `.PreRender(dt)` | *(client)* Before the frame renders (replaces `RenderStepped`) |
| `.PreAnimation(dt)` | Before animations step |
| `.PreSimulation(dt)` | Before physics (replaces `Stepped`) |
| `.PostSimulation(dt)` | After physics (replaces `Heartbeat`) |
| `.Heartbeat(dt)`, `.Stepped(time, dt)`, `.RenderStepped(dt)` | Still work. These are the older names. |
| `:BindToRenderStep(name, priority, fn)`, `:UnbindFromRenderStep(name)` | *(client)* Ordered render-step callbacks. Priorities come from `Enum.RenderPriority`. |
| `:BindToSimulation(fn, freq = Hz60, priority?)`, `:BindToAnimation(...)` and their `…Parallel` variants | Fixed-frequency callbacks (`Enum.StepFrequency`: `Hz60`, `Hz30`, `Hz15`, `Hz10`, `Hz5`, `Hz1`). Return a connection. |
| `:SetPredictionMode(inst, mode)`, `:GetPredictionStatus(inst)`, `:IsResimulating()`, `.Misprediction`, `.Rollback` | Server-authority and client-prediction features |

### 8.4 `TweenService`

```lua
local TweenService = game:GetService("TweenService")
local info = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tween = TweenService:Create(part, info, { Position = Vector3.new(0, 10, 0), Transparency = 0.5 })
tween:Play()
tween.Completed:Wait()
```

| Member | Notes |
|---|---|
| `:Create(instance, TweenInfo, goals) -> Tween` | Tweens number, bool, `CFrame`, `Color3`, `Vector2/3`, `UDim`, `UDim2`, `Rect`, `NumberRange`, `EnumItem` and other properties |
| `:GetValue(alpha, EasingStyle, EasingDirection) -> number` | Evaluates an easing curve |
| `:SmoothDamp(current, target, velocity, smoothTime, maxSpeed?, dt?) -> (value, newVelocity)` | Critically damped smoothing |
| `Tween:Play()`, `:Pause()`, `:Cancel()`, `.PlaybackState`, `.Completed(state)` | |

### 8.5 `CollectionService` (tags)

`:AddTag(inst, tag)`, `:RemoveTag(inst, tag)`, `:HasTag(inst, tag)`,
`:GetTags(inst)`, `:GetTagged(tag) -> {Instance}`, `:GetAllTags()`,
`:GetInstanceAddedSignal(tag)`, `:GetInstanceRemovedSignal(tag)`,
`.TagAdded(tag)`, `.TagRemoved(tag)`. There is also the newer
`:CreateCollection(query, root?) -> CollectionHandle` and
`:GetCollections(inst)`. Tags replicate. Use them for component-style code.

### 8.6 `HttpService` *(server; enable `HttpEnabled` in Game Settings)*

| Member | Notes |
|---|---|
| `:JSONEncode(value) -> string`, `:JSONDecode(json) -> any` | Work without `HttpEnabled` |
| `:GenerateGUID(wrapInBraces = true)`, `:UrlEncode(s)` | Work without `HttpEnabled` |
| `:GetAsync(url, nocache?, headers?)`, `:PostAsync(url, data, contentType?, compress?, headers?)` | *(yields)* |
| `:RequestAsync({Url, Method, Headers, Body, Compress}) -> {Success, StatusCode, StatusMessage, Headers, Body}` | *(yields)* The general-purpose request method |
| `:GetSecret(key) -> Secret` | Reads secrets stored in the experience's settings. Can be concatenated into headers without exposing the value. |
| `:CreateWebStreamClient(Enum.WebStreamClientType, options)` | Streaming responses such as SSE |
| `:RequestAccessTokenScopesAsync(scopes)` | OAuth token scopes |

Roblox's own web domains (`*.roblox.com`) are blocked. Use Open Cloud
endpoints where they are supported.

### 8.7 Other services at a glance

| Service | What it gives you (main members) |
|---|---|
| `Workspace` | The 3D world. Spatial queries ([§9.4](#94-spatial-queries-worldroot)), `CurrentCamera`, `Gravity`, `Terrain`, `StreamingEnabled` and streaming radii, `:GetServerTimeNow()` (clock synced between server and clients), `:GetRealPhysicsFPS()`, `FallenPartsDestroyHeight`, `GlobalWind`, `AirDensity` |
| `Lighting` | `ClockTime`, `TimeOfDay`, `Brightness`, `Ambient`, `OutdoorAmbient`, `FogColor/FogStart/FogEnd`, `GlobalShadows`, `ExposureCompensation`, `GeographicLatitude`, `LightingStyle`, `:GetSunDirection()`, `:GetMoonDirection()`, `:GetMinutesAfterMidnight()`. Children: `Sky`, `Atmosphere`, `Clouds` (under Terrain) and post effects. |
| `ReplicatedStorage` / `ReplicatedFirst` / `ServerStorage` / `ServerScriptService` | Containers ([§1.2](#12-script-types-and-runcontext)). `ReplicatedFirst:RemoveDefaultLoadingScreen()` hides the default loading screen. |
| `StarterGui` | `:SetCoreGuiEnabled(Enum.CoreGuiType, bool)`, `:GetCoreGuiEnabled`, `:SetCore(name, value)` (for example `"SendNotification"`, `"ResetButtonCallback"`), `:GetCore(name)`, `ScreenOrientation` |
| `StarterPlayer` | Default character settings: `CharacterWalkSpeed`, `CharacterJumpHeight` / `CharacterJumpPower`, `CharacterUseJumpPower`, `CameraMode`, `CameraMaxZoomDistance`, `LoadCharacterAppearance`, `EnableMouseLockOption`, `AutoJumpEnabled`, `UserEmotesEnabled` |
| `Teams` | `:GetTeams()`. `Team` has `TeamColor`, `AutoAssignable`, `:GetPlayers()`, `.PlayerAdded`, `.PlayerRemoved`. |
| `Debris` | `:AddItem(instance, lifetime = 10)` destroys the instance later without yielding |
| `SoundService` | `:PlayLocalSound(sound)` *(client)*, `AmbientReverb`, `RolloffScale`, `DopplerScale`, `:SetListener(type, ...)`, `RespectFilteringEnabled` |
| `PhysicsService` | Collision groups: `:RegisterCollisionGroup(name)`, `:CollisionGroupSetCollidable(a, b, bool)`, `:CollisionGroupsAreCollidable`, `:GetRegisteredCollisionGroups()`, `:IsCollisionGroupRegistered`, `:RenameCollisionGroup`, `:UnregisterCollisionGroup`, `:GetMaxCollisionGroups()`. Set `BasePart.CollisionGroup` to a group name. |
| `PathfindingService` | `:CreatePath(agentParams?) -> Path`. Agent params: `AgentRadius`, `AgentHeight`, `AgentCanJump`, `AgentCanClimb`, `WaypointSpacing`, `Costs`. `Path:ComputeAsync(start, finish)`, `Path.Status` (`Enum.PathStatus`), `Path:GetWaypoints() -> {PathWaypoint}`, `Path.Blocked(idx)`, `Path.Unblocked(idx)`. Tune with `PathfindingModifier` and `PathfindingLink` instances. |
| `ProximityPromptService` | Global prompt events (`PromptTriggered`, `PromptShown`, ...), `MaxPromptsVisible`, `Enabled`. Each `ProximityPrompt` has `ActionText`, `ObjectText`, `HoldDuration`, `KeyboardKeyCode`, `MaxActivationDistance`, `RequiresLineOfSight`, `Style`, `.Triggered(player)`, `.TriggerEnded`, `.PromptButtonHoldBegan` and `.PromptButtonHoldEnded`. |
| `TextService` | `:FilterStringAsync(text, fromUserId, TextFilterContext) -> TextFilterResult` *(server)*. The result has `:GetNonChatStringForBroadcastAsync()` and `:GetNonChatStringForUserAsync(userId)`. Also `:GetTextSize(...)`, `:GetTextBoundsAsync(GetTextBoundsParams)`, `:FilterAndTranslateStringAsync`. |
| `TextChatService` | The modern chat. `ChatVersion`, `CreateDefaultTextChannels`, `CreateDefaultCommands`, `.MessageReceived`, `.SendingMessage`, callbacks `OnIncomingMessage`, `OnBubbleAdded` and `OnChatWindowAdded`, `:DisplayBubble(part, text)`, `:CanUserChatAsync(userId)`, `:CanUsersChatAsync(a, b)`. `TextChannel` has `:SendAsync(text, metadata?)`, `:DisplaySystemMessage(text)`, `:AddUserAsync(userId)`, `.MessageReceived`, and the `ShouldDeliverCallback` and `OnIncomingMessage` callbacks. `TextChatCommand` has `PrimaryAlias` and `.Triggered`. |
| `LocalizationService` | `RobloxLocaleId`, `SystemLocaleId`, `:GetTranslatorForPlayerAsync(player)` (returns a `Translator` with `:Translate(context, text)` and `:FormatByKey(key, args)`), `:GetCountryRegionForPlayerAsync(player)` |
| `PolicyService` | `:GetPolicyInfoForPlayerAsync(player)` returns `AreAdsAllowed`, `ArePaidRandomItemsRestricted`, `AllowedExternalLinkReferences`, `IsPaidItemTradingAllowed`, `IsSubjectToChinaPolicies`, ... |
| `SocialService` | `:PromptGameInvite(player, ExperienceInviteOptions?)`, `:CanSendGameInviteAsync`, `:PromptLinkSharingAsync`, `:PromptRsvpToEventAsync(eventId)`, `:GetUpcomingExperienceEventsAsync()`, `:PromptRateExperienceAsync()`, `:GetPartyAsync(partyId)`, `:ShowSelfView()` |
| `GroupService` | `:GetGroupInfoAsync(id)`, `:GetGroupsAsync(userId)`, `:GetRolesInGroupAsync(userId, groupId)`, `:GetAlliesAsync(id)`, `:GetEnemiesAsync(id)`, `:PromptJoinAsync(groupId)` |
| `BadgeService` | `:AwardBadgeAsync(userId, badgeId)` *(server)*, `:UserHasBadgeAsync(userId, badgeId)`, `:GetUserBadgesAsync(userId, {badgeIds}) -> {badgeId, awardedDate}`, `:GetBadgeInfoAsync(badgeId)` |
| `InsertService` | `:LoadAsset(assetId) -> Model` (assets the experience owner owns, or Roblox-created ones), `:LoadAssetVersion(versionId)`, `:GetLatestAssetVersionAsync`, `:CreateMeshPartAsync(meshId, collisionFidelity, renderFidelity)` |
| `AssetService` | `:CreateEditableImage(opts?)`, `:CreateEditableMesh(opts?)`, `:CreateEditableImageAsync(content)`, `:CreateEditableMeshAsync(content)`, `:CreateMeshPartAsync(meshContent, opts?)`, `:CreatePlaceAsync`, `:GetGamePlacesAsync() -> Pages`, `:GetBundleDetailsAsync`, `:SearchAudioAsync(AudioSearchParams)`, `:GetAudioMetadataAsync`, `:LoadAssetAsync`, `:SavePlaceAsync`, `:CreateAssetAsync`, `:CreateAssetVersionAsync` |
| `ContentProvider` | `:PreloadAsync({instances or contentIds}, callback?)`, `RequestQueueSize`, `:GetAssetFetchStatus(contentId)`, `.AssetFetchFailed` |
| `GuiService` | `:GetGuiInset()`, `TopbarInset: Rect`, `:GetInsetArea(Enum.ScreenInsets)`, `SelectedObject` (gamepad selection), `GuiNavigationEnabled`, `AutoSelectGuiEnabled`, `MenuIsOpen`, `.MenuOpened`, `.MenuClosed`, `:IsTenFootInterface()`, `TouchControlsEnabled`, `PreferredTextSize`, `:InspectPlayerFromUserId` |
| `VRService` / `HapticService` / `GamepadService` | VR state (`VREnabled`, `:GetUserCFrame(Enum.UserCFrame)`, `.UserCFrameChanged`); rumble (`:SetMotor`, `:IsVibrationSupported`); virtual cursor (`:EnableGamepadCursor`) |
| `LogService` / `ScriptContext` | `.MessageOut(message, MessageType)`, `:GetLogHistory()`, structured logging (`:Info`, `:Warn`, `:Error`, `:GetLogger(name)`); `ScriptContext.Error(message, stackTrace, script)` |
| `AnalyticsService` | `:LogCustomEvent(player, name, value?, customFields?)`, `:LogEconomyEvent(...)`, `:LogFunnelStepEvent`, `:LogOnboardingFunnelStepEvent`, `:LogProgressionStartEvent/CompleteEvent/FailEvent`, `:GetPlayerSegmentsAsync(player)` |
| `EncodingService` | Works on `buffer`s: `:Base64Encode`, `:Base64Decode`, `:CompressBuffer(buf, Enum.CompressionAlgorithm.Zstd, level?)`, `:DecompressBuffer`, `:ComputeStringHash(s, Enum.HashAlgorithm)` and `:ComputeBufferHash` (`Md5`, `Sha1`, `Sha256`, `Blake2b`, `Blake3`) |
| `SerializationService` | `:SerializeValue(v, Enum.SerializationFormat?) -> buffer` and `:DeserializeValue(buf)` (formats `Binary`, `Json`, `Luau`), `:SerializeInstancesAsync({Instance}) -> buffer`, `:DeserializeInstancesAsync(buf)` |
| `WebSocketService` | `:CreateClient(uri) -> WebSocketClient`. The client has `:Send(text)`, `:Close()`, `ConnectionState`, `.Opened`, `.MessageReceived(data)` and `.Closed`. |
| `ConfigService` | Experience config values set from the Creator Hub: `:GetConfigAsync() -> ConfigSnapshot`, `:GetConfigForPlayerAsync(player)`. In tests, `:SetTestingValue` and `:ClearTestingValue`. |
| `SharedTableRegistry` | `:GetSharedTable(name)`, `:SetSharedTable(name, st)` ([§14](#14-parallel-luau)) |
| `ReflectionService` | Runtime class reflection: `:GetClass(name)`, `:GetClasses(filter?)`, `:GetPropertiesOfClass`, `:GetMethodsOfClass`, `:GetEventsOfClass` |
| `GeometryService` | Solid modelling at runtime: `:UnionAsync(part, parts, opts?)`, `:SubtractAsync`, `:IntersectAsync`, `:FragmentAsync`, `:SplitApartAsync`, `:BakeToMeshAsync`, `:SweepPartAsync`, `:CreateBasicMeshPart(Enum.BasicMeshPartShape)` |
| `CaptureService` | Screenshots and video capture: `:TakeScreenshotCaptureAsync`, `:StartVideoCaptureAsync`, `:PromptShareCapture`, `:PromptSaveCapturesToGallery` |
| `VoiceChatService` | `EnableDefaultVoice`, `UseAudioApi`, `:IsVoiceEnabledForUserIdAsync(userId)` |
| `AvatarEditorService` | Catalog and outfit prompts: `:PromptSaveAvatar`, `:PromptCreateOutfit`, `:SearchCatalogAsync(CatalogSearchParams)`, `:GetItemDetailsAsync`, `:PromptAllowInventoryReadAccess`, ... |
| `CommerceService`, `AdService`, `ExperienceNotificationService`, `RecommendationService`, `MatchmakingService` | Real-world commerce prompts; rewarded video ads (`:ShowRewardedVideoAdAsync`); notification opt-in prompts (`:PromptOptIn`); recommendation feeds; per-server matchmaking attributes (`:SetServerAttribute`) |
| `TestService` | `:Check(cond, desc)`, `:Require`, `:Fail`, `:Message`, `:Done()`. Newer test registry: `:RegisterTest(name, fn)`, `:RegisterSuite`, `:RunTestsAsync(filter?)`. |
| `Chat` | The legacy chat service. Use `TextChatService` for new work. |

---

## 9. Parts, models, physics and the world

### 9.1 `PVInstance` (shared by `BasePart` and `Model`)

`:GetPivot() -> CFrame` and `:PivotTo(cframe)`. These are the standard way to
move models and parts. They replace ~~`SetPrimaryPartCFrame`~~ and
~~`GetPrimaryPartCFrame`~~.

### 9.2 `BasePart`

| Group | Members |
|---|---|
| Transform | `CFrame`, `Position`, `Orientation` (degrees), `Rotation`, `Size`, `PivotOffset`, `ExtentsCFrame`, `ExtentsSize` |
| Appearance | `Color`, `BrickColor`, `Material`, `MaterialVariant`, `Transparency`, `Reflectance`, `CastShadow`, `TopSurface`/... |
| Physics | `Anchored`, `CanCollide`, `CanTouch`, `CanQuery`, `Massless`, `CollisionGroup`, `CustomPhysicalProperties`, `CurrentPhysicalProperties`, `Mass`, `AssemblyMass`, `AssemblyRootPart`, `AssemblyLinearVelocity`, `AssemblyAngularVelocity`, `AssemblyCenterOfMass`, `CenterOfMass`, `RootPriority`, `EnableFluidForces`, `AudioCanCollide` |
| Forces | `:ApplyImpulse(v)`, `:ApplyImpulseAtPosition(v, pos)`, `:ApplyAngularImpulse(v)`, `:GetVelocityAtPosition(pos)`, `:AngularAccelerationToTorque`, `:TorqueToAngularAcceleration` |
| Network ownership | `:SetNetworkOwner(player?)` *(server; `nil` means the server)*, `:GetNetworkOwner()`, `:SetNetworkOwnershipAuto()`, `:CanSetNetworkOwnership()` |
| Contacts | `.Touched(otherPart)`, `.TouchEnded(otherPart)`, `:GetTouchingParts()`, `:CanCollideWith(part)`, `:BindToCollisionSummaries(callback)` |
| Joints | `:GetJoints()`, `:GetConnectedParts(recursive?)`, `:GetNoCollisionConstraints()`, `:IsGrounded()` |
| Geometry | `:GetClosestPointOnSurface(pos)`, `:Resize(normalId, delta)`, `:UnionAsync(parts)`, `:SubtractAsync(parts)`, `:IntersectAsync(parts)` *(yields)* |
| Subclasses | `Part.Shape` (`Ball`, `Block`, `Cylinder`, `Wedge`, `CornerWedge`, `Capsule`); `MeshPart` (`MeshContent` / `MeshId`, `TextureContent` / `TextureID`, `DoubleSided`, `RenderFidelity`); `Seat` and `VehicleSeat` (`Occupant`, `:Sit(humanoid)`); `SpawnLocation` (`Neutral`, `TeamColor`, `Duration`); `Terrain` (voxel API: `:FillBlock`, `:FillBall`, `:FillRegion`, `:ReadVoxels`, `:WriteVoxels`, `:ReplaceMaterial`, `:Clear`, water properties) |

### 9.3 `Model`

`PrimaryPart`, `WorldPivot`, `ModelStreamingMode`, `LevelOfDetail`,
`:GetBoundingBox() -> (CFrame, Vector3)`, `:GetExtentsSize()`,
`:MoveTo(position)` (moves it up to avoid overlaps), `:TranslateBy(delta)`,
`:ScaleTo(factor)`, `:GetScale()`, and the streaming helpers
`:AddPersistentPlayer(player?)`, `:RemovePersistentPlayer` and
`:GetPersistentPlayers()`.

### 9.4 Spatial queries (`WorldRoot`)

`Workspace` and `WorldModel` provide these:

| Method | Returns |
|---|---|
| `:Raycast(origin, direction, RaycastParams?)` | `RaycastResult?`. `direction` sets the length. |
| `:Spherecast(position, radius, direction, params?)` | `RaycastResult?` |
| `:Blockcast(cframe, size, direction, params?)` | `RaycastResult?` |
| `:Shapecast(part, direction, params?)` | `RaycastResult?` |
| `:GetPartBoundsInBox(cframe, size, OverlapParams?)` | `{BasePart}` (bounding-box test, fast) |
| `:GetPartBoundsInRadius(position, radius, OverlapParams?)` | `{BasePart}` |
| `:GetPartsInPart(part, OverlapParams?)` | `{BasePart}` (exact geometry) |
| `:ArePartsTouchingOthers(parts, overlapIgnored?)` | `bool` |
| `:BulkMoveTo(parts, cframes, Enum.BulkMoveMode?)` | Fast way to move many parts |
| Collision-group methods (`:RegisterCollisionGroup`, ...) | Same as `PhysicsService` |

```lua
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances = { character }
local result = workspace:Raycast(origin, direction * 100, params)
if result then print(result.Instance, result.Position, result.Normal, result.Material) end
```

### 9.5 Constraints and movers

The mechanics:

- Attach constraints to `Attachment`s (`Attachment0` / `Attachment1`).
  `Attachment` has `CFrame`, `WorldCFrame`, `Axis` and `SecondaryAxis`.
- `WeldConstraint` (`Part0`, `Part1`) keeps the current offset between two parts.
- `Weld` and `Motor6D` (`Part0`, `Part1`, `C0`, `C1`, and `Transform` on
  `Motor6D`) are used in character rigs.

The constraint classes:

| Kind | Classes | Key properties |
|---|---|---|
| Velocity and force movers | `LinearVelocity` | `VelocityConstraintMode`, `VectorVelocity`, `MaxForce`, `RelativeTo` |
| | `AngularVelocity` | `AngularVelocity`, `MaxTorque` |
| | `VectorForce` | `Force` |
| | `Torque` | `Torque` |
| | `LineForce` | |
| Alignment | `AlignPosition` | `Mode` (`OneAttachment` / `TwoAttachment`), `Position`, `MaxForce`, `MaxVelocity`, `Responsiveness`, `RigidityEnabled` |
| | `AlignOrientation` | `CFrame`, `MaxTorque`, `Responsiveness`, `AlignType`, `PrimaryAxisOnly` |
| Mechanical | `HingeConstraint` | `ActuatorType` `Motor` / `Servo`, `TargetAngle`, `AngularSpeed`, `ServoMaxTorque` |
| | `PrismaticConstraint`, `CylindricalConstraint` | |
| | `BallSocketConstraint` | |
| | `UniversalConstraint` | |
| | `SpringConstraint` | `Stiffness`, `Damping`, `FreeLength` |
| | `RopeConstraint` | `Length`, `WinchEnabled` |
| | `RodConstraint` | |
| | `TorsionSpringConstraint` | |
| | `PlaneConstraint` | |
| | `RigidConstraint` | |
| | `NoCollisionConstraint` | |
| Characters | `ControllerManager` + `GroundController`, `AirController`, `SwimController`, `ClimbController` with sensors (`ControllerPartSensor`, `BuoyancySensor`) | Physics-based character controllers |

The legacy body movers (`BodyVelocity`, `BodyPosition`, `BodyGyro`,
`BodyForce`, `BodyAngularVelocity`, `BodyThrust`, `RocketPropulsion`) are
deprecated. Use the constraints above.

### 9.6 Effects and visuals

`ParticleEmitter` (`Rate`, `Lifetime`, `Speed`, `Color: ColorSequence`,
`Size: NumberSequence`, `:Emit(count)`, `:Clear()`), `Beam`, `Trail`,
`Highlight` (`Adornee`, `FillColor`, `OutlineColor`, `DepthMode`),
`PointLight`, `SpotLight` and `SurfaceLight` (`Brightness`, `Range`, `Color`,
`Shadows`), `Decal` and `Texture`, `SurfaceAppearance`, post effects in
`Lighting` or `Camera` (`BloomEffect`, `BlurEffect`, `ColorCorrectionEffect`,
`ColorGradingEffect`, `DepthOfFieldEffect`, `SunRaysEffect`), and `Atmosphere`,
`Sky` and `Clouds`. For runtime-generated content: `EditableImage` and
`EditableMesh` (from `AssetService`).

### 9.7 Audio

**`Sound`** (classic)

| Kind | Members |
|---|---|
| Properties | `SoundId` / `AudioContent`, `Volume`, `PlaybackSpeed`, `Looped`, `Playing`, `TimePosition`, `TimeLength`, `IsLoaded`, `PlaybackLoudness`, `RollOffMode`, `RollOffMinDistance`, `RollOffMaxDistance`, `SoundGroup`, `PlaybackRegion`, `LoopRegion` |
| Methods | `:Play()`, `:Stop()`, `:Pause()`, `:Resume()` |
| Events | `.Ended`, `.Loaded`, `.DidLoop` |

A `Sound` inside a part is positional. A `Sound` elsewhere is global.

**Audio API** (modular graph): `AudioPlayer` (`Asset`, `:Play()`),
`AudioEmitter`, `AudioListener`, `AudioDeviceInput` (voice),
`AudioDeviceOutput`, effects (`AudioReverb`, `AudioEqualizer`,
`AudioCompressor`, `AudioFader`, `AudioFilter`, `AudioPitchShifter`, …),
`AudioAnalyzer`, and `AudioTextToSpeech` / `AudioSpeechToText`. Connect nodes
with `Wire` (`SourceInstance`, `TargetInstance`).

---

## 10. Characters, humanoids and animation

### 10.1 Character structure

A player character is a `Model` that contains a `Humanoid`,
`HumanoidRootPart` (the root part), body parts, `Accessory` objects, and an
`Animator` under the `Humanoid`. R15 rigs have 15 body parts joined by
`Motor6D`s. R6 rigs have 6.

### 10.2 `Humanoid`

| Group | Members |
|---|---|
| Stats | `Health`, `MaxHealth`, `WalkSpeed` (default 16), `JumpPower` / `JumpHeight` + `UseJumpPower`, `HipHeight`, `MaxSlopeAngle`, `AutoRotate`, `AutoJumpEnabled`, `BreakJointsOnDeath`, `RequiresNeck` |
| State | `:GetState()`, `:ChangeState(Enum.HumanoidStateType)`, `:SetStateEnabled(state, bool)`, `:GetStateEnabled`, `.StateChanged(old, new)`, `Sit`, `Jump`, `PlatformStand`, `FloorMaterial`, `SeatPart`, `MoveDirection`, `RootPart`, `RigType` |
| Movement | `:Move(direction, relativeToCamera?)`, `:MoveTo(position, part?)` + `.MoveToFinished(reached)`, `WalkToPoint`, `WalkToPart`, `:GetMoveVelocity()` |
| Combat and life | `:TakeDamage(n)` (does nothing while a `ForceField` protects the character; set `Health` directly to bypass), `.Died`, `.HealthChanged(health)` |
| Appearance | `:ApplyDescriptionAsync(HumanoidDescription)`, `:ApplyDescriptionResetAsync`, `:GetAppliedDescription()`, `:AddAccessory(acc)`, `:GetAccessories()`, `:RemoveAccessories()`, `:ReplaceBodyPartR15`, `:BuildRigFromAttachments()`, `:ApplyAvatarRulesAsync` |
| Tools | `:EquipTool(tool)`, `:UnequipTools()` |
| Display | `DisplayName`, `DisplayDistanceType`, `HealthDisplayType`, `NameDisplayDistance`, `HealthDisplayDistance`, `NameOcclusion`, `CameraOffset` |
| Events | `.Running(speed)`, `.Jumping`, `.FreeFalling`, `.Climbing`, `.Swimming`, `.Seated(active, seat)`, `.Touched(hit, limb)`, `.FallingDown`, `.GettingUp`, `.Ragdoll` |
| Emotes | `:PlayEmoteAsync(name)` |

### 10.3 Animation

```lua
local animator = humanoid:FindFirstChildOfClass("Animator")
local anim = Instance.new("Animation")
anim.AnimationId = "rbxassetid://1234567890"
local track = animator:LoadAnimation(anim)    -- not Humanoid:LoadAnimation (deprecated)
track.Priority = Enum.AnimationPriority.Action
track:Play(0.1, 1, 1)                         -- fadeTime, weight, speed
track:GetMarkerReachedSignal("Hit"):Connect(function(param) end)
```

- **`Animator`**: `:LoadAnimation(Animation) -> AnimationTrack`,
  `:GetPlayingAnimationTracks()`, `:GetTrackByAnimationId(id)`,
  `.AnimationPlayed`, `:StepAnimations(dt)` (for previews in edit mode), and
  `RootMotion`. Use `AnimationController` + `Animator` for rigs that have no
  Humanoid.
- **`AnimationTrack`**

  | Kind | Members |
  |---|---|
  | Methods | `:Play(fade, weight, speed)`, `:Stop(fade)`, `:AdjustSpeed(s)`, `:AdjustWeight(w, fade)`, `:GetMarkerReachedSignal(name)`, `:GetTimeOfKeyframe(name)` |
  | Properties | `IsPlaying`, `Length`, `Looped`, `Priority` (`Idle`, `Movement`, `Action`–`Action4`, `Core`), `Speed`, `TimePosition`, `WeightCurrent` |
  | Events | `.Stopped`, `.Ended`, `.DidLoop` |

- **`KeyframeSequenceProvider`** / **`AnimationClipProvider`** load animation
  assets. **`IKControl`** provides inverse kinematics. **`FaceControls`**
  drives dynamic heads.

### 10.4 Tools and the Backpack

**`Tool`** (in `Backpack` or the character)

| Kind | Members |
|---|---|
| Properties | `RequiresHandle` (needs a part named `Handle`), `CanBeDropped`, `Enabled`, `Grip`, `ToolTip`, `ManualActivationOnly`, `TextureId` |
| Events | `.Equipped(mouse)`, `.Unequipped`, `.Activated`, `.Deactivated` |
| Methods | `:Activate()`, `:Deactivate()` |

`StarterPack` contents are copied into each new `Backpack`.

---

## 11. Input, camera and UI

### 11.1 `UserInputService` *(client)*

| Group | Members |
|---|---|
| Events | `.InputBegan(input, gameProcessed)`, `.InputChanged`, `.InputEnded`, `.JumpRequest`, `.TouchTap/TouchPinch/TouchPan/TouchSwipe/TouchRotate/TouchLongPress/TouchStarted/TouchMoved/TouchEnded`, `.GamepadConnected/Disconnected`, `.LastInputTypeChanged`, `.TextBoxFocused/FocusReleased`, `.WindowFocused/FocusReleased`, `.PointerAction`, `.DeviceAccelerationChanged/GravityChanged/RotationChanged` |
| Queries | `:IsKeyDown(Enum.KeyCode)`, `:IsMouseButtonPressed(Enum.UserInputType)`, `:GetKeysPressed()`, `:GetMouseLocation()`, `:GetMouseDelta()`, `:GetLastInputType()`, `:GetFocusedTextBox()`, `:GetConnectedGamepads()`, `:GetGamepadState(gp)`, `:IsGamepadButtonDown(gp, key)`, `:GetStringForKeyCode(key)`, `:GetImageForKeyCode(key)` |
| Device flags | `KeyboardEnabled`, `MouseEnabled`, `TouchEnabled`, `GamepadEnabled`, `GyroscopeEnabled`, `AccelerometerEnabled`, `PreferredInput` (an `Enum.PreferredInput`) |
| Mouse | `MouseBehavior` (`Default`, `LockCenter`, `LockCurrentPosition`), `MouseIconEnabled`, `MouseIcon` / `MouseIconContent`, `MouseDeltaSensitivity` |

**`InputObject`** has `KeyCode`, `UserInputType`, `UserInputState` (`Begin`,
`Change`, `End`, `Cancel`), `Position`, `Delta` and
`:IsModifierKeyDown(Enum.ModifierKey)`.

When `gameProcessed` is true, the engine or GUI already consumed the input
(for example, the player is typing in chat). Usually you should ignore it.

### 11.2 `ContextActionService` *(client)*

`:BindAction(name, handler(actionName, state, input), createTouchButton, ...inputTypes)`,
`:BindActionAtPriority(name, fn, touchBtn, priority, ...)`, `:UnbindAction(name)`,
`:SetTitle`, `:SetImage`, `:SetPosition`, `:SetDescription`, `:GetButton(name)`,
`:GetBoundActionInfo(name)`. A handler returns `Enum.ContextActionResult.Sink`
or `.Pass`.

### 11.3 Input Action System (newer, instance-based)

- `InputContext` (`Enabled`, `Priority`, `Sink`) contains `InputAction`s.
- An `InputAction` (`Type`: Bool / Direction1D / 2D / 3D …, `Enabled`,
  `:GetState()`, `.Pressed`, `.Released`, `.StateChanged(value)`) contains
  `InputBinding`s.
- An `InputBinding` (`KeyCode`, or the composite `Up`/`Down`/`Left`/`Right`,
  `UIButton`, `PrimaryModifier`, `Scale`, `Deadzone`, `ResponseCurve`) maps
  devices to the action.
- An `InputActionLabel` GUI shows the binding glyph.

### 11.4 `Camera` (`workspace.CurrentCamera`, *client*)

| Group | Members |
|---|---|
| Properties | `CFrame`, `Focus`, `CameraType` (`Custom`, `Scriptable`, `Follow`, `Track`, `Watch`, `Attach`, `Fixed`, `Orbital`), `CameraSubject`, `FieldOfView`, `FieldOfViewMode`, `ViewportSize`, `NearPlaneZ`, `ProjectionType`, `OrthographicSize`, `HeadLocked`, `VRTiltAndRollEnabled` |
| Projection | `:WorldToViewportPoint(v) -> (Vector3, onScreen)`, `:WorldToScreenPoint(v)` (includes the GUI inset), `:ViewportPointToRay(x, y, depth?)`, `:ScreenPointToRay(x, y, depth?)` |
| Other | `:GetPartsObscuringTarget(points, ignore)`, `:ZoomToExtents(cf, size)` |

To take full control, set `CameraType = Enum.CameraType.Scriptable`.

### 11.5 GUI

- **Containers** (`LayerCollector`): `ScreenGui` (`DisplayOrder`,
  `IgnoreGuiInset`, `ScreenInsets`, `ResetOnSpawn`, `ZIndexBehavior`,
  `Enabled`), `BillboardGui` (`Adornee`, `Size`, `StudsOffset`,
  `AlwaysOnTop`, `MaxDistance`) and `SurfaceGui` (`Face`, `PixelsPerStud`,
  `SizingMode`). Put a `ScreenGui` in `StarterGui` or in
  `Player.PlayerGui`.
- **`GuiObject`** (the base of all elements)

  | Kind | Members |
  |---|---|
  | Layout | `Position: UDim2`, `Size: UDim2`, `AnchorPoint`, `AutomaticSize`, `SizeConstraint`, `LayoutOrder`, `ZIndex`, `Rotation`, `ClipsDescendants` |
  | Appearance | `Visible`, `BackgroundColor3`, `BackgroundTransparency`, `BorderSizePixel` |
  | Interaction | `Active`, `Interactable`, `Selectable`, `NextSelectionUp/Down/Left/Right` |
  | Read-only | `AbsolutePosition`, `AbsoluteSize` |
  | Events | `.InputBegan/Changed/Ended`, `.MouseEnter`, `.MouseLeave`, `.MouseMoved`, `.MouseWheelForward/Backward`, `.SelectionGained/Lost`, `.TouchTap`, … |

- **Element types**:
  - `Frame`, `ScrollingFrame` (`CanvasSize`, `AutomaticCanvasSize`,
    `CanvasPosition`, `ScrollingDirection`), `CanvasGroup` (`GroupTransparency`)
  - `TextLabel`, `TextButton` and `TextBox`: `Text`, `ContentText`,
    `RichText`, `TextColor3`, `TextSize`, `TextScaled`, `TextWrapped`,
    `FontFace: Font`, `TextXAlignment`, `TextYAlignment`, `TextTruncate`,
    `LineHeight`, `MaxVisibleGraphemes`, `TextBounds`, `TextFits`.
    `TextBox` adds `PlaceholderText`, `ClearTextOnFocus`, `MultiLine`,
    `TextEditable`, `CursorPosition`, `:CaptureFocus()`, `:ReleaseFocus()`,
    `:IsFocused()`, `.FocusLost(enterPressed, input)` and `.Focused`.
  - `ImageLabel` and `ImageButton`: `Image`, `ImageContent`, `ImageColor3`,
    `ImageTransparency`, `ScaleType`, `SliceCenter`, `ImageRectOffset`,
    `ImageRectSize`, `ResampleMode`
  - `ViewportFrame` (render 3D objects into UI, with a `Camera`),
    `VideoFrame`, `Path2D`
- **`GuiButton`**: `.Activated(input, clickCount)` works with mouse, touch and
  gamepad, so prefer it. There are also `.MouseButton1Click`,
  `.MouseButton1Down/Up`, `.MouseButton2Click` and
  `.SecondaryActivated`, plus the properties `AutoButtonColor`, `Modal` and
  `Selected`.
- **Layout and modifier objects** (children of a `GuiObject`): `UIListLayout`
  (`FillDirection`, `Padding`, `SortOrder`, `HorizontalAlignment`,
  `VerticalAlignment`, `Wraps`, flex alignment), `UIFlexItem`,
  `UIGridLayout`, `UIPageLayout`, `UITableLayout`, `UIPadding`, `UICorner`
  (`CornerRadius`), `UIStroke` (`Thickness`, `Color`, `ApplyStrokeMode`),
  `UIGradient` (`Color`, `Transparency`, `Rotation`, `Offset`), `UIScale`,
  `UIAspectRatioConstraint`, `UISizeConstraint`, `UITextSizeConstraint`,
  `UIDragDetector`, `UIShadow` and `UIBlur`.
- **Styling**: `StyleSheet`, `StyleRule` (`Selector`, `:SetProperty`,
  `:SetProperties`), `StyleLink`, `StyleDerive` and `StyleQuery` let you
  define CSS-like rules that apply to tagged or classed UI.

### 11.6 World interaction objects

| Object | Members |
|---|---|
| `ClickDetector` | `MaxActivationDistance`, `CursorIcon`, `.MouseClick(player)`, `.RightMouseClick`, `.MouseHoverEnter`, `.MouseHoverLeave` |
| `DragDetector` (a `ClickDetector` subclass) | `DragStyle`, `ResponseStyle`, `Axis`, `MaxForce`, `RunLocally`, `.DragStart`, `.DragContinue`, `.DragEnd`, `:SetDragStyleFunction(fn)`, `:AddConstraintFunction(priority, fn)` |
| `ProximityPrompt` | See [§8.7](#87-other-services-at-a-glance) |
| `Dialog` / `DialogChoice` | Legacy NPC dialog |

---

## 12. Networking: remotes and bindables

| Object | Direction | API |
|---|---|---|
| `RemoteEvent` | Client → server | `remote:FireServer(...)` on the client, `remote.OnServerEvent:Connect(function(player, ...) end)` on the server |
| | Server → one client | `remote:FireClient(player, ...)`, received by `remote.OnClientEvent:Connect(function(...) end)` |
| | Server → all clients | `remote:FireAllClients(...)` |
| `UnreliableRemoteEvent` | Same API as `RemoteEvent` | Messages can drop or arrive out of order. Use it for frequent, cosmetic data. The payload size is limited. |
| `RemoteFunction` | Client → server → client | `remote:InvokeServer(...)` *(yields)*. The server sets `remote.OnServerInvoke = function(player, ...) return ... end`. |
| | Server → client → server | `remote:InvokeClient(player, ...)` with `OnClientInvoke`. Avoid it: a client can hang or error and stall the server. |
| `BindableEvent` | Same VM | `:Fire(...)`, `.Event` |
| `BindableFunction` | Same VM | `:Invoke(...)`, `OnInvoke` callback |

**What survives the trip** (remotes and bindables both serialize arguments):

- These go through: `nil`, booleans, numbers, strings, `buffer`s, engine data
  types, `EnumItem`s, and Instances. An Instance arrives as `nil` if the
  receiver cannot see it (for example, something in `ServerStorage`).
- Tables are **copied**. Metatables are stripped. Functions and threads are
  dropped.
- Mixed tables (array part plus dictionary part) and non-string dictionary
  keys are lossy. Send either pure arrays or string-keyed dictionaries.
- The `player` argument on `OnServerEvent` / `OnServerInvoke` is added by the
  engine and can be trusted. **Every other argument comes from the client and
  must be validated**: check types, ranges, ownership, distance and cooldowns.

---

## 13. Data, persistence and cross-server APIs

Everything in this section is **server-only**. All of it can fail and yields,
so wrap calls in `pcall`. In Studio, data stores only work when **Game
Settings → Security → Enable Studio Access to API Services** is on.

### 13.1 `DataStoreService`

| Member | Notes |
|---|---|
| `:GetDataStore(name, scope = "global", options?: DataStoreOptions) -> DataStore` | Standard versioned store |
| `:GetOrderedDataStore(name, scope?) -> OrderedDataStore` | Number values sorted by value. Use for leaderboards. |
| `:GetGlobalDataStore()` | Default store |
| `:GetRequestBudgetForRequestType(Enum.DataStoreRequestType) -> int` | Requests left in the current budget. Check this instead of hard-coding limits. |
| `:ListDataStoresAsync(prefix?, pageSize?, cursor?)` | Lists the stores in the experience |

**`GlobalDataStore` / `DataStore` methods**

| Method | Returns |
|---|---|
| `:GetAsync(key, DataStoreGetOptions?)` | `value, DataStoreKeyInfo`. Results are cached for about 4 s unless `UseCache = false`. |
| `:SetAsync(key, value, userIds?, DataStoreSetOptions?)` | `version: string`. Overwrites the value. |
| `:UpdateAsync(key, function(old, keyInfo) return new, userIds?, metadata? end)` | `value, keyInfo`. Safe read-modify-write. Reruns the function on conflict. Returning `nil` cancels the write. The function must not yield. |
| `:IncrementAsync(key, delta = 1, userIds?, options?)` | The new number |
| `:RemoveAsync(key)` | `oldValue, keyInfo`. Creates a tombstone version. |
| `DataStore:ListKeysAsync(prefix?, pageSize?, cursor?, excludeDeleted?)` | `DataStoreKeyPages` |
| `DataStore:ListVersionsAsync(key, sortDirection?, minDate?, maxDate?, pageSize?)` | `DataStoreVersionPages` |
| `DataStore:GetVersionAsync(key, version)`, `:GetVersionAtTimeAsync(key, unixMillis)` | Version history |
| `OrderedDataStore:GetSortedAsync(ascending, pageSize, min?, max?)` | `DataStorePages`. Each page item is `{key, value}`. |
| `OrderedDataStore:BatchGetAsync({keys})` | `{[key] = {value = ...}}` (ordered stores only) |

**`DataStoreKeyInfo`** has `Version`, `CreatedTime`, `UpdatedTime`,
`:GetUserIds()` and `:GetMetadata()`. **`Pages`** has `:GetCurrentPage()`,
`:AdvanceToNextPageAsync()` and `IsFinished`.

Stored values must be JSON-like: numbers, valid-UTF-8 strings, booleans,
`buffer`s, and tables that are either arrays or string-keyed dictionaries.
Instances and engine data types (`Vector3`, `CFrame`, …) are **not**
storable. Convert them to plain tables or attributes first, or use
`SerializationService`.

### 13.2 `MemoryStoreService`

Low-latency, in-memory data shared by all servers. Every item expires.

| Structure | API |
|---|---|
| `:GetSortedMap(name) -> MemoryStoreSortedMap` | `:SetAsync(key, value, expirationSec, sortKey?)`, `:GetAsync(key)`, `:UpdateAsync(key, fn, expiration)`, `:RemoveAsync(key)`, `:GetRangeAsync(Enum.SortDirection, count, lowerBound?, upperBound?)`, `:GetSizeAsync()` |
| `:GetQueue(name, invisibilityTimeout = 30) -> MemoryStoreQueue` | `:AddAsync(value, expiration, priority?)`, `:ReadAsync(count, allOrNothing?, waitTimeout?) -> (items, readId)`, `:RemoveAsync(readId)`, `:GetSizeAsync(excludeInvisible?)` |
| `:GetHashMap(name) -> MemoryStoreHashMap` | `:SetAsync(key, value, expiration)`, `:GetAsync`, `:UpdateAsync`, `:RemoveAsync`, `:ListItemsAsync(count) -> Pages` |
| `:GetDistributedCounter(name)` | `:GetAsync()`, `:IncrementAsync(delta, expiration)` |

The maximum expiration is **45 days (3,888,000 s)**.

### 13.3 `MessagingService` (cross-server pub/sub)

- `:PublishAsync(topic, message)` sends a message.
- `:SubscribeAsync(topic, function(msg) ... msg.Data, msg.Sent ... end) -> RBXScriptConnection`
  subscribes to a topic.

Documented limits:

| Limit | Value |
|---|---|
| Message size | 1 kB |
| Messages sent per server | 600 + 240 × players per minute |
| Messages received per topic | (40 + 80 × servers) per minute |
| Messages received for the whole game | (400 + 200 × servers) per minute |
| Subscriptions per server | 20 + 8 × players |
| Subscribe requests per server | 240 per minute |

### 13.4 `TeleportService`

| Member | Notes |
|---|---|
| `:TeleportAsync(placeId, {Player}, TeleportOptions?) -> TeleportAsyncResult` | *(server)* The one supported way to teleport |
| `TeleportOptions` | `ReservedServerId` (any GUID; the first teleport creates that reserved server and later ones join it), `VipServerId` (a private server's `PrivateServerId`), `ServerInstanceId` (a specific `JobId`), `ForcePublicServer`, `:SetTeleportData(data)`, `:GetTeleportData()`. These routing fields cannot be combined. |
| `:GetPlayerPlaceInstanceAsync(userId) -> (isSameServer, error, placeId, jobId)` | Finds a friend's server |
| `.TeleportInitFailed(player, Enum.TeleportResult, message, placeId, options)` | Retry with backoff on transient results |
| `:SetTeleportGui(gui)`, `:GetArrivingTeleportGui()`, `:GetLocalPlayerTeleportData()`, `.LocalPlayerArrivedFromTeleport` | *(client)* Loading screen and arrival data |
| Destination side | `player:GetJoinData().TeleportData`. To detect a reserved server: `game.PrivateServerId ~= "" and game.PrivateServerOwnerId == 0`. |

Teleport data passes through the client. **Do not trust it** for anything
valuable.

### 13.5 `MarketplaceService` (monetization)

| Member | Notes |
|---|---|
| `:PromptProductPurchase(player, productId)` | Developer products (consumable) |
| `:PromptGamePassPurchase(player, passId)` | Game passes |
| `:PromptPurchase(player, assetId)`, `:PromptBundlePurchase`, `:PromptBulkPurchase(player, lineItems, options)` | Avatar items |
| `:PromptSubscriptionPurchase(player, subId)`, `:PromptRobloxSubscriptionPurchase(player)` | Subscriptions |
| `:PromptCancelSubscription` | |
| `ProcessReceipt = function(receiptInfo) -> Enum.ProductPurchaseDecision` | *(server)* Set **once**. `receiptInfo` has `PlayerId`, `ProductId`, `PurchaseId`, `CurrencySpent`, `CurrencyType` and `PlaceIdWherePurchased`. Return `PurchaseGranted` only after the purchase is saved. Return `NotProcessedYet` to have it retried later. |
| `:BindReceiptHandler(Enum.ReceiptType, handler, filter?) -> RBXScriptConnection` | Newer per-product handlers that take precedence over `ProcessReceipt`. They return `Enum.ReceiptDecision.Processed` or `.NotProcessedYet`. They also handle Robux-transfer receipts. |
| `:UserOwnsGamePassAsync(userId, passId)`, `:GetPassOwnershipAsync(player, passId)` | Ownership checks |
| `:PlayerOwnsAssetAsync`, `:PlayerOwnsBundleAsync` | |
| `:GetProductInfoAsync(id, Enum.InfoType)`, `:GetDeveloperProductsAsync()` | Catalog info |
| `:GetUserSubscriptionStatusAsync(player, subId)`, `:GetSubscriptionProductInfoAsync` | Subscription status |
| `:GetUsersPriceLevelsAsync`, `:RankProductsAsync`, `:RecommendTopProductsAsync` | Price optimization and recommendations |
| `:PromptRobuxTransferAsync`, `:CanUsersTransferRobuxAsync` | Robux transfers |
| `.PromptProductPurchaseFinished(userId, productId, isPurchased)` | Only for UI. Grant products in the receipt handler, never here. |
| `.PromptGamePassPurchaseFinished(player, passId, wasPurchased)` | |
| `.PromptPurchaseFinished`, `.PromptSubscriptionPurchaseFinished` | |

---

## 14. Parallel Luau

Scripts under an **`Actor`** instance can run in parallel on several cores.

- `task.desynchronize()` switches to the parallel phase. `task.synchronize()`
  switches back to the serial phase.
- `signal:ConnectParallel(fn)` runs the handler in the parallel phase.
- `RunService:BindToSimulationParallel(...)` and
  `BindToAnimationParallel(...)` run per-frame work in parallel.
- In the parallel phase you may only call API members tagged `Safe`, and only
  *read* members tagged `ReadSafe` ([§1.5](#15-thread-safety)). Writing to most
  instance properties needs `task.synchronize()`.
- Actors communicate with each other through messages:
  `actor:SendMessage(topic, ...)` and
  `actor:BindToMessage(topic, fn)` / `actor:BindToMessageParallel(topic, fn)`.
- Shared state lives in a **`SharedTable`**:

  | Function | Notes |
  |---|---|
  | `SharedTable.new(t?)` | Creates one |
  | `st[key]` | Indexes like a normal table |
  | `SharedTable.increment(st, key, delta)` | Atomic |
  | `SharedTable.update(st, key, fn)` | Atomic |
  | `SharedTable.clone(st, deep?)`, `SharedTable.cloneAndFreeze` | Copies |
  | `SharedTable.size(st)`, `SharedTable.clear(st)`, `SharedTable.isFrozen(st)` | |

  Share one by name with
  `SharedTableRegistry:GetSharedTable(name)` / `:SetSharedTable(name, st)`.
- Each Actor has its own Luau VM. `require`d modules and `_G` are **not**
  shared across Actors.

---

## 15. Studio plugin API

Plugins are scripts that run in Studio with `PluginSecurity`. They are saved
as local plugins or published to the Creator Store. The command bar runs at
the same level.

### 15.1 The `plugin` global (`Plugin`)

```lua
local toolbar = plugin:CreateToolbar("My Tools")
local button  = toolbar:CreateButton("open", "Open the panel", "rbxassetid://ICON", "Panel")
local info = DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right, false, false, 300, 400, 200, 200)
local widget = plugin:CreateDockWidgetPluginGuiAsync("MyPanel", info)
widget.Title = "My Panel"
button.Click:Connect(function() widget.Enabled = not widget.Enabled end)
plugin.Unloading:Connect(function() --[[ cleanup ]] end)
```

| Member | Notes |
|---|---|
| `:CreateToolbar(name) -> PluginToolbar` | Then `toolbar:CreateButton(id, tooltip, icon, text?) -> PluginToolbarButton` (`.Click`, `:SetActive(bool)`, `ClickableWhenViewportHidden`, `Enabled`) |
| `:CreateDockWidgetPluginGuiAsync(id, DockWidgetPluginGuiInfo) -> DockWidgetPluginGui` | Dockable panel. A `LayerCollector` with `Title`, `Enabled`, `HostWidgetWasRestored`, `.WindowFocused`, `:BindToClose(fn)` |
| `:CreatePluginAction(id, text, statusTip, icon?, allowBinding?) -> PluginAction` | Has `.Triggered`. Users can bind it to a keyboard shortcut. |
| `:CreatePluginMenu(id, title?, icon?) -> PluginMenu` | `:AddNewAction`, `:AddAction`, `:AddMenu`, `:AddSeparator`, `:ShowAsync()` |
| `:GetSetting(key)`, `:SetSetting(key, value)` | Settings that persist per user |
| `:GetMouse() -> PluginMouse`, `:Activate(exclusiveMouse)`, `:Deactivate()`, `:IsActivated()`, `.Deactivation` | Viewport tool mode |
| `:SelectRibbonTool(Enum.RibbonTool, pos)`, `:GetSelectedRibbonTool()`, `:GetJoinMode()` | Studio tool state |
| `:Union`, `:Negate`, `:Separate`, `:Intersect` | Solid modelling on selections |
| `:StartDrag(dragData)` | Drag and drop into the viewport |
| `:PromptForExistingAssetIdAsync(type)`, `:PromptSaveSelectionAsync(name?)`, `:SaveSelectedToRoblox()`, `:ImportFbxRigAsync`, `:ImportFbxAnimationAsync` | Asset workflows |
| `.Unloading` | Fires before the plugin is unloaded or reloaded. Disconnect and clean up here. |

### 15.2 Studio services

| Service | Members |
|---|---|
| `Selection` | `:Get()`, `:Set({Instance})`, `:Add(list)`, `:Remove(list)`, `.SelectionChanged` |
| `ChangeHistoryService` (undo/redo) | Newer recording API: `local id = :TryBeginRecording(name, displayName?)`, make changes, then `:FinishRecording(id, Enum.FinishRecordingOperation.Commit)` (or `Cancel` / `Append`). `:IsRecordingInProgress`. Older: `:SetWaypoint(name)`. Also `:Undo()`, `:Redo()`, `:GetCanUndo()`, `:GetCanRedo()`, `:SetEnabled`, `:ResetWaypoints`, `.OnUndo`, `.OnRedo`, `.OnRecordingStarted`, `.OnRecordingFinished`. |
| `ScriptEditorService` | `:GetEditorSource(script)`, `:UpdateSourceAsync(script, fn(oldSource) -> newSource)`, `:OpenScriptDocumentAsync(script, opts?)`, `:FindScriptDocument(script)`, `:GetScriptDocuments()`, `:RegisterAutocompleteCallback(name, priority, fn)`, `:RegisterScriptAnalysisCallback(name, priority, fn)`, `.TextDocumentDidOpen/DidChange/DidClose`. `ScriptDocument` has `:GetText`, `:GetSelection`, `:EditTextAsync`, `:ForceSetSelectionAsync`, ... |
| `StudioService` | `ActiveScript`, `StudioLocaleId`, `RotateIncrement`, `:GetUserId()`, `:GetClassIcon(className)`, `:PromptImportFileAsync(filter)`, `:PromptImportFilesAsync`, `:GizmoRaycast(origin, dir, params?)` |
| `Studio` (`settings().Studio`) | Editor preferences. `Theme` is a `StudioTheme`. Call `Theme:GetColor(Enum.StudioStyleGuideColor.X)` to match Studio's colours in plugin UI. |
| `RunService` | `:Run()`, `:Stop()`, `:Pause()` *(plugin)*. `:IsEdit()` / `:IsRunMode()` |
| `Workspace` | `:ZoomToExtents()`, `:StepPhysics(dt, parts?)`, `:IKMoveTo(...)` *(plugin)* |
| `DataModel` | `:SetPlaceId`, `:SetUniverseId`, `:GetObjects(url)` *(plugin)* |
| `ScriptContext` | `:SetTimeout(seconds)` *(plugin)* |
| Script source | `Script.Source` and `ModuleScript.Source` are writable only at plugin level. When a script is open in an editor, prefer `ScriptEditorService:UpdateSourceAsync`. |

Assets: `InsertService:LoadAsset`, `AssetService:CreateAssetAsync`, and
`SerializationService` for rbxm-style round trips.

---

## 16. Deprecated APIs and their replacements

These are marked deprecated in this snapshot. Do not use them in new code.

| Deprecated | Use instead |
|---|---|
| `wait()`, `spawn()`, `delay()` | `task.wait()`, `task.spawn()` / `task.defer()`, `task.delay()` |
| `Instance:Remove()`, lower-case aliases (`:clone()`, `:destroy()`, `:findFirstChild()`, `.children`, …) | `:Destroy()` (or `Parent = nil`), and the PascalCase methods |
| `Model:SetPrimaryPartCFrame(cf)`, `:GetPrimaryPartCFrame()`, `:GetModelCFrame()`, `:GetModelSize()` | `Model:PivotTo(cf)`, `:GetPivot()`, `:GetBoundingBox()`, `:GetExtentsSize()` |
| `Model:MakeJoints()`, `BasePart:MakeJoints()`, `:BreakJoints()` | `WeldConstraint` / constraints. Destroy joints found with `BasePart:GetJoints()`. |
| `BasePart.Velocity`, `.RotVelocity` | `AssemblyLinearVelocity`, `AssemblyAngularVelocity` |
| `BasePart.Friction`, `.Elasticity`, `.SpecificGravity` | `CustomPhysicalProperties` |
| `BodyVelocity`, `BodyPosition`, `BodyGyro`, `BodyForce`, `BodyAngularVelocity`, `BodyThrust`, `RocketPropulsion` | `LinearVelocity`, `AlignPosition`, `AlignOrientation`, `VectorForce`, `AngularVelocity`, `Torque` |
| `workspace:FindPartOnRay*()`, `FindPartsInRegion3*()`, `IsRegion3Empty*()`, `Ray`-based queries | `workspace:Raycast()` + `RaycastParams`, `GetPartBoundsInBox()` / `GetPartBoundsInRadius()` / `GetPartsInPart()` + `OverlapParams` |
| `Humanoid:LoadAnimation()` | `Animator:LoadAnimation()` |
| `AnimationTrack.KeyframeReached` | `AnimationTrack:GetMarkerReachedSignal(name)` |
| `Humanoid:ApplyDescription()`, `:ApplyDescriptionReset()`, `:PlayEmote()` | The `…Async` versions |
| `Player:LoadCharacter()`, `:LoadCharacterWithHumanoidDescription()` | `:LoadCharacterAsync()`, `:LoadCharacterWithHumanoidDescriptionAsync()` |
| `Player:IsInGroup()`, `:IsFriendsWith()`, `:GetFriendsOnline()` | `:IsInGroupAsync()`, `:IsFriendsWithAsync()`, `:GetFriendsOnlineAsync()` |
| `Player:GetRankInGroup(Async)()`, `:GetRoleInGroup(Async)()` | `GroupService:GetRolesInGroupAsync(userId, groupId)` |
| `Player.MembershipType` | `Player.HasRobloxSubscription` |
| `Player:SaveNumber/LoadNumber/SaveString/…`, `DataReady`, `WaitForDataReady` | `DataStoreService` |
| `Players:GetHumanoidDescriptionFromUserId()`, `:CreateHumanoidModelFromDescription()`, … | The `…Async` versions |
| `Players.NumPlayers`, `Players.localPlayer`, `:getPlayers()`, `:playerFromCharacter()` | `#Players:GetPlayers()`, `LocalPlayer`, `:GetPlayers()`, `:GetPlayerFromCharacter()` |
| `TeleportService:Teleport()`, `:TeleportToPlaceInstance()`, `:TeleportToPrivateServer()`, `:TeleportPartyAsync()`, `:TeleportToSpawnByName()` | `TeleportService:TeleportAsync()` + `TeleportOptions` (from the server; clients ask through a remote) |
| `TeleportService:ReserveServer(Async)()`, `TeleportOptions.ShouldReserveServer`, `.ReservedServerAccessCode` | `TeleportOptions.ReservedServerId = HttpService:GenerateGUID(false)` |
| `DataModel.VIPServerId`, `.VIPServerOwnerId` | `PrivateServerId`, `PrivateServerOwnerId` |
| `DataModel.OnClose` | `game:BindToClose(fn)` |
| `GlobalDataStore:OnUpdate()` | `MessagingService` |
| `MarketplaceService:GetProductInfo()`, `:PlayerOwnsAsset()`, `:PlayerOwnsBundle()`, `:PromptPremiumPurchase()` | `:GetProductInfoAsync()`, `:PlayerOwnsAssetAsync()`, `:PlayerOwnsBundleAsync()`, `:PromptRobloxSubscriptionPurchase()` |
| `BadgeService:AwardBadge()`, `:UserHasBadge()`, `:CheckUserBadgesAsync()`, `:IsDisabled()`, `:IsLegal()` | `:AwardBadgeAsync()`, `:UserHasBadgeAsync()`, `:GetUserBadgesAsync()`, `GetBadgeInfoAsync().IsEnabled` |
| `InsertService:Insert()`, `:GetFreeModels()`, `:GetFreeDecals()` | `:LoadAsset()`, `:GetFreeModelsAsync()`, `:GetFreeDecalsAsync()` |
| `ContentProvider:Preload()` | `:PreloadAsync()` |
| `Camera.CoordinateFrame`, `:Interpolate()`, `:SetRoll()` | `Camera.CFrame`, `TweenService`, CFrame math |
| `UserInputService:GetUserCFrame()`, `.UserCFrameChanged`, `.VREnabled`, `.ModalEnabled` | `VRService:GetUserCFrame()`, `VRService.UserCFrameChanged`, `VRService.VREnabled`, `GuiService.TouchControlsEnabled` |
| `StarterGui.ResetPlayerGuiOnSpawn` | `ScreenGui.ResetOnSpawn` (per `LayerCollector`) |
| `Plugin:CreateDockWidgetPluginGui()`, `:ImportFbxRig()`, `:PromptSaveSelection()`, `:OpenScript()` | The `…Async` versions; `ScriptEditorService:OpenScriptDocumentAsync()` |
| `Path:GetPointCoordinates()`, `:CheckOcclusionAsync()` | `Path:GetWaypoints()`, `Path.Blocked` |
| `TextFilterResult:GetChatForUserAsync()`, `Chat` (legacy) | `TextChatService` |
| `Hint`, `Message`, `Hat`, `HopperBin`, `Status` | `ScreenGui` / `TextLabel`, `Accessory`, `Tool` |
| `table.getn()`, `table.foreach()`, `table.foreachi()`, `getfenv()`, `setfenv()` | `#t`, `for k, v in t do`, explicit module tables |

---

## 17. Common patterns and recipes

### 17.1 Player lifecycle with leaderstats (server)

```lua
local Players = game:GetService("Players")

local function onPlayerAdded(player: Player)
    local leaderstats = Instance.new("Folder")
    leaderstats.Name = "leaderstats"          -- this exact name shows on the player list
    local coins = Instance.new("IntValue")
    coins.Name = "Coins"
    coins.Parent = leaderstats
    leaderstats.Parent = player

    player.CharacterAdded:Connect(function(character)
        local humanoid = character:WaitForChild("Humanoid") :: Humanoid
        humanoid.Died:Connect(function() print(player.Name, "died") end)
    end)
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, p in Players:GetPlayers() do task.spawn(onPlayerAdded, p) end  -- players who joined early
```

### 17.2 Saving with retries and `BindToClose` (server)

```lua
local DataStoreService = game:GetService("DataStoreService")
local store = DataStoreService:GetDataStore("PlayerData_v1")

local function save(player: Player, data)
    for attempt = 1, 3 do
        local ok, err = pcall(function()
            store:UpdateAsync("user_" .. player.UserId, function(old)
                return data, { player.UserId }
            end)
        end)
        if ok then return true end
        warn("Save failed:", err)
        task.wait(2 ^ attempt)
    end
    return false
end

-- getData(player) stands for your own function that returns the session data
game:BindToClose(function()  -- the server has about 30 s to finish
    local pending = 0
    for _, p in game:GetService("Players"):GetPlayers() do
        pending += 1
        task.spawn(function()
            save(p, getData(p))
            pending -= 1
        end)
    end
    while pending > 0 do task.wait() end
end)
```

### 17.3 Validating a remote (server)

```lua
local remote = game.ReplicatedStorage.Remotes.RequestBuy
local lastCall = {}
remote.OnServerEvent:Connect(function(player, itemId)
    if typeof(itemId) ~= "string" or #itemId > 50 then return end    -- type and size check
    local now = os.clock()
    if lastCall[player] and now - lastCall[player] < 0.5 then return end -- rate limit
    lastCall[player] = now
    -- look up the price on the server; never trust a price from the client
end)
game:GetService("Players").PlayerRemoving:Connect(function(p) lastCall[p] = nil end)
```

### 17.4 Client input (LocalScript)

```lua
local UserInputService = game:GetService("UserInputService")
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.E then
        game.ReplicatedStorage.Remotes.Interact:FireServer()
    end
end)
```

### 17.5 ModuleScript pattern

```lua
-- ReplicatedStorage/Shared/Inventory (ModuleScript)
local Inventory = {}
Inventory.__index = Inventory

export type Inventory = typeof(setmetatable({} :: { items: {string} }, Inventory))

function Inventory.new(): Inventory
    return setmetatable({ items = {} }, Inventory)
end

function Inventory.add(self: Inventory, item: string)
    table.insert(self.items, item)
end

return Inventory
```

### 17.6 Developer product receipt (server)

```lua
local MarketplaceService = game:GetService("MarketplaceService")
local handlers = { [123456] = function(player) --[[ grant 100 coins and persist ]] return true end }

MarketplaceService.ProcessReceipt = function(info)
    local player = game:GetService("Players"):GetPlayerByUserId(info.PlayerId)
    local handler = handlers[info.ProductId]
    if not player or not handler then return Enum.ProductPurchaseDecision.NotProcessedYet end
    local ok, granted = pcall(handler, player)
    if ok and granted then return Enum.ProductPurchaseDecision.PurchaseGranted end
    return Enum.ProductPurchaseDecision.NotProcessedYet
end
```

Production code should also record `info.PurchaseId` in a data store, so the
same purchase is never granted twice.

### 17.7 Tag-driven components (CollectionService)

```lua
local CollectionService = game:GetService("CollectionService")
local function setupLava(part: BasePart)
    part.Touched:Connect(function(hit)
        local hum = hit.Parent and hit.Parent:FindFirstChildOfClass("Humanoid")
        if hum then hum.Health = 0 end
    end)
end
for _, p in CollectionService:GetTagged("Lava") do setupLava(p) end
CollectionService:GetInstanceAddedSignal("Lava"):Connect(setupLava)
```

---

## 18. Gotchas and limits

**Language**

- Arrays are **1-indexed**. `#t` is only reliable for sequences without holes.
- `0` and `""` are **truthy**. Only `nil` and `false` are falsy.
- String patterns are not regex. `string.split` takes a plain separator.
- Angles in `CFrame.Angles`, `math.sin` and similar functions are radians.
  `Orientation` and `Rotation` properties are degrees.

**Yielding and connections**

- Some callbacks cannot yield: `UpdateAsync` transform functions and
  metamethods (`__index`, `__eq`, …). Do the yielding work before the call.
- `pcall` all `…Async` calls, since they hit network services.
- Connections live until disconnected or until the instance is destroyed.
  Disconnect any that capture players or characters, to avoid memory leaks.

**Replication and timing**

- `Players.LocalPlayer.Character` can be `nil` at startup. Use
  `player.Character or player.CharacterAdded:Wait()`.
- The client cannot see `ServerStorage` or `ServerScriptService`. Objects that
  the server parents to `nil` do not exist on clients.
- Changes the client makes do not replicate ([§1.3](#13-clientserver-model)).
  Validate every remote argument.
- `Touched` fires many times per contact. Debounce it.
- `Instance.new(class, parent)`: set the properties first, then `Parent`. The
  two-argument form is slower.

**Documented limits**

| API | Limit |
|---|---|
| `HttpService` | 500 external requests per minute per server (plus 2,500 per minute for Open Cloud requests) |
| `MessagingService` | 1 kB per message ([§13.3](#133-messagingservice-cross-server-pubsub)) |
| `UnreliableRemoteEvent` | Payloads over 1,000 bytes are dropped |
| `MemoryStoreService` | Maximum item expiration 45 days |
| `DataStoreService` | Values must be valid UTF-8 or JSON-serializable. Request budgets scale with player count: read them at runtime with `GetRequestBudgetForRequestType`. Size and throughput limits are on the "Data stores → Error codes and limits" page in the creator docs. |
| `game:BindToClose` | Callbacks get about **30 seconds** before the server shuts down |
| `Instance` attributes | Names up to 100 characters, letters/digits/`._-/` only, not starting with `RBX` |

## Appendix A — Services index

These are the 126 non-deprecated services in this snapshot that have at least one member scripts can use (or that are standard containers). Get any of them with `game:GetService("Name")`.

**Gameplay and runtime (69)**: `AdService`, `AnalyticsService`, `AnimationClipProvider`, `AssetService`, `AvatarEditorService`, `BadgeService`, `CaptureService`, `Chat`, `CollectionService`, `CommerceService`, `ConfigService`, `ContentProvider`, `ContextActionService`, `DataStoreService`, `Debris`, `EncodingService`, `ExperienceNotificationService`, `GamepadService`, `GenerationService`, `GeometryService`, `GroupService`, `GuiService`, `HapticService`, `HttpService`, `InsertService`, `KeyframeSequenceProvider`, `Lighting`, `LocalizationService`, `LogService`, `MarketplaceService`, `MatchmakingService`, `MaterialService`, `MemoryStoreService`, `MessagingService`, `ModerationService`, `NotificationService`, `PathfindingService`, `PhysicsService`, `Players`, `PolicyService`, `ProximityPromptService`, `RecommendationService`, `ReflectionService`, `ReplicatedFirst`, `ReplicatedStorage`, `RunService`, `ScriptContext`, `SerializationService`, `ServerScriptService`, `ServerStorage`, `SharedTableRegistry`, `SocialService`, `SoundService`, `StarterGui`, `StarterPack`, `StarterPlayer`, `Stats`, `Teams`, `TeleportService`, `TestService`, `TextChatService`, `TextService`, `TweenService`, `UserInputService`, `UserService`, `VRService`, `VoiceChatService`, `WebSocketService`, `Workspace`

**Studio, plugins and tooling (29)**: `BranchService`, `ChangeHistoryService`, `DebugSettings`, `DebuggerManager`, `DraggerService`, `ExplorerServiceVisibilityService`, `HeapProfilerService`, `IncrementalPatchBuilder`, `InstanceFileSyncService`, `LinkedInstanceService`, `LiveSyncService`, `MicroProfilerService`, `NetworkSettings`, `PhysicsSettings`, `PluginConnectionService`, `PluginDebugService`, `PluginService`, `RenderSettings`, `ScriptDebuggerService`, `ScriptEditorService`, `ScriptProfilerService`, `Selection`, `Studio`, `StudioCaptureService`, `StudioDeviceSimulatorService`, `StudioService`, `StudioTestService`, `TestCoordinatorService`, `VirtualFileSystem`

**Specialized, beta or mostly internal (28)**: `AssetDeliveryProxy`, `AuthService`, `AvatarCreationService`, `CoreGui`, `CoreGuiConfiguration`, `FeatureMatchingService`, `HttpRbxApiService`, `InstanceRegistryService`, `IntegrityService`, `LanguageService`, `MLService`, `NavigationService`, `NetworkClient`, `NetworkServer`, `PlaceSettings`, `PlayerViewService`, `QueueService`, `RemoteCommandService`, `RomarkService`, `RuntimeContentService`, `SceneAnalysisService`, `ScriptService`, `TaskScheduler`, `UniqueIdLookupService`, `UserGameSettings`, `VideoCaptureService`, `VideoService`, `VoiceChatInternal`

---

## Appendix B — Creatable classes by branch

These are the 339 non-deprecated classes that the API dump does not mark `NotCreatable`, grouped by their top-level ancestor below `Instance`. A few of them, such as `Player` or the `ReflectionMetadata*` classes, are only meaningful to the engine or Studio. The **Instance** group holds classes that inherit directly from `Instance`.

- **Instance** (170): AccessoryDescription, Accoutrement, AdPlacement, AdPortal, AdvancedDragger, Animation, AnimationBinding, AnimationController, AnimationNodeDefinition, AnimationPlayer, AnimationRigData, AnimationValueNodeDefinition, AnimationValueOutputDefinition, Animator, Annotation, Atmosphere, Attachment, AudioAnalyzer, AudioChannelMixer, AudioChannelSplitter, AudioChorus, AudioCompressor, AudioDeviceInput, AudioDeviceOutput, AudioDistortion, AudioEcho, AudioEmitter, AudioEqualizer, AudioFader, AudioFilter, AudioFlanger, AudioGate, AudioLimiter, AudioListener, AudioPitchShifter, AudioPlayer, AudioRecorder, AudioReverb, AudioSearchParams, AudioSpeechToText, AudioStreamReader, AudioStreamWriter, AudioTextToSpeech, AudioTremolo, AudioWindSynthesizer, AvatarAbilityRules, AvatarAccessoryRules, AvatarAnimationRules, AvatarBodyRules, AvatarClothingRules, AvatarCollisionRules, AvatarEffectDescription, AvatarRules, Backpack, Beam, BindableEvent, BindableFunction, BodyPartDescription, Breakpoint, ClickDetector, Clouds, CompositeValueCurve, Configuration, ControlState, ControllerManager, CustomLog, DataStoreGetOptions, DataStoreIncrementOptions, DataStoreOptions, DataStoreSetOptions, DebuggerWatch, Dialog, DialogChoice, DigitsRigDescription, Dragger, EulerRotationCurve, ExperienceInviteOptions, ExplorerFilter, Explosion, FaceControls, FeatureMatchingTable, Fire, FloatCurve, Folder, FollowRotationBoneBehavior, FollowTwistBoneBehavior, ForceField, GetTextBoundsParams, HapticEffect, HiddenSurfaceRemovalAsset, Highlight, Humanoid, HumanoidDescription, HumanoidRigDescription, IKControl, InputAction, InputBinding, InputContext, Keyframe, KeyframeMarker, LocalizationTable, MakeupDescription, MarkerCurve, MaterialVariant, NavigationGenerator, NavigationLink, NavigationMeshConfiguration, NavigationModifier, NoCollisionConstraint, Noise, OperationGraph, PartOperationAsset, ParticleEmitter, ParticleEmitter2D, Path3D, PathfindingLink, PathfindingModifier, Player, PlayerRole, PluginAction, PluginCapabilities, ProximityPrompt, RTAnimationTracker, RealtimeMedia, ReflectionMetadata, ReflectionMetadataCallbacks, ReflectionMetadataClasses, ReflectionMetadataEnums, ReflectionMetadataEvents, ReflectionMetadataFunctions, ReflectionMetadataProperties, ReflectionMetadataYieldFunctions, RemoteFunction, RenderingTest, RotationCurve, Sky, Smoke, Sound, SoundGroup, Sparkles, StandalonePluginScripts, StarterGear, StateMachineDefinition, StateMachineTransitionDefinition, StudioAttachment, StudioCallout, StyleDerive, StyleLink, StyleQuery, SurfaceAppearance, Team, TeleportOptions, TerrainDetail, TerrainRegion, TextChannel, TextChatCommand, TextChatMessageProperties, TextDocument, TextGenerator, TrackerStreamAnimation, Trail, ValueCurve, Vector3Curve, VideoDeviceInput, VideoPlayer, VisualizationMode, VisualizationModeCategory, WeldConstraint, Wire, WrapTextureTransfer
- **GuiBase** (33): AdGui, ArcHandles, BillboardGui, BoxHandleAdornment, CanvasGroup, ConeHandleAdornment, CylinderHandleAdornment, Frame, Handles, ImageButton, ImageHandleAdornment, ImageLabel, InputActionLabel, LineHandleAdornment, ParabolaAdornment, Path2D, PyramidHandleAdornment, RelativeGui, ScreenGui, ScrollingFrame, SelectionBox, SelectionSphere, SphereHandleAdornment, SurfaceGui, SurfaceSelection, TextBox, TextButton, TextChannelWindow, TextLabel, VideoDisplay, VideoFrame, ViewportFrame, WireframeHandleAdornment
- **Constraint** (19): AlignOrientation, AlignPosition, AngularVelocity, AnimationConstraint, BallSocketConstraint, CylindricalConstraint, HingeConstraint, LineForce, LinearVelocity, PlaneConstraint, PrismaticConstraint, RigidConstraint, RodConstraint, RopeConstraint, SpringConstraint, Torque, TorsionSpringConstraint, UniversalConstraint, VectorForce
- **PVInstance** (19): Actor, Camera, CornerWedgePart, IntersectOperation, MeshPart, Model, NegateOperation, Part, PartOperation, ProceduralModel, Seat, SpawnLocation, Tool, TrussPart, UnionOperation, VehicleSeat, ViewportCamera, WedgePart, WorldModel
- **UIBase** (16): UIAspectRatioConstraint, UIBlur, UICorner, UIDragDetector, UIFlexItem, UIGradient, UIGridLayout, UIListLayout, UIPadding, UIPageLayout, UIScale, UIShadow, UISizeConstraint, UIStroke, UITableLayout, UITextSizeConstraint
- **ValueBase** (11): BinaryStringValue, BoolValue, BrickColorValue, CFrameValue, Color3Value, IntValue, NumberValue, ObjectValue, RayValue, StringValue, Vector3Value
- **SoundEffect** (9): ChorusSoundEffect, CompressorSoundEffect, DistortionSoundEffect, EchoSoundEffect, EqualizerSoundEffect, FlangeSoundEffect, PitchShiftSoundEffect, ReverbSoundEffect, TremoloSoundEffect
- **PostEffect** (6): BloomEffect, BlurEffect, ColorCorrectionEffect, ColorGradingEffect, DepthOfFieldEffect, SunRaysEffect
- **CharacterAppearance** (5): BodyColors, CharacterMesh, Pants, Shirt, ShirtGraphic
- **SensorBase** (5): AtmosphereSensor, BuoyancySensor, ControllerPartSensor, FluidForceSensor, PhysicsActivitySensor
- **ControllerBase** (4): AirController, ClimbController, GroundController, SwimController
- **JointInstance** (4): Motor, Motor6D, VelocityMotor, Weld
- **ReflectionMetadataItem** (4): ReflectionMetadataClass, ReflectionMetadataEnum, ReflectionMetadataEnumItem, ReflectionMetadataMember
- **AnimationClip** (3): AnimationGraphDefinition, CurveAnimation, KeyframeSequence
- **BaseWrap** (3): WrapDeformer, WrapLayer, WrapTarget
- **Controller** (3): HumanoidController, SkateboardController, VehicleController
- **DataModelMesh** (3): BlockMesh, FileMesh, SpecialMesh
- **Light** (3): PointLight, SpotLight, SurfaceLight
- **LuaSourceContainer** (3): LocalScript, ModuleScript, Script
- **BaseRemoteEvent** (2): RemoteEvent, UnreliableRemoteEvent
- **FaceInstance** (2): Decal, Texture
- **PoseBase** (2): NumberPose, Pose
- **StyleBase** (2): StyleRule, StyleSheet
- **Accoutrement** (1): Accessory
- **Annotation** (1): WorkspaceAnnotation
- **Attachment** (1): Bone
- **ClickDetector** (1): DragDetector
- **FaceControls** (1): CustomFaceControls
- **Folder** (1): GeneratedFolder
- **TextChatMessageProperties** (1): BubbleChatMessageProperties
- **TweenBase** (1): Tween

---

## Appendix C — Enum index

All 676 non-deprecated enums, accessed as `Enum.<Name>.<Item>`. List the items at runtime with `Enum.<Name>:GetEnumItems()`.

AccessModifierType, AccessoryType, AccountLinkAvailability, ActionOnAutoResumeSync, ActionOnStopSync, ActionType, ActivePayerStatus, ActuatorRelativeTo, ActuatorType, AdAvailabilityResult, AdEventType, AdFormat, AdShape, AdTeleportMethod, AdUIEventType, AdUIType, AdUnitStatus, AdornCullingMode, AdornShading, AgeCheckStatus, AlignType, AlphaMode, AnalyticsCustomFieldKeys, AnalyticsEconomyAction, AnalyticsEconomyFlowType, AnalyticsEconomyTransactionType, AnalyticsLogLevel, AnalyticsProgressionStatus, AnalyticsProgressionType, AnimatedImageScaleType, AnimationClipFromVideoStatus, AnimationNodeBlend2DInputMode, AnimationNodeBlendMode, AnimationNodeInterruptible, AnimationNodePhaseSync, AnimationNodePlayMode, AnimationNodeTransitionType, AnimationNodeTransitionWhen, AnimationNodeType, AnimationNodeWaitFor, AnimationPriority, AnimationValueNodeType, AnimatorRetargetingMode, AnnotationChannelContentPreference, AnnotationEditingMode, AnnotationPlaceContentPreference, AnnotationRequestStatus, AnnotationRequestType, AntiAliasing, AppLifecycleManagerState, AppShellActionType, AppShellFeature, AppUpdateStatus, ApplyShadowMode, ApplyStrokeMode, AspectType, AssetCreatorType, AssetFetchStatus, AssetRepresentation, AssetType, AssetTypeVerification, AudioApiRollout, AudioCaptureMode, AudioChannelLayout, AudioFilterType, AudioPositionType, AudioSampleFormat, AudioSimulationFidelity, AudioSortType, AudioSubType, AudioWindowSize, AuthorityMode, AutoIndentRule, AutomaticSize, AvatarAssetType, AvatarChatServiceFeature, AvatarContextMenuOption, AvatarEffectType, AvatarGenerationError, AvatarItemType, AvatarPromptResult, AvatarSettingsAccessoryLimitMethod, AvatarSettingsAccessoryMode, AvatarSettingsAnimationClipsMode, AvatarSettingsAnimationPacksMode, AvatarSettingsAppearanceMode, AvatarSettingsBuildMode, AvatarSettingsCharacterControllerMode, AvatarSettingsClothingMode, AvatarSettingsCollisionMode, AvatarSettingsCustomAccessoryMode, AvatarSettingsCustomBodyType, AvatarSettingsCustomClothingMode, AvatarSettingsHitAndTouchDetectionMode, AvatarSettingsJumpMode, AvatarSettingsLegacyCollisionMode, AvatarSettingsScaleMode, AvatarSettingsTouchAndQueryDetectionMode, AvatarThumbnailCustomizationType, AvatarUnificationMode, Axis, BasicMeshPartShape, BenefitType, BinType, BodyPart, BodyPartR15, BorderMode, BorderStrokePosition, BranchStatus, BreakReason, BreakpointRemoveReason, BulkMoveMode, BundleType, Button, ButtonStyle, CageType, CameraMode, CameraNavigationModel, CameraPanMode, CameraRotateCursorLock, CameraSpeedAdjustBinding, CameraType, CanCollaborateError, CaptureGalleryPermission, CaptureType, CatalogCategoryFilter, CatalogSortAggregation, CatalogSortType, CellBlock, CellMaterial, CellOrientation, CenterDialogType, CharacterControlMode, ChatCallbackType, ChatColor, ChatMode, ChatPrivacyMode, ChatRestrictionStatus, ChatStyle, ChatVersion, ClientAnimatorThrottlingMode, CloseReason, CollaboratorStatus, CollisionFidelity, CommandPermission, CompileTarget, CompletionAcceptanceBehavior, CompletionItemKind, CompletionItemTag, CompletionTriggerKind, CompositeValueCurveType, CompressionAlgorithm, ComputerCameraMovementMode, ComputerMovementMode, ConfigSnapshotErrorState, ConnectionError, ConnectionState, ContentExportFormat, ContentExportIssue, ContentSourceType, ContextActionPriority, ContextActionResult, ControlMode, CoreGuiType, CreateAssetResult, CreateContentResult, CreateOutfitFailure, CreatorType, CreatorTypeFilter, CurrencyType, CustomCameraMode, DataModelChangeType, DataModelExtractorFileType, DataStoreRequestType, DebugBreakModeType, DebuggerEndReason, DebuggerExceptionBreakMode, DebuggerFrameType, DebuggerPauseReason, DebuggerResumeType, DebuggerStatus, DefaultScriptSyncFileType, DevCameraOcclusionMode, DevComputerCameraMovementMode, DevComputerMovementMode, DevTouchCameraMovementMode, DevTouchMovementMode, DeveloperMemoryTag, DeviceFeatureType, DeviceForm, DeviceLevel, DeviceSimulatorScalingMode, DeviceType, DialogBehaviorType, DialogPurpose, DialogTone, DigitsRigDescriptionSide, DiscountType, DisplayScalingMode, DisplaySize, DistanceAttenuationMode, DomainType, DominantAxis, DraftStatusCode, DragDetectorDragStyle, DragDetectorPermissionPolicy, DragDetectorResponseStyle, DraggerCoordinateSpace, DraggerMovementMode, DraggingScrollBar, EasingDirection, EasingStyle, EditableStatus, ElasticBehavior, EmitterPositionType, EngagementLevel, EngineFolder, EnviromentalPhysicsThrottle, ExperienceActivationStatus, ExperienceAuthScope, ExperienceEventStatus, ExperienceRatingResult, ExperienceStateCaptureSelectionMode, ExperienceStateRecordingLoadMode, ExperienceStateRecordingLoadSourceType, ExperienceStateRecordingPlaybackMode, ExplosionType, ExternalEditorMode, FACSDataLod, FacialAgeEstimationResultType, FacialAnimationStreamingState, FacsActionUnit, FeatureChannelEncoding, FeatureMatchingSource, FeatureNormalization, FeatureRestrictionAbuseVector, FeatureSelectionMode, FeedbackType, FieldOfViewMode, FillDirection, FilterErrorType, FilterResult, FilterType, FinishRecordingOperation, FluidFidelity, FluidForces, FollowTwistBoneAxisMode, Font, FontSize, FontStyle, FontWeight, ForceLimitMode, FormFactor, FrameStyle, FramerateManagerMode, FriendRequestEvent, FriendStatus, FriendsCallingEndReason, FriendsCallingParticipantErrors, FriendsCallingParticipantLeaveReason, FriendsCallingParticipantStatus, FriendsCallingPhase, FrustumStreamingMode, FunctionalTestResult, GameAvatarType, GameDownloadPhase, GameDownloadResult, GameDownloadStartResult, GamepadType, GenerateMomentTextResult, GradientTileMode, GradientType, GraphicsMode, GraphicsOptimizationMode, GroupMembershipStatus, GuiNavigationDirection, GuiState, GuiType, HandlesStyle, HapticEffectType, HashAlgorithm, HighlightDepthMode, HorizontalAlignment, HoverAnimateSpeed, HttpCachePolicy, HttpCompression, HttpContentType, HttpError, HttpRequestType, HumanoidCollisionType, HumanoidDisplayDistanceType, HumanoidHealthDisplayType, HumanoidRigType, HumanoidStateType, IKCollisionsMode, IKControlConstraintSupport, IKControlType, IXPLoadingStatus, ImageAlphaType, ImageCombineType, InOut, InfoType, InitialDockState, InputActionType, InputBindingType, InputSink, InputType, InstanceFileSyncStatus, IntentReplicability, IntermediateMeshGenerationResult, InternalVideoUsage, InterpolationThrottlingMode, InviteState, ItemLineAlignment, JoinSource, JointCreationMode, KeyCode, KeyCodeStringFormat, KeyInterpolationMode, KeywordFilterType, KnownWindow, LeftRight, LexemeType, LightAttenuationMode, LightingStyle, Limb, LineJoinMode, ListDisplayMode, ListenerLocation, ListenerPositionType, ListenerType, LiveEditingAtomicUpdateResponse, LiveEditingBroadcastMessageType, LoadCharacterLayeredClothing, LoadDynamicHeads, LocationType, LuauTypeCheckMode, MakeupType, MarketplaceBulkPurchasePromptStatus, MarketplaceItemPurchaseStatus, MarketplaceProductType, MarkupKind, MatchmakingType, Material, MaterialPattern, MembershipType, MemoryPressure, MergeConflictType, MergeResolution, MergeStatus, MeshAttribute, MeshPartDetailLevel, MeshPartHeadsAndAccessories, MeshScaleUnit, MeshType, MessageType, MetadataFieldType, ModelLevelOfDetail, ModelStreamingBehavior, ModelStreamingMode, ModerationResultCategory, ModerationResultLabel, ModerationStatus, ModifierKey, MouseBehavior, MoveState, MuteState, NameOcclusion, NavigationGenerationScope, NavigationModifierMode, NavigationPathFollowerStatus, NavigationPathStatus, NegateOperationHiddenHistory, NetworkOwnership, NetworkStatus, NoiseType, NormalId, NotificationButtonType, OperationType, OrientationAlignmentMode, OrthographicMode, OutfitSource, OutfitType, OutputLayoutMode, OverrideMouseIconBehavior, PackagePermission, PageMilestoneType, PageType, PartType, ParticleEmitter2DEmissionMode, ParticleEmitterShape, ParticleEmitterShapeInOut, ParticleEmitterShapeStyle, ParticleFlipbookLayout, ParticleFlipbookMode, ParticleFlipbookTextureCompatible, ParticleOrientation, PathStatus, PathWaypointAction, PathfindingUseImprovedSearch, PeoplePageLayout, PerformanceOverlayMode, PermissionLevelShown, PhysicalConstraintType, PhysicsSimulationRate, PhysicsSteppingMethod, PinExperienceStatus, PioneerSource, PlaceContentPreference, PlacePublishType, Platform, PlaybackState, PlayerActions, PlayerCharacterDestroyBehavior, PlayerChatType, PlayerDeviceTrustDecision, PlayerDeviceTrustLevel, PlayerExitReason, PlayerPlatformActivationStatus, PlayerPlatformSpenderStatus, PlayerPresence, PluginConnectionTargetType, PoseEasingDirection, PoseEasingStyle, PositionAlignmentMode, PredictionMode, PredictionStatus, PredictiveStreamingMode, PreferredInput, PreferredTextSize, PrefetchDownloadStatus, PrimitiveType, ProductLocationRestriction, ProductPurchaseChannel, ProductPurchaseDecision, ProjectionType, PromptAccountLinkResult, PromptCreateAssetResult, PromptCreateAvatarResult, PromptCreateOutfitResult, PromptCreatePlatformContentResult, PromptExperienceDetailsResult, PromptLinkSharingResult, PromptPublishAssetResult, PropertyStatus, ProximityPromptExclusivity, ProximityPromptInputType, ProximityPromptStyle, PurchaseOption, QualityLevel, QueueDecision, R15CollisionType, RaycastFilterType, ReadCapturesFromGalleryResult, ReceiptDecision, ReceiptType, RecommendationActionType, RecommendationDepartureIntent, RecommendationImpressionType, RecommendationItemContentType, RecommendationItemVisibility, RecommendationPreferenceTargetType, RecommendationPreferenceType, RejectCharacterDeletions, RenderFidelity, RenderPriority, RenderingCacheOptimizationMode, RenderingTestComparisonMethod, ReplicateInstanceDestroySetting, ReplicationMode, ResamplerMode, ReservedHighlightId, RestPose, RestPoseModel, ReturnKeyType, ReverbType, ReviewableContentState, RibbonTool, RigLabel, RigScale, RigType, RobuxTransferEligibility, RollOffMode, RolloutState, RotationOrder, RotationType, RsvpStatus, RtlTextSupport, RunContext, RunState, RuntimeUndoBehavior, SafeAreaCompatibility, SalesTypeFilter, SandboxedInstanceMode, SaveAvatarThumbnailCustomizationFailure, SavedQualitySetting, ScaleType, ScopeCheckResult, ScreenInsets, ScreenOrientation, ScreenshotCaptureResult, ScriptScannerUpdateType, ScriptStoppedReason, ScriptVariableScope, ScrollBarInset, ScrollState, ScrollingDirection, SecurityCapability, SelectionBehavior, SelectionRenderMode, SelfViewPosition, SensorMode, SensorUpdateType, SerializationFormat, ServerLiveEditingMode, ServiceVisibility, Severity, ShowAdResult, SignalBehavior, SimulationMode, SizeConstraint, SlimEligibilityProblemType, SlimTintMode, SlimTranscoderStatus, SlimViewContext, SolverConvergenceMetricType, SolverConvergenceVisualizationMode, SortDirection, SortOrder, SpecialKey, StartCorner, StateObjectFieldType, StateReferenceFrame, StepFrequency, StreamOutBehavior, StreamingIntegrityMode, StreamingPauseMode, StrokeSizingMode, StudioAction, StudioCameraMode, StudioCaptureBufferStatus, StudioCaptureScreenshotFormat, StudioCloseMode, StudioDataModelType, StudioPlaceUpdateFailureReason, StudioScriptEditorColorCategories, StudioScriptEditorColorPresets, StudioStyleGuideColor, StudioStyleGuideModifier, Style, SubscriptionExpirationReason, SubscriptionPaymentStatus, SubscriptionPeriod, SubscriptionState, SurfaceConstraint, SurfaceGuiShape, SurfaceGuiSizingMode, SurfaceType, SwipeDirection, SyncConflictResolution, SystemThemeValue, TableMajorAxis, TeamCreateErrorState, Technology, TelemetryBackend, TelemetryStandardizedField, TeleportMethod, TeleportResult, TeleportState, TeleportType, TerrainAcquisitionMethod, TerrainFace, TerrainLiquidMergeOperation, TerrainSolidMergeOperation, TestCaseStatus, TestRunStatus, TextChannelDisplayMode, TextChatCommandMatchMode, TextChatMessageStatus, TextDirection, TextFilterContext, TextInputType, TextTruncate, TextXAlignment, TextYAlignment, TextureMode, TextureQueryType, ThreadPoolConfig, ThrottlingPriority, ThumbnailSize, ThumbnailType, TickCountSampleMethod, TitleBarControlsPosition, TitleBarMode, TonemapperPreset, TopBottom, TouchCameraMovementMode, TouchMovementMode, TrackerError, TrackerExtrapolationFlagMode, TrackerFaceTrackingStatus, TrackerLodFlagMode, TrackerLodValueMode, TrackerMode, TrackerPromptEvent, TrackerType, TriStateBoolean, TweenStatus, UIBlurStrength, UICaptureMode, UIDragDetectorBoundingBehavior, UIDragDetectorDragRelativity, UIDragDetectorDragSpace, UIDragDetectorDragStyle, UIDragDetectorResponseStyle, UIDragSpeedAxisMapping, UIFlexAlignment, UIFlexMode, UIInteractionMode, UITheme, UiMessageType, UpdateState, UploadCaptureResult, UsageContext, UserAcquisitionSource, UserCFrame, UserIdMode, UserInputState, UserInputType, UserNewReturningStatus, UserReturnStatus, VRComfortSetting, VRControllerModelMode, VRDeviceType, VRLaserPointerMode, VRPresentationMode, VRSafetyBubbleMode, VRScaling, VRSessionState, VRTouchpad, VRTouchpadMode, VelocityConstraintMode, VerifiedLevel, VerticalAlignment, VerticalScrollBarPosition, VibrationMotor, VideoCaptureResult, VideoCaptureStartedResult, VideoDeviceCaptureQuality, VideoError, VideoSampleSize, ViewMode, VirtualCursorMode, VirtualFileAccessMode, VirtualInputMode, VoiceChatDistanceAttenuationType, VoiceChatState, VoiceClientLeaveReasons, VoiceControlPath, VoiceRccReconnectReason, VolumetricAudio, WaterDirection, WaterForce, WebSocketState, WebStreamClientState, WebStreamClientType, WeldConstraintPreserve, WhenUserFirstPlayed, WhisperChatPrivacyMode, WindSoundProfile, WindowFullscreenMethod, WindowState, WrapLayerAutoSkin, WrapLayerDebugMode, WrapTargetDebugMode, ZIndexBehavior

---

## Appendix D — Commonly used enums with items

Items are listed as `Name = Value`. Deprecated items are left out.

- **`Enum.KeyCode`** (192): None=0, Backspace=8, Tab=9, Clear=12, Return=13, Pause=19, Escape=27, Space=32, QuotedDouble=34, Hash=35, Dollar=36, Percent=37, Ampersand=38, Quote=39, LeftParenthesis=40, RightParenthesis=41, Asterisk=42, Plus=43, Comma=44, Minus=45, Period=46, Slash=47, Zero=48, One=49, Two=50, Three=51, Four=52, Five=53, Six=54, Seven=55, Eight=56, Nine=57, Colon=58, Semicolon=59, LessThan=60, Equals=61, GreaterThan=62, Question=63, At=64, LeftBracket=91, BackSlash=92, RightBracket=93, Caret=94, Underscore=95, Backquote=96, A=97, B=98, C=99, D=100, E=101, F=102, G=103, H=104, I=105, J=106, K=107, L=108, M=109, N=110, O=111, P=112, Q=113, R=114, S=115, T=116, U=117, V=118, W=119, X=120, Y=121, Z=122, LeftCurly=123, Pipe=124, RightCurly=125, Tilde=126, Delete=127, KeypadZero=256, KeypadOne=257, KeypadTwo=258, KeypadThree=259, KeypadFour=260, KeypadFive=261, KeypadSix=262, KeypadSeven=263, KeypadEight=264, KeypadNine=265, KeypadPeriod=266, KeypadDivide=267, KeypadMultiply=268, KeypadMinus=269, KeypadPlus=270, KeypadEnter=271, KeypadEquals=272, Up=273, Down=274, Right=275, Left=276, Insert=277, Home=278, End=279, PageUp=280, PageDown=281, F1=282, F2=283, F3=284, F4=285, F5=286, F6=287, F7=288, F8=289, F9=290, F10=291, F11=292, F12=293, F13=294, F14=295, F15=296, NumLock=300, CapsLock=301, ScrollLock=302, RightShift=303, LeftShift=304, RightControl=305, LeftControl=306, RightAlt=307, LeftAlt=308, RightMeta=309, LeftMeta=310, LeftSuper=311, RightSuper=312, Mode=313, Compose=314, Help=315, Print=316, SysReq=317, Break=318, Menu=319, Power=320, Euro=321, Undo=322, ButtonX=1000, ButtonY=1001, ButtonA=1002, ButtonB=1003, ButtonR1=1004, ButtonL1=1005, ButtonR2=1006, ButtonL2=1007, ButtonR3=1008, ButtonL3=1009, ButtonStart=1010, ButtonSelect=1011, DPadLeft=1012, DPadRight=1013, DPadUp=1014, DPadDown=1015, Thumbstick1=1016, Thumbstick2=1017, Thumbstick1Up=1018, Thumbstick1Down=1019, Thumbstick1Left=1020, Thumbstick1Right=1021, Thumbstick2Up=1022, Thumbstick2Down=1023, Thumbstick2Left=1024, Thumbstick2Right=1025, MouseLeftButton=1026, MouseRightButton=1027, MouseMiddleButton=1028, MousePosition=1033, TouchPosition=1034, MouseWheel=1035, TrackpadPan=1040, TrackpadPinch=1045, MouseDelta=1048, TouchDelta=1049, TouchPinch=1050, ButtonCenter=1051, ButtonBack=1052, ButtonUp=1053, ButtonDown=1054, ButtonLeft=1055, ButtonRight=1056, RotationRate=1061, PitchRate=1062, YawRate=1063, RollRate=1064, LinearAcceleration=1070, Gravity=1075, PitchTilt=1080, RollTilt=1081, SpatialOrientation=1082
- **`Enum.UserInputType`** (21): MouseButton1=0, MouseButton2=1, MouseButton3=2, MouseWheel=3, MouseMovement=4, Touch=7, Keyboard=8, Focus=9, Accelerometer=10, Gyro=11, Gamepad1=12, Gamepad2=13, Gamepad3=14, Gamepad4=15, Gamepad5=16, Gamepad6=17, Gamepad7=18, Gamepad8=19, TextInput=20, InputMethod=21, None=22
- **`Enum.UserInputState`** (5): Begin=0, Change=1, End=2, Cancel=3, None=4
- **`Enum.ModifierKey`** (4): Shift=0, Ctrl=1, Alt=2, Meta=3
- **`Enum.ContextActionResult`** (2): Sink=0, Pass=1
- **`Enum.Material`** (45): Plastic=256, SmoothPlastic=272, Neon=288, Wood=512, WoodPlanks=528, Marble=784, Basalt=788, Slate=800, CrackedLava=804, Concrete=816, Limestone=820, Granite=832, Pavement=836, Brick=848, Pebble=864, Cobblestone=880, Rock=896, Sandstone=912, CorrodedMetal=1040, DiamondPlate=1056, Foil=1072, Metal=1088, Grass=1280, LeafyGrass=1284, Sand=1296, Fabric=1312, Snow=1328, Mud=1344, Ground=1360, Asphalt=1376, Salt=1392, Ice=1536, Glacier=1552, Glass=1568, ForceField=1584, Air=1792, Water=2048, Cardboard=2304, Carpet=2305, CeramicTiles=2306, ClayRoofTiles=2307, RoofShingles=2308, Leather=2309, Plaster=2310, Rubber=2311
- **`Enum.PartType`** (6): Ball=0, Block=1, Cylinder=2, Wedge=3, CornerWedge=4, Capsule=5
- **`Enum.NormalId`** (6): Right=0, Top=1, Back=2, Left=3, Bottom=4, Front=5
- **`Enum.Axis`** (3): X=0, Y=1, Z=2
- **`Enum.SurfaceType`** (10): Smooth=0, Glue=1, Weld=2, Studs=3, Inlet=4, Universal=5, Hinge=6, Motor=7, SteppingMotor=8, SmoothNoOutlines=10
- **`Enum.HumanoidStateType`** (17): FallingDown=0, Ragdoll=1, GettingUp=2, Jumping=3, Swimming=4, Freefall=5, Flying=6, Landed=7, Running=8, RunningNoPhysics=10, StrafingNoPhysics=11, Climbing=12, Seated=13, PlatformStanding=14, Dead=15, Physics=16, None=18
- **`Enum.HumanoidRigType`** (2): R6=0, R15=1
- **`Enum.AnimationPriority`** (7): Idle=0, Movement=1, Action=2, Action2=3, Action3=4, Action4=5, Core=1000
- **`Enum.EasingStyle`** (13): Linear=0, Sine=1, Back=2, Quad=3, Quart=4, Quint=5, Bounce=6, Elastic=7, Exponential=8, Circular=9, Cubic=10, Bezier=11, Spring=12
- **`Enum.EasingDirection`** (3): In=0, Out=1, InOut=2
- **`Enum.PlaybackState`** (6): Begin=0, Delayed=1, Playing=2, Paused=3, Completed=4, Cancelled=5
- **`Enum.RaycastFilterType`** (2): Exclude=0, Include=1
- **`Enum.CameraType`** (8): Fixed=0, Attach=1, Watch=2, Track=3, Follow=4, Custom=5, Scriptable=6, Orbital=7
- **`Enum.MouseBehavior`** (3): Default=0, LockCenter=1, LockCurrentPosition=2
- **`Enum.CoreGuiType`** (10): PlayerList=0, Health=1, Backpack=2, Chat=3, All=4, EmotesMenu=5, SelfView=6, Captures=7, AvatarSwitcher=8, ExperienceShop=9
- **`Enum.RenderPriority`** (5): First=0, Input=100, Camera=200, Character=300, Last=2000
- **`Enum.StepFrequency`** (6): Hz60=0, Hz30=1, Hz15=2, Hz10=3, Hz5=4, Hz1=5
- **`Enum.RunContext`** (4): Legacy=0, Server=1, Client=2, Plugin=3
- **`Enum.SortDirection`** (2): Ascending=0, Descending=1
- **`Enum.ThumbnailType`** (3): HeadShot=0, AvatarBust=1, AvatarThumbnail=2
- **`Enum.ThumbnailSize`** (7): Size48x48=0, Size180x180=1, Size420x420=2, Size60x60=3, Size100x100=4, Size150x150=5, Size352x352=6
- **`Enum.TextXAlignment`** (3): Left=0, Right=1, Center=2
- **`Enum.TextYAlignment`** (3): Top=0, Center=1, Bottom=2
- **`Enum.TextTruncate`** (3): None=0, AtEnd=1, SplitWord=2
- **`Enum.FillDirection`** (2): Horizontal=0, Vertical=1
- **`Enum.HorizontalAlignment`** (3): Center=0, Left=1, Right=2
- **`Enum.VerticalAlignment`** (3): Center=0, Top=1, Bottom=2
- **`Enum.SortOrder`** (2): Name=0, LayoutOrder=2
- **`Enum.AutomaticSize`** (4): None=0, X=1, Y=2, XY=3
- **`Enum.ScaleType`** (5): Stretch=0, Slice=1, Tile=2, Fit=3, Crop=4
- **`Enum.ZIndexBehavior`** (2): Global=0, Sibling=1
- **`Enum.FontWeight`** (9): Thin=100, ExtraLight=200, Light=300, Regular=400, Medium=500, SemiBold=600, Bold=700, ExtraBold=800, Heavy=900
- **`Enum.FontStyle`** (2): Normal=0, Italic=1
- **`Enum.ProductPurchaseDecision`** (2): NotProcessedYet=0, PurchaseGranted=1
- **`Enum.ReceiptDecision`** (2): NotProcessedYet=0, Processed=1
- **`Enum.ReceiptType`** (3): DeveloperProduct=0, RobuxTransferSender=1, RobuxTransferReceiver=2
- **`Enum.InfoType`** (5): Asset=0, Product=1, GamePass=2, Subscription=3, Bundle=4
- **`Enum.TeleportResult`** (8): Success=0, Failure=1, GameNotFound=2, GameEnded=3, GameFull=4, Unauthorized=5, Flooded=6, IsTeleporting=7
- **`Enum.PathStatus`** (2): Success=0, NoPath=5
- **`Enum.PathWaypointAction`** (3): Walk=0, Jump=1, Custom=2
- **`Enum.PlayerExitReason`** (3): Unknown=0, PlatformKick=1, CreatorKick=2
- **`Enum.MessageType`** (4): MessageOutput=0, MessageInfo=1, MessageWarning=2, MessageError=3
- **`Enum.DataStoreRequestType`** (17): GetAsync=0, SetIncrementAsync=1, UpdateAsync=2, GetSortedAsync=3, SetIncrementSortedAsync=4, OnUpdate=5, ListAsync=6, GetVersionAsync=7, RemoveVersionAsync=8, StandardRead=9, StandardWrite=10, StandardList=11, StandardRemove=12, OrderedRead=13, OrderedWrite=14, OrderedList=15, OrderedRemove=16
- **`Enum.TextFilterContext`** (2): PublicChat=1, PrivateChat=2
- **`Enum.CompressionAlgorithm`** (1): Zstd=0
- **`Enum.HashAlgorithm`** (5): Blake2b=0, Blake3=1, Md5=2, Sha1=3, Sha256=4
- **`Enum.SerializationFormat`** (3): Binary=0, Json=1, Luau=2
- **`Enum.VelocityConstraintMode`** (3): Line=0, Plane=1, Vector=2
- **`Enum.ActuatorRelativeTo`** (3): Attachment0=0, Attachment1=1, World=2
- **`Enum.ActuatorType`** (3): None=0, Motor=1, Servo=2
- **`Enum.PositionAlignmentMode`** (2): OneAttachment=0, TwoAttachment=1
- **`Enum.OrientationAlignmentMode`** (2): OneAttachment=0, TwoAttachment=1
- **`Enum.RollOffMode`** (4): Inverse=0, Linear=1, LinearSquare=2, InverseTapered=3
- **`Enum.ProximityPromptStyle`** (2): Default=0, Custom=1
- **`Enum.ProximityPromptExclusivity`** (3): OnePerButton=0, OneGlobally=1, AlwaysShow=2
- **`Enum.HighlightDepthMode`** (2): AlwaysOnTop=0, Occluded=1
- **`Enum.ParticleEmitterShape`** (4): Box=0, Sphere=1, Cylinder=2, Disc=3
- **`Enum.InputActionType`** (6): Bool=0, Direction1D=1, Direction2D=2, Direction3D=3, ViewportPosition=4, CFrame=5
- **`Enum.FinishRecordingOperation`** (3): Cancel=0, Commit=1, Append=2
- **`Enum.InitialDockState`** (5): Top=0, Bottom=1, Left=2, Right=3, Float=4
- **`Enum.SecurityCapability`** (51): RunClientScript=0, RunServerScript=1, AccessOutsideWrite=2, LoadString=4, ScriptGlobals=5, CreateInstances=6, Basic=7, Audio=8, DataStore=9, Network=10, Physics=11, UI=12, CSG=13, Chat=14, Animation=15, Input=17, Environment=18, RemoteEvent=19, LegacySound=20, Players=21, CapabilityControl=22, Plugin=23, LocalUser=24, WritePlayer=25, RobloxScript=26, RobloxEngine=27, Unassigned=28, InternalTest=29, PluginOrOpenCloud=30, Assistant=31, RemoteCommand=32, AssetRead=33, AssetManagement=34, DynamicGeneration=35, PlatformAvatarEditing=36, AssetCreateUpdate=37, Capture=38, SensitiveInput=39, Monetization=40, LoadOwnedAsset=41, Social=42, ServerCommunication=43, Logging=44, PromptExternalPurchase=45, Groups=46, Teleport=47, Consequences=48, Material=49, AvatarBehavior=50, AvatarAppearance=51, LoadUnownedAsset=52

---

## Appendix E — Sources and how to refresh

**Sources used for this snapshot (December 2026)**

- The engine API dump for client version `0.751.0.7511587`: `API-Dump.json`, as
  mirrored by the community Roblox-Client-Tracker project
  (`https://raw.githubusercontent.com/MaximumADHD/Roblox-Client-Tracker/roblox/API-Dump.json`).
  Every class, member, security level, thread-safety tag and enum count in
  this file comes from it.
- The official reference YAML in
  [Roblox/creator-docs](https://github.com/Roblox/creator-docs) under
  `content/en-us/reference/engine/`:
  - `globals/LuaGlobals.yaml` and `globals/RobloxGlobals.yaml`
  - `libraries/*.yaml` (`math`, `string`, `table`, `task`, `coroutine`, `bit32`, `buffer`, `vector`, `utf8`, `os`, `debug`)
  - `datatypes/*.yaml`
  - `classes/*.yaml` (deprecation messages and limits)
- The human-readable docs are at <https://create.roblox.com/docs/reference/engine>.

**Refreshing the generated parts**

1. Download the latest `API-Dump.json`. Inside Studio, `ReflectionService`
   gives the same information at runtime.
2. For each class, members whose `Security` is `None` are the game API.
   `PluginSecurity` members are the plugin API. Everything else is internal.
3. Skip members tagged `Deprecated`, `Hidden` or `NotScriptable`. Read
   `Tags` for `Yields`, `ReadOnly`, `NotCreatable` and `Service`, and read
   `ThreadSafety` for Parallel Luau.
4. Rebuild Appendices A–D from the class and enum lists. Compare against the
   creator-docs YAML for new `deprecation_message` values and update
   [§16](#16-deprecated-apis-and-their-replacements).

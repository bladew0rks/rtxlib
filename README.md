# rtxlib

Low-allocation utility library for Garry's Mod. Most hot-path APIs operate on plain numbers or write into caller-provided tables/matrices instead of allocating `Vector`/`Angle`/`Matrix` objects.

## Install

Drop it into `garrysmod/addons`, or vendor `lua/rtxlib/` into your addon:

```lua
AddCSLuaFile("youraddon/vendor/rtxlib/init.lua")
include("youraddon/vendor/rtxlib/init.lua")
```

If another addon loads a newer copy, `rtxlib.VERSION` prevents older copies from overwriting it. If your autorun runs alphabetically before `rtxlib`, call `if not rtxlib then include("rtxlib/init.lua") end`.

## Modules

| Module | Summary |
|---|---|
| [`rtxlib.math`](#rtxlibmath) | Scalar helpers, axis rotation, 3x4 array matrices, `BlendMatrix` |
| [`rtxlib.quat`](#rtxlibquat) | Plain-number quaternions and `rtxlib.Quaternion` objects |
| [`rtxlib.ease`](#rtxlibease) | Frame-rate independent `Lerp`, `Damp`, easing curves |
| [`rtxlib.spring`](#rtxlibspring) | `SmoothDamp`, `SmoothDampAngle`, `DampQuat`, `Step`, `SecondOrder` |
| [`rtxlib.curve`](#rtxlibcurve) | Catmull-Rom, Hermite, Bezier, arc-length `Path` |
| [`rtxlib.random`](#rtxlibrandom) | Seeded RNG, stateless `Hash`, Perlin `Noise` + fBm |
| [`rtxlib.ds`](#rtxlibds) | `Pool`, `Ring`, `Heap`, `LRU` |
| [`rtxlib.signal`](#rtxlibsignal) | Signals with `Connect`, `Once`, `Fire`, `FireFast`, `Wait` |
| [`rtxlib.trove`](#rtxlibtrove) | Scoped cleanup tracker for hooks, timers, net, callbacks, entities, signals, tasks |
| [`rtxlib.spatial`](#rtxlibspatial) | 3D spatial `Hash` and `Octree` |
| [`rtxlib.geom`](#rtxlibgeom) | Raycasts, closest points, overlaps, `Frustum`, 2D rect/poly helpers |
| [`rtxlib.bone`](#rtxlibbone) | Safe bone matrix copy/set, cached lookups, subtree delta transforms |
| [`rtxlib.ik`](#rtxlibik) | Two-bone IK on numbers or directly on entity bones |
| [`rtxlib.anim`](#rtxlibanim) | Cached lowercase `SequenceName` |
| [`rtxlib.net`](#rtxlibnet) | Quantized writers/readers, `Schema`, chunked `SendLarge` |
| [`rtxlib.buf`](#rtxlibbuf) | Binary `Reader`/`Writer` and bitstream |
| [`rtxlib.mdl`](#rtxlibmdl) | `.mdl` binary parser (bones, sequences, events, includes) |
| [`rtxlib.task`](#rtxlibtask) | Pooled coroutine scheduler and frame-time budgeting |
| [`rtxlib.bench`](#rtxlibbench) | Micro-benchmarks and live scope profiler with HUD overlay |
| [`rtxlib.layout`](#rtxliblayout) | Immediate-mode Clay-style flexbox layout |

---

## `rtxlib.math`

- `Clamp01(x)` — clamps `x` to `[0, 1]`.
- `Smoothstep(t)` / `Smoothstep01(t)` — cubic smoothstep.
- `Unit(x, y, z)` -> `ux, uy, uz, len` — returns `0, 0, 0, 0` if length `< 1e-6`.
- `RotateXYZ(vx, vy, vz, ax, ay, az, cos, sin)` -> `x, y, z` — Rodrigues rotation around unit axis `a`.
- `TurnMatrix(mat, axis, cos, sin, pivot)` -> `mat` — rotates a `VMatrix` in place around `pivot`.
- `ReadMatrix(out, mat)` — unpacks a `VMatrix` into a 12-number row-major 3x4 table (`out[1..12]`).
- `CopyMatrix(out, src)` — copies 12 numbers.
- `MulMatrix(out, lhs, rhs)` — `out = lhs * rhs` for 12-number 3x4 tables.
- `InvMulMatrix(out, lhs, rhs)` -> `bool` — `out = lhs^-1 * rhs`; returns `false` if singular.
- `QuatRot(x, y, z, w)` / `BetweenRot(ax, ay, az, bx, by, bz)` / `RotMul(out, mat)` — builds a scratch 3x3 rotation and left-multiplies `mat`'s rotation part into `out`.
- `BlendMatrix(from, to, w, out)` -> `out` — decomposes two `VMatrix` transforms, slerps rotation, lerps translation and scale into `out`.

## `rtxlib.quat`

Plain-number functions take and return `(x, y, z, w)` with no allocations. Angles are degrees in `FromAngles`/`ToAngles`; radians in `AxisAngle`/`ToAxisAngle`/`Angle`/`Integrate`.

- `Dot`, `Normalize`, `Mul`, `Inverse`, `Log`, `Exp`, `Pow`, `Difference`
- `AxisAngle(ax, ay, az, rad)` / `ToAxisAngle(x, y, z, w)` -> `ax, ay, az, rad`
- `Rotate(x, y, z, w, vx, vy, vz)` -> `vx, vy, vz`
- `Slerp(ax, ay, az, aw, bx, by, bz, bw, t)` / `Nlerp(...)` / `Angle(...)`
- `FromBasis(m00..m22)` / `FromRotation(m00..m22)` / `FromMatrix(mat)`
- `ToRotation(x, y, z, w)` -> 9 numbers / `ToMatrix(out, x, y, z, w, tx, ty, tz, sx, sy, sz)` -> `out`
- `FromAngles(p, y, r)` / `ToAngles(x, y, z, w)` -> `p, y, r`
- `LookRotation(fx, fy, fz, ux, uy, uz)` — `u` defaults to `0, 0, 1`.
- `ToRotationVector(x, y, z, w)` / `AngularVelocity(a..., b..., dt)` / `Integrate(x, y, z, w, rx, ry, rz, dt)`
- `RotateOnto(x, y, z, w, fx, fy, fz, tx, ty, tz)` — shortest rotation from direction `f` to `t`, composed onto `q`.
- `SwingTwist(x, y, z, w, ax, ay, az)` -> `sx, sy, sz, sw, tx, ty, tz, tw` — decomposes `q` around unit axis `a` so `q = swing * twist`.

`rtxlib.Quaternion` wraps the same operations as objects: `.new(x, y, z, w)`, `.identity`, `.axisAngle(axis, rad)`, `.angles(ang)`, `.lookRotation(fwd, up)`, `.matrix(mat)`, `.IsQuaternion(v)`, with `*`, `^`, `-`, `==` and matching methods (`:Slerp`, `:Rotate`, `:ToMatrix`, `:SwingTwist`, etc.).

## `rtxlib.ease`

- `Delta()` — `RealFrameTime() * game.GetTimeScale()`, or `0` when paused.
- `Lerp(cur, target, time, dt)` — moves `cur` toward `target` linearly over `time` seconds (`dt` defaults to `Delta()`).
- `DampFactor(speed, dt)` — `1 - exp(-speed * dt)`.
- `Damp(cur, target, speed, dt)` — exponential smoothing toward `target`.
- Curves (`t` in `0..1`): `InQuad`, `OutQuad`, `InOutQuad`, `InCubic`, `OutCubic`, `InOutCubic`, `InSine`, `OutSine`, `InOutSine`, `InExpo`, `OutExpo`, `InCirc`, `OutCirc`, `InBack`, `OutBack`, `InElastic`, `OutElastic`, `InBounce`, `OutBounce`, `InOutBounce`.

## `rtxlib.spring`

- `SmoothDamp(cur, target, vel, smoothTime, dt, maxSpeed)` -> `value, vel` — critically damped spring.
- `SmoothDampAngle(cur, target, vel, smoothTime, dt, maxSpeed)` -> `angle, vel` — wraps shortest 360° delta.
- `DampQuat(ax, ay, az, aw, bx, by, bz, bw, speed, dt)` -> `x, y, z, w`.
- `Step(cur, target, vel, stiffness, damping, dt)` -> `value, vel` — sub-stepped Hooke spring (120 Hz).
- `SecondOrder(freq, damping, response, x1, x2, x3, x4)` — 1 to 4 channel second-order dynamics object with `:SetParams(freq, damping, response)`, `:Reset(...)`, `:Update(dt, ...)`.

## `rtxlib.curve`

- `CatmullRom(p0, p1, p2, p3, t)` / `CatmullRomDeriv(p0, p1, p2, p3, t)`
- `Hermite(p0, m0, p1, m1, t)`
- `QuadBezier(p0, p1, p2, t)` / `CubicBezier(p0, p1, p2, p3, t)` / `Bezier(points, t)`
- `Sample(keys, x)` / `SampleRows(rows, frame, column)` — Catmull-Rom lookup over keyframe tables.
- `Path(points)` — arc-length parameterized 3D Catmull-Rom spline from `{ Vector, ... }`:
  - `:Length()`
  - `:At(frac)` -> `x, y, z` (`frac` in `0..1`)
  - `:Tangent(frac)` -> `ux, uy, uz`
  - `:Closest(x, y, z)` -> `frac, px, py, pz, dist`
  - `:Point(seg, t)`, `:Deriv(seg, t)`, `:Rebuild()`

## `rtxlib.random`

- `Hash(a, b, c)` -> `[0, 1)` — deterministic stateless hash of 1–3 numbers.
- `New(seed)` — xorshift32 RNG: `:Seed(seed)`, `:Next()`, `:Float()`, `:Range(lo, hi)`, `:Int(lo, hi)`, `:Bool(chance)`, `:Sign()`, `:Normal(mean, dev)`, `:Pick(list)`, `:Shuffle(list)`.
- `Noise(seed)` — Perlin noise: `:Get1(x)`, `:Get2(x, y)`, `:Get3(x, y, z)`, `:Fbm(x, y, z, octaves, lacunarity, gain)` (omit `z` for 2D, omit `y, z` for 1D).

## `rtxlib.ds`

- `Pool(create, reset)` — object pool: `:Get()`, `:Put(obj)`, `:Count()`.
- `Ring(capacity)` — fixed-size ring buffer (overwrites oldest on full, returning dropped item): `:Push(v)`, `:Pop()`, `:Peek()`, `:At(i)`, `:Count()`, `:Clear()`.
- `Heap(less)` — binary min-heap (default `a < b`): `:Push(v)`, `:Pop()`, `:Peek()`, `:Count()`, `:Clear()`.
- `LRU(capacity)` — O(1) LRU cache with node recycling (`:Set` returns evicted `key, value` if full): `:Get(k)`, `:Set(k, v)`, `:Remove(k)`, `:Clear()`, `:Count()`.

## `rtxlib.signal`

- `New()` / `Is(v)`
- `sig:Connect(fn)` -> `conn` (`conn:Disconnect()`, `conn.Connected`)
- `sig:Once(fn)` -> `conn` (no wrapper closure allocated)
- `sig:Fire(...)` — calls listeners via `xpcall` with `ErrorNoHaltWithStack`.
- `sig:FireFast(...)` — direct call without `xpcall` (JIT-friendly for hot paths).
- `sig:Wait()` — yields current coroutine until next fire, returning fired arguments.
- `sig:DisconnectAll()` / `sig:Destroy()`

## `rtxlib.trove`

Tracks resources and cleans them up in reverse order on `:Clean()` (alias `:Destroy()`).

```lua
local t = rtxlib.trove.New()
t:AttachToEntity(ent)
t:Hook("Think", function() ... end)
t:Connect(mySignal, onEvent)
t:Delay(2, function() ... end)
```

- `New()`
- `:Add(obj, method)` — auto-detects functions, `Destroy`/`Disconnect`/`Clean`/`Remove` methods, and valid GMod entities/panels.
- `:Hook(event, fn, name)`, `:Timer(delay, reps, fn)`, `:Receive(name, fn)`, `:Callback(ent, event, fn)`
- `:Connect(signal, fn)`, `:Task(fn, ...)`, `:Delay(sec, fn, ...)`, `:Model(mdl, renderGroup)`, `:Extend()`
- `:Remove(obj)`, `:AttachToEntity(ent)`, `:Clean()`

## `rtxlib.spatial`

- `Hash(cellSize)` — uniform 3D grid (default `128`), pools empty cell tables:
  - `:Insert(item, x, y, z)`, `:Update(item, x, y, z)`, `:Remove(item)`, `:Position(item)`, `:Count()`, `:Clear()`
  - `:QueryBox(minX, minY, minZ, maxX, maxY, maxZ, out)` -> `out, count`
  - `:Query(x, y, z, radius, out)` -> `out, count`
  - `:Nearest(x, y, z, maxRadius)` -> `item, dist`
- `Octree(minPos, maxPos, capacity, maxDepth)` — dynamic 3D octree (pools nodes, prunes empty leaves):
  - Same `:Insert`, `:Update`, `:Remove`, `:Clear`, `:Count`, `:QueryBox`, `:Query`, `:Nearest`.

Pass a reused table as `out` to avoid query allocations.

## `rtxlib.geom`

All functions take plain numbers and allocate nothing. Ray functions return hit distance `t` (or `tNear, tFar`, `0` if starting inside) or `nil` on miss.

- Rays: `RayPlane`, `RaySphere`, `RayAABB`, `RayOBB(ox, oy, oz, dx, dy, dz, mat12, minX..maxZ)`, `RayCapsule`, `RayTriangle(ox..dz, ax..cz, cull)` -> `t, u, v`
- Closest points: `ClosestPointSegment` -> `cx, cy, cz, t, dist2`, `ClosestPointAABB` -> `cx, cy, cz, dist2`, `ClosestPointTriangle` -> `qx, qy, qz, dist2`, `SegmentSegment` -> `c1x..c2z, s, t, dist2`
- Overlaps: `AABBOverlap`, `SphereAABB`, `CapsuleSphere`, `CapsuleCapsule`
- `Frustum()` — reusable 6-plane frustum:
  - `:SetPerspective(ox, oy, oz, fx, fy, fz, rx, ry, rz, ux, uy, uz, fovDeg, aspect, near, far)`
  - `:SetPlane(i, nx, ny, nz, d)`
  - `:Point(x, y, z)`, `:Sphere(x, y, z, r)`, `:AABB(minX, minY, minZ, maxX, maxY, maxZ)`
- 2D: `PointInRect`, `RectOverlap`, `RectIntersect` -> `x, y, w, h`, `PointInPoly(px, py, flatVerts, n)`, `SegmentIntersect2D` -> `x, y, t, u`

## `rtxlib.bone`

- `Copy(ent, bone, out)` -> `out` or `nil` — safely copies a bone matrix into `out`, returning `nil` if the bone wasn't built this setup.
- `Set(ent, bone, mat)` -> `bool` — only sets if the bone is valid this setup.
- `Id(ent, name)` -> `id` or `nil` — per-model cached `LookupBone`.
- `Children(ent, bone, stop)` -> `{ id, ... }` — per-model cached descendant list, optionally stopping at `stop`.
- `ApplyDelta(ent, bone, mat, stop)` -> `bool` — moves `bone` to `mat` and propagates the delta transform to its children.

## `rtxlib.ik`

- `TwoBone(rx, ry, rz, tx, ty, tz, px, py, pz, upper, lower, stretch)` -> `kx, ky, kz, hx, hy, hz` — pure-number 2-bone solver with pole vector `p` and optional soft stretch (`> 1`).
- `Solve(ent, upperBone, lowerBone, endBone, target, pole, stretch)` -> `bool` — solves and writes directly to an entity's bone matrices.

## `rtxlib.anim`

- `SequenceName(ent, seq)` — cached lowercase `GetSequenceName` per entity/model (`seq` defaults to `ent:GetSequence()`).

## `rtxlib.net`

Quantized primitives:
- `WriteFixed(v, max, bits)` / `ReadFixed(max, bits)`
- `WriteRange(v, min, max, bits)` / `ReadRange(min, max, bits)`
- `WriteFlags(bits, ...)` / `ReadFlags(bits)`
- `WriteVarUInt(v)` / `ReadVarUInt()`
- `WriteNormal(dir, bits)` / `ReadNormal(bits, out)` — octahedral encoding (default 12 bits/axis).
- `WritePosition(pos, bits)` / `ReadPosition(bits, out)` — world bounds `±32768` (default 20 bits/axis).
- `WriteAngle(ang, bits)` / `ReadAngle(bits, out)` — default 12 bits/axis.
- `WriteQuat(x, y, z, w, bits)` (or `(quatObj, bits)`) / `ReadQuat(bits)` -> `x, y, z, w` — smallest-three encoding (default 10 bits/axis = 32 bits total).

Schemas (`Read(out)` reuses existing `Vector`/`Angle`/`Quaternion`/`Color` objects inside `out`):

```lua
local Packet = rtxlib.net.Schema({
    { "id", "varuint" },
    { "pos", "position", 20 },
    { "rot", "quat", 10 },
    { "hp", "fixed", 100, 8 },
})
Packet:Write(data)
Packet:Read(reusedTbl)
```

Supported field types: `uint`, `int`, `varuint`, `bool`, `fixed`, `range`, `normal`, `position`, `qangle`, `quat`, `color`, `float`, `double`, `string`, `entity`, `vector`, `angle`.

Chunked transfers (LZMA-compressed, rate-limited):
- `SendLarge(name, data, target)` — client sends to server; server sends to `target` or broadcasts if `nil`.
- `ReceiveLarge(name, function(data, ply) ... end)`

## `rtxlib.buf`

Stateless 0-based little-endian reads on raw strings: `U8`, `I8`, `U16`, `I16`, `U32`, `I32`, `F32`, `F64`, `CString`.

Reusable cursor `Reader(data, pos)` and `Writer()` (pre-interned byte table, zero intermediate string allocations):

```lua
local w = rtxlib.buf.Writer()
w:VarUInt(42):F32(3.14):Bits(5, 3):Bits(1, 1):Align():String("hi")
local blob = w:Finish()

local r = rtxlib.buf.Reader(blob)
local id, f, a, b = r:VarUInt(), r:F32(), r:Bits(3), r:Bits(1)
r:Align()
local s = r:String()
```

- `Reader`: `:Reset(data, pos)`, `:Tell()`, `:Size()`, `:Remaining()`, `:EOF()`, `:Seek(pos)`, `:Skip(n)`, `:Align()`, `:U8`..`:I32`, `:Bool()`, `:F32()`, `:F64()`, `:VarUInt()`, `:VarInt()` (ZigZag), `:Bytes(n)`, `:String()`, `:CString()`, `:Vec3()`, `:Vector(out)`, `:Bits(n)` (1–32 bits).
- `Writer`: `:Reset()`, `:Clear()`, `:Size()`, `:Align()`, matching writers for every `Reader` type, `:Finish()`.

## `rtxlib.mdl`

Cached `.mdl` header parser (versions 44–49, follows `$includemodel` up to depth 4):
- `Read(path)` -> `{ path, version, name, bones, sequences, includes }`
- `Sequences(path)` / `Sequence(path, name)` -> `{ label, activity, len, frames, fps, events }`
- `Bones(path)` -> `{ [0..n-1] = { name, parent, pos, quat, flags, proctype }, count = n }`
- `Clear(path)` — clears one entry or the whole cache.
- Raw helpers: `Int32`, `Int16`, `Float`, `String`.

## `rtxlib.task`

Pooled coroutine scheduler stepped on `Think`.

```lua
local h = rtxlib.task.Spawn(function()
    for i = 1, 50000 do
        DoWork(i)
        rtxlib.task.YieldIfOver(2)
    end
end)
```

- `Spawn(fn, ...)` -> `handle` (runs immediately until first yield)
- `Defer(fn, ...)` -> `handle` (runs next tick)
- `Delay(sec, fn, ...)` / `DelayReal(sec, fn, ...)` -> `handle` (`CurTime` / `RealTime`)
- `Wait(sec)` / `WaitReal(sec)` -> `elapsed` (inside coroutine)
- `NextFrame()` -> `dt` (inside coroutine)
- `YieldIfOver(budgetMs)` -> `yielded` — yields until next tick if the current task slice exceeded `budgetMs`.
- `Cancel(handle)` (or `handle:Cancel()` / `handle:Destroy()`), `Running()`, `Count()`, `Step(now, realNow)`

## `rtxlib.bench`

Micro-benchmarks (warms up JIT trace before measuring time and GC delta):
- `Measure(fn, iters, warmup)` -> `avgUs, allocBytesPerOp, totalMs, allocKB`
- `Run(fn, iters, warmup)` -> `{ iterations, totalMs, avgUs, allocKB, allocBytes }`
- `Compare(cases, iters, warmup)` -> sorted array with `.name` and `.ratio`
- `Format(name, res)` -> summary string

Live scope profiler:

```lua
rtxlib.bench.Begin("hud")
    rtxlib.bench.Begin("layout")
    DoLayout()
    rtxlib.bench.End()
rtxlib.bench.End()
rtxlib.bench.Frame()
rtxlib.bench.Draw(10, 10, 320, 16.67)
```

- `Begin(name)`, `End()`, `Wrap(name, fn)`, `Frame()`, `AutoFrame(enabled, hookName)`
- `Get(name)` -> `lastMs, avgMs, maxMs, lastCalls, avgAllocKB`
- `Scopes()`, `SetWindow(frames)`, `TrackAllocs(bool)`, `Reset(name)`, `Draw(x, y, width, budgetMs)`

## `rtxlib.layout`

Immediate-mode flexbox layout inspired by Clay.

```lua
local L = rtxlib.layout
L.Begin(ScrW(), ScrH())
L.Open({ w = 300, h = L.Fit(), direction = "column", padding = 8, gap = 6, color = bg })
    L.Open({ w = L.Grow(), justify = "between", alignY = "center" })
        L.Text("Health", { font = "DermaDefault", color = color_white })
        L.Text("100", { font = "DermaDefault", color = color_white })
    L.Close()
L.Close()
local cmds, n = L.End()
L.Draw(cmds, n)
```

- Sizing: `fixed` number, `Fit(min, max)` (default), `Grow(min, max)`, `Percent(frac, min, max)`.
- Tree: `Begin(w, h)`, `Open(cfg)`, `Text(str, cfg)`, `Image(mat, cfg)`, `Close()`, `End()` -> `cmds, count`, `Draw(cmds, n)`.
- Box `cfg` fields: `id`, `w`, `h`, `x`, `y`, `direction` (`"row"`/`"column"`), `padding` (number or `{ l, t, r, b }`), `gap`, `lineGap`, `wrap` (`true` for row flex-wrap), `alignX`, `alignY`, `alignSelf` (`"start"`/`"center"`/`"end"`/`"stretch"`), `justify` (`"start"`/`"center"`/`"end"`/`"between"`/`"around"`/`"evenly"`), `aspectRatio`, `color`, `radius`, `border` (`{ color, width }` or `{ color, l, t, r, b, betweenChildren }`), `clip`, `scrollX`, `scrollY`, `floating` (`true` or `{ z, anchor, attachX, attachY, selfX, selfY, x, y, passThrough }`), `custom` (`function(x, y, w, h, cmd)`).
- Text `cfg` fields: `id`, `w`, `h`, `font`, `color`, `align`, `lineHeight`, `wrap` (`false` disables), `ellipsis` (`true` or suffix string when `wrap == false`).
- Queries (valid after `End()`): `Get(id)` -> `x, y, w, h`, `ClipRect(id)`, `ContentSize(id)`, `PointerOver(id, mx, my)`, `Hovered(mx, my)`.
- Fonts & cache: `SetMeasure(fn)`, `SetFont(name, fn)`, `SetCacheSize(n)`, `ClearCache()`.
- Debug view: `Snapshot()`, `DrawDebug(snap, ox, oy, scale, mx, my)` -> `hoveredIdx`, `DrawDebugInfo(snap, i, ox, oy, scale)`, `DebugTreeSize(snap, title)`, `DrawDebugTree(snap, x, y, hovered, title)`.

## License

MIT

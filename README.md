# rtxlib

High performance somewhat general purpose utility library for Garry's Mod.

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
| [`rtxlib.math`](docs/math.md) | Scalar helpers, axis rotation, 3x4 array matrices, `BlendMatrix` |
| [`rtxlib.quat`](docs/quat.md) | Plain-number quaternions and `rtxlib.Quaternion` objects |
| [`rtxlib.ease`](docs/ease.md) | Frame-rate independent `Lerp`, `Damp`, easing curves |
| [`rtxlib.spring`](docs/spring.md) | `SmoothDamp`, `SmoothDampAngle`, `DampQuat`, `Step`, `SecondOrder` |
| [`rtxlib.curve`](docs/curve.md) | Catmull-Rom, Hermite, Bezier, arc-length `Path` |
| [`rtxlib.random`](docs/random.md) | Seeded RNG, stateless `Hash`, Perlin `Noise` + fBm |
| [`rtxlib.ds`](docs/ds.md) | `Pool`, `Ring`, `Heap`, `LRU` |
| [`rtxlib.signal`](docs/signal.md) | Signals with `Connect`, `Once`, `Fire`, `FireFast`, `Wait` |
| [`rtxlib.trove`](docs/trove.md) | Scoped cleanup tracker for hooks, timers, net, callbacks, entities, signals, tasks |
| [`rtxlib.spatial`](docs/spatial.md) | 3D spatial `Hash` and `Octree` |
| [`rtxlib.geom`](docs/geom.md) | Raycasts, closest points, overlaps, `Frustum`, 2D rect/poly helpers |
| [`rtxlib.bone`](docs/bone.md) | Safe bone matrix copy/set, cached lookups, subtree delta transforms |
| [`rtxlib.ik`](docs/ik.md) | Two-bone IK on numbers or directly on entity bones |
| [`rtxlib.anim`](docs/anim.md) | Cached lowercase `SequenceName` |
| [`rtxlib.net`](docs/net.md) | Quantized writers/readers, `Schema`, chunked `SendLarge` |
| [`rtxlib.buf`](docs/buf.md) | Binary `Reader`/`Writer` and bitstream |
| [`rtxlib.mdl`](docs/mdl.md) | `.mdl` binary parser (bones, sequences, events, includes) |
| [`rtxlib.task`](docs/task.md) | Pooled coroutine scheduler and frame-time budgeting |
| [`rtxlib.bench`](docs/bench.md) | Micro-benchmarks and live scope profiler with HUD overlay |
| [`rtxlib.layout`](docs/layout.md) | Immediate-mode Clay-style flexbox layout |
| [`rtxlib.goap`](docs/goap.md) | Regressive A* Goal-Oriented Action Planner |

## License

MIT

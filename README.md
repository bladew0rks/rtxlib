# rtxlib

Performance oriented util lib for Garry's Mod

## Install

Drop it into `garrysmod/addons`, or vendor it: copy `lua/rtxlib/` into your addon and load it

```lua
AddCSLuaFile("youraddon/vendor/rtxlib/init.lua")
include("youraddon/vendor/rtxlib/init.lua")
```

## Modules

| Module | Contents |
|---|---|
| `rtxlib.math` | `Clamp01`, `Smoothstep`, `Unit`, axis rotation, 3x4 matrix helpers, `BlendMatrix` |
| `rtxlib.quat` | Quaternions as plain numbers (`Mul`, `Slerp`, `FromMatrix`, `ToAngles`, ...) and `rtxlib.Quaternion` objects |
| `rtxlib.ease` | Frame-rate independent `Lerp`, `Damp`, and the usual easing curves |
| `rtxlib.spring` | `SmoothDamp`, `SmoothDampAngle`, `DampQuat`, `Step`, `SecondOrder` |
| `rtxlib.curve` | Catmull-Rom, Hermite, Bezier, arc-length `Path` (`At`, `Tangent`, `Closest`) |
| `rtxlib.random` | Seeded RNG, stateless `Hash`, Perlin `Noise` with fBm |
| `rtxlib.ds` | `Pool`, `Ring`, `Heap`, `LRU` |
| `rtxlib.signal` | Events: `Connect`, `Once`, `Fire`, `FireFast`, `Wait` |
| `rtxlib.trove` | Cleanup tracker for hooks, timers, net receivers, callbacks, entities, signals, tasks |
| `rtxlib.spatial` | Spatial `Hash` and `Octree` for radius, box and nearest queries |
| `rtxlib.geom` | Ray intersections (plane, sphere, AABB, OBB, capsule, triangle), closest points, overlaps, `Frustum`, 2D rect/poly helpers |
| `rtxlib.bone` | Safe `Copy` (returns `nil` for bones not built this setup), `Set`, `Id`, `Children`, `ApplyDelta` |
| `rtxlib.ik` | Two-bone IK on numbers or straight on an entity's bones |
| `rtxlib.anim` | Cached lowercase `SequenceName` |
| `rtxlib.net` | Quantized writes (fixed, range, flags, varuint, normals, positions, angles, quats), message `Schema`, chunked `SendLarge` |
| `rtxlib.buf` | Binary `Reader`/`Writer` and bitstream (u8-f64, varint, strings, vec3, bit packing) |
| `rtxlib.mdl` | Reads .mdl files: bones, sequences, events, includes |
| `rtxlib.task` | Pooled coroutine scheduler: `Spawn`, `Defer`, `Delay`, `Wait`, `NextFrame`, `YieldIfOver`, `Cancel` |
| `rtxlib.bench` | Micro-benchmarks (`Measure`, `Run`, `Compare`) and live zero-alloc scope profiler with HUD overlay |
| `rtxlib.layout` | Immediate-mode Clay-style flexbox layout: sizing, flex-wrap, clipping/scrolling, floating overlays, hit testing, debug view |

## License

MIT

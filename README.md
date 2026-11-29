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
| `rtxlib.spring` | `SmoothDamp`, `Step`, `SecondOrder` |
| `rtxlib.curve` | Catmull-Rom, Hermite, Bezier, arc-length `Path` |
| `rtxlib.random` | Seeded RNG, stateless `Hash`, Perlin `Noise` with fBm |
| `rtxlib.ds` | `Pool`, `Ring`, `Heap`, `LRU` |
| `rtxlib.signal` | Events: `Connect`, `Once`, `Fire`, `Wait` |
| `rtxlib.trove` | Cleanup tracker for hooks, timers, net receivers, callbacks, entities, signals |
| `rtxlib.spatial` | Spatial `Hash` and `Octree` for radius, box and nearest queries |
| `rtxlib.bone` | Safe `Copy` (returns `nil` for bones not built this setup), `Set`, `Id`, `Children`, `ApplyDelta` |
| `rtxlib.ik` | Two-bone IK on numbers or straight on an entity's bones |
| `rtxlib.anim` | Cached lowercase `SequenceName` |
| `rtxlib.net` | Quantized writes (fixed, range, flags, normals, positions), message `Schema`, chunked `SendLarge` |
| `rtxlib.mdl` | Reads .mdl files: bones, sequences, events, includes |

## License

MIT

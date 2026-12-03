# `rtxlib.mdl`

Cached binary parser for Source `.mdl` files (versions 44–49). Follows `$includemodel` references up to depth 4 and merges included sequences.

```lua
local seq = rtxlib.mdl.Sequence("models/weapons/c_smg1.mdl", "reload")
if seq then print(seq.len, #seq.events) end
```

## Functions

| Function | Returns | Notes |
|---|---|---|
| `Read(path)` | `model` or `nil` | `{ path, version, name, skins, bones, hitboxes, bodygroups, sequences, includes }` |
| `Sequences(path)` | `{ [lowerName] = seq }` | Empty table if unreadable |
| `Sequence(path, name)` | `seq` or `nil` | `{ label, activity, len, frames, fps, events }` where each event is `{ cycle, event, options }` |
| `Bones(path)` | `{ [0..n-1] = bone, count = n }` | Each bone has `{ name, parent, pos, quat, poseToBone, flags, proctype, procindex, quatRule }` |
| `Hitboxes(path)` | `{ hitbox, ... }` | Each hitbox has `{ bone, group, index, min, max }` |
| `Bodygroups(path)` | `{ [0..n-1] = group, count = n }` | Each group has `{ id, name, num, base, submodels, blank }`; each submodel `[0..num-1]` has `{ name, meshes, vertices, blank }` (`blank` is true when `meshes <= 0`, `vertices <= 0`, or the name/stem is empty or `"blank"`) |
| `Clear(path)` | | Evicts one path or clears the entire cache if `path` is `nil` |

Low-level helpers (0-based offsets): `Int32(data, offset)`, `Int16(data, offset)`, `Float(data, offset)`, `String(data, offset)`.

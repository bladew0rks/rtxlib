# `rtxlib.net`

Quantized networking helpers, reusable message schemas, and chunked large transfers.

## Quantized Writers & Readers

| Write | Read | Notes |
|---|---|---|
| `WriteFixed(v, max, bits)` | `ReadFixed(max, bits)` | Unsigned `[0, max]` |
| `WriteRange(v, min, max, bits)` | `ReadRange(min, max, bits)` | `[min, max]` |
| `WriteFlags(bits, ...)` | `ReadFlags(bits)` | Packs/unpacks booleans as a bitmask |
| `WriteVarUInt(v)` | `ReadVarUInt()` | 7-bit LEB128 unsigned varint |
| `WriteNormal(dir, bits)` | `ReadNormal(bits, out)` | Octahedral unit vector (default `12` bits/axis) |
| `WritePosition(pos, bits)` | `ReadPosition(bits, out)` | World bounds `±32768` (default `20` bits/axis) |
| `WriteAngle(ang, bits)` | `ReadAngle(bits, out)` | 3-axis `[0, 360)` (default `12` bits/axis) |
| `WriteQuat(x, y, z, w, bits)` | `ReadQuat(bits)` -> `x, y, z, w` | Smallest-three encoding (default `10` bits/axis = 32 bits total). Also accepts `(quatObj, bits)` |

Pass an existing `Vector`/`Angle` as `out` to avoid allocating a new one.

## `Schema`

Define packet layouts once. Passing a reused `out` table to `Read(out)` reuses existing `Vector`, `Angle`, `Quaternion`, and `Color` fields in place.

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

Field types: `uint(bits)`, `int(bits)`, `varuint`, `bool`, `fixed(max, bits)`, `range(min, max, bits)`, `normal(bits)`, `position(bits)`, `qangle(bits)`, `quat(bits)`, `color`, `float`, `double`, `string`, `entity`, `vector`, `angle`.

## Large Transfers

Compresses with `util.Compress`, splits into 32 KB chunks, and enforces upload/client rate limits.

- `SendLarge(name, data, target)` — client sends to server; server sends to `target` (or broadcasts if `nil`).
- `ReceiveLarge(name, function(data, ply) ... end)`

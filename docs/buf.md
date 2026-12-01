# `rtxlib.buf`

Little-endian binary reader, writer, and bitstream. `Writer` writes into a pre-interned 1-byte string table so no intermediate strings are allocated until `:Finish()`.

```lua
local w = rtxlib.buf.Writer()
w:VarUInt(42):F32(3.14):Bits(5, 3):Bits(1, 1):Align():String("hi")
local blob = w:Finish()

local r = rtxlib.buf.Reader(blob)
local id, f, a, b = r:VarUInt(), r:F32(), r:Bits(3), r:Bits(1)
r:Align()
local s = r:String()
```

## Stateless Reads

0-based byte offsets directly on a Lua string:

`U8`, `I8`, `U16`, `I16`, `U32`, `I32`, `F32`, `F64`, `CString`

## `Reader`

- `BUF.Reader(data, pos)` (0-based `pos`, defaults to `0`)
- Cursor: `:Reset(data, pos)`, `:Tell()`, `:Size()`, `:Remaining()`, `:EOF()`, `:Seek(pos)`, `:Skip(n)`, `:Align()`
- Numbers: `:U8()`, `:I8()`, `:Bool()`, `:U16()`, `:I16()`, `:U32()`, `:I32()`, `:F32()`, `:F64()`, `:VarUInt()`, `:VarInt()` (ZigZag)
- Data: `:Bytes(n)`, `:String()` (VarUInt-prefixed), `:CString()` (null-terminated)
- Vectors: `:Vec3()` -> `x, y, z`, `:Vector(out)` -> `Vector`
- Bits: `:Bits(n)` (`1..32` bits, LSB-first)

## `Writer`

All write methods return `self` for chaining.

- `BUF.Writer()`
- State: `:Reset()` (reuses internal table), `:Clear()`, `:Size()`, `:Align()`, `:Finish()` -> `string`
- Numbers: `:U8(v)`, `:I8(v)`, `:Bool(v)`, `:U16(v)`, `:I16(v)`, `:U32(v)`, `:I32(v)`, `:F32(v)`, `:F64(v)`, `:VarUInt(v)`, `:VarInt(v)`
- Data: `:Bytes(str)`, `:String(str)`, `:CString(str)`
- Vectors: `:Vec3(x, y, z)`, `:Vector(vec)`
- Bits: `:Bits(value, n)` (`1..32` bits, LSB-first)

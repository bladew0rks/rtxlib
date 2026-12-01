# `rtxlib.math`

Scalar helpers, axis rotation, and 3x4 array matrix math.

## Scalars & Vectors

| Function | Returns | Notes |
|---|---|---|
| `Clamp01(x)` | `number` | Clamps `x` to `[0, 1]` |
| `Smoothstep(t)` | `number` | `t * t * (3 - 2 * t)` |
| `Smoothstep01(t)` | `number` | `Smoothstep(Clamp01(t))` |
| `Unit(x, y, z)` | `ux, uy, uz, len` | Returns `0, 0, 0, 0` when length `< 1e-6` |
| `RotateXYZ(vx, vy, vz, ax, ay, az, cos, sin)` | `x, y, z` | Rodrigues rotation around unit axis `a` |

## Matrices

3x4 array matrices are plain 12-number row-major tables (`m[1..12]`).

| Function | Returns | Notes |
|---|---|---|
| `TurnMatrix(mat, axis, cos, sin, pivot)` | `mat` | Rotates a `VMatrix` in place around `pivot` |
| `ReadMatrix(out, mat)` | | Unpacks `VMatrix` into `out[1..12]` |
| `CopyMatrix(out, src)` | | Copies 12 numbers from `src` to `out` |
| `MulMatrix(out, lhs, rhs)` | | `out = lhs * rhs` |
| `InvMulMatrix(out, lhs, rhs)` | `bool` | `out = lhs^-1 * rhs` (`false` if singular) |
| `QuatRot(x, y, z, w)` | | Writes unit quaternion into internal scratch 3x3 |
| `BetweenRot(ax, ay, az, bx, by, bz)` | | Writes rotation from `a` to `b` into scratch 3x3 |
| `RotMul(out, mat)` | | Left-multiplies `mat`'s 3x3 rotation by scratch 3x3 into `out` |
| `BlendMatrix(from, to, w, out)` | `out` | Slerps rotation and lerps pos/scale between two `VMatrix`es |

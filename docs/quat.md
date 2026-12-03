# `rtxlib.quat`

Quaternions as plain numbers (`x, y, z, w`) with no allocations, plus `rtxlib.Quaternion` objects.

Angles are degrees in `FromAngles`/`ToAngles` and radians in `AxisAngle`/`ToAxisAngle`/`Angle`/`Integrate`.

## Plain-Number API

| Function | Returns | Notes |
|---|---|---|
| `Dot(ax..aw, bx..bw)` | `number` | Dot product |
| `Normalize(x, y, z, w)` | `x, y, z, w` | Identity `0, 0, 0, 1` if degenerate |
| `Mul(ax..aw, bx..bw)` | `x, y, z, w` | Hamilton product |
| `Inverse(x, y, z, w)` | `x, y, z, w` | Multiplicative inverse |
| `AxisAngle(ax, ay, az, rad)` | `x, y, z, w` | From unit axis and angle |
| `ToAxisAngle(x, y, z, w)` | `ax, ay, az, rad` | |
| `Rotate(x, y, z, w, vx, vy, vz)` | `vx, vy, vz` | Rotates vector by unit quaternion |
| `Slerp(a..., b..., t)` | `x, y, z, w` | Shortest-path spherical lerp |
| `Nlerp(a..., b..., t)` | `x, y, z, w` | Normalized linear lerp |
| `Angle(a..., b...)` | `rad` | Angle between two unit quaternions |
| `FromBasis(m00..m22)` | `x, y, z, w` | From orthonormal 3x3 basis |
| `FromRotation(m00..m22)` | `x, y, z, w` | Normalizes columns then converts |
| `FromMatrix(mat)` | `x, y, z, w` | From `VMatrix` |
| `ToRotation(x, y, z, w)` | `m00..m22` | 9 numbers |
| `ToMatrix(out, x, y, z, w, tx, ty, tz, sx, sy, sz)` | `out` | Writes into `VMatrix` (pos defaults `0`, scale `1`) |
| `FromAngles(p, y, r)` | `x, y, z, w` | Source pitch/yaw/roll (degrees) |
| `ToAngles(x, y, z, w)` | `p, y, r` | Source pitch/yaw/roll (degrees) |
| `LookRotation(fx, fy, fz, ux, uy, uz)` | `x, y, z, w` | `u` defaults to `0, 0, 1` |
| `Log(x, y, z, w)` / `Exp(x, y, z, w)` | `x, y, z, w` | |
| `Pow(x, y, z, w, power)` | `x, y, z, w` | |
| `Difference(a..., b...)` | `x, y, z, w` | Relative rotation from `a` to `b` |
| `ToRotationVector(x, y, z, w)` | `rx, ry, rz` | Axis scaled by angle |
| `AngularVelocity(a..., b..., dt)` | `wx, wy, wz` | Rad/s from `a` to `b` over `dt` |
| `Integrate(x, y, z, w, rx, ry, rz, dt)` | `x, y, z, w` | Integrates angular velocity |
| `FromTo(ax, ay, az, bx, by, bz)` | `x, y, z, w` | Shortest-arc rotation from `a` to `b` |
| `RotateOnto(x, y, z, w, fx, fy, fz, tx, ty, tz)` | `x, y, z, w` | Composes shortest rotation from `f` to `t` onto `q` |
| `SwingTwist(x, y, z, w, ax, ay, az)` | `sx..sw, tx..tw` | Decomposes `q = swing * twist` around unit axis `a` |

## `rtxlib.Quaternion` Objects

Constructors:
- `Quaternion.new(x, y, z, w)`
- `Quaternion.identity`
- `Quaternion.axisAngle(axis, rad)`
- `Quaternion.angles(ang)`
- `Quaternion.lookRotation(forward, up)`
- `Quaternion.matrix(mat)`
- `Quaternion.fromTo(from, to)`
- `Quaternion.IsQuaternion(value)`

Supports `*` (quat or `Vector`), `^`, `-`, `==`, `tostring`, plus `:Unpack()`, `:Dot()`, `:Slerp()`, `:Nlerp()`, `:Angle()`, `:RotateTowards()`, `:ToMatrix(pos, out)`, `:ToAngles()`, `:ToAxisAngle()`, `:Inverse()`, `:Conjugate()`, `:Normalize()`, `:Magnitude()`, `:SqrMagnitude()`, `:Log()`, `:Exp()`, `:Pow()`, `:Difference()`, `:AngularVelocity()`, `:Integrate()`, `:Rotate()`, `:SwingTwist(axis)`.

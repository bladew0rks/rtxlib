# `rtxlib.curve`

Splines, Bezier evaluation, and arc-length 3D paths.

## Curves

| Function | Notes |
|---|---|
| `CatmullRom(p0, p1, p2, p3, t)` | |
| `CatmullRomDeriv(p0, p1, p2, p3, t)` | First derivative |
| `Hermite(p0, m0, p1, m1, t)` | |
| `QuadBezier(p0, p1, p2, t)` | |
| `CubicBezier(p0, p1, p2, p3, t)` | |
| `Bezier(points, t)` | Arbitrary-degree De Casteljau (reuses internal scratch table) |
| `Sample(keys, x)` | Catmull-Rom interpolation over a 1-based array |
| `SampleRows(rows, frame, column)` | Same over a table of rows |

## `Path`

Arc-length parameterized 3D Catmull-Rom path.

```lua
local path = rtxlib.curve.Path({ Vector(0, 0, 0), Vector(100, 50, 0), Vector(200, 0, 0) })
local x, y, z = path:At(0.5)
local tx, ty, tz = path:Tangent(0.5)
```

| Method | Returns | Notes |
|---|---|---|
| `CURVE.Path(points)` | `Path` | Takes `{ Vector, ... }` |
| `:Length()` | `number` | Total arc length |
| `:At(frac)` | `x, y, z` | Position at normalized distance `[0, 1]` |
| `:Tangent(frac)` | `ux, uy, uz` | Unit tangent at `frac` |
| `:Closest(x, y, z)` | `frac, px, py, pz, dist` | Closest point on path |
| `:Point(seg, t)` | `x, y, z` | Raw segment evaluation |
| `:Deriv(seg, t)` | `dx, dy, dz` | Raw segment derivative |
| `:Rebuild()` | | Recomputes arc-length table after editing `xs`/`ys`/`zs` |

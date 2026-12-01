# `rtxlib.geom`

Zero-allocation 3D and 2D intersection, distance, overlap, and frustum culling helpers operating on plain numbers.

## Rays

Ray functions take origin `(ox, oy, oz)` and direction `(dx, dy, dz)`. They return `nil` on miss, or hit distance `t` (`0` if the origin starts inside).

| Function | Returns | Notes |
|---|---|---|
| `RayPlane(ox..dz, px, py, pz, nx, ny, nz)` | `t` | |
| `RaySphere(ox..dz, cx, cy, cz, radius)` | `tNear, tFar` | |
| `RayAABB(ox..dz, minX..maxZ)` | `tNear, tFar` | |
| `RayOBB(ox..dz, mat, minX..maxZ)` | `tNear, tFar` | `mat` is a 12-number 3x4 table (`rtxlib.math.ReadMatrix`) |
| `RayCapsule(ox..dz, ax..bz, radius)` | `t` | Analytic cylinder + hemisphere caps |
| `RayTriangle(ox..dz, ax..cz, cull)` | `t, u, v` | Möller–Trumbore; set `cull = true` for backface culling |

## Closest Points & Overlaps

| Function | Returns |
|---|---|
| `ClosestPointSegment(px, py, pz, ax..bz)` | `cx, cy, cz, t, dist2` |
| `ClosestPointAABB(px, py, pz, minX..maxZ)` | `cx, cy, cz, dist2` |
| `ClosestPointTriangle(px, py, pz, ax..cz)` | `qx, qy, qz, dist2` |
| `SegmentSegment(p1x..q1z, p2x..q2z)` | `c1x..c2z, s, t, dist2` |
| `AABBOverlap(aMinX..aMaxZ, bMinX..bMaxZ)` | `bool` |
| `SphereAABB(cx, cy, cz, radius, minX..maxZ)` | `bool` |
| `CapsuleSphere(ax..bz, r1, cx, cy, cz, r2)` | `bool` |
| `CapsuleCapsule(a1x..b1z, r1, a2x..b2z, r2)` | `bool` |

## `Frustum`

Reusable 6-plane frustum for culling.

```lua
local fr = rtxlib.geom.Frustum()
local fwd, right, up = ang:Forward(), ang:Right(), ang:Up()
fr:SetPerspective(pos.x, pos.y, pos.z, fwd.x, fwd.y, fwd.z, right.x, right.y, right.z, up.x, up.y, up.z, fov, ScrW() / ScrH(), 4, 4000)

if fr:AABB(minX, minY, minZ, maxX, maxY, maxZ) then ... end
```

- `GEOM.Frustum()`
- `:SetPerspective(ox..oz, fx..fz, rx..rz, ux..uz, fovDeg, aspect, near, far)`
- `:SetPlane(index, nx, ny, nz, d)` (index `1..6`)
- `:Point(x, y, z)` -> `bool`
- `:Sphere(x, y, z, radius)` -> `bool`
- `:AABB(minX, minY, minZ, maxX, maxY, maxZ)` -> `bool`

## 2D Helpers

| Function | Returns | Notes |
|---|---|---|
| `PointInRect(px, py, x, y, w, h)` | `bool` | |
| `RectOverlap(ax, ay, aw, ah, bx, by, bw, bh)` | `bool` | |
| `RectIntersect(ax, ay, aw, ah, bx, by, bw, bh)` | `x, y, w, h` | `nil` if disjoint |
| `PointInPoly(px, py, verts, n)` | `bool` | Flat `{ x1, y1, x2, y2, ... }` |
| `SegmentIntersect2D(ax, ay, bx, by, cx, cy, dx, dy)` | `x, y, t, u` | `nil` if no intersection |

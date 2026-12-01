# `rtxlib.spatial`

3D spatial lookups with pooled internal tables. Pass a reused `out` table to `Query`/`QueryBox` to avoid allocations.

## `Hash`

Uniform 3D grid hash (pools empty cell tables). Best when objects are spread out and move frequently.

```lua
local grid = rtxlib.spatial.Hash(128)
grid:Insert(ent, x, y, z)
grid:Update(ent, nx, ny, nz)

local found, n = grid:Query(x, y, z, 256, scratch)
```

| Method | Returns | Notes |
|---|---|---|
| `SPATIAL.Hash(cellSize)` | `Hash` | `cellSize` defaults to `128` |
| `:Insert(item, x, y, z)` | | Inserts or updates |
| `:Update(item, x, y, z)` | | Moves item between cells only if cell changed |
| `:Remove(item)` | `bool` | |
| `:Position(item)` | `x, y, z` | |
| `:Count()` | `number` | |
| `:Clear()` | | |
| `:QueryBox(minX..maxZ, out)` | `out, count` | Appends matches into `out` |
| `:Query(x, y, z, radius, out)` | `out, count` | Sphere query |
| `:Nearest(x, y, z, maxRadius)` | `item, dist` | Expanding search (`maxRadius` defaults to `cellSize * 16`) |

## `Octree`

Dynamic 3D octree (pools nodes and prunes empty leaves on removal). Better when objects cluster unevenly across a large world.

| Method | Returns | Notes |
|---|---|---|
| `SPATIAL.Octree(minPos, maxPos, capacity, maxDepth)` | `Octree` | Defaults: `capacity = 8`, `maxDepth = 8` |
| `:Insert(item, x, y, z)` | | |
| `:Update(item, x, y, z)` | | Stays in place if still inside leaf bounds |
| `:Remove(item)` | `bool` | Prunes empty sibling leaves |
| `:Clear()` | | |
| `:Count()` | `number` | |
| `:QueryBox(minX..maxZ, out)` | `out, count` | |
| `:Query(x, y, z, radius, out)` | `out, count` | |
| `:Nearest(x, y, z, maxRadius)` | `item, dist` | Branch-and-bound search (`maxRadius` optional) |

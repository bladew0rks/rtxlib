# `rtxlib.ds`

Small, low-allocation data structures.

## `Pool`

```lua
local pool = rtxlib.ds.Pool(function() return {} end, table.Empty)
local t = pool:Get()
pool:Put(t)
```

- `DS.Pool(create, reset)`
- `:Get()`, `:Put(obj)`, `:Count()`

## `Ring`

Fixed-capacity ring buffer. Pushing when full overwrites and returns the oldest entry.

- `DS.Ring(capacity)`
- `:Push(value)` -> dropped value or `nil`
- `:Pop()`, `:Peek()`, `:At(i)` (1-based), `:Count()`, `:Clear()`

## `Heap`

Binary min-heap (or custom comparator `less(a, b)`).

- `DS.Heap(less)`
- `:Push(value)`, `:Pop()`, `:Peek()`, `:Count()`, `:Clear()`

## `LRU`

O(1) least-recently-used cache. Recycles evicted and removed nodes to avoid per-insert allocations once warm.

- `DS.LRU(capacity)`
- `:Get(key)` -> value or `nil`
- `:Set(key, value)` -> evicted `key, value` (if full)
- `:Remove(key)` -> removed value or `nil`
- `:Clear()`, `:Count()`

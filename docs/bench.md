# `rtxlib.bench`

Micro-benchmarks (time + exact GC allocation delta) and a zero-allocation live frame profiler with a HUD overlay.

## Micro-Benchmarks

Warms up the LuaJIT trace in the same loop before stopping GC so trace compilation doesn't skew `allocBytes`.

```lua
local res = rtxlib.bench.Compare({
    { "old", OldFn },
    { "new", NewFn },
}, 10000, 500)

for i = 1, #res do print(rtxlib.bench.Format(nil, res[i])) end
```

| Function | Returns | Notes |
|---|---|---|
| `Measure(fn, iters, warmup)` | `avgUs, allocBytes, totalMs, allocKB` | Defaults: `1000`, `200` |
| `Run(fn, iters, warmup)` | `{ iterations, totalMs, avgUs, allocKB, allocBytes }` | |
| `Compare(cases, iters, warmup)` | `{ res, ... }` | Accepts `{ { name, fn }, ... }` or `{ name = fn }`; sorted fastest first with `.ratio` |
| `Format(name, res)` | `string` | Single-line summary |

## Live Scope Profiler

```lua
rtxlib.bench.Begin("hud")
    rtxlib.bench.Begin("layout")
    DoLayout()
    rtxlib.bench.End()
rtxlib.bench.End()
rtxlib.bench.Frame()
rtxlib.bench.Draw(10, 10, 320, 16.67)
```

| Function | Notes |
|---|---|
| `Begin(name)` / `End()` | Nested timing scopes; `End()` returns `elapsedMs, allocKB` |
| `Count(name, delta)` | Adds `delta` (default `1`) to a named per-frame counter |
| `Wrap(name, fn)` | Returns a wrapper that times `fn` |
| `Frame()` | Commits current frame into rolling stats |
| `AutoFrame(enabled, hookName)` | Hooks `Frame()` automatically (`PostRender` on client, `Think` on server) |
| `Get(name)` | Returns `lastMs, avgMs, maxMs, lastCalls, avgAllocKB` |
| `GetCount(name)` | Returns `last, avg` for a counter |
| `Scopes()` | Returns `scopeList, count` |
| `Counts()` | Returns `countList, count` |
| `SetWindow(frames)` | Rolling window length (default `120`) |
| `TrackAllocs(enabled)` | Enables live `collectgarbage("count")` tracking per scope (default `false`) |
| `Reset(name)` | Resets one scope, or clears all scopes if `name` is `nil` |
| `Draw(x, y, width, budgetMs)` | Draws HUD overlay, returns `width, height` |

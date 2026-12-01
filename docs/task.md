# `rtxlib.task`

Pooled coroutine scheduler stepped automatically on `Think`. Uses binary min-heaps for sleeping tasks and double-buffered queues for next-frame wakes.

```lua
local h = rtxlib.task.Spawn(function()
    for i = 1, 50000 do
        DoWork(i)
        rtxlib.task.YieldIfOver(2)
    end
end)
```

## Scheduling

| Function | Returns | Notes |
|---|---|---|
| `Spawn(fn, ...)` | `handle` | Runs immediately in a pooled coroutine until it yields or finishes |
| `Defer(fn, ...)` | `handle` | Runs on the next `Think` |
| `Delay(sec, fn, ...)` | `handle` | Runs after `sec` game seconds (`CurTime`) |
| `DelayReal(sec, fn, ...)` | `handle` | Runs after `sec` real seconds (`RealTime`) |
| `Cancel(handle)` | | Cancels a task (also `handle:Cancel()` / `handle:Destroy()`, works with `rtxlib.trove`) |

## Inside a Coroutine

| Function | Returns | Notes |
|---|---|---|
| `Wait(sec)` | `elapsed` | Sleeps in game time (`<= 0` or `nil` waits one frame) |
| `WaitReal(sec)` | `elapsed` | Sleeps in real time |
| `NextFrame()` | `dt` | Yields until next `Think` |
| `YieldIfOver(budgetMs)` | `bool` | Yields until next frame if current slice exceeded `budgetMs` (default `1`) |

## Inspection

- `Running()` -> current task `handle` or `nil`
- `Count()` -> number of pending/sleeping tasks
- `Step(now, realNow)` -> advances scheduler manually (normally called by `Think`)

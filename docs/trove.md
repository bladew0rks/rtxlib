# `rtxlib.trove`

Tracks hooks, timers, net receivers, entities, signals, and tasks so they can all be torn down in one call. Items are cleaned up in reverse order.

```lua
local trove = rtxlib.trove.New()
trove:AttachToEntity(ent)
trove:Hook("Think", function() ... end)
trove:Connect(mySignal, onEvent)
trove:Delay(2, function() ... end)
```

| Method | Returns | Notes |
|---|---|---|
| `TROVE.New()` | `Trove` | |
| `:Add(obj, method)` | `obj` | Auto-detects functions, `Destroy`/`Disconnect`/`Clean`/`Remove` methods, and valid GMod objects |
| `:Hook(event, fn, name)` | `name` | Auto-generates unique hook name if omitted |
| `:Timer(delay, reps, fn)` | `name` | Creates and tracks a timer |
| `:Receive(name, fn)` | `fn` | Registers and cleans up `net.Receive` |
| `:Callback(ent, event, fn)` | `id` | Tracks `ent:AddCallback` |
| `:Connect(signal, fn)` | `conn` | Connects and tracks an `rtxlib.signal` |
| `:Task(fn, ...)` | `handle` | Spawns and tracks an `rtxlib.task` |
| `:Delay(sec, fn, ...)` | `handle` | Schedules and tracks `rtxlib.task.Delay` |
| `:Model(model, renderGroup)` | `CSEnt` | Creates and tracks a `ClientsideModel` |
| `:Extend()` | `Trove` | Creates a child trove cleaned up with the parent |
| `:Remove(obj)` | `bool` | Cleans and removes a single tracked item |
| `:AttachToEntity(ent)` | | Calls `:Clean()` when `ent` is removed |
| `:Clean()` / `:Destroy()` | | Cleans all tracked items |

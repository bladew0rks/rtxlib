# `rtxlib.signal`

Lightweight event signals with coroutine `Wait` support.

```lua
local onHit = rtxlib.signal.New()
local conn = onHit:Connect(function(dmg) print(dmg) end)
onHit:Fire(25)
conn:Disconnect()
```

| Function / Method | Notes |
|---|---|
| `SIGNAL.New()` | Creates a signal |
| `SIGNAL.Is(value)` | Returns `true` if `value` is a signal |
| `:Connect(fn)` | Returns `Connection` (`conn:Disconnect()`, `conn.Connected`) |
| `:Once(fn)` | Auto-disconnects on first fire (no wrapper closure) |
| `:Fire(...)` | Calls listeners via `xpcall` + `ErrorNoHaltWithStack` |
| `:FireFast(...)` | Direct call without `xpcall` (JIT-friendly) |
| `:Wait()` | Yields current coroutine until next fire, returns fired args |
| `:DisconnectAll()` / `:Destroy()` | Disconnects all listeners |

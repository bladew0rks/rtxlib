# `rtxlib.spring`

Spring dampers and second-order dynamics.

## Functions

| Function | Returns | Notes |
|---|---|---|
| `SmoothDamp(cur, target, vel, smoothTime, dt, maxSpeed)` | `value, vel` | Critically damped spring |
| `SmoothDampAngle(cur, target, vel, smoothTime, dt, maxSpeed)` | `angle, vel` | Wraps shortest 360° delta |
| `DampQuat(ax..aw, bx..bw, speed, dt)` | `x, y, z, w` | Frame-rate independent quaternion damping |
| `Step(cur, target, vel, stiffness, damping, dt)` | `value, vel` | Hooke spring sub-stepped at 120 Hz |

## `SecondOrder`

1 to 4 channel second-order filter (frequency in Hz, damping ratio, initial response).

```lua
local s = rtxlib.spring.SecondOrder(2.5, 0.7, 0, x, y, z)
local ox, oy, oz = s:Update(dt, tx, ty, tz)
```

| Method | Notes |
|---|---|
| `SPRING.SecondOrder(freq, damping, response, x1, x2, x3, x4)` | Channel count matches arguments passed (1–4) |
| `:SetParams(freq, damping, response)` | Updates filter constants |
| `:Reset(x1, x2, x3, x4)` | Snaps position and zeros velocity |
| `:Update(dt, x1, x2, x3, x4)` | Advances filter and returns updated channels |

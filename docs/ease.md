# `rtxlib.ease`

Frame-rate independent smoothing and standard easing curves.

## Time & Smoothing

| Function | Notes |
|---|---|
| `Delta()` | `RealFrameTime() * game.GetTimeScale()`, or `0` when paused |
| `Lerp(cur, target, time, dt)` | Moves `cur` linearly toward `target` over `time` seconds (`dt` defaults to `Delta()`) |
| `DampFactor(speed, dt)` | `1 - exp(-speed * dt)` |
| `Damp(cur, target, speed, dt)` | Exponentially approaches `target` |

## Easing Curves

All take `t` in `[0, 1]`:

- Quad: `InQuad`, `OutQuad`, `InOutQuad`
- Cubic: `InCubic`, `OutCubic`, `InOutCubic`
- Sine: `InSine`, `OutSine`, `InOutSine`
- Expo: `InExpo`, `OutExpo`
- Circ: `InCirc`, `OutCirc`
- Back: `InBack`, `OutBack`
- Elastic: `InElastic`, `OutElastic`
- Bounce: `InBounce`, `OutBounce`, `InOutBounce`

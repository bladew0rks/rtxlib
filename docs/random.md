# `rtxlib.random`

Deterministic hashing, seeded RNG, and Perlin noise.

## Hash

- `Hash(a, b, c)` -> `[0, 1)` — stateless hash of 1 to 3 numbers.

## Seeded RNG

```lua
local rng = rtxlib.random.New(1337)
local n = rng:Int(1, 6)
```

| Method | Notes |
|---|---|
| `RANDOM.New(seed)` | Creates an xorshift32 RNG |
| `:Seed(seed)` | Resets state |
| `:Next()` | Unsigned 32-bit integer |
| `:Float()` | `[0, 1)` |
| `:Range(lo, hi)` | Float in `[lo, hi)` |
| `:Int(lo, hi)` | Integer in `[lo, hi]` |
| `:Bool(chance)` | `chance` defaults to `0.5` |
| `:Sign()` | `-1` or `1` |
| `:Normal(mean, deviation)` | Gaussian (Box-Muller, caches spare) |
| `:Pick(list)` | Random element |
| `:Shuffle(list)` | In-place Fisher-Yates, returns `list` |

## Perlin Noise

```lua
local noise = rtxlib.random.Noise(42)
local v = noise:Fbm(x * 0.01, y * 0.01, nil, 4)
```

| Method | Notes |
|---|---|
| `RANDOM.Noise(seed)` | Builds 256-entry permutation table |
| `:Get1(x)` | 1D Perlin noise |
| `:Get2(x, y)` | 2D Perlin noise |
| `:Get3(x, y, z)` | 3D Perlin noise |
| `:Fbm(x, y, z, octaves, lacunarity, gain)` | Fractal Brownian motion (`y`/`z` optional for 1D/2D; defaults `4, 2, 0.5`) |

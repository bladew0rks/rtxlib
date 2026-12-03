# `rtxlib.ik`

Two-bone analytical inverse kinematics.

## Functions

| Function | Returns | Notes |
|---|---|---|
| `TwoBone(rx, ry, rz, tx, ty, tz, px, py, pz, upper, lower, stretch)` | `kx, ky, kz, hx, hy, hz` | Pure-number solver: root `r`, target `t`, pole direction `p`, segment lengths `upper`/`lower`, optional `stretch > 1` for soft reach extension |
| `Solve(ent, upperBone, lowerBone, endBone, target, pole, stretch, endRot)` | `bool` | Solves and writes directly into `ent`'s bone matrices (`pole` optional; defaults to current bend direction; optional `endRot` `VMatrix` overrides end bone orientation) |

```lua
rtxlib.ik.Solve(ent, upperArm, forearm, hand, targetPos, elbowPole, 1.05)
```

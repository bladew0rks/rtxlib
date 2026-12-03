# `rtxlib.goap`

Regressive A* Goal-Oriented Action Planner (F.E.A.R.-style).

Searches backward from a goal's `desired` world state through action `eff` -> `pre` links until all requirements are satisfied by the current `world` state.

```lua
local planner = rtxlib.goap.Planner({
    rtxlib.goap.Action({
        name = "TakeCover",
        eff = { atCover = true },
        cost = 2,
    }),
    rtxlib.goap.Action({
        name = "Reload",
        pre = { atCover = true },
        eff = { hasAmmo = true },
        cost = 1,
    }),
    rtxlib.goap.Action({
        name = "Attack",
        pre = { hasAmmo = true },
        eff = { targetDead = true },
        cost = 1,
    }),
})

local goals = {
    rtxlib.goap.Goal({ name = "Kill", desired = { targetDead = true }, priority = 10 }),
}

local goal, plan = rtxlib.goap.Choose(planner, goals, { atCover = false, hasAmmo = false, targetDead = false })
-- plan = { TakeCover, Reload, Attack }
```

## Functions

| Function | Returns | Notes |
|---|---|---|
| `Action(spec)` | `action` | `{ name, pre, eff, cost, check, enter, tick, exit, data }`; `cost` can be a number or `fn(agent, world)`; `check(agent, world)` is an optional procedural precondition |
| `Goal(spec)` | `goal` | `{ name, desired, priority, data }`; `priority` can be a number or `fn(agent, world)` (`<= 0` skips goal) |
| `Planner(actions, maxNodes)` | `planner` | Default `maxNodes = 64` |
| `planner:AddAction(action)` | `action` | Appends an action to the planner |
| `planner:Plan(world, goal, agent, maxNodes)` | `plan, cost, expanded` | Returns ordered action list (first-to-last) or `nil` |
| `Choose(planner, goals, world, agent, maxNodes)` | `goal, plan, cost, priority, expanded` | Evaluates goals highest-priority first and returns the first achievable plan |

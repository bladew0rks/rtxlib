# `rtxlib.layout`

Immediate-mode Clay-style flexbox layout engine. Elements, draw commands, and in-frame sizing descriptors are pooled; text measurement and line wrapping use a bounded `rtxlib.ds.LRU` cache.

```lua
local L = rtxlib.layout
L.Begin(ScrW(), ScrH())
L.Open({ w = 300, h = L.Fit(), direction = "column", padding = 8, gap = 6, color = bg })
    L.Open({ w = L.Grow(), justify = "between", alignY = "center" })
        L.Text("Health", { font = "DermaDefault", color = color_white })
        L.Text("100", { font = "DermaDefault", color = color_white })
    L.Close()
L.Close()
local cmds, n = L.End()
L.Draw(cmds, n)
```

## Sizing

- Fixed pixels: plain number (e.g. `w = 200`)
- `Fit(min, max)` — fits content (default when `w`/`h` is omitted)
- `Grow(min, max)` — fills remaining space
- `Percent(fraction, min, max)` — fraction of parent inner size

Descriptors created between `Begin()` and `End()` are pooled for the frame. Descriptors created outside `Begin()`/`End()` are permanent and safe to reuse in static config tables.

## Building & Drawing

| Function | Returns | Notes |
|---|---|---|
| `Begin(width, height)` | | Starts a layout frame |
| `Open(cfg)` | `element` | Opens a container box |
| `Text(text, cfg)` | `element` | Adds a text leaf |
| `Image(material, cfg)` | `element` | Adds a textured quad leaf |
| `Close()` | | Closes current container |
| `End()` | `cmds, count` | Solves layout and emits draw commands |
| `Draw(cmds, n)` | | Renders emitted commands with `surface`/`render` |

## Config Fields

**Box (`Open`)**:
- Layout: `id`, `w`, `h`, `x`, `y`, `direction` (`"row"` or `"column"`), `padding` (number or `{ l, t, r, b }`), `gap`, `lineGap`, `wrap` (`true` for row flex-wrap), `aspectRatio`
- Alignment: `alignX` (`"left"`/`"center"`/`"right"`), `alignY` (`"top"`/`"center"`/`"bottom"`), `alignSelf` (`"start"`/`"center"`/`"end"`/`"stretch"`), `justify` (`"start"`/`"center"`/`"end"`/`"between"`/`"around"`/`"evenly"`)
- Appearance: `color`, `radius`, `border` (`{ color, width }` or `{ color, l, t, r, b, betweenChildren }`), `custom` (`function(x, y, w, h, cmd)`)
- Clipping & scroll: `clip` (`true` or `{ x, y }`), `scrollX`, `scrollY`
- Floating overlays: `floating` (`true` or `{ z, anchor, attachX, attachY, selfX, selfY, x, y, passThrough }`) — `anchor` is `"parent"` (default) or `"root"`

**Text (`Text`)**: `id`, `w`, `h`, `font`, `color`, `align`, `lineHeight`, `wrap` (`false` disables), `ellipsis` (`true` or custom suffix string when `wrap == false`).

**Image (`Image`)**: `id`, `w`, `h`, `aspectRatio`, `color`, `u0`, `v0`, `u1`, `v1`.

## Queries & Hit Testing

Valid after `End()` until the next `Begin()`:

| Function | Returns | Notes |
|---|---|---|
| `Get(id)` | `x, y, w, h` | Laid-out bounds |
| `ClipRect(id)` | `x, y, w, h` | Visible bounds intersected with active clip rects |
| `ContentSize(id)` | `w, h` | Unclipped content size (useful for scrollbars) |
| `PointerOver(id, mx, my)` | `bool` | Respects clip rects and higher-z floating overlays |
| `Hovered(mx, my)` | `id` or `nil` | Topmost element with an `id` under cursor |

## Fonts & Cache

- `SetMeasure(fn)` — override default `surface.GetTextSize` measurement (`fn(text, font) -> w, h`).
- `SetFont(name, fn)` — custom measurer for a specific font name (`fn(text) -> w, h`).
- `SetCacheSize(limit)` — per-font LRU limit (default `512`).
- `ClearCache()` — clears cached text measurements and wrapped lines.

## Debug Inspector

- `Snapshot()` -> copies the last layout tree into a persistent table.
- `DrawDebug(snap, ox, oy, scale, mx, my)` -> draws boxes, padding, gaps; returns hovered index.
- `DrawDebugInfo(snap, i, ox, oy, scale)` -> draws sizing/padding tooltip for element `i`.
- `DebugTreeSize(snap, title)` -> `w, h, lineH`
- `DrawDebugTree(snap, x, y, hovered, title)` -> `w, h`

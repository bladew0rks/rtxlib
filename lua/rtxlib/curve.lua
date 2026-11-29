local CURVE = rtxlib.curve
local sqrt, floor = math.sqrt, math.floor

local function CatmullRom(p0, p1, p2, p3, t)
    local t2, t3 = t * t, t * t * t
    return 0.5 * (2 * p1 + (p2 - p0) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2 + (3 * p1 - p0 - 3 * p2 + p3) * t3)
end
CURVE.CatmullRom = CatmullRom

function CURVE.Hermite(p0, m0, p1, m1, t)
    local t2, t3 = t * t, t * t * t
    return (2 * t3 - 3 * t2 + 1) * p0 + (t3 - 2 * t2 + t) * m0 + (-2 * t3 + 3 * t2) * p1 + (t3 - t2) * m1
end

function CURVE.QuadBezier(p0, p1, p2, t)
    local u = 1 - t
    return u * u * p0 + 2 * u * t * p1 + t * t * p2
end

function CURVE.CubicBezier(p0, p1, p2, p3, t)
    local u = 1 - t
    return u * u * u * p0 + 3 * u * u * t * p1 + 3 * u * t * t * p2 + t * t * t * p3
end

local work = {}

function CURVE.Bezier(points, t)
    local n = #points
    for i = 1, n do work[i] = points[i] end
    for level = n - 1, 1, -1 do
        for i = 1, level do work[i] = work[i] + (work[i + 1] - work[i]) * t end
    end
    return work[1]
end

function CURVE.Sample(keys, x)
    local n = #keys
    if n == 0 then return 0 end
    if n == 1 then return keys[1] end

    local i = floor(x)
    local f = x - i
    local a, b, c, d = i, i + 1, i + 2, i + 3
    a = a < 1 and 1 or (a > n and n or a)
    b = b < 1 and 1 or (b > n and n or b)
    c = c < 1 and 1 or (c > n and n or c)
    d = d < 1 and 1 or (d > n and n or d)
    return CatmullRom(keys[a], keys[b], keys[c], keys[d], f)
end

function CURVE.SampleRows(rows, frame, column)
    local n = #rows
    if n == 0 then return 0 end

    local i = floor(frame)
    local f = frame - i
    local a, b, c, d = i, i + 1, i + 2, i + 3
    a = a < 1 and 1 or (a > n and n or a)
    b = b < 1 and 1 or (b > n and n or b)
    c = c < 1 and 1 or (c > n and n or c)
    d = d < 1 and 1 or (d > n and n or d)
    return CatmullRom(rows[a][column], rows[b][column], rows[c][column], rows[d][column], f)
end

local Path = {}
Path.__index = Path

local PATH_STEPS = 16

function CURVE.Path(points)
    local self = setmetatable({ xs = {}, ys = {}, zs = {}, dist = {}, ts = {} }, Path)
    for i, p in ipairs(points) do self.xs[i], self.ys[i], self.zs[i] = p.x, p.y, p.z end
    self.n = #points
    self:Rebuild()
    return self
end

function Path:Point(seg, t)
    local n, xs, ys, zs = self.n, self.xs, self.ys, self.zs
    local a, b, c, d = seg - 1, seg, seg + 1, seg + 2
    a = a < 1 and 1 or a
    c = c > n and n or c
    d = d > n and n or d
    return CatmullRom(xs[a], xs[b], xs[c], xs[d], t), CatmullRom(ys[a], ys[b], ys[c], ys[d], t), CatmullRom(zs[a], zs[b], zs[c], zs[d], t)
end

function Path:Rebuild()
    local dist, ts = self.dist, self.ts
    for k in pairs(dist) do dist[k] = nil end
    for k in pairs(ts) do ts[k] = nil end
    if self.n < 2 then
        self.length = 0
        return
    end

    local total, count = 0, 1
    local px, py, pz = self:Point(1, 0)
    dist[1], ts[1] = 0, 0
    for seg = 1, self.n - 1 do
        for s = 1, PATH_STEPS do
            local t = s / PATH_STEPS
            local x, y, z = self:Point(seg, t)
            total = total + sqrt((x - px) ^ 2 + (y - py) ^ 2 + (z - pz) ^ 2)
            px, py, pz = x, y, z
            count = count + 1
            dist[count], ts[count] = total, (seg - 1) + t
        end
    end
    self.length = total
end

function Path:Length()
    return self.length
end

function Path:At(frac)
    if self.n == 0 then return 0, 0, 0 end
    if self.n == 1 then return self.xs[1], self.ys[1], self.zs[1] end

    local target = (frac < 0 and 0 or (frac > 1 and 1 or frac)) * self.length
    local dist, ts = self.dist, self.ts
    local lo, hi = 1, #dist
    while hi - lo > 1 do
        local mid = floor((lo + hi) / 2)
        if dist[mid] < target then lo = mid else hi = mid end
    end

    local span = dist[hi] - dist[lo]
    local u = ts[lo] + (span > 0 and (target - dist[lo]) / span or 0) * (ts[hi] - ts[lo])
    local seg = floor(u)
    if seg >= self.n - 1 then seg, u = self.n - 2, self.n - 1 end
    return self:Point(seg + 1, u - seg)
end

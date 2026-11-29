local SPATIAL = rtxlib.spatial
local floor, sqrt = math.floor, math.sqrt

local OFFSET, SPAN = 65536, 131072

local Hash = {}
Hash.__index = Hash

function SPATIAL.Hash(cellSize)
    return setmetatable({ size = cellSize or 128, cells = {}, where = {}, px = {}, py = {}, pz = {}, n = 0 }, Hash)
end

local function Key(self, x, y, z)
    local s = self.size
    return (floor(x / s) + OFFSET) + (floor(y / s) + OFFSET) * SPAN + (floor(z / s) + OFFSET) * SPAN * SPAN
end

local function Unlink(self, item, key)
    local cell = self.cells[key]
    if not cell then return end

    cell[item] = nil
    if next(cell) == nil then self.cells[key] = nil end
end

function Hash:Insert(item, x, y, z)
    if self.where[item] then return self:Update(item, x, y, z) end

    local key = Key(self, x, y, z)
    local cell = self.cells[key]
    if not cell then
        cell = {}
        self.cells[key] = cell
    end

    cell[item] = true
    self.where[item] = key
    self.px[item], self.py[item], self.pz[item] = x, y, z
    self.n = self.n + 1
end

function Hash:Update(item, x, y, z)
    local old = self.where[item]
    if not old then return self:Insert(item, x, y, z) end

    self.px[item], self.py[item], self.pz[item] = x, y, z
    local key = Key(self, x, y, z)
    if key == old then return end

    Unlink(self, item, old)
    local cell = self.cells[key]
    if not cell then
        cell = {}
        self.cells[key] = cell
    end
    cell[item] = true
    self.where[item] = key
end

function Hash:Remove(item)
    local key = self.where[item]
    if not key then return false end

    Unlink(self, item, key)
    self.where[item] = nil
    self.px[item], self.py[item], self.pz[item] = nil, nil, nil
    self.n = self.n - 1
    return true
end

function Hash:Position(item)
    return self.px[item], self.py[item], self.pz[item]
end

function Hash:Count()
    return self.n
end

function Hash:Clear()
    self.cells, self.where, self.px, self.py, self.pz, self.n = {}, {}, {}, {}, {}, 0
end

function Hash:QueryBox(minX, minY, minZ, maxX, maxY, maxZ, out)
    out = out or {}
    local count = #out
    local s, cells, px, py, pz = self.size, self.cells, self.px, self.py, self.pz

    for cz = floor(minZ / s), floor(maxZ / s) do
        for cy = floor(minY / s), floor(maxY / s) do
            for cx = floor(minX / s), floor(maxX / s) do
                local cell = cells[(cx + OFFSET) + (cy + OFFSET) * SPAN + (cz + OFFSET) * SPAN * SPAN]
                if cell then
                    for item in pairs(cell) do
                        local x, y, z = px[item], py[item], pz[item]
                        if x >= minX and x <= maxX and y >= minY and y <= maxY and z >= minZ and z <= maxZ then
                            count = count + 1
                            out[count] = item
                        end
                    end
                end
            end
        end
    end

    return out, count
end

function Hash:Query(x, y, z, radius, out)
    out = out or {}
    local start = #out
    local _, count = self:QueryBox(x - radius, y - radius, z - radius, x + radius, y + radius, z + radius, out)

    local r2, px, py, pz = radius * radius, self.px, self.py, self.pz
    local kept = start
    for i = start + 1, count do
        local item = out[i]
        local dx, dy, dz = px[item] - x, py[item] - y, pz[item] - z
        if dx * dx + dy * dy + dz * dz <= r2 then
            kept = kept + 1
            out[kept] = item
        end
    end
    for i = kept + 1, count do out[i] = nil end

    return out, kept
end

function Hash:Nearest(x, y, z, maxRadius)
    local best, bestD2
    local s = self.size
    local radius = s
    maxRadius = maxRadius or s * 16

    while radius <= maxRadius * 2 do
        local found, count = self:Query(x, y, z, math.min(radius, maxRadius), self.scratch or {})
        self.scratch = found
        for i = 1, count do
            local item = found[i]
            local dx, dy, dz = self.px[item] - x, self.py[item] - y, self.pz[item] - z
            local d2 = dx * dx + dy * dy + dz * dz
            if not bestD2 or d2 < bestD2 then best, bestD2 = item, d2 end
            found[i] = nil
        end
        if best or radius >= maxRadius then break end
        radius = radius * 2
    end

    return best, bestD2 and sqrt(bestD2)
end

local Octree = {}
Octree.__index = Octree

local function NewNode(minX, minY, minZ, maxX, maxY, maxZ, depth)
    return { minX = minX, minY = minY, minZ = minZ, maxX = maxX, maxY = maxY, maxZ = maxZ, depth = depth, items = {}, n = 0 }
end

function SPATIAL.Octree(minPos, maxPos, capacity, maxDepth)
    return setmetatable({
        root = NewNode(minPos.x, minPos.y, minPos.z, maxPos.x, maxPos.y, maxPos.z, 0),
        capacity = capacity or 8,
        maxDepth = maxDepth or 8,
        px = {}, py = {}, pz = {}, node = {}, n = 0,
    }, Octree)
end

local function ChildIndex(node, x, y, z)
    local mx, my, mz = (node.minX + node.maxX) * 0.5, (node.minY + node.maxY) * 0.5, (node.minZ + node.maxZ) * 0.5
    return 1 + (x >= mx and 1 or 0) + (y >= my and 2 or 0) + (z >= mz and 4 or 0)
end

local function Split(self, node)
    local mx, my, mz = (node.minX + node.maxX) * 0.5, (node.minY + node.maxY) * 0.5, (node.minZ + node.maxZ) * 0.5
    local children = {}
    for i = 0, 7 do
        local hx, hy, hz = i % 2 == 1, math.floor(i / 2) % 2 == 1, i >= 4
        children[i + 1] = NewNode(hx and mx or node.minX, hy and my or node.minY, hz and mz or node.minZ,
            hx and node.maxX or mx, hy and node.maxY or my, hz and node.maxZ or mz, node.depth + 1)
    end
    node.children = children

    for item in pairs(node.items) do
        local child = children[ChildIndex(node, self.px[item], self.py[item], self.pz[item])]
        child.items[item] = true
        child.n = child.n + 1
        self.node[item] = child
    end
    node.items, node.n = {}, 0
end

local function InsertAt(self, node, item, x, y, z)
    while node.children do node = node.children[ChildIndex(node, x, y, z)] end

    node.items[item] = true
    node.n = node.n + 1
    self.node[item] = node

    if node.n > self.capacity and node.depth < self.maxDepth then Split(self, node) end
end

function Octree:Insert(item, x, y, z)
    if self.node[item] then self:Remove(item) end

    self.px[item], self.py[item], self.pz[item] = x, y, z
    InsertAt(self, self.root, item, x, y, z)
    self.n = self.n + 1
end

function Octree:Remove(item)
    local node = self.node[item]
    if not node then return false end

    node.items[item] = nil
    node.n = node.n - 1
    self.node[item] = nil
    self.px[item], self.py[item], self.pz[item] = nil, nil, nil
    self.n = self.n - 1
    return true
end

function Octree:Update(item, x, y, z)
    local node = self.node[item]
    if node and x >= node.minX and x < node.maxX and y >= node.minY and y < node.maxY and z >= node.minZ and z < node.maxZ then
        self.px[item], self.py[item], self.pz[item] = x, y, z
        return
    end
    self:Insert(item, x, y, z)
end

function Octree:Count()
    return self.n
end

local function BoxQuery(self, node, minX, minY, minZ, maxX, maxY, maxZ, out, count)
    if node.maxX < minX or node.minX > maxX or node.maxY < minY or node.minY > maxY or node.maxZ < minZ or node.minZ > maxZ then
        return count
    end

    if node.children then
        for i = 1, 8 do count = BoxQuery(self, node.children[i], minX, minY, minZ, maxX, maxY, maxZ, out, count) end
        return count
    end

    local px, py, pz = self.px, self.py, self.pz
    for item in pairs(node.items) do
        local x, y, z = px[item], py[item], pz[item]
        if x >= minX and x <= maxX and y >= minY and y <= maxY and z >= minZ and z <= maxZ then
            count = count + 1
            out[count] = item
        end
    end
    return count
end

function Octree:QueryBox(minX, minY, minZ, maxX, maxY, maxZ, out)
    out = out or {}
    local count = BoxQuery(self, self.root, minX, minY, minZ, maxX, maxY, maxZ, out, #out)
    return out, count
end

function Octree:Query(x, y, z, radius, out)
    out = out or {}
    local start = #out
    local _, count = self:QueryBox(x - radius, y - radius, z - radius, x + radius, y + radius, z + radius, out)

    local r2, px, py, pz = radius * radius, self.px, self.py, self.pz
    local kept = start
    for i = start + 1, count do
        local item = out[i]
        local dx, dy, dz = px[item] - x, py[item] - y, pz[item] - z
        if dx * dx + dy * dy + dz * dz <= r2 then
            kept = kept + 1
            out[kept] = item
        end
    end
    for i = kept + 1, count do out[i] = nil end

    return out, kept
end

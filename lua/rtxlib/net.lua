local NET = rtxlib.net
local floor, sqrt, abs = math.floor, math.sqrt, math.abs
local band, lshift = bit.band, bit.lshift
local writeUInt, readUInt = net.WriteUInt, net.ReadUInt

local function Steps(bits)
    return lshift(1, bits) - 1
end

function NET.WriteFixed(value, maxValue, bits)
    local steps = Steps(bits)
    local q = floor(value / maxValue * steps + 0.5)
    writeUInt(q < 0 and 0 or (q > steps and steps or q), bits)
end

function NET.ReadFixed(maxValue, bits)
    return readUInt(bits) / Steps(bits) * maxValue
end

function NET.WriteRange(value, minValue, maxValue, bits)
    NET.WriteFixed(value - minValue, maxValue - minValue, bits)
end

function NET.ReadRange(minValue, maxValue, bits)
    return minValue + NET.ReadFixed(maxValue - minValue, bits)
end

function NET.WriteFlags(bits, ...)
    local value = 0
    for i = 1, bits do
        if select(i, ...) then value = value + lshift(1, i - 1) end
    end
    writeUInt(value, bits)
end

local function Unpack(value, i, bits)
    if i > bits then return end
    return band(value, lshift(1, i - 1)) ~= 0, Unpack(value, i + 1, bits)
end

function NET.ReadFlags(bits)
    return Unpack(readUInt(bits), 1, bits)
end

local function OctWrap(a, b)
    return (1 - abs(b)) * (a >= 0 and 1 or -1), (1 - abs(a)) * (b >= 0 and 1 or -1)
end

function NET.WriteNormal(dir, bits)
    bits = bits or 12
    local x, y, z = dir.x, dir.y, dir.z
    local l1 = abs(x) + abs(y) + abs(z)
    if l1 < 1e-9 then x, y, z, l1 = 0, 0, 1, 1 end

    local u, v = x / l1, y / l1
    if z < 0 then u, v = OctWrap(u, v) end

    NET.WriteRange(u, -1, 1, bits)
    NET.WriteRange(v, -1, 1, bits)
end

function NET.ReadNormal(bits, out)
    bits = bits or 12
    local u, v = NET.ReadRange(-1, 1, bits), NET.ReadRange(-1, 1, bits)
    local z = 1 - abs(u) - abs(v)
    if z < 0 then u, v = OctWrap(u, v) end

    local len = sqrt(u * u + v * v + z * z)
    out = out or Vector()
    out:SetUnpacked(u / len, v / len, z / len)
    return out
end

local WORLD_HALF = 32768

function NET.WritePosition(pos, bits)
    bits = bits or 20
    NET.WriteRange(pos.x, -WORLD_HALF, WORLD_HALF, bits)
    NET.WriteRange(pos.y, -WORLD_HALF, WORLD_HALF, bits)
    NET.WriteRange(pos.z, -WORLD_HALF, WORLD_HALF, bits)
end

function NET.ReadPosition(bits, out)
    bits = bits or 20
    out = out or Vector()
    out:SetUnpacked(NET.ReadRange(-WORLD_HALF, WORLD_HALF, bits), NET.ReadRange(-WORLD_HALF, WORLD_HALF, bits), NET.ReadRange(-WORLD_HALF, WORLD_HALF, bits))
    return out
end

local Schema = {}
Schema.__index = Schema

local function FieldCodec(kind, a, b, c)
    if kind == "uint" then
        return function(v) writeUInt(v, a) end, function() return readUInt(a) end
    elseif kind == "int" then
        return function(v) net.WriteInt(v, a) end, function() return net.ReadInt(a) end
    elseif kind == "bool" then
        return net.WriteBool, net.ReadBool
    elseif kind == "fixed" then
        return function(v) NET.WriteFixed(v, a, b) end, function() return NET.ReadFixed(a, b) end
    elseif kind == "range" then
        return function(v) NET.WriteRange(v, a, b, c) end, function() return NET.ReadRange(a, b, c) end
    elseif kind == "normal" then
        return function(v) NET.WriteNormal(v, a) end, function() return NET.ReadNormal(a) end
    elseif kind == "position" then
        return function(v) NET.WritePosition(v, a) end, function() return NET.ReadPosition(a) end
    elseif kind == "float" then
        return net.WriteFloat, net.ReadFloat
    elseif kind == "double" then
        return net.WriteDouble, net.ReadDouble
    elseif kind == "string" then
        return net.WriteString, net.ReadString
    elseif kind == "entity" then
        return net.WriteEntity, net.ReadEntity
    elseif kind == "vector" then
        return net.WriteVector, net.ReadVector
    elseif kind == "angle" then
        return net.WriteAngle, net.ReadAngle
    end

    error("rtxlib.net.Schema: unknown field type '" .. tostring(kind) .. "'", 3)
end

function NET.Schema(fields)
    local self = setmetatable({ names = {}, writers = {}, readers = {}, n = #fields }, Schema)
    for i, field in ipairs(fields) do
        self.names[i] = field[1]
        self.writers[i], self.readers[i] = FieldCodec(field[2], field[3], field[4], field[5])
    end
    return self
end

function Schema:Write(data)
    local names, writers = self.names, self.writers
    for i = 1, self.n do writers[i](data[names[i]]) end
end

function Schema:Read(out)
    out = out or {}
    local names, readers = self.names, self.readers
    for i = 1, self.n do out[names[i]] = readers[i]() end
    return out
end

local LARGE = "rtxlib_large"
local CHUNK = 32000
local PARTIAL_TIMEOUT = 30
local MAX_UPLOAD = 1048576
local UPLOAD_RATE = 65536
local CLIENT_RATE = 49152
local MAX_DECOMPRESSED = 16777216

if SERVER then util.AddNetworkString(LARGE) end

local state = RTXLibLargeState or { handlers = {}, queue = {}, partials = {}, nextId = 0 }
RTXLibLargeState = state
local handlers, queue, partials = state.handlers, state.queue, state.partials

function NET.ReceiveLarge(name, callback)
    handlers[name] = callback
end

function NET.SendLarge(name, data, target)
    local packed = util.Compress(data) or ""
    state.nextId = (state.nextId + 1) % 65536

    queue[#queue + 1] = {
        name = name,
        id = state.nextId,
        data = packed,
        count = math.max(1, math.ceil(#packed / CHUNK)),
        index = 1,
        target = target,
    }
end

local function SendChunk(job)
    local from = (job.index - 1) * CHUNK + 1
    local chunk = string.sub(job.data, from, from + CHUNK - 1)

    net.Start(LARGE)
    net.WriteString(job.name)
    writeUInt(job.id, 16)
    writeUInt(job.index, 16)
    writeUInt(job.count, 16)
    writeUInt(#chunk, 16)
    net.WriteData(chunk, #chunk)

    if CLIENT then
        net.SendToServer()
    elseif job.target then
        net.Send(job.target)
    else
        net.Broadcast()
    end

    job.index = job.index + 1
end

local function ClientBudget(bytes)
    local now = RealTime()
    local window = state.window
    if not window or now - window.since >= 1 then
        window = { since = now, bytes = 0 }
        state.window = window
    end
    if window.bytes > 0 and window.bytes + bytes > CLIENT_RATE then return false end

    window.bytes = window.bytes + bytes
    return true
end

hook.Add("Think", "rtxlib.net.Large", function()
    for i = #queue, 1, -1 do
        local job = queue[i]
        local size = math.min(CHUNK, #job.data - (job.index - 1) * CHUNK)
        if SERVER or ClientBudget(size) then
            SendChunk(job)
            if job.index > job.count then table.remove(queue, i) end
        end
    end

    local now = RealTime()
    for key, part in pairs(partials) do
        if now - part.started > PARTIAL_TIMEOUT then partials[key] = nil end
    end
end)

local function UploadAllowed(ply, bytes)
    local now = RealTime()
    local budget = ply.RTXLibUpload
    if not budget or now - budget.since >= 1 then
        budget = { since = now, bytes = 0 }
        ply.RTXLibUpload = budget
    end

    budget.bytes = budget.bytes + bytes
    return budget.bytes <= UPLOAD_RATE
end

net.Receive(LARGE, function(len, ply)
    local name = net.ReadString()
    local id, index, count, size = readUInt(16), readUInt(16), readUInt(16), readUInt(16)
    local chunk = net.ReadData(size)

    local handler = handlers[name]
    if not handler or index < 1 or index > count then return end
    if SERVER and (count * CHUNK > MAX_UPLOAD or not UploadAllowed(ply, size)) then return end

    local key = (IsValid(ply) and ply:EntIndex() or 0) .. ":" .. name .. ":" .. id
    local part = partials[key]
    if not part then
        part = { started = RealTime(), count = count, got = 0, chunks = {} }
        partials[key] = part
    end
    if part.count ~= count or part.chunks[index] then return end

    part.chunks[index] = chunk
    part.got = part.got + 1
    if part.got < count then return end

    partials[key] = nil
    local data = util.Decompress(table.concat(part.chunks), MAX_DECOMPRESSED)
    if data then handler(data, ply) end
end)

local VERSION = 5

local FILES = { "math", "ease", "spring", "curve", "random", "ds", "quat", "matrix", "bone", "anim", "ik", "net", "mdl" }
local MODULES = { "math", "ease", "spring", "curve", "random", "ds", "quat", "bone", "anim", "ik", "net", "mdl" }

if SERVER then
    for _, name in ipairs(FILES) do AddCSLuaFile(name .. ".lua") end
end

if rtxlib and (rtxlib.VERSION or 0) >= VERSION then return end

rtxlib = { VERSION = VERSION }
for _, name in ipairs(MODULES) do rtxlib[name] = {} end

for _, name in ipairs(FILES) do include(name .. ".lua") end

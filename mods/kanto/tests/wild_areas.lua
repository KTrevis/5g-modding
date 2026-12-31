-- The Pokédex AREA map. Every zone with wild Pokémon needs a marker, and
-- kanto_wild.txt must list the same species as the scripts that roll them.
package.path = "mods/kanto/?.lua;" .. package.path
local markers, rows = {}, {}
for line in io.lines("mods/kanto/kanto.txt") do
    markers[tonumber(line:match("^%d+"))] = true
end
for line in io.lines("mods/kanto/kanto_wild.txt") do
    if line:sub(1, 1) ~= "#" then
        local ids = {}
        for id in line:gmatch("%d+") do ids[#ids+1] = tonumber(id) end
        assert(not rows[ids[1]], "duplicate zone " .. ids[1])
        assert(markers[ids[2]], "no marker at " .. ids[2])
        rows[ids[1]] = {table.unpack(ids, 3)}
    end
end

local shapes = {}
for line in io.lines("mods/kanto/kanto_area.txt") do
    if line:sub(1, 1) ~= "#" then
        local ids = {}
        for id in line:gmatch("%d+") do ids[#ids+1] = tonumber(id) end
        assert(markers[ids[1]] and not shapes[ids[1]], "bad shape " .. ids[1])
        assert(#ids == 1 or #ids >= 5 and #ids <= 17 and #ids % 2 == 1, "bad road " .. ids[1])
        for i = 2, #ids do assert(ids[i] < (i % 2 == 0 and 256 or 168)) end
        shapes[ids[1]] = true
    end
end
for line in io.lines("mods/kanto/kanto.txt") do
    local zone, name = line:match("^(%d+) %d+ %d+ (.*)")
    if name:match("^Route %d+$") or name:match("^Route %d+ %- %a+$") then
        -- The map draws Route 28 as a marker without a road.
        assert(shapes[tonumber(zone)] or name == "Route 28", name .. " has no road")
    end
end

local function read(path)
    local file = assert(io.open(path, "rb"))
    local data = file:read("a")
    file:close()
    return data
end
local zones, count = read("mods/kanto/a/0/1/2/0"), 0
for _, zone in ipairs(require("geography").zones) do
    local encounters = string.unpack("<I2", zones, zone*48 + 21)
    local parent = string.unpack("<I2", zones, zone*48 + 25)
    if encounters ~= 0xffff then
        local rates = read("mods/kanto/a/1/2/6/" .. encounters):sub(1, 7)
        if rates:find("[^\0]") then
            count = count + 1
            assert(markers[zone] or rows[zone] or markers[parent], "zone without a marker " .. zone)
        end
    end
end
assert(count > 100)

local function same(zone, slots)
    local expected, listed = {}, {}
    for species in slots:gmatch("{(%d+),%d+}") do expected[tonumber(species)] = true end
    for _, species in ipairs(rows[zone] or {}) do listed[species] = true end
    assert(next(expected), "no slots for " .. zone)
    for species in pairs(expected) do assert(listed[species], zone .. " misses " .. species) end
    for species in pairs(listed) do assert(expected[species], zone .. " has no " .. species) end
end
local safari, tower = read("mods/kanto/zones/fuchsia/safari.lua"), read("mods/kanto/zones/lavender/tower_scope.lua")
for zone = 680, 683 do same(zone, assert(safari:match("%[" .. zone .. "%] = ([^\n]+)"))) end
local fourth = assert(tower:match("local fourth = ([^\n]+)"))
for zone = 504, 508 do
    local slots = assert(tower:match("%[" .. zone .. "%] = ([^\n]+)"))
    same(zone, slots:find("fourth", 1, true) and fourth or slots)
end
print("Every wild Kanto zone has a place on the Pokédex map")

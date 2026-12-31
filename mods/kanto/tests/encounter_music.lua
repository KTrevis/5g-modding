package.path = "mods/kanto/?.lua;" .. package.path
local zone, music, changes = 451, 1161, 0
Mod = {Game = {
    Zone = function() return zone end,
    FieldMusic = function() return music end,
    ChangeMusic = function(id)
        music, changes = id, changes + 1
        return true
    end,
}}

-- Verify the actual SDAT declaration order, including all earlier additions.
local names, nextId = {}, 2076
for line in io.lines("mods/kanto/wb_sound_data.sdat/sdat.txt") do
    local name = line:match("^seq%s+(%S+)")
    if name then
        names[nextId] = name
        nextId = nextId + 1
    end
end

local encounter = require("systems.trainers.encounter_music")
local function check(sprite, class, expected)
    local restore = assert(encounter(sprite, class))
    assert(names[music] == expected)
    restore()
    assert(music == 1161)
end
check(15, nil, "HG_1113")
check(11, nil, "HG_1114")
check(62, nil, "HG_1115")
check(12550, nil, "HG_1112")
check(12551, nil, "HG_1112")
check(nil, 36, "HG_1115")

-- A whiteout to another region must not restore the previous route there.
local restore = assert(encounter(15))
zone, music = 391, 1018
local before = changes
restore()
assert(not encounter(15) and not encounter(nil, 36))
assert(changes == before and music == 1018)
print("Kanto encounter themes and region boundary OK")

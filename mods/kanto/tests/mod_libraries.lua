-- Exercise the imported modules with a second campaign's IDs and save keys.
local hooks, ready, enter, idle, catalog, request, arrival = {}, nil, {}, {}
local zone, caught, flags = 101, {[210]=0, [211]=1, [212]=1}, {[0]=1, [1]=1}
local Q = {
    data = {ports=8},
    onReady = function(callback) ready = callback end,
    map = function(id)
        return {
            onEnter = function(_, callback)
                local before = enter[id]
                enter[id] = function() if before then before() end callback() end
            end,
            onIdle = function(_, callback) idle[id] = callback end,
        }
    end,
    run = function(name, callback) assert(name == "isles-fly") callback() end,
    choose = function(_, choices) assert(#choices == 1 and choices[1] == "Harbor") return 1 end,
}
package.loaded["mods.scenario-kit.quest"] = Q
package.loaded["mods.regions.registry"] = {
    SetRegions = function(list, data) assert(data == Q.data) catalog = list end,
    SetRegionVisits = function(id, mask) assert(id == "isles" and mask == 12) end,
}
Mod = {
    On = function(event, callback) hooks[event] = callback end,
    Game = {
        Zone = function() return zone end,
        BadgeHas = function(id) return flags[id] end,
        DexCaught = function(id) return caught[id] end,
        SetCustomFly = function(enabled) return enabled end,
        TakeFlyRequest = function() return request end,
        Warp = function(id, x, z, dir) arrival = {id, x, z, dir} return true end,
    },
}
local prepare = require("mods.regions.region")
local region = prepare {
    id = "isles", visits = "ports", startZone = 101, zones={101, 105}, outdoor={101, 105},
    towns = {{zone=101, bit=4}, {zone=105, bit=8, name="Harbor", x=8, z=9}},
    permits = {[19]={badge=1}},
}
assert(region.contains(105) and not region.contains(428) and region.initialVisits == 4)
local moves = require("mods.adventure.field_moves")(region)
local known = {slot=0, site=2, move=19, known=1}
hooks["move.known"](known)
assert(known.known == 1)
flags[1] = nil
hooks["move.known"](known)
assert(known.known == 0)
local progress = require("mods.regions.progress")
assert(progress.hasBadges(1) and not progress.hasBadges(2))
assert(progress.caught(210, 212) == 2 and progress.caught(210, 213) == nil)
local install = require("mods.regions.fly")
install({region}, {
    user = function(move, slot) assert(move == 19 and slot == 3) return {} end,
    fly = function(_, slot, town) assert(slot == 3 and town == "Harbor") return true end,
})
ready()
assert(catalog[1] == region)
enter[101]()
assert(Q.data.ports == 12 and Q.data.flyTowns == nil)
idle[101]()
request = 3
idle[101]()
assert(table.concat(arrival, ",") == "105,8,9,1")

local pick = require("mods.adventure.encounters")
local random, roll = math.random
math.random = function(max) assert(max == 7) return roll end
for i = 1, 7 do
    roll = i
    local species, level = pick({{210, 25}, {212, 50}}, {2, 7})
    assert(species == (i <= 2 and 210 or 212) and level == (i <= 2 and 25 or 50))
end
math.random = random
print("Regional progress, Fly and encounter limits work with independent data")

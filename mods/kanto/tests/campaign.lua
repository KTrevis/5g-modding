-- Register the complete campaign. No callbacks are played and no save is written.
package.path = "mods/kanto/?.lua;" .. package.path
local validate = require("eidos.tools.validate_campaign")
local function noop() end
local manifest = assert(io.open("mods/kanto/eidos_mod.json"))
local dependencies = {}
for id in assert(manifest:read("a"):match('"dependencies"%s*:%s*%[(.-)%]')):gmatch('"([%w_-]+)"') do
    dependencies[#dependencies+1] = id
end
manifest:close()
Mod = {
    Session = {}, Storage = {Load=function() return "" end},
    On=noop, OnFishingSlot=noop, DeferReload=noop,
    Field={Register=noop, OnActorUpdate=noop},
    Manifest={dependencies=dependencies},
    Game={GetInventory=function() return {Count=function() return 0 end} end, OnZoneEnter=noop, SetMoveReminder=noop},
}
dofile("mods/kanto/tests/support/tables.lua")
require("campaign.services")
local Q = require("mods.scenario-kit.quest")
local geography = require("geography")
local report = validate(require("campaign.save").fields, geography)
local region = require("campaign.region")
report.field(region.visits, "number", "visits")
report.field(region.badges, "number", "badges")

local function observe(module, key, inspect)
    local original = assert(module[key])
    module[key] = function(...)
        inspect(...)
        return original(...)
    end
end
observe(Q, "map", function(zone)
    -- The native credits recovery path may load the original bedroom.
    if zone ~= 391 then report.zone(zone) end
end)
observe(Q, "define", function() report.quests = report.quests+1 end)
observe(require("mods.actors.placement"), "place", report.actor)
observe(require("systems.trainers.trainer"), "place", report.trainer)
observe(require("systems.trainers.trainer"), "watch", function(_, id, _, _, _, sight)
    -- Silph 5F has a one-tile corridor in front of the Card Key guard.
    assert(sight ~= 1 or id == "silphTrainer10", "Check the sight line for " .. id)
end)
observe(require("mods.gym-kit.gym"), "leader", function(spec)
    report.field(spec.id, "boolean", "gym")
    if spec.prize then report.field(spec.prize.flag, "boolean", spec.id) end
    for _, key in ipairs(spec.retire or {}) do report.field(key, "boolean", spec.id) end
end)
local world = require("mods.world-kit.world")
observe(world, "warp", function(dest) report.zone(dest.zone, "warp") end)
observe(world, "connection", function(_, from, to)
    report.zone(from, "connection source")
    report.zone(to, "connection destination")
end)
observe(world, "group", function(zones)
    for _, zone in ipairs(zones) do report.zone(zone, "map group") end
end)
observe(world, "door", function(spec)
    if spec.state == Q.data then report.field(spec.key, "boolean", "door") end
end)
local progress = require("mods.progression-kit.progression")
observe(progress, "flag", function(state, key)
    if state == Q.data then report.field(key, "boolean", "progression") end
end)
observe(progress, "value", function(state, key, expected)
    if state == Q.data then report.field(key, type(expected), "progression") end
end)
observe(progress, "sequence", function(state, key)
    if state == Q.data then report.field(key, "number", "progression") end
end)
local puzzle = require("mods.puzzle-kit.puzzle")
observe(puzzle, "group", function(state, keys, goal)
    if state == Q.data then
        for _, key in ipairs(keys) do report.field(key, type(goal), "puzzle") end
    end
end)
local bind = puzzle.bind
function puzzle.bind(...)
    local instance = bind(...)
    observe(instance, "switch", function(state, key)
        if state == Q.data then report.field(key, "boolean", "switch") end
    end)
    return instance
end
require("systems.field.pickup")
require("quests.legendary")
observe(package.loaded, "systems.field.pickup", function(_, flag) report.field(flag, "boolean", "pickup") end)
observe(package.loaded, "quests.legendary", function(spec) report.field(spec.flag, "boolean", spec.id) end)
dofile("mods/kanto/main.lua")
-- Inspection reads live prerequisites without running a scene or saving.
Mod.Game.BadgeHas = function() return 0 end
Mod.Game.PartyCount = function() return 0 end
local inspected = {}
for _, row in ipairs(progress.inspect()) do
    assert(not inspected[row.id] and type(row.ready) == "boolean")
    inspected[row.id] = row
end
assert(#inspected["league.registration"].conditions == 9)
for i = 1, 7 do assert(#inspected["route23." .. i].conditions == 2) end
for _, id in ipairs({"lorelei", "bruno", "agatha", "lance", "champion", "hall"}) do
    assert(not inspected["league." .. id].ready)
end
assert(not inspected["cerulean.cave"].ready and not Q.active())
for name in pairs(package.loaded) do
    if not name:match("^mods%.") then
        local path = package.searchpath(name, "mods/kanto/?.lua")
        if path then
            local file = assert(io.open(path))
            report.source(path, file:read("a"))
            file:close()
        end
    end
end
assert(report.actors > 0 and report.teams > 0 and report.quests > 0 and report.fields > 0)
print(("Kanto: %d actors, %d trainers, %d teams, %d quests, %d save fields checked")
    :format(report.actors, report.trainers, report.teams, report.quests, report.fields))

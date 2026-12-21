-- Landing cells are one tile south of the Pokémon Center, Mom's house or
-- the League entrance, in matrix coordinates. Keep the saved bits stable.
local Q, G = Mod.Quest(), Mod.Game
local moves = require("field_moves")
local region = require("region")
local towns = region.towns
Q.onReady(function()
    G.SetRegions({region}, Q.data)
end)

for _, town in ipairs(towns) do
    Q.map(town.zone):onEnter(function()
        Q.data[region.visits] = (Q.data[region.visits] or region.initialVisits) | town.bit
        G.SetRegionVisits(region.id, Q.data[region.visits])
    end)
end

local function travel(slot)
    local mon = moves.user(19, slot)
    if not mon then return end
    local visited, labels, choices = Q.data[region.visits] or region.initialVisits, {}, {}
    for _, town in ipairs(towns) do
        if town.zone ~= G.Zone() and visited & town.bit ~= 0 then
            labels[#labels+1], choices[#choices+1] = town.name, town
        end
    end
    if #choices == 0 then return Q.say("Visit another town first!") end
    local town = choices[Q.choose("Fly to where?", labels)]
    if not town then return end
    if moves.fly(mon, slot, town.name) and not G.Warp(town.zone, town.x, town.z, 1) then
        Q.say("You can't land there right now.")
    end
end

-- The SDK limits the picker to the current zone. Register on the first
-- idle tick after every entry, then handle requests only for the fallback picker.
local armed
local function idle()
    if not armed then armed = G.SetCustomFly(true) return end
    local slot = G.TakeFlyRequest()
    if slot then Q.run("kanto-fly", function() travel(slot) end) end
end
for _, zone in ipairs(region.outdoor) do
    local map = Q.map(zone)
    map:onEnter(function() armed = false end)
    map:onIdle(idle)
end

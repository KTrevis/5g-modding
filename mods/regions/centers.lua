-- Positive keys map Center interiors to towns. Campaigns own the home rows.
local centers = {}

function centers.collect(regions)
    local towns = {}
    for _, region in ipairs(regions) do
        if region.centers then
            for zone, town in pairs(assert(Mod.ReadTable(region.centers), region.centers)) do
                if zone > 0 then
                    assert(not towns[zone], "duplicate Center " .. zone)
                    assert(region.contains(zone), "Center outside " .. region.id .. ": " .. zone)
                    towns[zone] = town
                end
            end
        end
    end
    return towns
end

-- Black's Center template gives object 7 a line about White Forest.
-- Binding an absent object does not spawn it.
function centers.bind(towns, actors, L)
    local Q = require("mods.scenario-kit.quest")
    local registry = require("mods.regions.registry")
    local function backpacker()
        local id = registry.GetRegion()
        local name = id and L("region." .. id)
        if not name or name == "region." .. id then return Q.say(L("center_visitors.free_healing")) end
        Q.say(L("center_visitors.regional_healing", name))
    end
    for zone in pairs(towns) do actors.onTalk(Q.map(zone):npc(7), backpacker) end
end

return centers --[[@as RegionalCenters]]

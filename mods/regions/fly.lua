-- Install once for the supplied set of regions. SetRegions replaces the
-- full catalog on every load. Each picker has its own visit mask.
local registry = require("mods.regions.registry")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game

-- Keep the native map and the script picker on the same route snapshot.
local function install(region, moves, routes)
    local towns = region.towns
    local text = moves.flyText or {}
    for _, town in ipairs(towns) do
        Q.map(town.zone):onEnter(function()
            Q.data[region.visits] = (Q.data[region.visits] or region.initialVisits) | town.bit
            registry.SetRegionVisits(region.id, Q.data[region.visits])
        end)
    end

    local function travel(slot)
        local mon = moves.user(19, slot)
        if not mon then return end
        local labels, choices = {}, {}
        for _, destination in ipairs(routes[region]) do
            local visited = Q.data[destination.visits] or destination.initialVisits
            for _, town in ipairs(destination.towns) do
                if town.zone ~= G.Zone() and visited & town.bit ~= 0 and town.x and town.z then
                    labels[#labels+1], choices[#choices+1] = town.name, town
                end
            end
        end
        if #choices == 0 then return Q.say(text.empty or "Visit another town first!") end
        local town = choices[Q.choose(text.prompt or "Fly to where?", labels)]
        if not town then return end
        if moves.fly(mon, slot, town.name) and not G.Warp(town.zone, town.x, town.z, 1) then
            Q.say(text.failed or "You can't land there right now.")
        end
    end

    -- The SDK limits the picker to the current zone. Register on the first
    -- idle tick after every entry, then handle requests only for the fallback picker.
    local armed
    local function idle()
        if not armed then armed = G.SetCustomFly(true) return end
        local slot = G.TakeFlyRequest()
        if slot then Q.run(region.id .. "-fly", function() travel(slot) end) end
    end
    for _, zone in ipairs(region.outdoor) do
        local map = Q.map(zone)
        map:onEnter(function() armed = false end)
        map:onIdle(idle)
    end
end

local function connected(origin, destination)
    return origin.travel == true and destination.travel == true
end

local function installFly(regions, moves, allow)
    local routes = {}
    local policy = allow or connected
    Q.onReady(function()
        for _, origin in ipairs(regions) do
            local choices = {}
            routes[origin] = choices
            for _, target in ipairs(regions) do
                if origin == target or policy(origin, target, Q.data) then
                    choices[#choices+1] = target
                    choices[target] = true
                end
            end
        end
        registry.SetRegions(regions, Q.data, function(origin, target)
            return routes[origin][target] == true
        end)
    end)
    for _, region in ipairs(regions) do
        install(region, moves, routes)
    end
end

return installFly --[[@as InstallFly]]

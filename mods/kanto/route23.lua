local World = require("mods.world-kit.world")
local Q = require("mods.scenario-kit.quest")
local P = require("mods.progression-kit.progression")
local retry = require("scene_retry")(16)
local actors = require("actors")
local route = Q.map(750)
-- The Indigo Plateau occupies the first block of the shared matrix.
local originZ = 32

local function checkpoint(badge, center, localZ, name, city, welcome)
    local z = originZ + localZ
    local key = "route23Pass" .. badge
    local earned = P.badge(badge, name .. " Badge")
    local passed = P.define("route23." .. badge, {
        P.flag(Q.data, key, "Pass the inspection"),
        earned,
    })
    local function closed() return not passed() end
    local gate = World.line(center - 1, z - 1, 3, false, closed)
    local open = World.line(center - 1, z - 1, 3, false, function() return false end)
    actors.onEnter(750, gate)

    local function inspect()
        if not earned.test() then
            Q.say("This post needs the " .. name .. " Badge. Try the Gym in " .. city .. ".")
            return
        end
        if not retry(open) then
            gate()
            return Q.say("The gate is stuck. Please try again.")
        end
        if not Q.data[key] then
            Q.say(name .. " Badge verified. " .. welcome)
            Q.data[key] = true
        else
            Q.say(welcome)
        end
    end
    actors.place {zone = 750, id = "route23-" .. badge, sprite = 72,
        x = center - 2, z = z, dir = 3, talk = inspect}
    for x = center - 1, center + 1 do
        route:onInteract(x, z - 1, inspect, closed)
    end
    route:onStep(function(e)
        if math.abs(e.x - center) > 1 or e.z ~= z or not closed() then return end
        Q.run(key, function()
            inspect()
            if closed() then Q.player:walkTo(e.x, z + 1) end
        end)
    end)
end

checkpoint(1, 18, 151, "Cascade", "Cerulean City", "The next arch is to the west.")
checkpoint(2, 11, 142, "Thunder", "Vermilion City", "Take the paved path east.")
checkpoint(3, 17, 125, "Rainbow", "Celadon City", "Use Surf beyond this arch.")
checkpoint(4, 18, 114, "Soul", "Fuchsia City", "Head west around the island.")
checkpoint(5, 12, 96, "Marsh", "Saffron City", "Land on the north bank.")
checkpoint(6, 17, 63, "Volcano", "Cinnabar Island", "One more inspection before the cave.")
checkpoint(7, 9, 37, "Earth", "Viridian City", "All eight! Victory Road is yours to explore.")

route:onInteract(7, originZ + 33, function()
    Q.say("Victory Road. Bring a partner who can use Strength to move boulders.")
end)
route:onInteract(21, originZ + 3, function()
    Q.say("Indigo Plateau. Take the pass on your left to reach the Pokémon League.")
end)

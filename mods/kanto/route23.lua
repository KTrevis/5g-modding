local World = require("mods.world-kit.world")
local Q = require("mods.scenario-kit.quest")
local P = require("mods.progression-kit.progression")
local retry = require("scene_retry")(16)
local actors = require("actors")
local route = Q.map(750)
-- The Indigo Plateau occupies the first block of the shared matrix.
local originZ = 32

local function checkpoint(badge, localZ, name, city, welcome)
    local z = originZ + localZ
    local key = "route23Pass" .. badge
    local left = badge % 2 == 1
    local earned = P.badge(badge, name .. " Badge")
    local passed = P.define("route23." .. badge, {
        P.flag(Q.data, key, "Pass the inspection"),
        earned,
    })
    local function closed() return not passed() end
    local function gate()
        return World.block(16, z - 1, closed())
    end
    actors.onEnter(750, gate)

    local function inspect()
        if not earned.test() then
            Q.say("This post needs the " .. name .. " Badge. Try the Gym in " .. city .. ".")
            return
        end
        if not World.block(16, z - 1, false, retry) then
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
        x = left and 15 or 17, z = z, dir = left and 3 or 2, talk = inspect}
    route:onInteract(16, z - 1, inspect, closed)
    route:onStep(function(e)
        if e.x ~= 16 or e.z ~= z or not closed() then return end
        Q.run(key, function()
            inspect()
            if closed() then Q.player:walkTo(16, z + 1) end
        end)
    end)
end

checkpoint(1, 85, "Cascade", "Cerulean City", "Follow the white fences up the pass.")
checkpoint(2, 77, "Thunder", "Vermilion City", "See that flash on the ridge? That's the next watch.")
checkpoint(3, 69, "Rainbow", "Celadon City", "The river is high today. Keep your Badge case dry!")
checkpoint(4, 61, "Soul", "Fuchsia City", "Use Surf between the rocks to reach the far bank.")
checkpoint(5, 44, "Marsh", "Saffron City", "Take a breather here. The last two posts are uphill.")
checkpoint(6, 36, "Volcano", "Cinnabar Island", "One more inspection before the cave.")
checkpoint(7, 28, "Earth", "Viridian City", "All eight! Victory Road is yours to explore.")

route:onInteract(14, originZ + 24, function()
    Q.say("Victory Road. Bring a partner who can use Strength to move boulders.")
end)
route:onInteract(21, originZ + 3, function()
    Q.say("Indigo Plateau. Take the pass on your left to reach the Pokémon League.")
end)

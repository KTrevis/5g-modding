local L = require("campaign.kanto_text")
local World = require("mods.world-kit.world")
local Q = require("mods.scenario-kit.quest")
local P = require("mods.progression-kit.progression")
local retry = require("systems.field.scene_retry")(16)
local actors = require("characters.actors")
local route = Q.map(750)
-- The Indigo Plateau occupies the first block of the shared matrix.
local originZ = 32

local function checkpoint(badge, center, localZ, name, city, welcome)
    local z = originZ + localZ
    local key = "route23Pass" .. badge
    local earned = P.badge(badge, L("route23.1_badge", name))
    local passed = P.define("route23." .. badge, {
        P.flag(Q.data, key, L("route23.pass_the_inspection")),
        earned,
    })
    local function closed() return not passed() end
    local gate = World.line(center - 1, z - 1, 3, false, closed)
    local open = World.line(center - 1, z - 1, 3, false, function() return false end)
    actors.onEnter(750, gate)

    local function inspect()
        if not earned.test() then
            Q.say(L("route23.this_post_needs_the_1_badge", name, city))
            return
        end
        if not retry(open) then
            gate()
            return Q.say(L("route23.the_gate_is_stuck_please_try"))
        end
        if not Q.data[key] then
            Q.say(L("route23.1_badge_verified_2", name, welcome))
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

checkpoint(1, 18, 151, L("route23.cascade"), L("route23.cerulean_city"), L("route23.the_next_arch_is_to_the"))
checkpoint(2, 11, 142, L("route23.thunder"), L("route23.vermilion_city"), L("route23.take_the_paved_path_east"))
checkpoint(3, 17, 125, L("route23.rainbow"), L("route23.celadon_city"), L("route23.use_surf_beyond_this_arch"))
checkpoint(4, 18, 114, L("route23.soul"), L("route23.fuchsia_city"), L("route23.head_west_around_the_island"))
checkpoint(5, 12, 96, L("route23.marsh"), L("route23.saffron_city"), L("route23.land_on_the_north_bank"))
checkpoint(6, 17, 63, L("route23.volcano"), L("route23.cinnabar_island"), L("route23.one_more_inspection_before_the_cave"))
checkpoint(7, 9, 37, L("route23.earth"), L("route23.viridian_city"), L("route23.all_eight_victory_road_is_yours"))

route:onInteract(7, originZ + 33, function()
    Q.say(L("route23.victory_road_bring_a_partner_who"))
end)
route:onInteract(21, originZ + 3, function()
    Q.say(L("route23.indigo_plateau_take_the_pass_on"))
end)

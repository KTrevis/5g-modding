-- Matrix coordinates. Match FireRed's outdoor signs and Safari Zone,
-- HeartGold's Saffron station district and the campaign's own ferry piers.
local Q = require("mods.scenario-kit.quest")
local L = require("campaign.kanto_text")

local function sign(zone, x, z, text)
    Q.map(zone):onInteract(x, z, function() Q.say(text) end)
end

sign(428, 42, 267, L("signs.menu"))
sign(428, 54, 270, L("signs.lab"))
sign(455, 27, 38, L("signs.zubat"))

sign(458, 172, 84, L("signs.misty"))
sign(458, 165, 88, L("signs.cerulean"))
sign(458, 156, 91, L("signs.bike"))
sign(458, 164, 95, L("signs.items"))

sign(473, 12, 18, L("signs.station"))
sign(473, 23, 18, L("signs.saffron"))
sign(473, 43, 16, L("signs.dojo"))
sign(473, 50, 16, L("sabrina.saffron_city_pok_mon_gym_leader"))
sign(473, 26, 42, L("signs.silph"))
sign(473, 41, 50, L("signs.psychic"))

sign(545, 124, 277, L("signs.club"))
sign(545, 148, 266, L("signs.vermilion"))
sign(545, 149, 278, L("signs.harbor"))
sign(545, 125, 284, L("signs.surge"))

sign(575, 88, 194, L("signs.store"))
sign(575, 96, 191, L("signs.mansion"))
sign(575, 92, 198, L("signs.celadon"))
sign(575, 103, 196, L("signs.accuracy"))
sign(575, 103, 203, L("signs.arcade"))
sign(575, 108, 203, L("signs.prizes"))
sign(575, 115, 203, L("signs.guard"))
sign(575, 86, 211, L("signs.erika"))

local rest = L("signs.rest")
sign(680, 79, 98, L("signs.steps"))
sign(680, 84, 97, rest)
sign(680, 87, 91, L("signs.center"))
sign(681, 111, 68, L("signs.walk"))
sign(681, 112, 87, L("signs.east"))
sign(681, 137, 75, rest)
sign(682, 55, 56, L("signs.ahead"))
sign(682, 65, 60, L("signs.north"))
sign(682, 71, 61, L("signs.grass"))
sign(682, 76, 57, L("signs.hm"))
sign(682, 86, 38, rest)
sign(683, 46, 71, L("signs.teeth"))
sign(683, 55, 72, L("signs.search"))
sign(683, 41, 81, rest)
sign(683, 54, 88, L("signs.west"))

-- Keep the old standalone wharfs readable for saves made before the move.
for stop, pier in ipairs(require("systems.travel.piers")) do
    if pier.quay then
        local text = L("signs.ferry", pier.name)
        sign(pier.zone, pier.x - 2, pier.quay, text)
        sign(stop == 1 and 804 or 817 + stop, 14, 8, text)
    end
end

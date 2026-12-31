local L = require("campaign.kanto_text")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local lighting = require("systems.field.field_lighting")
local kit = require("mods.cutscene-kit.cutscene")

local function awakening(actor)
    local target, player = actor:Inspect(), G.GetPlayer().position
    lighting.shot(target.x, target.z, 18, function(camera, light)
        G.PlaySound(1461)
        kit.animate(144, function(t)
            if t == 54 then G.PlaySound(1462) end
            if t == 94 then G.PlayCry(150) end
            if t % 2 == 0 then
                -- Two slow contractions draw attention to the islet.
                -- The cry sends the violet light out across the water.
                local power = math.min(1, t/52, (144-t)/50)
                local pulse = math.sin(math.pi*t/47)^2
                local radius = 120-power*(100-28*pulse)
                local tint = t < 94 and 0x240c41 or 0xc898fa
                light(tint, math.floor(radius), math.floor(power*(190-56*pulse)))
            end
            if t == 126 and camera then camera.pan(player.x, player.z, 18) end
        end)
    end)
end

local P = require("mods.progression-kit.progression")
require("quests.legendary") {
    zone = 765, id = "mewtwo", sprite = 4247, x = 19, z = 17,
    species = 150, level = 70, flag = "beatMewtwo",
    unlocked = P.define("cerulean.mewtwo", {P.flag(Q.data, "leagueChampion", L("mewtwo.enter_the_hall_of_fame"))}),
    intro = awakening,
    prompt = L("mewtwo.the_water_is_perfectly_still_a"),
}

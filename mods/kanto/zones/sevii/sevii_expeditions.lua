local L = require("campaign.kanto_text")
local Q = require("mods.scenario-kit.quest")
local state = Q.data
local healParty = require("systems.services.heal_party")
return function(person, gift)
    person(889, "spa-master", 44, 16, 36, function()
        if state.seviiSmash then return Q.say(L("sevii_expeditions.rock_smash_can_break_a_stone")) end
        Q.say(L("sevii_expeditions.i_dug_this_spring_out_of"))
        gift(619,L("sevii_expeditions.tm94_rock_smash"),"seviiSmash",true)
    end, nil, 2)
    person(889, "spa", 26, 14, 36, function()
        if Q.ask(L("sevii_expeditions.warm_water_does_wonders_for_sore")) ~= 1 then return end
        healParty()
        Q.say(L("sevii_expeditions.your_team_looks_refreshed_watch_your"))
    end)
    person(905, "caver", 44, 13, 18, L("sevii_expeditions.draw_each_room_before_choosing_an"))
    person(920, "echo", 24, 16, 24, L("sevii_expeditions.i_thought_someone_was_calling_for"))

    require("zones.sevii.sevii_tower")(person, gift)
end

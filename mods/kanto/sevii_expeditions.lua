local Q = require("mods.scenario-kit.quest")
local state = Q.data
local healParty = require("heal_party")
return function(person, gift)
    person(889, "spa-master", 44, 16, 36, function()
        if state.seviiSmash then return Q.say("Rock Smash can break a stone as easily as a cracked shell.") end
        Q.say("I dug this spring out of solid rock. You can learn to break rocks too!")
        gift(619,"TM94 Rock Smash","seviiSmash",true)
    end, nil, 2)
    person(889, "spa", 26, 14, 36, function()
        if Q.ask("Warm water does wonders for sore muscles. Shall I draw a bath for your team?") ~= 1 then return end
        healParty()
        Q.say("Your team looks refreshed. Watch your step on the way out!")
    end)
    person(905, "caver", 44, 13, 18, "Draw each room before choosing an exit. If the rocks look familiar, check your first sketch.")
    person(920, "echo", 24, 16, 24, "I thought someone was calling for help. It was my own voice from three bends back!")

    require("sevii_tower")(person, gift)
end

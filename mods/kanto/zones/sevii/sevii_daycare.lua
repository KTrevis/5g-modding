local L = require("campaign.kanto_text")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local actors, s = require("characters.actors"), Q.data

local function togepi()
    if s.seviiEgg then return Q.say(L("sevii_daycare.it_was_a_togepi_egg_raise")) end
    if not s.seviiEggReserved then
        local first = G.GetPartyMember(1)
        if not first or first.isEgg == 1 or first.friendship ~= 255 then
            return Q.say(L("sevii_daycare.let_me_see_your_lead_pok"))
        end
        Q.say(L("sevii_daycare.you_treat_your_pok_mon_right"))
        s.seviiEggReserved = true
    end
    if G.PartyCount() >= 6 then return Q.say(L("sevii_daycare.your_party_is_full_ill_keep")) end
    if not G.GiveEgg(175) then return Q.say(L("sevii_daycare.i_cant_hand_it_over_just")) end
    s.seviiEgg, s.seviiEggReserved = true, nil
    Q.say(L("sevii_daycare.you_received_an_egg_from_the"))
end

local daycare = require("systems.services.daycare")

return function(person, house)
    house(850,26,daycare.desk)
    person(814,"egg-gentleman",44,16,33,togepi)
    local refresh, displayed = {}, nil
    for i,x in ipairs({18,21}) do
        refresh[i] = actors.place {zone=813,id="sevii-daycare-"..i,sprite=44,x=x,z=29,dir=1,
            when=function() return G.DaycareEggReady() == (i==2) end,talk=daycare.attendant}
    end
    Q.map(813):onIdle(function()
        local index = G.DaycareEggReady() and 2 or 1
        if displayed == index then return end
        if refresh[3-index]() ~= false and refresh[index]() ~= false then displayed=index end
    end)
end

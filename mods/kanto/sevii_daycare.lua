local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local actors, s = require("actors"), Q.data

local function togepi()
    if s.seviiEgg then return Q.say("It was a Togepi Egg. Raise it with the same care you give your other Pokémon!") end
    if not s.seviiEggReserved then
        local first = G.GetPartyMember(1)
        if not first or first.isEgg == 1 or first.friendship ~= 255 then
            return Q.say("Let me see your lead Pokémon. Travel together a little longer, then come see me again.")
        end
        Q.say("You treat your Pokémon right. I think you can be entrusted with this.")
        s.seviiEggReserved = true
    end
    if G.PartyCount() >= 6 then return Q.say("Your party is full. I'll keep this Egg for you.") end
    if not G.GiveEgg(175) then return Q.say("I can't hand it over just now. Come back in a moment.") end
    s.seviiEgg, s.seviiEggReserved = true, nil
    Q.say("You received an Egg from the gentleman! Keep it in your party and walk with it.")
end

local daycare = require("daycare")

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

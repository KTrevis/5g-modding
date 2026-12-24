local actors = require("actors")
local Q = require("mods.scenario-kit.quest")

local function visitor(zone, id, sprite, x, z, talk)
    actors.place {zone=zone, id=id, sprite=sprite, x=x, z=z, dir=1, talk=talk}
end

visitor(439, "viridian-rest", 11, 3, 15, function()
    Q.say("My partner used up every move getting here. One visit to the nurse and we can battle again!")
end)

visitor(447, "pewter-nap", 11, 3, 15, function()
    Q.say("I stayed up all night to hear Jigglypuff sing. I remember the first note. Then it was morning.")
end)
visitor(447, "pewter-club", 26, 5, 13, function()
    if Q.data.berryBulletin then
        Q.say("Show our bulletin to the editor in the west house in Cerulean. He keeps a little treat for readers.")
    elseif Q.ask("I run the Berry Club. Want a copy of our first bulletin?") == 1 then
        Q.data.berryBulletin = true
        Q.say("Berry Club, issue one! A ripe Oran Berry has a deep blue skin. Our editor lives in west Cerulean.")
    else
        Q.say("I'll keep a copy for you.")
    end
end)
visitor(447, "pewter-trade-moon", 11, 9, 12, function()
    Q.say("I caught two Clefairy. My friend has two Pikachu. Can you guess what we're about to do?")
end)
visitor(447, "pewter-trade-spark", 11, 9, 17, function()
    Q.say("I'm sending Pikachu home with my friend. I packed its favorite snack for the trip.")
end)

visitor(463, "cerulean-boxes", 11, 3, 15, function()
    Q.say("Bill spent weeks looking for one rare Pokémon. It was in the last Box he checked!")
end)
visitor(463, "cerulean-upstairs", 26, 5, 13, function()
    Q.say("The stairs lead to the communication room. My friends and I meet there to talk about trades.")
end)

visitor(547, "vermilion-types", 31, 3, 15, function()
    if Q.ask("Can you pick a good type to face an Electric Pokémon?") == 1 then
        Q.say("My pick is Ground. Even a little Diglett can shrug off a Thunder Shock!")
    else
        Q.say("Electric attacks can't touch Ground types. Try looking in Diglett's Cave.")
    end
end)

actors.place {zone=437, id="viridian-customer", sprite=30, x=4, z=6, dir=3,
    talk=function() Q.say("I came for Potions. Looks like everyone else had the same idea!") end}

actors.place {zone=501, id="lavender-battle-items", sprite=25, x=9, z=6, dir=1,
    talk=function() Q.say("I'm looking for X Attack and X Speed. You use them during a battle.") end}

actors.place {zone=501, id="lavender-revive", sprite=30, x=4, z=8, dir=3,
    talk=function() Q.say("I always pack a Revive for the trip through Rock Tunnel. It gets a fainted Pokémon back on its feet!") end}

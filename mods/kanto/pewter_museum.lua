local Q = require("mods.scenario-kit.quest")
local World = require("mods.world-kit.world")
local Economy = require("mods.shop-kit.economy")
local actors, items = require("actors"), require("items")
local state, lobby, upstairs = Q.data, Q.map(444), Q.map(445)

-- The partition at x=13 has two openings. The east entrance leads
-- directly to the research room, independently of admission.
local function closed() return not state.museumTicket end
local doors = World.line(13, 5, 2, true, closed)
actors.onEnter(444, function()
    -- A pre-ticket save may load inside the gallery or return from upstairs.
    -- Keep the exit usable even with an empty wallet.
    local p = Q.player:position()
    if p and p.x and p.x <= 13 then state.museumTicket = true end
    return doors()
end)
Q.map(443):onEnter(function() state.museumTicket = nil end)

local function admit()
    if not closed() then return Q.say("Take plenty of time to look around!") end
    if Q.ask("It's 50 for a child's ticket. Would you like to come in?") == 1 then
        local paid, reason = Economy.transaction(Economy.money, 50, function()
            state.museumTicket = true
            if doors() then return true end
            state.museumTicket = nil
            doors()
            return false
        end)
        if paid then return Q.say("That's 50. Thank you! Enjoy the exhibits!") end
        Q.say(reason == "funds" and "You don't have enough money." or "I can't open the doors. Please try again.")
    end
    Q.say("Come again!")
end
actors.place {id = "museum-tickets", zone = 444, x = 16, z = 6, sprite = 12576, dir = 2, talk = admit}
lobby:onStep(function(e)
    if closed() and e.x == 14 and (e.z == 5 or e.z == 6) then
        Q.run("museum-admission", function()
            admit()
            if closed() then Q.player:walkTo(15, e.z) end
        end)
    end
end)
for z = 5, 6 do lobby:onInteract(13, z, admit, closed) end
lobby:onInteract(17, 6, function()
    if Q.player:position().x < 17 then return admit() end
    if Q.ask("You can't sneak in the back way! Oh, well... Do you know what amber is?") == 1 then
        Q.say("There's a lab trying to bring ancient Pokémon back to life from amber.")
    else
        Q.say("Amber is fossilized tree sap.")
    end
end)

actors.place {id = "museum-amber", zone = 444, x = 22, z = 5, sprite = 12576, dir = 1,
    talk = function()
        if state.gotOldAmber then return Q.say("Shh! Get the Old Amber checked at a Pokémon Lab!") end
        Q.say("Shh! I think this amber contains Pokémon DNA! What if we could bring that Pokémon back to life?")
        Q.say("My colleagues won't listen. Will you take it to a Pokémon Lab and get it examined?")
        if not Q.player:receiveItem(items.oldAmber) then return Q.say("You don't have space for this!") end
        state.gotOldAmber = true
        Q.reward(items.oldAmber, "Old Amber", "Added to the Bag", items.keyItemJingle)
        Q.say("You received the Old Amber!")
    end}
lobby:onInteract(24, 7, function() Q.say("The amber is clear and golden!") end,
    function() return not state.gotOldAmber end)
-- The models in Black's gallery reverse the original display order.
lobby:onInteract(7, 5, function() Q.say("Kabutops once lived in prehistoric seas.") end)
lobby:onInteract(7, 9, function() Q.say("Aerodactyl once flew through prehistoric skies.") end)

local function visitor(zone, id, sprite, x, z, dir, text)
    actors.place {zone = zone, id = id, sprite = sprite, x = x, z = z, dir = dir,
        talk = function() Q.say(text) end}
end
visitor(444, "museum-admirer", 44, 9, 5, 2, "That is one magnificent fossil!")
visitor(444, "museum-researcher", 12576, 27, 8, 2, "We're proud of our two fossils. Both are very rare prehistoric Pokémon!")
-- FireRed's tutor shares the research room with the fossil scientists.
local specialists = require("move_specialists")
actors.place {zone = 444, id = "museum-tutor", sprite = 12576, x = 26, z = 5, dir = 3,
    talk = specialists.tutor("taughtSeismicToss", 69, "Seismic Toss",
        "Seismic Toss deals damage equal to the user's level.", specialists.machine(69))}

visitor(445, "museum-moon", 11, 5, 9, 0, "A Moon Stone? What's so special about it?")
visitor(445, "museum-landing", 69, 3, 5, 3, "July 20, 1969! The first moon landing! I bought a color TV to watch it!")
visitor(445, "museum-space", 12576, 10, 5, 1, "We have a space exhibit now.")
visitor(445, "museum-daughter", 9, 16, 9, 3, "I want a Pikachu! It's so cute! I asked my daddy to catch one for me!")
visitor(445, "museum-father", 64, 17, 9, 2, "Yes, a Pikachu soon, I promise!")
upstairs:onInteract(6, 8, function() Q.say("Meteorite from Mt. Moon. Could this be a Moon Stone?") end)
upstairs:onInteract(15, 8, function() Q.say("Space Shuttle Columbia") end)

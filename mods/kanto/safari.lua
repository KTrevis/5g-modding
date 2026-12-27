local World = require("mods.world-kit.world")
local Patrol = require("mods.actors.patrol")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local state, player = Q.data, Q.player
local actors, items = require("actors"), require("items")
local fieldMoves = require("field_moves")
local gate = Q.map(623)
local enterPark = World.warp {zone=680, x=79, z=100, dir=0}

local ticket = require("mods.adventure.safari_visit")(state, "safariSteps", "safariBalls")
local playing, clear, expired = ticket.active, ticket.clear, ticket.expired

-- A failed return leaves the ticket intact. Both the keeper and the
-- turnstile can retry it without billing for another visit.
local function leave()
    if Q.ask("You still have " .. state.safariSteps .. " steps. End your safari now?") ~= 1 then
        if not enterPark() then
            Q.say("The gate is stuck. Your ticket is still valid. Talk to me to try again.")
        end
        return
    end
    clear()
    Q.say("I'll take the spare Safari Balls. Enjoy your finds!")
    player:walkTo(6, 7)
end

local function admit()
    if playing() then return leave() end
    local balance = G.Money() or 0
    if Q.ask("A safari costs 500. You get 30 Safari Balls and 500 steps. Ready?") ~= 1 then
        Q.say("Come back whenever you're ready.")
    elseif balance < 500 then
        Q.say("You'll need 500 for a ticket. I'll save you a place!")
    else
        -- No movement is charged for the trip through the gate.
        Q.say("Here are 30 Safari Balls! Head east, then north and west to reach the Secret House.")
        if ticket.admit(500, 500, 30, enterPark) then return end
        Q.say("The gate is stuck. Please try again.")
    end
    player:walkTo(6, 7)
end

actors.place {zone = 623, id = "safari-keeper", sprite = 72, x = 5, z = 5, dir = 3, talk = admit}
actors.onEnter(623, function() return World.block(6, 4, true) end)
gate:onInteract(6, 4, admit)
gate:onStep(function(e)
    if e.x == 6 and e.z == 5 and e.dir == 0 then Q.run("safari-ticket", admit) end
end)
gate:onEnter(function()
    if playing() then Q.run("safari-exit", leave) else clear() end
end)

local returnToGate = World.warp {
    zone=623, x=6, z=7, dir=1, retry=require("scene_retry")(30), accepted=clear,
}

local function finish(message)
    Q.say("Ding-dong! " .. message .. " Your safari is over.")
    returnToGate()
    if expired() then Q.say("The gate is stuck. Take a step to try again.") end
end

local grass = require("safari_grass")

local function tallGrass(zone, e)
    local spans = grass[zone][e.z]
    if spans then
        for i = 1, #spans, 2 do
            if e.x >= spans[i] and e.x <= spans[i+1] then return true end
        end
    end
    return false
end

local slots = {
    [680] = {{32,22},{111,25},{48,22},{102,24},{33,31},{102,25},{30,31},{47,30},{123,23},{113,23}},
    [681] = {{32,24},{84,26},{46,22},{102,25},{33,33},{102,23},{29,24},{47,25},{115,25},{123,28}},
    [682] = {{32,22},{111,26},{46,23},{102,25},{33,30},{102,27},{30,30},{49,32},{113,26},{128,28}},
    [683] = {{32,25},{84,26},{48,23},{102,24},{33,33},{102,26},{29,25},{49,31},{128,26},{115,28}},
}

local battle = require("safari_battle")
local function afterBattle()
    if state.safariBalls == 0 then finish("That was your last Safari Ball.") end
end

local rollEncounter = require("mods.adventure.encounters")
local searches = require("mods.adventure.searches")
local limits = {20,40,55,65,75,85,90,95,99,100}
local function encounter(zone)
    battle(rollEncounter(slots[zone], limits))
    afterBattle()
end
for zone = 680, 683 do
    searches.list(zone, "grass", slots[zone], limits)
    Q.map(zone):onEnter(searches.publish)
    Q.map(zone):onIdle(function()
        if not playing() or Q.active() then return end
        local species, level, traits = searches.take(zone)
        if not species then return end
        Q.run("safari-wild", function()
            battle(species, level, nil, traits)
            afterBattle()
        end)
    end)
end

Mod.On("encounter.wild", function(e)
    if not slots[e.zone] then return end
    if searches.active() then return true end
    -- Rustling grass keeps its own table but plays by the Safari's rules.
    -- Refusing the native battle also clears the spot.
    if e.method == G.ENCOUNTER_SHAKING and playing() and not Q.active() and (e.species or 0) ~= 0 then
        local species, level = e.species, e.level
        Q.run("safari-wild", function()
            battle(species, level)
            afterBattle()
        end)
        return true
    end
    -- Grass rolls are scripted. Only the Bag's fishing event may own a
    -- native encounter, and it must use the current visit's Safari Balls.
    if e.method ~= G.ENCOUNTER_FISHING or not playing() or Q.active()
        or not e.species or e.species == 0 then return true end
    return not battle(e.species, e.level, afterBattle)
end)
local function retryExit()
    if expired() then Q.run("safari-return", returnToGate) end
end
for zone = 680, 688 do
    local map = Q.map(zone)
    map:onEnter(retryExit)
    map:onStep(function(e)
        if not playing() then return retryExit() end
        if zone > 683 or Q.active() then return end
        if not ticket.step() then
            Q.run("safari-time", function() finish("Time's up!") end)
        elseif tallGrass(zone, e) and not searches.active() and math.random(256) <= 30 then
            Q.run("safari-wild", function() encounter(zone) end)
        end
    end)
end

local groundItem = require("pickup")
local function showPickup(item, label)
    Q.reward(item, label, "Found on the ground")
    Q.say("You found " .. label .. "!")
end
local function pickup(zone, x, z, flag, id, label)
    groundItem(zone, flag, x, z, id, label, {found = showPickup, when = zone ~= 622 and playing or nil})
end

pickup(680, 79, 86, "safariNugget", items.nugget, "Nugget")
pickup(681, 125, 78, "safariFullRestore", 23, "Full Restore")
pickup(681, 106, 74, "safariEastPotion", 24, "Max Potion")
pickup(681, 122, 84, "safariCarbos", 48, "Carbos")
pickup(681, 117, 70, "safariTM37", items.tm37, "TM37 Egg Bomb")
pickup(682, 80, 36, "safariProtein", 46, "Protein")
pickup(682, 69, 51, "safariTM40", items.tm40, "TM40 Skull Bash")
pickup(683, 40, 84, "safariWestPotion", 24, "Max Potion")
pickup(683, 29, 74, "safariTM32", items.tm32, "TM32 Double Team")
pickup(683, 52, 85, "safariMaxRevive", 29, "Max Revive")
pickup(683, 46, 73, "gotGoldTeeth", items.goldTeeth, "Gold Teeth")

for index, hint in ipairs({
    "Take the eastern trail. The bridge to the north lies beyond it.",
    "Bait keeps Pokémon nearby but makes them harder to catch. Rocks do the opposite!",
    "The western trail leads south. The Secret House is across the clearing.",
    "The Warden lost his teeth just east of the Secret House. Look for something shiny!",
}) do
    actors.place {zone = 683 + index, id = "safari-guide-" .. index, sprite = 15,
        x = 8, z = 7, dir = index % 2 == 0 and 2 or 1, talk = function()
            Q.say(hint)
            if playing() then Q.say(state.safariSteps .. " steps and " .. state.safariBalls .. " Safari Balls left.") end
        end}
end

local function machine(id, flag, number, name)
    if not player:receiveItem(id) then return Q.say("Make room in your Bag. I'll hold on to it.") end
    state[flag] = true
    Q.reward(id, number, name, items.keyItemJingle)
    Q.say("You received " .. number .. " " .. name .. "!")
end

actors.place {zone = 688, id = "safari-host", when = playing, sprite = 69, x = 8, z = 7, dir = 1,
    talk = function()
        if state.gotHM03 then return Q.say("With HM03 and the Soul Badge, a Pokémon that can learn Surf can carry you across water.") end
        Q.say("You found the Secret House! You've earned a prize. Keep it in your Bag and win the Soul Badge to cross water with a Pokémon that can learn Surf.")
        machine(items.hm03, "gotHM03", "HM03", "Surf")
    end}

actors.place {zone = 622, id = "warden", sprite = 69, x = 6, z = 7, dir = 1,
    talk = function()
        if state.gotHM04 then return Q.say("The Rainbow Badge lets your Pokémon use Strength to push boulders.") end
        if not state.gaveGoldTeeth then
            if not player:hasItem(items.goldTeeth) then
                return Q.say("Mmph... fhafari... teef! The Warden points at his mouth, then at the park.")
            end
            if Q.ask("Give the Gold Teeth to the Warden?") ~= 1 then return end
            if not player:handOverItem(items.goldTeeth) then return end
            state.gaveGoldTeeth = true
            Q.say("Ah, my teeth! I can talk again. I dropped them while checking the western trail.")
        end
        Q.say("Take this as a thank-you. Strength lets your Pokémon push boulders once you have the Rainbow Badge.")
        machine(items.hm04, "gotHM04", "HM04", "Strength")
    end}

-- The cabinet and planter enclose the candy on three sides. Push north
-- from the south wall to open the remaining side of the alcove.
pickup(622, 2, 8, "wardenCandy", 50, "Rare Candy")
actors.place {zone = 622, id = "warden-rock", sprite = 206, x = 3, z = 8, dir = 1,
    talk = function(actor)
        local p, rock = player:position(), actor:Inspect()
        if not p or not rock or rock.z ~= 8 or p.x ~= 3 or p.z ~= 9 then return Q.say("There's no room to push it that way.") end
        if fieldMoves.strength("Use Strength to push the boulder?", "A Pokémon could push this boulder with Strength.",
            "You need the Rainbow Badge to use Strength here.", "You'll need HM04 and a Pokémon that can learn Strength.") then
            Q.walk(actor, {Patrol.Move.up(1)}, 120)
        end
    end}

actors.place {zone = 623, id = "safari-instructor", x = 7, z = 6, sprite = 24, dir = 2,
    talk = function()
        if Q.ask("Is this your first visit to the Safari Zone?") ~= 1 then
            return Q.say("A regular, eh? Good luck out there!")
        end
        Q.say("For ¥500 you get 30 Safari Balls and 500 steps. The game ends when either runs out.")
        Q.say("Throw a Safari Ball to catch a Pokémon. Bait keeps it nearby. A rock makes it easier to catch, but it might run!")
    end}

local function guest(zone, id, x, z, sprite, text, dir)
    actors.place {zone = zone, id = "safari-" .. id, x = x, z = z, sprite = sprite, dir = dir or 1,
        talk = function() Q.say(text) end}
end
guest(684, "sara", 5, 6, 26, "Sara: Have you seen Erik? We agreed to meet at the zoo. I thought he meant in here!", 3)
guest(684, "gifts", 12, 4, 11, "I'm catching Pokémon to take home as gifts!")
guest(685, "count", 5, 6, 24, "How many did you catch? I'm worn out!", 2)
guest(685, "chansey", 12, 4, 19, "I caught a Chansey! That made the whole trip worthwhile.", 2)
guest(686, "collector", 5, 6, 11, "You can keep anything you find here. Watch your step count if you go after every item!", 3)
guest(686, "eevee", 12, 4, 44, "My Eevee evolved into Flareon. My friend's turned into Vaporeon. How did that happen?", 2)
guest(687, "bait", 5, 6, 63, "I throw bait if a Pokémon looks ready to bolt. A rock might scare it off.", 2)
guest(687, "hiker", 12, 4, 28, "I walked all that way and didn't meet the Pokémon I wanted. Time for another try!")

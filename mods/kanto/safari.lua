local Q, G = Mod.Quest(), Mod.Game
local state, player = Q.data, Q.player
local actors, items = require("actors"), require("items")
local fieldMoves = require("field_moves")
local gate = Q.map(623)

local function playing()
    return (state.safariSteps or 0) > 0 and (state.safariBalls or 0) > 0
end

local function clear()
    state.safariSteps, state.safariBalls = 0, 0
end

-- A failed return leaves the ticket intact. Both the keeper and the
-- turnstile can retry it without billing for another visit.
local function leave()
    if Q.ask("You still have " .. state.safariSteps .. " steps. End your safari now?") ~= 1 then
        if not G.Warp(680, 79, 100, 0) then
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
        if G.MoneySet(balance - 500) == 0 and G.Money() == balance - 500 and G.Warp(680, 79, 100, 0) then
            state.safariSteps, state.safariBalls = 500, 30
            return
        end
        G.MoneySet(balance)
        Q.say("The gate is stuck. Please try again.")
    end
    player:walkTo(6, 7)
end

actors.place {zone = 623, id = "safari-keeper", sprite = 72, x = 5, z = 5, dir = 3, talk = admit}
actors.onEnter(623, function() return G.SetTileBlocked(6, 4, true) end)
gate:onInteract(6, 4, admit)
gate:onStep(function(e)
    if e.x == 6 and e.z == 5 and e.dir == 0 then Q.run("safari-ticket", admit) end
end)
gate:onEnter(function()
    if playing() then Q.run("safari-exit", leave) else clear() end
end)

-- When exactly one counter is exhausted, the return is still pending.
-- Keep it across saves. Retry on movement or entry if the field stays busy.
local function expired()
    return not playing() and ((state.safariSteps or 0) > 0 or (state.safariBalls or 0) > 0)
end

local retry = require("scene_retry")(30)
local function returnToGate()
    if retry(G.Warp, 623, 6, 7, 1) then clear() end
end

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

local names = {
    [29] = "Nidoran F", [30] = "Nidorina", [32] = "Nidoran M", [33] = "Nidorino",
    [46] = "Paras", [47] = "Parasect", [48] = "Venonat", [49] = "Venomoth",
    [84] = "Doduo", [102] = "Exeggcute", [111] = "Rhyhorn", [113] = "Chansey",
    [115] = "Kangaskhan", [123] = "Scyther", [128] = "Tauros",
}
local slots = {
    [680] = {{32,22},{111,25},{48,22},{102,24},{33,31},{102,25},{30,31},{47,30},{123,23},{113,23}},
    [681] = {{32,24},{84,26},{46,22},{102,25},{33,33},{102,23},{29,24},{47,25},{115,25},{123,28}},
    [682] = {{32,22},{111,26},{46,23},{102,25},{33,30},{102,27},{30,30},{49,32},{113,26},{128,28}},
    [683] = {{32,25},{84,26},{48,23},{102,24},{33,33},{102,26},{29,25},{49,31},{128,26},{115,28}},
}

local function encounter(zone)
    local roll, index = math.random(100), 1
    for i, limit in ipairs({20,40,55,65,75,85,90,95,99,100}) do
        if roll <= limit then index = i break end
    end
    local species, level = table.unpack(slots[zone][index])
    local name = names[species]
    local p = player:position()
    local wild
    if p then
        for _, offset in ipairs({{0,-1,1},{1,0,2},{-1,0,3},{0,1,0}}) do
            local x, z = p.x + offset[1], p.z + offset[2]
            if tallGrass(zone, {x = x, z = z}) then
                wild = G.SpawnNPC {id = "safari-wild", zone = zone, sprite = 4097 + species,
                    x = x, z = z, dir = offset[3]}
                if wild then break end
            end
        end
    end
    Q.say("A wild " .. name .. " appeared!")
    local chance, escape = index >= 9 and 10 or 35, 25
    while state.safariBalls > 0 do
        local choice = Q.choose(name .. " Lv. " .. level .. "   Balls: " .. state.safariBalls ..
            "   Steps: " .. state.safariSteps, {"Safari Ball", "Bait", "Rock", "Run"})
        if choice == 1 then
            state.safariBalls = state.safariBalls - 1
            if math.random(100) <= chance then
                local destination = G.GivePokemon(species, level)
                if destination then
                    Q.reward({species = species}, "Caught " .. name .. "!",
                        destination == "box" and "Sent to your PC" or "Joined your team")
                    Q.say(name .. (destination == "box" and " went to your PC!" or " joined your team!"))
                else
                    Q.say("Your team and PC have no room. You released " .. name .. ".")
                end
                break
            end
            Q.say(name .. " broke free!")
        elseif choice == 2 then
            chance, escape = math.max(5, chance // 2), 10
            Q.say(name .. " stopped to eat.")
        elseif choice == 3 then
            chance, escape = math.min(85, chance * 2), 50
            Q.say(name .. " is angry!")
        else
            break
        end
        if state.safariBalls == 0 then break end
        if math.random(100) <= escape then Q.say(name .. " fled!") break end
    end
    if wild then wild:Despawn() end
    if state.safariBalls == 0 then finish("That was your last Safari Ball.") end
end

Mod.On("encounter.wild", function(e)
    if slots[e.zone] then return true end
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
        state.safariSteps = state.safariSteps - 1
        if state.safariSteps == 0 then
            Q.run("safari-time", function() finish("Time's up!") end)
        elseif tallGrass(zone, e) and math.random(256) <= 30 then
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
        x = 8, z = 7, dir = 1, talk = function()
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
        if state.gotHM03 then return Q.say("With the Soul Badge, a Pokémon that knows Surf can carry you across water.") end
        Q.say("You found the Secret House! You've earned a prize. Teach Surf to a Pokémon and win the Soul Badge to cross water.")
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
            "You need the Rainbow Badge to use Strength here.", "Teach Strength to a Pokémon and bring it here.") then
            Q.walk(actor, {G.Move.up(1)}, 120)
        end
    end}

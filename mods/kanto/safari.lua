local Q, G = Mod.Quest(), Mod.Game
local state, player = Q.data, Q.player
local actors, items = require("actors"), require("items")
local gate = Q.map(623)

local function playing()
    return (state.safariSteps or 0) > 0 and (state.safariBalls or 0) > 0
end

local function clear()
    state.safariSteps, state.safariBalls = 0, 0
end

local function admit()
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
    if e.x == 6 and e.z == 5 and not playing() and e.dir == 0 then Q.run("safari-ticket", admit) end
end)
gate:onEnter(function()
    if playing() then
        Q.run("safari-exit", function()
            if Q.ask("You still have " .. state.safariSteps .. " steps. End your safari now?") ~= 1
                and G.Warp(680, 79, 100, 0) then return end
            clear()
            Q.say("I'll take the spare Safari Balls. Enjoy your finds!")
            player:walkTo(6, 7)
        end)
    end
end)

local function finish(message)
    clear()
    Q.say("Ding-dong! " .. message .. " Your safari is over.")
    G.Warp(623, 6, 7, 1)
end

-- Grass spans from maps/plans/safari-*.json, in world coordinates.
-- Each row contains pairs of inclusive X bounds, starting at its Z offset.
local grass = {
    [680] = {
        [78] = {68, 71, 85, 89},
        [79] = {66, 73, 82, 91},
        [80] = {65, 73, 81, 92},
        [81] = {65, 73, 80, 92},
        [82] = {65, 72, 80, 91},
        [83] = {66, 70, 81, 84, 88, 90},
        [84] = {66, 68, 71, 71},
        [85] = {67, 67, 70, 71},
        [86] = {70, 71},
        [87] = {69, 71},
        [88] = {69, 71, 88, 89},
        [89] = {70, 71, 88, 91},
        [90] = {89, 93},
        [91] = {89, 95},
        [92] = {89, 95},
        [93] = {90, 93},
        [94] = {68, 75, 89, 95},
        [95] = {67, 76, 89, 94},
        [96] = {67, 76, 88, 92},
        [97] = {68, 75, 88, 91},
        [98] = {68, 78, 87, 90},
        [99] = {70, 76, 86, 89},
    },
    [681] = {
        [66] = {114, 129, 133, 137},
        [67] = {114, 127, 132, 138},
        [68] = {116, 124, 131, 138},
        [69] = {129, 138},
        [70] = {129, 138},
        [71] = {130, 132, 138, 138},
        [72] = {129, 132, 138, 138},
        [73] = {109, 109, 114, 114, 130, 131},
        [74] = {108, 109, 114, 115},
        [75] = {107, 109, 111, 112, 114, 116},
        [76] = {106, 106, 110, 113},
        [77] = {106, 106, 109, 114},
        [78] = {106, 106, 109, 114, 119, 125},
        [79] = {106, 106, 110, 113, 119, 125},
        [80] = {107, 109, 111, 112, 114, 116},
        [81] = {114, 115},
        [82] = {114, 114},
        [84] = {134, 136},
        [85] = {134, 137},
        [86] = {127, 137},
        [87] = {127, 137},
        [88] = {123, 135},
    },
    [682] = {
        [34] = {79, 83},
        [35] = {53, 54, 57, 58, 78, 83},
        [36] = {52, 59, 76, 82},
        [37] = {52, 59, 76, 81},
        [38] = {53, 58, 76, 81},
        [39] = {53, 58, 77, 81},
        [40] = {52, 58, 77, 82},
        [41] = {54, 58, 63, 65, 78, 83},
        [42] = {54, 54, 57, 58, 63, 65, 79, 84},
        [43] = {63, 66, 82, 84},
        [44] = {63, 66},
        [45] = {63, 65},
        [46] = {61, 66},
        [47] = {59, 65},
        [48] = {59, 64},
        [49] = {60, 61},
        [52] = {60, 63},
        [53] = {58, 64},
        [54] = {57, 64, 71, 75},
        [55] = {57, 58, 63, 64, 71, 75},
        [56] = {57, 58, 63, 64, 71, 75},
        [57] = {57, 58, 63, 63, 69, 75},
        [58] = {58, 58, 70, 75},
        [59] = {58, 58, 70, 77},
        [60] = {72, 78},
        [61] = {72, 78},
    },
    [683] = {
        [86] = {28, 29},
        [87] = {27, 29},
        [88] = {27, 29},
        [89] = {27, 46},
        [90] = {29, 46},
        [91] = {30, 44},
    },
}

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
for zone = 680, 683 do
    local map = Q.map(zone)
    map:onStep(function(e)
        if not playing() or Q.active() then return end
        state.safariSteps = state.safariSteps - 1
        if state.safariSteps == 0 then
            Q.run("safari-time", function() finish("Time's up!") end)
        elseif tallGrass(zone, e) and math.random(256) <= 30 then
            Q.run("safari-wild", function() encounter(zone) end)
        end
    end)
end

local function pickup(zone, x, z, flag, id, label)
    actors.place {zone = zone, id = flag, sprite = 110, x = x, z = z, dir = 1,
        when = function() return not state[flag] end,
        talk = function(actor)
            if not player:receiveItem(id) then return Q.say("Your Bag is full.") end
            state[flag] = true
            actor:Despawn()
            Q.reward(id, label, "Found on the ground")
            Q.say("You found " .. label .. "!")
        end}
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

actors.place {zone = 688, id = "safari-host", sprite = 69, x = 8, z = 7, dir = 1,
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
        if not player:hasItem(items.hm04) then return Q.say("A Pokémon could push this boulder with Strength.") end
        if G.BadgeHas(3) ~= 1 then return Q.say("You need the Rainbow Badge to use Strength here.") end
        local knows = false
        for _, mon in ipairs(G.GetParty()) do
            if mon.isEgg == 0 then
                for slot = 1, 4 do
                    if mon["move" .. slot] == 70 then knows = true end
                end
            end
        end
        if not knows then return Q.say("Teach Strength to a Pokémon and bring it here.") end
        local p, rock = player:position(), actor:Inspect()
        if not p or not rock or rock.z ~= 8 or p.x ~= 3 or p.z ~= 9 then return Q.say("There's no room to push it that way.") end
        if Q.ask("Use Strength to push the boulder?") ~= 1 then return end
        if not actor:Play(G.Move.sequence({G.Move.up(1)})) then return end
        for _ = 1, 120 do
            local info = actor:Inspect()
            if not info or info.state ~= "playing" then return end
            G.HoldDirections()
            coroutine.yield()
        end
    end}

local Q, G = Mod.Quest(), Mod.Game
local state, actors, fight = Q.data, require("actors"), require("pewter_npcs")
local north, south = Q.map(471), Q.map(515)

north:onInteract(183, 130, function()
    Q.say("Underground Path - Follow the stairs east of the gate to reach Route 6.")
end)
south:onInteract(153, 229, function()
    Q.say("Underground Path - North to Cerulean City. For Vermilion City, follow the road past the pond.")
end)

local function hiddenItem(x, z, flag, item, name)
    Q.map(701):onInteract(x, z, function()
        if not Q.player:receiveItem(item) then
            Q.say("There's no room in your Bag for the " .. name .. ".")
            return
        end
        state[flag] = true
        Q.say("Something was tucked between the tiles! You found " .. (item == 61 and "an " or "a ") .. name .. "!")
        Q.reward(item, name, "Underground Path")
    end, function() return not state[flag] end)
end
hiddenItem(14, 5, "tunnelFullRestore", 23, "Full Restore")
hiddenItem(16, 48, "tunnelXSpecial", 61, "X Special")

-- The north and east checkpoints are outdoor exits. The other two have
-- gatehouses. Block every lane, including approaches from the sides.
local drinks = {{30, "Fresh Water"}, {31, "Soda Pop"}, {32, "Lemonade"}}
local function gate(zone, x, z, dx, dz, width, guardX, guardZ, direction, detour)
    local map = Q.map(zone)
    local function closed() return not state.gaveSaffronDrink end
    local function barriers()
        for lane = 0, width - 1 do
            if not G.SetTileBlocked(x + lane * math.abs(dz), z + lane * math.abs(dx), closed()) then
                return false
            end
        end
        return true
    end
    actors.onEnter(zone, barriers)

    local function check()
        if not closed() then
            Q.say("You're on the list. All four gates are open to you.")
            return
        end
        local bag = G.GetInventory()
        for _, drink in ipairs(drinks) do
            if bag:Count(drink[1]) > 0 then
                if not bag:Remove(drink[1]) then
                    Q.say("Hold on to that drink for now. Please try again.")
                    return
                end
                state.gaveSaffronDrink = true
                barriers()
                Q.say("Thanks for the " .. drink[2] .. "! I'll radio the other posts. You can enter Saffron City now.")
                return
            end
        end
        Q.say("The water's off in the guardhouse. Could you spare a drink? " .. detour)
    end
    if zone == 710 or zone == 712 then
        map:npc(0):visibleWhen(function() return false end)
    end
    actors.place {id = "saffron-gate-" .. zone, zone = zone, sprite = 72,
        x = guardX, z = guardZ, dir = direction, talk = check}
    for lane = 0, width - 1 do
        map:onInteract(x + lane * math.abs(dz), z + lane * math.abs(dx), check, closed)
    end
    map:onStep(function(e)
        if not closed() then return end
        local u, v = e.x + dx - x, e.z + dz - z
        if dx == 0 and v == 0 and u >= 0 and u < width
            or dz == 0 and u == 0 and v >= 0 and v < width then
            Q.run("saffron-gate", function()
                check()
                if closed() then Q.player:walkTo(e.x - dx, e.z - dz) end
            end)
        end
    end)
end
gate(471, 175, 130, 0, 1, 4, 174, 129, 3, "The tunnel to Route 6 is just east of here.")
gate(710, 7, 4, 0, -1, 1, 4, 5, 1, "The tunnel on Route 6 leads to Cerulean City.")
gate(712, 12, 6, 1, 0, 3, 7, 4, 1, "Take the tunnel on Route 7 to reach Lavender Town.")
gate(495, 188, 175, -1, 0, 3, 190, 174, 1, "The tunnel on Route 8 leads to Celadon City.")

local function label(mon)
    return (mon:Name() or "Pokémon") .. " Lv. " .. mon.level
end

-- The native daycare owns the boarder, growth and fee across saves.
local function daycare()
    local quote, reason = G.GetDaycare()
    if quote then
        if Q.ask("Your Pokémon is at Lv. " .. quote.level .. ". Pick it up for " .. quote.price .. "?") ~= 1 then
            Q.say("We'll keep training together.")
            return
        end
        local slot, why = G.WithdrawDaycare(quote.personality, quote.price)
        if slot then
            Q.say(label(G.GetPartyMember(slot)) .. " is back on your team!")
        elseif why == "full" then
            Q.say("Make room in your party first.")
        elseif why == "funds" then
            Q.say("You need a little more money. Your Pokémon can stay here.")
        else
            Q.say("Let me check the fee again. Talk to me in a moment.")
        end
        return
    end
    if reason ~= "empty" then
        Q.say("I'm unable to take another Pokémon right now.")
        return
    end
    if G.PartyCount() < 2 then
        Q.say("You need a partner for the road. Bring at least two Pokémon.")
        return
    end
    local mon, slot = Q.choosePokemon("Who should train here?", label)
    if not mon or type(slot) ~= "number" then return end
    local name, pid = mon:Name() or "your Pokémon", mon.personality
    if not pid then return end
    if Q.ask("Leave " .. name .. " here? Pick-up costs 100 plus 100 per level gained.") ~= 1 then return end
    local ok, why = G.DepositDaycare(slot, pid)
    if ok then
        Q.say("I'll look after " .. name .. ". Your walks help it grow!")
    elseif why == "last" then
        Q.say("You'll need another healthy Pokémon to travel.")
    elseif why == "egg" then
        Q.say("I can't take Eggs here.")
    else
        Q.say("I couldn't take that Pokémon. Please check your party.")
    end
end
actors.place {id = "route5-daycare", zone = 472, sprite = 69, x = 6, z = 5, dir = 1, talk = daycare}

local function trade()
    if state.tradedSpot then
        Q.say("My new partner loves the echo down those stairs. How's SPOT?")
        return
    end
    if Q.ask("My Nidoran♀ is called SPOT. Would you trade a Nidoran♂ for her?") ~= 1 then return end
    local mon = Q.choosePokemon("Choose a Nidoran♂.", label)
    if not mon then return end
    if mon.species ~= 32 then
        Q.say("I'm looking for a Nidoran♂. I'll wait here.")
        return
    end
    if not mon:Trade {wanted = 32, species = 29, trainer = "Lina", trainerId = 50700,
        female = true, nickname = "SPOT"} then
        Q.say("The trade didn't go through. Check for a held item first.")
        return
    end
    state.tradedSpot = true
    Q.say("You traded Nidoran♂ for SPOT, a Nidoran♀!")
end
actors.place {id = "route5-trade", zone = 700, sprite = 14, x = 8, z = 6, dir = 2, talk = trade}
actors.place {id = "route6-guide", zone = 702, sprite = 15, x = 8, z = 6, dir = 2, talk = function()
    Q.say("Hear that whistle? That's the harbor! Go outside and follow the road south to Vermilion City.")
end}

-- Route 6 starts at (128, 192) in matrix 281. The pair by the bend
-- only battle when spoken to. All four sight lines stay on dry land.
local function trainer(index, x, z, dir, range, sprite, class, name, party, before, after)
    local flag = "beatRoute6Trainer" .. index
    local function challenge(actor)
        if state[flag] then Q.say(after) return end
        local info = actor:Inspect()
        if not info then return end
        Q.say(before)
        if fight(south:npc(info.object), name, class, party) then
            state[flag] = true
            Q.say(after)
        end
    end
    actors.place {id = flag, zone = 515, sprite = sprite, x = x, z = z, dir = dir, talk = challenge}
    if range == 0 then return end
    south:onStep(function(e)
        if state[flag] or e.z ~= z then return end
        -- These actors are spawned by Lua, outside the native trainer table.
        local distance = (e.x - x) * (dir == 3 and 1 or -1)
        if distance < 1 or distance > range then return end
        local actor = G.GetNPC(flag)
        if actor then Q.run(flag, function() challenge(actor) end) end
    end)
end
trainer(1, 138, 233, 3, 0, 30, 50, "Finn", {{7, 20, 67, 55, 33, 44}},
    "We're comparing moves. Want to see my Squirtle in action?", "A strong shell can only take so much!")
trainer(2, 139, 233, 2, 0, 31, 49, "Mia", {{19, 16, 50, 33, 98, 44}, {25, 16, 9, 84, 98, 86}},
    "Finn counts on defense. I like to strike first!", "You read my opening move perfectly.")
trainer(3, 134, 227, 3, 4, 11, 2, "Roy", {{13, 16, 19, 40, 81}, {10, 16, 19, 33, 81}, {13, 16, 19, 40, 81}},
    "I found a whole team in this patch of grass!", "My team could use some time at the Day Care.")
trainer(4, 145, 246, 2, 3, 30, 50, "Max", {{21, 16, 51, 64, 45, 43}, {20, 16, 50, 44, 98, 39}},
    "Race you to the harbor! First, a battle!", "I can hear the ship from here.")
trainer(5, 145, 245, 2, 3, 31, 49, "Tess", {{16, 16, 51, 16, 28, 98}, {16, 16, 51, 16, 28, 98}, {16, 16, 51, 16, 28, 98}},
    "My three Pidgey fly in formation. Watch!", "We'll practice our landings next.")
trainer(6, 152, 239, 2, 3, 11, 2, "Nico", {{12, 20, 14, 93, 77, 16}},
    "Butterfree spotted you from across the pond!", "The flowers by the shore are its favorite.")

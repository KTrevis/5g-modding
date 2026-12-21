local Q, G = Mod.Quest(), Mod.Game
local state, actors = Q.data, require("actors")
local fight, items = require("pewter_npcs"), require("items")
local moves = require("field_moves")
local road, lookout = Q.map(521), Q.map(523)

local caught = require("kanto_caught")

local function aide(zone, x, flag, threshold, item, name, subtitle, tip)
    actors.place {id = flag, sprite = 73, zone = zone, x = x, z = 6, dir = 1, talk = function()
        if state[flag] then Q.say(tip) return end
        if zone == 441 and not state.clearedRoute2Door then
            Q.say("Could you clear the small tree outside with Cut first?")
            return
        end
        if Q.ask("I'm Professor Oak's aide. May I check your Pokédex? I've got a " .. name ..
            " for anyone who's caught " .. threshold .. " Kanto species.") ~= 1 then return end
        local count = caught()
        if not count then Q.say("I can't read the records. Try again in a moment.") return end
        if count < threshold then
            Q.say("You've caught " .. count .. " so far. Just " .. (threshold - count) .. " more to go!")
            return
        end
        Q.say(count .. " Kanto species! I'll send your results to the lab.")
        local alreadyOwned = Q.player:hasItem(item)
        if not alreadyOwned and not Q.player:receiveItem(item) then
            Q.say("Make some room in your Bag. I'll hold on to it for you.")
            return
        end
        state[flag] = true
        if not alreadyOwned then
            Q.say("You received the " .. name .. (flag == "gotFlash" and " for Flash!" or "!"))
            Q.reward(item, name, subtitle, items.keyItemJingle)
        end
        Q.say(tip)
    end}
end
aide(441, 4, "gotFlash", 10, 397, "TM70", "Flash",
    "Teach Flash to a Pokémon. With the Boulder Badge, you can light up Rock Tunnel.")
aide(523, 5, "gotItemfinder", 30, 471, "Dowsing MCHN", "Route 11",
    "The Dowsing MCHN helps you look for hidden items. Try the ground by the west entrance to this gate.")

-- The Route 2 map has one house and no separate gatehouse.
actors.place {id = "route2-tree", zone = 440, sprite = moves.cutTreeSprite, x = 50, z = 104, dir = 1,
    when = function() return not state.clearedRoute2Door end,
    talk = function(actor)
        Q.say("A small tree blocks the entrance.")
        if moves.cut("Use Cut on this tree?") and actor:Despawn() then
            state.clearedRoute2Door = true
            Q.say("The path is clear!")
        end
    end}

local function trader(zone, flag, wanted, offer, species, partner, nickname, owner)
    actors.place {id = flag, zone = zone, sprite = 11, x = 10, z = 6, dir = 1, talk = function()
        if state[flag] then Q.say("How's " .. nickname .. "? My " .. offer .. " has settled in!") return end
        if Q.ask("Would you trade your " .. offer .. " for my " .. partner .. ", " .. nickname .. "?") ~= 1 then return end
        local mon = Q.choosePokemon("Choose " .. offer .. ".", function(p)
            return (p:Name() or "Pokémon") .. " Lv. " .. p.level
        end)
        if not mon then return end
        if mon.species ~= wanted then Q.say("I'm still looking for " .. offer .. ".") return end
        if not mon:Trade {wanted = wanted, species = species, trainer = owner, trainerId = 50000 + zone,
            female = species == 30, nickname = nickname} then
            Q.say("The trade didn't go through. Check for a held item first.")
            return
        end
        state[flag] = true
        Q.say("You traded " .. offer .. " for " .. nickname .. ", a " .. partner .. "!")
    end}
end
trader(441, "tradedMarcel", 63, "Abra", 122, "Mr. Mime", "MARCEL", "Kai")
trader(523, "tradedTerry", 33, "Nidorino", 30, "Nidorina", "TERRY", "Sam")

lookout:onInteract(4, 2, function()
    Q.say(state.clearedRoute12Snorlax and "Through the binoculars, you see anglers walking along Route 12."
        or "Through the binoculars, you see a Snorlax fast asleep across Route 12!")
end)
lookout:onInteract(8, 2, function()
    Q.say("You look west through the binoculars. A trail of little mounds leads into Diglett's Cave!")
end)
actors.place {id = "route11-guide", zone = 522, sprite = 15, x = 4, z = 4, dir = 1, talk = function()
    Q.say("Head upstairs for the view. A researcher up there wants to meet trainers with 30 Kanto species.")
end}
actors.place {id = "diglett-south", zone = 642, sprite = 67, x = 14, z = 16, dir = 1, talk = function()
    Q.say("Diglett dug all the way to Route 2. Take the ladder and follow the tunnel northwest.")
end}
actors.place {id = "diglett-north", zone = 640, sprite = 69, x = 14, z = 16, dir = 1, talk = function()
    Q.say("The house south of here has a visitor from the lab. Bring a Pokémon that knows Cut.")
end}
road:onInteract(167, 271, function() Q.say("Route 11 - Vermilion City to the west. Route 12 to the east.") end)
road:onInteract(173, 271, function() Q.say("Diglett's Cave - Underground passage to Route 2.") end)
road:onInteract(226, 271, function()
    if not Q.player:receiveItem(78) then Q.say("Your Bag is full.") return end
    state.route11Rope = true
    Q.say("You found an Escape Rope buried near the gate!")
    Q.reward(78, "Escape Rope", "Route 11")
end, function() return not state.route11Rope end)

-- Road coordinates are local to the map plan. Its origin in the matrix is (160, 256).
local function trainer(index, x, z, dir, range, sprite, class, name, party, before, after)
    x, z = 160 + x, 256 + z
    local flag = "beatRoute11Trainer" .. index
    local function challenge(actor)
        if state[flag] then Q.say(after) return end
        local info = actor:Inspect()
        if not info then return end
        Q.say(before)
        if fight(road:npc(info.object), name, class, party) then
            state[flag] = true
            Q.say(after)
        end
    end
    actors.place {id = flag, zone = 521, sprite = sprite, x = x, z = z, dir = dir, talk = challenge}
    road:onStep(function(e)
        if state[flag] or e.z ~= z then return end
        local distance = (e.x - x) * (dir == 3 and 1 or -1)
        if distance < 1 or distance > range then return end
        local actor = G.GetNPC(flag)
        if actor then Q.run(flag, function() challenge(actor) end) end
    end)
end
trainer(1, 26, 11, 3, 3, 44, 76, "Hal", {{60,18,11,55,95}, {116,18,33,145,108}},
    "Heads, I lead with Poliwag. Tails, Horsea!", "That coin always lands on heads.")
trainer(2, 39, 12, 2, 2, 44, 76, "Len", {{69,18,34,22,35}, {43,18,34,71,77}},
    "I picked my team on a walk through the grass.", "Next time I'll try fishing.")
trainer(3, 32, 16, 3, 3, 11, 2, "Bo", {{23,21,22,44,40,35}},
    "Watch where you step! That's my Ekans!", "It likes the warm stones.")
trainer(4, 40, 18, 3, 3, 67, 44, "Gus", {{81,21,42,84,48,33}},
    "My compass spins whenever I send this one out!", "I should stick to the signs.")
trainer(5, 26, 20, 3, 4, 11, 2, "Tim", {{27,19,8,10,28}, {41,19,39,44,48}},
    "I've been training underground!", "Zubat misses the dark.")
trainer(6, 48, 10, 3, 3, 44, 76, "Oli", {{100,18,43,84,33}, {81,18,42,84,48}},
    "I bet you'll get a shock out of this!", "I think my hair is standing up.")
trainer(7, 58, 11, 2, 3, 44, 76, "Vic", {{58,18,22,52,44}, {37,18,18,52,98}},
    "Two fire types on a sunny day. I like my odds!", "Time for a cool drink.")
trainer(8, 55, 16, 2, 4, 11, 2, "Kit", {{19,17,50,98,33}, {19,17,50,98,44}, {20,17,50,44,98}},
    "Three sets of teeth! Count them!", "My shoelaces never last long.")
trainer(9, 48, 23, 3, 3, 67, 44, "Dex", {{81,18,42,84,33}, {81,18,42,84,48}, {82,18,42,84,49}},
    "I built a whole circuit out here!", "One loose connection and it all falls apart.")
trainer(10, 59, 25, 2, 4, 11, 2, "Jay", {{32,18,38,64,24}, {33,18,38,40,24}},
    "My two partners sharpen their horns on that fence!", "Look closely. You can see the scratches!")

-- Both pickups sit along the eastern path, clear of the gaps in the ledges.
local function pickup(flag, z, item, name)
    actors.place {id = flag, zone = 440, sprite = 110, x = 55, z = z,
        when = function() return not state[flag] end,
        talk = function(actor)
            if not Q.player:receiveItem(item) then Q.say("Your Bag is full.") return end
            state[flag] = true
            actor:Despawn()
            Q.say("You found " .. name .. "!")
        end}
end
pickup("route2HpUp", 116, 45, "an HP Up")
pickup("route2MoonStone", 128, 81, "a Moon Stone")

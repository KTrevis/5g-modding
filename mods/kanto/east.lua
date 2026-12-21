local Q, G = Mod.Quest(), Mod.Game
local state, actors = Q.data, require("actors")
local moves = require("field_moves")
local fight, items = require("pewter_npcs"), require("items")
local road, river = Q.map(514), Q.map(509)

-- The fence funnels both approaches onto a single tile east of Cerulean.
actors.place {zone = 514, id = "route9Tree", x = 195, z = 81, sprite = moves.cutTreeSprite, dir = 1,
    when = function() return not state.cutRoute9 end,
    talk = function(actor)
        if moves.cut() and actor:Despawn() then state.cutRoute9 = true end
    end}

road:onInteract(222, 80, function()
    Q.say("Route 9 - Cerulean City to the west. Follow the high path east to the river.")
end)
river:onInteract(272, 94, function()
    Q.say("Rock Tunnel - North entrance. Teach Flash to light the way, or follow the walls in the dark.")
end)
river:onInteract(269, 145, function()
    Q.say("Rock Tunnel - South entrance. Both trails lead down to Lavender Town.")
end)

local function treasure(map, flag, x, z, item, name, visible)
    local function available() return not state[flag] end
    local function collect(actor)
        if not Q.player:receiveItem(item) then Q.say("Your Bag is full.") return end
        state[flag] = true
        if visible then actor:Despawn() end
        Q.say("You found " .. name .. "!")
        Q.reward(item, name, map == road and "Route 9" or "Route 10")
    end
    if visible then
        actors.place {zone = 514, id = flag, sprite = 110, x = x, z = z, dir = 1, when = available, talk = collect}
    else
        map:onInteract(x, z, collect, available)
    end
end
treasure(road, "route9Teleport", 206, 90, items.tm30, "TM30 Teleport", true)
treasure(road, "route9Ether", 215, 78, 38, "an Ether")
treasure(river, "route10SuperPotion", 269, 94, 26, "a Super Potion")
treasure(river, "route10MaxEther", 266, 147, 39, "a Max Ether")

-- Positions here are local to the two plans in matrix 281. Stop each
-- sight line before the next ledge, fence, building or other trainer.
local vectors = {[0] = {0,-1}, {0,1}, {-1,0}, {1,0}}
local function trainer(route, index, kind, name, x, z, dir, range, party, before, after)
    local zone = route == 9 and 514 or 509
    local map = Q.map(zone)
    x, z = x + (route == 9 and 192 or 256), z + 64
    local flag = "beatRoute" .. route .. "Trainer" .. index
    local function challenge(actor)
        if state[flag] then Q.say(after) return end
        local info = actor:Inspect()
        if not info then return end
        Q.say(before)
        if fight(map:npc(info.object), name, kind[2], party) then
            state[flag] = true
            Q.say(after)
        end
    end
    actors.place {zone = zone, id = flag, sprite = kind[1], x = x, z = z, dir = dir, talk = challenge}
    local dx, dz = vectors[dir][1], vectors[dir][2]
    map:onStep(function(e)
        if state[flag] or Q.active() then return end
        local distance = (e.x - x) * dx + (e.z - z) * dz
        if distance < 1 or distance > range or x + dx * distance ~= e.x or z + dz * distance ~= e.z then return end
        local actor = G.GetNPC(flag)
        if actor then Q.run(flag, function() challenge(actor) end) end
    end)
end

local girl, boy, hiker, bug, scientist = {31,49}, {30,50}, {64,74}, {11,2}, {73,52}
local oddish, bellsprout = {43,18,34,71,77,78}, {69,18,34,22,35,79}
local rock, snake = {74,21,69,88,111,205}, {95,21,69,88,99,20}
local geodude, machop = {74,20,69,88,111,205}, {66,20,62,67,116,2}
local bee = {15,19,68,31,116,41}

trainer(9, 1, girl, "Ivy", 15,18, 2,3, {oddish,bellsprout,oddish,bellsprout},
    "My team grows in pairs. Can you spot the pattern?", "Next time I'll mix up the order!")
trainer(9, 2, boy, "Ashby", 22,23, 0,1, {{58,21,22,52,44,46},{4,21,66,52,108,10}},
    "These two kept our camp warm all night.", "There's a ball below the ledge to the west. Did you see it?")
trainer(9, 3, boy, "Dale", 24,26, 3,2, {{19,19,50,98,44,39},{50,19,8,189,10,45},{23,19,22,40,44,35},{27,19,8,10,28,129}},
    "Four sets of tracks and only one pair of boots. Guess who's with me!", "Diglett's trail is the easy one.")
trainer(9, 4, girl, "Cleo", 27,16, 3,2, {{52,23,53,44,6,103}},
    "Meowth keeps digging around the ledges. Look what it found!", "Try searching the west end of the ledge.")
trainer(9, 5, hiker, "Flint", 35,20, 3,1, {machop,{95,20,69,88,99,20}},
    "Steady feet! Show me your stance.", "Take the path above the ledges to reach the river.")
trainer(9, 6, hiker, "Bert", 39,23, 0,1, {geodude,machop,geodude},
    "I brought two rocks and a friend to lift them!", "My turn to carry the packs.")
trainer(9, 7, bug, "Wes", 44,17, 3,1, {bee,bee},
    "Hear that hum? Both of them are ready!", "They sound louder when they fly together.")
trainer(9, 8, hiker, "Doug", 55,16, 0,2, {rock,snake},
    "I train on the steepest part of the trail.", "Keep east along the top. The river is just ahead.")
trainer(9, 9, bug, "Pip", 58,10, 1,2, {{10,20,19,33,81},{13,20,19,40,81},{48,20,14,93,77,50}},
    "One of my bugs can see in the dark. Can you tell which?", "Venonat spots every little light in the tunnel.")

trainer(10, 1, scientist, "Watts", 27,54, 2,4, {{111,30,31,30,39,23},{108,30,20,122,35,23}},
    "My meter just spiked! Let's test your team's power.", "Even here, I can hear the generators.")
trainer(10, 2, hiker, "Glen", 9,82, 0,2, {rock,snake},
    "How about one last climb before town?", "I can see the tower from this ridge.")
trainer(10, 3, scientist, "Reed", 2,86, 0,4, {{104,20,69,125,29,39},{79,20,12,55,93,45}},
    "I've timed every echo on this slope. Want to make one?", "Even Slowpoke heard that!")
trainer(10, 4, girl, "Luz", 14,20, 2,3, {{25,20,9,84,86,98},{35,20,56,1,47,3}},
    "Pikachu lights the path. Clefairy sets the pace.", "Need a rest? The Pokémon Center is just south of here.")
trainer(10, 5, hiker, "Gran", 14,36, 0,2, {{95,19,69,88,99,20},{75,19,69,88,205,111}},
    "Let's see how you handle a rockslide!", "Flash helps in the tunnel. Ask the aide on Route 2.")
trainer(10, 6, girl, "Wren", 10,91, 3,2, {{16,21,51,16,98,28},{17,21,51,16,98,28}},
    "My birds always race me to Lavender Town!", "Follow their shadows south. You're almost there.")

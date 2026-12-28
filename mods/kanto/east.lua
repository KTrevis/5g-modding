local Trainer = require("trainer")
local Q = require("mods.scenario-kit.quest")
local state, actors = Q.data, require("actors")
local moves = require("field_moves")
local items = require("items")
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
    Q.say("Rock Tunnel - North entrance. Bring Flash to light the way, or follow the walls in the dark.")
end)
river:onInteract(269, 145, function()
    Q.say("Rock Tunnel - South entrance. Both trails lead down to Lavender Town.")
end)

local groundItem = require("pickup")
local function treasure(map, flag, x, z, item, name, visible)
    groundItem(map == road and 514 or 509, flag, x, z, item, name, {
        hidden = not visible, location = map == road and "Route 9" or "Route 10",
    })
end
treasure(road, "route9Teleport", 206, 90, items.tm30, "TM30 Teleport", true)
treasure(road, "route9Ether", 215, 78, 38, "an Ether")
treasure(river, "route10SuperPotion", 269, 94, 26, "a Super Potion")
treasure(river, "route10MaxEther", 266, 147, 39, "a Max Ether")

-- Positions here are local to the two plans in matrix 281. Stop each
-- sight line before the next ledge, fence, building or other trainer.
local function trainer(route, index, kind, name, x, z, dir, range, party, before, after)
    local zone = route == 9 and 514 or 509
    x, z = x + (route == 9 and 192 or 256), z + 64
    Trainer.place {zone = zone, id = "beatRoute" .. route .. "Trainer" .. index,
        x = x, z = z, dir = dir, sight = range, sprite = kind[1],
        name = name, class = kind[2], party = party,
        before = before, after = after}
end

local girl, boy, hiker, bug, scientist = {31,49}, {30,50}, {64,74}, {11,2}, {73,52}

trainer(9, 1, girl, "Ivy", 15,18, 2,3, {{43,18,34,230,77,78,79}, {69,18,34,74,35,79,77}, {43,18,34,230,77,78,79}, {69,18,34,74,35,79,77}},
    "My team grows in pairs. Can you spot the pattern?", "Next time I'll mix up the order!")
trainer(9, 2, boy, "Ashby", 22,23, 2,3, {{58,21,22,46,52,43,316}, {4,21,66,45,52,232,108}},
    "These two kept our camp warm all night.", "There's a ball below the ledge to the west. Did you see it?")
trainer(9, 3, boy, "Dale", 24,26, 3,2, {{19,19,50,33,39,98,158}, {27,19,8,10,111,28,40}, {23,19,22,35,43,40,44}, {27,19,8,10,111,28,40}},
    "Four sets of tracks and only one pair of boots. Guess who's with me!", "Diglett's trail is the easy one.")
trainer(9, 4, girl, "Cleo", 27,16, 3,2, {{52,23,53,10,45,44,6}},
    "Meowth keeps digging around the ledges. Look what it found!", "Try searching the west end of the ledge.")
trainer(9, 5, hiker, "Flint", 35,20, 2,3, {{66,20,62,43,116,2,69}, {95,20,69,103,20,88,106}},
    "Steady feet! Show me your stance.", "Take the path above the ledges to reach the river.")
trainer(9, 6, hiker, "Bert", 39,23, 2,3, {{74,20,69,111,300,88,222}, {66,20,62,43,116,2,69}, {74,20,69,111,300,88,222}},
    "I brought two rocks and a friend to lift them!", "My turn to carry the packs.")
trainer(9, 7, bug, "Wes", 44,17, 2,2, {{15,19,68,31,116}, {15,19,68,31,116}},
    "Hear that hum? Both of them are ready!", "They sound louder when they fly together.")
trainer(9, 8, hiker, "Doug", 55,16, 0,2, {{74,21,69,222,88,300,111}, {95,21,69,106,88,20,103}},
    "I train on the steepest part of the trail.", "Keep east along the top. The river is just ahead.")
trainer(9, 9, bug, "Pip", 58,10, 1,2, {{10,20,19,33,81}, {13,20,19,40,81}, {48,20,14,193,48,93,77}},
    "One of my bugs can see in the dark. Can you tell which?", "Venonat spots every little light in the tunnel.")

trainer(10, 1, scientist, "Watts", 27,54, 2,4, {{111,29,31,23,31,184,350}, {108,29,20,111,282,23,35}},
    "My meter just spiked! Let's test your team's power.", "Even here, I can hear the generators.")
trainer(10, 2, hiker, "Glen", 9,82, 0,2, {{74,21,69,222,88,300,111}, {95,21,69,106,88,20,103}},
    "How about one last climb before town?", "I can see the tower from this ridge.")
trainer(10, 3, scientist, "Reed", 2,86, 0,4, {{104,20,69,39,125,29,43}, {79,20,12,33,45,55,93}},
    "I've timed every echo on this slope. Want to make one?", "Even Slowpoke heard that!")
trainer(10, 4, girl, "Luz", 14,20, 2,3, {{25,20,9,86,98,104,21}, {35,20,56,227,47,3,266}},
    "Pikachu lights the path. Clefairy sets the pace.", "Need a rest? The Pokémon Center is just south of here.")
trainer(10, 5, hiker, "Gran", 14,36, 0,3, {{95,19,69,103,20,88,106}, {75,19,69,111,300,88,222}},
    "Let's see how you handle a rockslide!", "Flash helps in the tunnel. Ask the aide on Route 2.")
trainer(10, 6, girl, "Wren", 10,91, 3,3, {{16,21,51,28,16,98,18}, {17,21,51,28,16,98,18}},
    "My birds always race me to Lavender Town!", "Follow their shadows south. You're almost there.")

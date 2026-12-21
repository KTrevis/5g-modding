local Q, G = Mod.Quest(), Mod.Game
local state, actors = Q.data, require("actors")
local moves, fight = require("field_moves"), require("pewter_npcs")
local road = Q.map(495)

road:onInteract(198, 171, function()
    Q.say("Route 8 - Take the stairs inside to reach Celadon City without passing through Saffron.")
end)
Q.map(518):onInteract(129, 180, function()
    Q.say("Route 7 - Celadon City lies to the west. The Underground Path leads east to Lavender Town.")
end)
actors.place {zone = 705, id = "west-shopper", sprite = 31, x = 8, z = 6, dir = 2,
    talk = function()
        Q.say("I'm taking the tunnel to the big store in Celadon. They even sell drinks on the roof!")
    end}
actors.place {zone = 704, id = "west-hiker", sprite = 44, x = 8, z = 6, dir = 2,
    talk = function()
        Q.say("I could hear snoring all the way from the far side of Celadon. Who sleeps in the middle of a road?")
    end}

local function hiddenItem(x, z, flag, item, name)
    Q.map(706):onInteract(x, z, function()
        if not Q.player:receiveItem(item) then Q.say("Your Bag is full.") return end
        state[flag] = true
        Q.say("You found " .. name .. " under a loose tile!")
        Q.reward(item, name, "Underground Path")
    end, function() return not state[flag] end)
end
hiddenItem(20, 3, "westTunnelNugget", require("items").nugget, "a Nugget")
hiddenItem(44, 3, "westTunnelElixir", 40, "an Elixir")

-- Only the fenced grass requires Cut. The path around it stays open.
local function tree(flag, x, z)
    actors.place {zone = 495, id = flag, sprite = moves.cutTreeSprite, x = x, z = z, dir = 1,
        when = function() return not state[flag] end,
        talk = function(actor)
            if moves.cut("Use Cut on this tree?") and actor:Despawn() then state[flag] = true end
        end}
end
tree("cutRoute8West", 215, 181)
tree("cutRoute8East", 229, 178)

-- Trainer coordinates are local to the Route 8 plan.
local vectors = {[0] = {0,-1}, {0,1}, {-1,0}, {1,0}}
local function trainer(index, kind, name, x, z, dir, range, party, before, after)
    x, z = x + 160, z + 160
    local flag = "beatRoute8Trainer" .. index
    local function challenge(actor)
        if state[flag] then Q.say(after) return end
        local info = actor:Inspect()
        if not info then return end
        Q.say(before)
        if fight(road:npc(info.object), name, kind[2], party) then
            state[flag] = true
            Q.say(after)
        end
    end
    actors.place {zone = 495, id = flag, sprite = kind[1], x = x, z = z, dir = dir, talk = challenge}
    local dx, dz = vectors[dir][1], vectors[dir][2]
    road:onStep(function(e)
        if state[flag] or Q.active() then return end
        local distance = (e.x - x) * dx + (e.z - z) * dz
        if distance < 1 or distance > range or x + dx * distance ~= e.x or z + dz * distance ~= e.z then return end
        local actor = G.GetNPC(flag)
        if actor then Q.run(flag, function() challenge(actor) end) end
    end)
end

local researcher, gentleman, girl = {73,52}, {44,76}, {31,49}
local voltorb, poliwag = {100,20,43,49,33,103}, {60,22,11,55,95,3}
local grimer, meowth, clefairy = {88,22,1,124,1,50}, {52,24,53,44,6,103}, {35,22,56,1,47,3}
trainer(1, researcher, "Vic", 32,12, 3,3, {voltorb,{109,20,26,123,33,108},voltorb,{81,20,42,84,48,33}},
    "My detector keeps buzzing. Can we run a quick test?", "It was picking up Magnemite the whole time!")
trainer(2, gentleman, "Cyril", 37,20, 0,4, {poliwag,poliwag,{61,22,11,55,95,3}},
    "Which way do the spirals turn? Take a good look!", "You spotted the one that turns the other way.")
trainer(3, researcher, "Emil", 73,15, 0,4, {grimer,{89,22,1,124,1,50},grimer},
    "I took three samples from a drain. All three wriggled away!", "I think we owe the city a new drain.")
trainer(4, girl, "Iris", 61,10, 2,2, {{29,23,38,40,24,10},{30,23,38,40,24,10}},
    "These two can hear footsteps over the ridge.", "They heard you coming before I did!")
trainer(5, researcher, "Otis", 61,11, 3,3, {{109,26,26,123,33,108}},
    "Which way is the wind blowing? This matters!", "Keep Koffing out of the tunnel. Lesson learned.")
trainer(6, girl, "Nell", 61,12, 2,3, {meowth,meowth,meowth},
    "Three hungry mouths and only one tin of food!", "Maybe I can buy a few more tins in Celadon.")
trainer(7, girl, "Faye", 61,13, 3,2, {{16,19,51,16,98,28},{19,19,50,98,44,39},{32,19,38,40,24,64},{52,19,53,44,6,103},{25,19,9,84,86,98}},
    "My friends each picked a partner for me. Ready to meet them?", "Five partners, five different ways to make me smile.")
trainer(8, gentleman, "Roy", 81,20, 1,2, {{58,24,22,52,44,46},{37,24,18,52,98,39}},
    "Two warm tails are all I need to camp out here.", "We keep well away from the dry grass.")
trainer(9, girl, "Lily", 86,16, 2,4, {clefairy,clefairy},
    "My Clefairy found each other under a full moon.", "Take the path above the fence for the tunnel.")

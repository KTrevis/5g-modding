local Trainer = require("trainer")
local Q = require("mods.scenario-kit.quest")
local state, actors = Q.data, require("actors")
local moves = require("field_moves")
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

local groundItem = require("pickup")
local function hiddenItem(x, z, flag, item, name)
    groundItem(706, flag, x, z, item, name, {
        hidden = true, location = "Underground Path", message = "You found " .. name .. " under a loose tile!",
    })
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
local function trainer(index, kind, name, x, z, dir, range, party, before, after)
    x, z = x + 160, z + 160
    Trainer.place {zone = 495, id = "beatRoute8Trainer" .. index,
        x = x, z = z, dir = dir, sight = range, sprite = kind[1],
        name = name, class = kind[2], party = party,
        before = before, after = after}
end

local researcher, gentleman, girl = {73,52}, {44,76}, {31,49}
trainer(1, researcher, "Vic", 32,12, 3,3, {{100,20,43,49,103,33,268}, {109,20,26,124,123,33,139}, {100,20,43,49,103,33,268}, {81,20,42,49,48,84,33}},
    "My detector keeps buzzing. Can we run a quick test?", "It was picking up Magnemite the whole time!")
trainer(2, gentleman, "Cyril", 37,20, 0,4, {{60,22,11,145,95,55,3}, {60,22,11,145,95,55,3}, {61,22,11,145,95,55,3}},
    "Which way do the spirals turn? Take a good look!", "You spotted the one that turns the other way.")
trainer(3, researcher, "Emil", 73,15, 0,4, {{88,22,1,106,50,124,107}, {89,22,1,106,50,124,107}, {88,22,1,106,50,124,107}},
    "I took three samples from a drain. All three wriggled away!", "I think we owe the city a new drain.")
trainer(4, girl, "Iris", 61,10, 2,3, {{29,23,38,24,40,44,270}, {30,23,38,39,24,40,44}},
    "These two can hear footsteps over the ridge.", "They heard you coming before I did!")
trainer(5, researcher, "Otis", 61,11, 3,3, {{109,26,26,124,108,123,120}},
    "Which way is the wind blowing? This matters!", "Keep Koffing out of the tunnel. Lesson learned.")
trainer(6, girl, "Nell", 61,12, 2,3, {{52,24,53,10,45,44,6}, {52,24,53,10,45,44,6}, {52,24,53,10,45,44,6}},
    "Three hungry mouths and only one tin of food!", "Maybe I can buy a few more tins in Celadon.")
trainer(7, girl, "Faye", 61,13, 3,3, {{16,19,51,28,16,98,18}, {19,19,50,33,39,98,158}, {32,19,38,64,116,24,40}, {52,19,53,10,45,44,6}, {25,19,9,39,86,98,104}},
    "My friends each picked a partner for me. Ready to meet them?", "Five partners, five different ways to make me smile.")
trainer(8, gentleman, "Roy", 81,20, 1,3, {{58,24,22,46,52,43,316}, {37,24,18,46,98,261,109}},
    "Two warm tails are all I need to camp out here.", "We keep well away from the dry grass.")
trainer(9, girl, "Lily", 86,16, 2,4, {{35,22,56,47,3,266,107}, {35,22,56,47,3,266,107}},
    "My Clefairy found each other under a full moon.", "Take the path above the fence for the tunnel.")

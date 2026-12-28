local Gym = require("mods.gym-kit.gym")
local classes = require("classes")
local region = require("region")
local registry = require("mods.regions.registry")
local Trainer = require("trainer")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local state, actors = Q.data, require("actors")
local moves, items = require("field_moves"), require("items")
local GYM, RAINBOW = 576, 3
local gym = Q.map(GYM)

actors.place {id = "celadon-gym-tree", zone = 575, x = 81, z = 211, sprite = moves.cutTreeSprite, dir = 1,
    when = function() return not state.cutCeladonGym end,
    talk = function(actor)
        if moves.cut("Use Cut on this tree?") and actor:Despawn() then
            state.cutCeladonGym = true
            Q.say("The path into the garden is clear!")
        end
    end}

actors.place {id = "celadon-guide", zone = GYM, x = 8, z = 44, sprite = 12554, dir = 2,
    talk = function()
        Q.say(state.beatErika and "That Rainbow Badge looks great on you, champ!"
            or "Erika's Pokémon can put your team to sleep. Got any Awakenings in your Bag?")
    end}

local function trainer(index, x, z, dir, range, sprite, name, class, party, before, after)
    Trainer.place {zone = GYM, id = "beatGarden" .. index,
        x = x, z = z, dir = dir, sight = range, sprite = sprite,
        name = name, class = class, party = party,
        before = name .. ": " .. before, after = name .. ": " .. after, leader = "beatErika"}
end

local function sprout(level) return {69, level, 34, 22, 35, 77} end
local function bell(level) return {70, level, 34, 75, 35, 78} end
local function oddish(level) return {43, level, 34, 72, 51, 78} end
local function gloom(level) return {44, level, 34, 72, 51, 79} end
local function ivy() return {2, 24, 65, 75, 73, 33} end

trainer(1, 4, 42, 3, 3, 15, "Fern", 3, {sprout(23), bell(23)},
    "Watch those roots! My Bellsprout planted itself in the path.", "Up ahead, stay on the path between the hedges.")
trainer(2, 10, 29, 2, 2, 17, "Viola", 42, {oddish(21), sprout(21), oddish(21), sprout(21)},
    "I planted two rows of flowers. Then both rows got up and followed me!", "The ones in the pots are real flowers. I think.")
trainer(3, 11, 14, 2, 2, 37, "Dawn", 25, {{1, 24, 65, 22, 73, 33}, ivy()},
    "See that bud opening? We trained all spring for this.", "Ivysaur turns to catch the light, even indoors.")
trainer(4, 3, 14, 3, 2, 17, "Rose", 42, {sprout(24), sprout(24)},
    "My two partners sway in perfect time. Can you keep up?", "They both started swaying when you walked in.")
trainer(5, 11, 10, 2, 2, 15, "Daisy", 3, {oddish(23), gloom(23)},
    "I grew up in this garden. So did my Oddish!", "Gloom smells sweet to me. You get used to it.")
trainer(6, 3, 10, 3, 2, 17, "Hazel", 42, {{102,24,34,95,115,73,93}},
    "I count six on my team. How many do you see?", "Six faces, but they make every decision together.")
trainer(7, 9, 6, 2, 2, 31, "Laurel", 49, {{69,22,34,35,78,77,74}, {43,22,34,77,78,71,230}, {70,22,34,22,78,77,74}, {44,22,34,71,78,77,230}, {2,22,65,75,79,22,73}},
    "I tend the toughest patch in the garden. Let's see how you fare!", "Erika is right beside me. Watch out for Mega Drain.")

local function explainMegaDrain()
    Q.say("Erika: Mega Drain restores half the damage you deal as HP. Try it when your partner needs a little care.")
end

actors.place {id = "erika", zone = GYM, x = 7, z = 4, dir = 1, sprite = 12555,
    when = require("vs_seeker").home(4),
    talk = Gym.leader {
        id = "beatErika", badge = RAINBOW, region = region, receiveBadge = registry.receiveBadge,
        challenge = function(actor)
            local info = actor:Inspect()
            if not info then return end
            Q.say("Erika: Welcome to my garden. Can you hear the leaves stirring? My team knows a challenger is here.")
            return Trainer.fight(gym:npc(info.object), "Erika", classes.erika, {
                {71, 29, 34, 75, 35, 77}, {114, 24, 34, 20, 72, 78}, {45, 29, 34, 72, 80, 79},
            })
        end,
        victory = function()
            Q.say("Erika: What a lovely battle! You gave each of your partners room to shine.")
        end,
        retry = "Erika: Please speak to me again to collect your Badge.",
        earned = function()
            Q.say("You received the Rainbow Badge!")
            Q.say("Erika: Once a partner learns Strength, you can move boulders outside battle.")
        end,
        prize = {
            flag = "gotTM21", item = items.tm21, title = "TM21", caption = "Mega Drain", jingle = items.keyItemJingle,
            full = "Erika: Your Bag is full. I'll keep the TM here for you.",
            received = function()
                Q.say("You received TM21, Mega Drain!")
                explainMegaDrain()
            end,
        },
        after = explainMegaDrain,
    }}

local Gym = require("mods.gym-kit.gym")
local classes = require("classes")
local region = require("region")
local registry = require("mods.regions.registry")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local state, gym, MARSH = Q.data, Q.map(477), 5
local actors, Trainer, items = require("actors"), require("trainer"), require("items")

-- Green pads are reciprocal. The red pad returns to the entrance. Keep all landing tiles clear.
actors.onTalk(gym:npc(8), function()
    if state.beatSabrina then
        Q.say("You beat Sabrina! And here I was, ready to draw you a map.")
    else
        Q.say("Green pads come in pairs. The red pad in the middle room brings you back here.")
        Q.say("Sabrina is in the middle room. Try a Bug or Dark move against her Psychic types!")
    end
end)

local function plaque()
    Q.say("Saffron City Pokémon Gym. Leader: Sabrina. Specialty: Psychic Pokémon.")
    if state.beatSabrina then Q.say("Your name has been added to the list of winning Trainers!") end
end
gym:onInteract(13, 24, plaque)
gym:onInteract(17, 24, plaque)

local function trainer(index, npcId, column, name, class, party, before, after)
    local flag, npc = "beatSaffronTrainer" .. index, gym:npc(npcId)
    Trainer.place {npc = npc, zone = 477, id = flag, leader = "beatSabrina", lane = column,
        dir = 1, sight = 3, name = name, class = class, party = party,
        fieldText = true, before = name .. ": " .. before, after = name .. ": " .. after}
end

trainer(1, 1, 15, "Amanda", 36, {{92,34,26,101,109,138,194}, {93,34,26,101,109,325,138}},
    "I can hear a voice behind that wall. Can you?", "It was Haunter practicing my laugh!")
trainer(2, 2, 25, "Johan", 35, {{64,31,28,60,115,105,248}, {79,31,12,55,93,50,29}, {122,31,43,115,345,227,60}, {64,31,28,60,115,105,248}},
    "I've seen your first move in a dream.", "I woke up before the end of the battle.")
trainer(3, 3, 5, "Stacy", 36, {{93,38,26,101,109,325,138}},
    "Something followed you through the pad.", "Haunter slips straight through the walls. Lucky thing!")
trainer(4, 5, 25, "Tyron", 35, {{122,34,43,345,227,60,278}, {64,34,28,115,105,248,272}},
    "Can you find the edge of Mr. Mime's barrier?", "Watch its hands. They trace the edges.")
trainer(5, 6, 5, "Tasha", 36, {{92,33,26,101,109,138,194}, {92,33,26,101,109,138,194}, {93,33,26,101,109,325,138}},
    "It took three ghosts to teach me how to float.", "I still need the pads to get around.")
trainer(6, 7, 25, "Cameron", 35, {{79,33,12,55,93,50,29}, {79,33,12,55,93,50,29}, {80,33,12,55,93,50,29}},
    "My Slowpoke knew you were coming an hour ago.", "It only just told me.")
trainer(7, 0, 5, "Preston", 35, {{80,38,12,50,29,133,110}},
    "Slowbro and I can battle without saying a word.", "We have a lot to talk about now.")

local leader = gym:npc(4)
leader:visibleWhen(require("vs_seeker").home(6))
actors.onTalk(leader, Gym.leader {
    id = "beatSabrina", badge = MARSH, region = region, receiveBadge = registry.receiveBadge,
    challenge = function()
        Q.say("Sabrina: I saw you arrive in this room before you even stepped on the first pad.")
        Q.say("Sabrina: But when I tried to see who would win, the vision went dark. Show me why.")
        return Trainer.fight(leader, "Sabrina", classes.sabrina, {{64,38,28,60,115,248,347}, {122,37,43,112,60,226,347}, {49,38,19,60,16,141,48}, {65,43,28,94,105,248,347}})
    end,
    victory = function()
        Q.say("Sabrina: I could see your thoughts, but your Pokémon made their own choices. You earned this.")
    end,
    retry = "Sabrina: Speak to me again to collect your Badge.",
    earned = function() Q.say("You received the Marsh Badge!") end,
    prize = {
        flag = "gotTM46", item = items.tm46, title = "TM46", caption = "Calm Mind", jingle = items.keyItemJingle,
        full = "Sabrina: Make some room in your Bag. I'll hold on to your TM.",
        received = function()
            Q.say("You received TM46, Calm Mind!")
            Q.say("Sabrina: A quiet mind strengthens both Sp. Atk and Sp. Def.")
        end,
    },
    after = function() Q.say("Sabrina: When I close my eyes now, I see you heading for another Gym.") end,
})

local region = require("region")
local Q, G = Mod.Quest(), Mod.Game
local state, gym, MARSH = Q.data, Q.map(477), 5
local actors, fight, items = require("actors"), require("pewter_npcs"), require("items")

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
    local function challenge()
        if not state[flag] and not state.beatSabrina then
            Q.say(name .. ": " .. before)
            if not fight(npc, name, class, party, {id = flag}) then return end
            state[flag] = true
        end
        Q.say(name .. ": " .. after)
    end
    actors.onTalk(npc, challenge)
    gym:onStep(function(e)
        if e.x == column and not state[flag] and not state.beatSabrina then
            actors.challengeOnSight(npc, flag, 3, 1, challenge)
        end
    end)
end

local function ghost(species, level) return {species, level, 26, 101, 122, 109} end
local function kadabra(level) return {64, level, 28, 60, 105, 115} end
local function mime(level) return {122, level, 43, 93, 112, 3} end
local function slowpoke(level) return {79, level, 12, 55, 93, 29} end
local function slowbro(level) return {80, level, 12, 55, 93, 110} end

trainer(1, 1, 15, "Amanda", 36, {ghost(92, 34), ghost(93, 34)},
    "I can hear a voice behind that wall. Can you?", "It was Haunter practicing my laugh!")
trainer(2, 2, 25, "Johan", 35, {kadabra(31), slowpoke(31), mime(31), kadabra(31)},
    "I've seen your first move in a dream.", "I woke up before the end of the battle.")
trainer(3, 3, 5, "Stacy", 36, {ghost(93, 38)},
    "Something followed you through the pad.", "Haunter slips straight through the walls. Lucky thing!")
trainer(4, 5, 25, "Tyron", 35, {mime(34), kadabra(34)},
    "Can you find the edge of Mr. Mime's barrier?", "Watch its hands. They trace the edges.")
trainer(5, 6, 5, "Tasha", 36, {ghost(92, 33), ghost(92, 33), ghost(93, 33)},
    "It took three ghosts to teach me how to float.", "I still need the pads to get around.")
trainer(6, 7, 25, "Cameron", 35, {slowpoke(33), slowpoke(33), slowbro(33)},
    "My Slowpoke knew you were coming an hour ago.", "It only just told me.")
trainer(7, 0, 5, "Preston", 35, {slowbro(38)},
    "Slowbro and I can battle without saying a word.", "We have a lot to talk about now.")

local leader = gym:npc(4)
actors.onTalk(leader, function()
    if not state.beatSabrina then
        Q.say("Sabrina: I saw you arrive in this room before you even stepped on the first pad.")
        Q.say("Sabrina: But when I tried to see who would win, the vision went dark. Show me why.")
        if not fight(leader, "Sabrina", 23, {
            kadabra(38), mime(37), {49, 38, 19, 60, 16, 78}, {65, 43, 28, 94, 149, 105},
        }) then return end
        state.beatSabrina = true
        Q.say("Sabrina: I could see your thoughts, but your Pokémon made their own choices. You earned this.")
    end
    local granted, received = Q.player:receiveBadge(region, MARSH)
    if not granted then return Q.say("Sabrina: Speak to me again to collect your Badge.") end
    if received then
        Q.say("You received the Marsh Badge!")
    end
    if not state.gotTM46 then
        if not Q.player:receiveItem(items.tm46) then
            Q.say("Sabrina: Make some room in your Bag. I'll hold on to your TM.")
            return
        end
        state.gotTM46 = true
        Q.reward(items.tm46, "TM46", "Psywave", items.keyItemJingle)
        Q.say("You received TM46, Psywave!")
        Q.say("Sabrina: The damage varies with each use. Even I can't predict it.")
        return
    end
    Q.say("Sabrina: When I close my eyes now, I see you heading for another Gym.")
end)

local L = require("campaign.kanto_text")
local Gym = require("mods.gym-kit.gym")
local classes = require("data.classes")
local region = require("campaign.region")
local registry = require("mods.regions.registry")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local state, gym, MARSH = Q.data, Q.map(477), 5
local actors, Trainer, items = require("characters.actors"), require("systems.trainers.trainer"), require("data.items")

-- Green pads are reciprocal. The red pad returns to the entrance. Keep all landing tiles clear.
actors.onTalk(gym:npc(8), function()
    if state.beatSabrina then
        Q.say(L("sabrina.you_beat_sabrina_and_here_i"))
    else
        Q.say(L("sabrina.green_pads_come_in_pairs_the"))
        Q.say(L("sabrina.sabrina_is_in_the_middle_room"))
    end
end)

local function plaque()
    Q.say(L("sabrina.saffron_city_pok_mon_gym_leader"))
    if state.beatSabrina then Q.say(L("sabrina.your_name_has_been_added_to")) end
end
gym:onInteract(13, 24, plaque)
gym:onInteract(17, 24, plaque)

local function trainer(index, npcId, column, name, class, party, before, after)
    local flag, npc = "beatSaffronTrainer" .. index, gym:npc(npcId)
    Trainer.place {npc = npc, zone = 477, id = flag, leader = "beatSabrina", lane = column,
        dir = 1, sight = 3, name = name, class = class, party = party,
        fieldText = true, before = name .. ": " .. before, after = name .. ": " .. after}
end

trainer(1, 1, 15, L("sabrina.amanda"), 36, {{92,34,26,101,109,138,194}, {93,34,26,101,109,325,138}},
    L("sabrina.i_can_hear_a_voice_behind"), L("sabrina.it_was_haunter_practicing_my_laugh"))
trainer(2, 2, 25, L("sabrina.johan"), 35, {{64,31,28,60,115,105,248}, {79,31,12,55,93,50,29}, {122,31,43,115,345,227,60}, {64,31,28,60,115,105,248}},
    L("sabrina.ive_seen_your_first_move_in"), L("sabrina.i_woke_up_before_the_end"))
trainer(3, 3, 5, L("sabrina.stacy"), 36, {{93,38,26,101,109,325,138}},
    L("sabrina.something_followed_you_through_the_pad"), L("sabrina.haunter_slips_straight_through_the_wall"))
trainer(4, 5, 25, L("sabrina.tyron"), 35, {{122,34,43,345,227,60,278}, {64,34,28,115,105,248,272}},
    L("sabrina.can_you_find_the_edge_of"), L("sabrina.watch_its_hands_they_trace_the"))
trainer(5, 6, 5, L("sabrina.tasha"), 36, {{92,33,26,101,109,138,194}, {92,33,26,101,109,138,194}, {93,33,26,101,109,325,138}},
    L("sabrina.it_took_three_ghosts_to_teach"), L("sabrina.i_still_need_the_pads_to"))
trainer(6, 7, 25, L("sabrina.cameron"), 35, {{79,33,12,55,93,50,29}, {79,33,12,55,93,50,29}, {80,33,12,55,93,50,29}},
    L("sabrina.my_slowpoke_knew_you_were_coming"), L("sabrina.it_only_just_told_me"))
trainer(7, 0, 5, L("sabrina.preston"), 35, {{80,38,12,50,29,133,110}},
    L("sabrina.slowbro_and_i_can_battle_without"), L("sabrina.we_have_a_lot_to_talk"))

local leader = gym:npc(4)
leader:visibleWhen(require("systems.trainers.vs_seeker").home(6))
actors.onTalk(leader, Gym.leader {
    id = "beatSabrina", badge = MARSH, region = region, receiveBadge = registry.receiveBadge,
    challenge = function()
        Q.say(L("sabrina.sabrina_i_saw_you_arrive_in"))
        Q.say(L("sabrina.sabrina_but_when_i_tried_to"))
        return Trainer.fight(leader, L("sabrina.sabrina"), classes.sabrina, {{64,38,28,60,115,248,347}, {122,37,43,112,60,226,347}, {49,38,19,60,16,141,48}, {65,43,28,94,105,248,347}})
    end,
    victory = function()
        Q.say(L("sabrina.sabrina_i_could_see_your_thoughts"))
    end,
    retry = L("sabrina.sabrina_speak_to_me_again_to"),
    earned = function() Q.say(L("sabrina.you_received_the_marsh_badge")) end,
    prize = {
        flag = "gotTM46", item = items.tm46, title = L("sabrina.tm46"), caption = L("sabrina.calm_mind"), jingle = items.keyItemJingle,
        full = L("sabrina.sabrina_make_some_room_in_your"),
        received = function()
            Q.say(L("sabrina.you_received_tm46_calm_mind"))
            Q.say(L("sabrina.sabrina_a_quiet_mind_strengthens_both"))
        end,
    },
    after = function() Q.say(L("sabrina.sabrina_when_i_close_my_eyes")) end,
})

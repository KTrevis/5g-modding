local L = require("campaign.kanto_text")
local slidingGate = require("systems.field.sliding_gate")
local classes = require("data.classes")
local World = require("mods.world-kit.world")
local Patrol = require("mods.actors.patrol")
local region = require("campaign.region")
local registry = require("mods.regions.registry")
local Q = require("mods.scenario-kit.quest")
local state, gym, actors = Q.data, Q.map(739), require("characters.actors")
local Trainer, items = require("systems.trainers.trainer"), require("data.items")
local VOLCANO, TM38 = 6, 365 -- Native Fire Blast

local P = require("mods.progression-kit.progression")
local unlocked = P.define("cinnabar.gym", {{label=L("blaine.find_the_secret_key"), test=function()
    return Q.player:hasItem(items.secretKey)
end}})
local function gymLocked() return not unlocked() end
actors.onEnter(726, function()
    return World.block(55, 394, gymLocked())
end)
Q.map(726):onInteract(55, 394, function()
    Q.say(L("blaine.the_gym_is_locked_the_keyhole"))
end, gymLocked)

actors.place {id = "cinnabarGuide", zone = 739, sprite = 82, x = 18, z = 27, dir = 1,
    talk = function()
        if state.beatBlaine then return Q.say(L("blaine.i_could_hear_blaine_laughing_all")) end
        Q.say(L("blaine.check_the_terminal_beside_each_gate"))
        Q.say(L("blaine.miss_one_and_the_trainer_takes"))
    end}
local function plaque()
    Q.say(L("blaine.cinnabar_island_gym_leader_blaine_speci"))
    if state.beatBlaine then Q.say(L("blaine.your_name_is_etched_into_the")) end
end
gym:onInteract(12, 28, plaque)
gym:onInteract(18, 28, plaque)

-- Trainer zero is an optional challenger. Each other Trainer controls one gate.
local function station(i, name, party, before, after, question, answer)
    local flag, gate = "beatCinnabarTrainer" .. i, "cinnabarGate" .. i
    local left, z = i % 2 == 1, i == 0 and 26 or 30 - 4 * i
    local open
    local function unlock()
        open()
        Q.say(L("blaine.gate_1_slides_open", i))
    end
    local function challenge(actor)
        if not state[flag] and not state.beatBlaine then
            Q.say(name .. ": " .. before)
            if not Trainer.fight(gym:npc(actor:Inspect().object), name, left and 57 or 52, party, {id = flag}) then return end
            state[flag] = true
            if question and not state[gate] then unlock() end
        end
        Q.say(name .. ": " .. after)
    end
    actors.place {id = flag, zone = 739, x = left and 12 or 18, z = z,
        sprite = left and 61 or 73, dir = 1, talk = challenge}
    if not question then return end
    open = slidingGate {
        key=gate, zone=739, x=15, z=z-1, cleared="beatBlaine",
        panels={{15.5,z-.375,-1.25,0}}, reader={16,z-1},
        inspect = function()
            local choice = Q.choose(question, {L("blaine.yes"), L("blaine.no")})
            if not choice then return end
            if choice == answer then
                Q.say(L("blaine.correct"))
                unlock()
            else
                Q.say(L("blaine.wrong_1_steps_in_for_a", name))
                challenge(Patrol.GetNPC(flag))
            end
        end}
end

station(0, L("blaine.avery"), {{77,34,50,52,23,83,36}, {4,34,66,232,108,184,53}, {37,34,18,109,286,53,219}, {58,34,22,43,316,36,172}},
    L("blaine.can_you_keep_track_of_four"), L("blaine.even_my_ponyta_has_trouble_keeping"))
station(1, L("blaine.quinn"), {{58,36,18,43,316,36,172}, {37,36,18,109,286,53,219}, {38,36,18,52,98,109,219}},
    L("blaine.i_used_to_pick_locks_now"), L("blaine.that_first_one_takes_two_steps"),
    L("blaine.can_a_caterpie_eventually_become_a"), 1)
station(2, L("blaine.erik"), {{37,36,18,109,286,53,219}, {37,36,18,109,286,53,219}, {38,36,18,52,98,109,219}},
    L("blaine.my_team_keeps_the_lab_warm"), L("blaine.eight_badges_fit_in_a_kanto"),
    L("blaine.does_kanto_issue_nine_different_gym"), 2)
station(3, L("blaine.ramon"), {{77,41,50,23,83,36,97}},
    L("blaine.see_those_hoofprints_thats_my_starting"), L("blaine.two_evolutions_take_poliwag_to_poliwrat"),
    L("blaine.does_poliwag_evolve_three_times_to"), 2)
station(4, L("blaine.derek"), {{78,41,50,83,36,97,31}},
    L("blaine.my_stopwatch_broke_trying_to_time"), L("blaine.ground_types_can_shrug_off_a"),
    L("blaine.can_thunderbolt_hit_an_ordinary_diglett"), 2)
station(5, L("blaine.dusty"), {{37,37,18,286,53,219,288}, {58,37,18,316,36,172,270}},
    L("blaine.two_flames_never_flicker_quite_the"), L("blaine.how_you_train_makes_a_difference"),
    L("blaine.can_two_vulpix_at_the_same"), 1)
station(6, L("blaine.zac"), {{58,37,18,316,36,172,270}, {37,37,18,286,53,219,288}},
    L("blaine.blaine_let_me_write_the_last"), L("blaine.he_made_me_cross_out_my"),
    L("blaine.is_tombstoner_a_real_pok_mon"), 2)

actors.place {id = "blaine", zone = 739, x = 15, z = 3, dir = 1, sprite = 12557,
    when = require("systems.trainers.vs_seeker").home(7), talk = function(actor)
    if not state.beatBlaine then
        Q.say(L("blaine.blaine_six_clicks_i_can_tell"))
        Q.say(L("blaine.blaine_one_last_question_what_burns"))
        if not Trainer.fight(gym:npc(actor:Inspect().object), L("blaine.blaine"), classes.blaine, {{58,42,18,44,46,36,126}, {77,40,50,23,340,83,126}, {78,42,50,23,340,83,126}, {59,47,22,44,46,36,126}}) then return end
        state.beatBlaine = true
        Q.say(L("blaine.blaine_ha_that_look_in_your"))
    end
    local granted, received = registry.receiveBadge(region, VOLCANO)
    if not granted then return Q.say(L("blaine.blaine_come_talk_to_me_again")) end
    if received then
        Q.say(L("blaine.you_received_the_volcano_badge"))
    end
    if state.gotTM38 then return Q.say(L("blaine.blaine_keep_that_fire_alive_all")) end
    if not Q.player:hasItem(TM38) and not Q.player:receiveItem(TM38) then
        return Q.say(L("blaine.blaine_make_room_in_your_bag"))
    end
    state.gotTM38 = true
    Q.reward(TM38, L("blaine.tm38"), L("blaine.fire_blast"), items.keyItemJingle)
    Q.say(L("blaine.you_received_tm38_fire_blast"))
    Q.say(L("blaine.blaine_watch_the_flames_spread_into"))
end}

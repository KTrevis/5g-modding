local L = require("campaign.kanto_text")
local Patrol = require("mods.actors.patrol")
local classes = require("data.classes")
local region = require("campaign.region")
local registry = require("mods.regions.registry")
local Trainer = require("systems.trainers.trainer")
local Q = require("mods.scenario-kit.quest")
local state, gym, actors = Q.data, Q.map(438), require("characters.actors")
local items = require("data.items")
local EARTH = 7

-- Retire the plan's five placeholders, including the one on the leader's rug.
for i = 0, 4 do gym:npc(i):visibleWhen(function() return false end) end

-- Straight runs from each arrow to its gold stop on viridian-gym.
local runs = {
    [3] = {[19] = {11,3}}, [4] = {[11] = {17,4}, [18] = {18,14}},
    [10] = {[5] = {5,17}}, [13] = {[16] = {16,15}}, [14] = {[19] = {19,4}},
    [17] = {[6] = {14,17}}, [18] = {[5] = {14,18}},
    [20] = {[1] = {1,11}, [2] = {2,13}},
    [21] = {[14] = {6,21}}, [22] = {[14] = {2,22}},
}
gym:onStep(function(e)
    local stop = runs[e.z] and runs[e.z][e.x]
    if stop then Q.run("viridianArrow", function() Q.player:spinTo(stop[1], stop[2]) end) end
end)

actors.place {id = "viridianGuide", zone = 438, x = 18, z = 19, sprite = 82, dir = 1,
    talk = function()
        if state.beatGiovanniGym then return Q.say(L("viridian_gym.eight_badges_take_the_road_west")) end
        Q.say(L("viridian_gym.the_arrows_carry_you_to_a"))
        Q.say(L("viridian_gym.see_the_cracks_in_the_floor"))
    end}
local function plaque()
    Q.say(state.beatGiovanniGym and L("viridian_gym.viridian_gym_two_new_names_gleam")
        or L("viridian_gym.viridian_gym_your_rival_signed_the"))
end
gym:onInteract(15, 20, plaque)
gym:onInteract(19, 20, plaque)

local function trainer(n, name, x, z, dir, range, sprite, class, party, before, after)
    Trainer.place {zone = 438, id = "viridianTrainer" .. n,
        x = x, z = z, dir = dir, sight = range, sprite = sprite,
        name = name, class = class, party = party,
        before = name .. ": " .. before, after = name .. ": " .. after, leader = "beatGiovanniGym"}
end

trainer(1, L("viridian_gym.yuji"), 12,10,1,4,73,52, {{28,38,8,163,129,28,40}, {75,38,69,350,222,300,111}, {95,38,69,225,201,88,20}, {75,38,69,350,222,205,111}, {105,38,69,155,29,43,45}},
    L("viridian_gym.listen_to_the_floor_can_you"), L("viridian_gym.that_is_a_lot_of_ground"))
trainer(2, L("viridian_gym.atsushi"), 11,14,0,4,61,57, {{66,40,62,279,233,66,238,item=241}, {67,40,62,69,193,279,233,item=241}},
    L("viridian_gym.i_train_on_moving_tiles_try"), L("viridian_gym.you_planted_your_feet_just_in"))
trainer(3, L("viridian_gym.jason"), 10,10,1,4,36,24, {{111,43,31,184,350,32,36}},
    L("viridian_gym.one_straight_run_is_all_we"), L("viridian_gym.turning_is_still_a_work_in"))
trainer(4, L("viridian_gym.kiyo"), 3,11,2,2,61,57, {{67,43,62,193,279,233,66,item=241}},
    L("viridian_gym.a_gold_tile_makes_a_fine"), L("viridian_gym.take_the_narrow_path_along_the"))
trainer(5, L("viridian_gym.samuel"), 13,6,3,3,73,52, {{28,37,8,163,129,28,40}, {28,37,8,163,129,28,40}, {111,38,31,36,350,31,184}, {33,39,38,31,30,40,24}, {34,39,38,37,24,40,116}},
    L("viridian_gym.my_partner_can_hear_your_footsteps"), L("viridian_gym.that_horn_can_drill_through_solid"))
trainer(6, L("viridian_gym.takashi"), 10,4,2,3,61,57, {{67,38,62,69,193,279,233,item=241}, {66,38,62,193,279,233,66,item=241}, {67,38,62,69,193,279,233,item=241}},
    L("viridian_gym.think_you_can_push_past_all"), L("viridian_gym.the_leader_trains_alone_these_days"))
trainer(7, L("viridian_gym.cole"), 3,20,3,3,36,24, {{24,39,22,44,137,103,51}, {128,39,22,184,228,207,156}},
    L("viridian_gym.a_coil_and_a_charge_which"), L("viridian_gym.arbok_sets_the_pace_for_tauros"))
trainer(8, L("viridian_gym.warren"), 6,8,2,3,73,52, {{105,37,69,155,29,43,45}, {105,37,69,155,29,43,45}, {111,38,31,36,350,31,184}, {30,39,38,154,44,40,24}, {31,39,38,34,44,40,24}},
    L("viridian_gym.those_scuffs_on_the_walls_are"), L("viridian_gym.leave_room_for_the_tail_when"))

actors.place {id = "gymGiovanni", zone = 438, x = 4, z = 4, dir = 1, sprite = 12556,
    when = function() return not state.giovanniLeft end,
    talk = function(actor)
        if not state.beatGiovanniGym then
            Q.say(L("viridian_gym.giovanni_so_you_found_my_hideout"))
            Q.say(L("viridian_gym.giovanni_this_time_i_wont_hold"))
            if not Trainer.fight(gym:npc(actor:Inspect().object), L("viridian_gym.giovanni"), classes.giovanni, {
                {111,45,31,36,350,184,89},
                {51,42,8,163,328,189,89},
                {31,44,38,34,24,40,89},
                {34,45,38,37,24,40,89},
                {111,50,31,36,350,184,89},
            }) then return end
            state.beatGiovanniGym = true
        end
        local granted, received = registry.receiveBadge(region, EARTH)
        if not granted then return Q.say(L("viridian_gym.giovanni_speak_to_me_again_for")) end
        if received then
            Q.say(L("viridian_gym.you_received_the_earth_badge"))
        end
        if state.gotTM27 then
            Q.say(L("viridian_gym.giovanni_after_a_defeat_like_that"))
            Q.say(L("viridian_gym.giovanni_from_now_on_ill_devote"))
            local M, p = Patrol.Move, Q.player:position()
            local path = p.x == 5 and p.z == 4 and {M.down(2), M.right(3), M.down(8)}
                or {M.right(1), M.down(2), M.right(2), M.down(8)}
            if actors.leave(actor, path) then state.giovanniLeft = true end
            return
        end
        -- Older saves could already have picked up Earthquake at Silph Co.
        local legacy = Q.player:hasItem(items.tm26)
        local tm = legacy and items.tm27 or items.tm26
        if not Q.player:hasItem(tm) and not Q.player:receiveItem(tm) then
            return Q.say(L("viridian_gym.giovanni_make_room_in_your_bag"))
        end
        state.gotTM27 = true
        if legacy then
            Q.reward(tm, L("viridian_gym.tm27"), L("viridian_gym.fissure"), items.keyItemJingle)
            Q.say(L("viridian_gym.you_received_tm27_fissure"))
        else
            Q.reward(tm, L("viridian_gym.tm26"), L("viridian_gym.earthquake"), items.keyItemJingle)
            Q.say(L("viridian_gym.you_received_tm26_earthquake"))
            Q.say(L("viridian_gym.giovanni_earthquake_hits_everyone_aroun"))
        end
    end}

local L = require("campaign.kanto_text")
local speak = require("mods.actors.speaker")
local World = require("mods.world-kit.world")
local Trainer = require("systems.trainers.trainer")
local Q = require("mods.scenario-kit.quest")
local state, actors, items = Q.data, require("characters.actors"), require("data.items")
local moves = require("systems.field.field_moves")
local north, slope, south = 536, 539, 542
local origin = {[north] = 160, [slope] = 224, [south] = 352}

-- Positions below are local to the three route plans.
local function trainer(index, zone, kind, name, x, z, dir, range, party, before, after)
    z = z + origin[zone]
    Trainer.place {zone = zone, id = "beatCyclist" .. index,
        x = x, z = z, dir = dir, sight = range, sprite = kind[1],
        name = name, class = kind[2], party = party,
        before = before, after = after}
end

local biker, tough, keeper = {12573,72}, {61,57}, {30,50}
trainer(1, north, biker, L("cycling.kip"), 39,42, 2,3, {{88,29,1,103,107,124,50}, {109,29,26,108,124,123,33}},
    L("cycling.hold_up_can_you_tell_which"), L("cycling.oh_grimer_got_into_my_saddlebag"))
trainer(2, north, tough, L("cycling.finn"), 36,44, 3,4, {{66,28,62,2,69,193,279}, {56,28,72,2,154,116,69}, {66,28,62,2,69,193,279}},
    L("cycling.my_crew_can_lift_a_bike"), L("cycling.putting_it_down_gently_is_harder"))
trainer(3, north, tough, L("cycling.dale"), 33,43, 0,2, {{56,29,72,2,154,116,69}, {66,29,62,2,69,193,279}},
    L("cycling.you_got_past_that_sleeping_giant"), L("cycling.i_tried_ringing_my_bell_for"))
trainer(4, north, biker, L("cycling.rudy"), 31,42, 2,3, {{110,33,26,120,124,108,114}},
    L("cycling.my_partner_runs_on_fumes"), L("cycling.best_stay_upwind_of_us"))
trainer(5, north, tough, L("cycling.gene"), 28,41, 3,3, {{56,29,72,2,154,116,69}, {66,29,62,2,69,193,279}},
    L("cycling.last_one_up_the_hill_carries"), L("cycling.machop_likes_that_part_best"))
trainer(6, north, biker, L("cycling.walt"), 25,43, 3,4, {{110,28,26,108,124,123,33}, {109,28,26,108,124,123,33}, {110,28,26,108,124,123,33}},
    L("cycling.i_found_a_shortcut_through_a"), L("cycling.now_my_whole_gang_smells_like"))
trainer(7, slope, tough, L("cycling.leon"), 33,19, 2,4, {{56,29,72,2,154,116,69}, {57,29,72,154,116,69,99}},
    L("cycling.race_you_to_the_next_bend"), L("cycling.my_primeape_hates_coming_second"))
trainer(8, slope, tough, L("cycling.glen"), 32,16, 3,3, {{66,29,62,2,69,193,279}, {68,29,62,2,69,193,279}},
    L("cycling.we_train_with_the_wind_against"), L("cycling.now_for_the_ride_back_up"))
trainer(9, slope, biker, L("cycling.clay"), 30,18, 0,4, {{110,28,26,108,124,123,33}, {109,28,26,108,124,123,33}, {110,28,26,108,124,123,33}},
    L("cycling.did_you_see_that_cloud_behind"), L("cycling.no_rain_today_just_weezing"))
trainer(10, slope, biker, L("cycling.lyle"), 27,32, 2,3, {{89,33,1,50,124,107,103}},
    L("cycling.see_that_slick_on_the_road"), L("cycling.ill_get_a_mop"))
trainer(11, slope, biker, L("cycling.oren"), 39,34, 3,4, {{100,29,43,209,49,103,268}, {100,29,43,209,49,103,268}},
    L("cycling.those_red_lights_arent_reflectors"), L("cycling.they_spark_every_time_i_brake"))
trainer(12, slope, tough, L("cycling.hank"), 41,58, 2,2, {{67,33,62,69,193,279,233}},
    L("cycling.my_chain_snapped_want_a_battle"), L("cycling.machoke_just_tied_the_ends_together"))
trainer(13, slope, tough, L("cycling.bert"), 24,68, 3,3, {{56,26,72,2,154,116,69}, {56,26,72,2,154,116,69}, {68,26,62,2,69,193,279}, {66,26,62,2,69,193,279}},
    L("cycling.four_training_partners_pick_a_lane"), L("cycling.we_take_turns_leading_the_pack"))
trainer(14, slope, tough, L("cycling.cody"), 39,98, 3,4, {{57,29,72,154,116,69,99}, {67,29,62,2,69,193,279}},
    L("cycling.my_partners_keep_racing_each_other"), L("cycling.at_least_we_all_made_it"))
trainer(15, slope, biker, L("cycling.joel"), 27,98, 2,3, {{110,29,26,124,108,123,33}, {89,29,1,103,107,124,50}},
    L("cycling.hear_the_sea_below_us"), L("cycling.i_come_down_here_to_listen"))
trainer(16, slope, biker, L("cycling.rex"), 32,119, 1,3, {{109,25,26,108,124,123,33}, {110,25,26,108,124,123,33}, {109,25,26,108,124,123,33}, {109,25,26,108,124,123,33}, {110,25,26,108,124,120,33}},
    L("cycling.one_last_sprint_before_the_bend"), L("cycling.stay_on_the_road_it_turns"))
trainer(17, south, keeper, L("cycling.noel"), 42,23, 3,4, {{21,29,51,43,31,228,332}, {22,29,51,45,43,31,228}},
    L("cycling.i_can_spot_a_spearow_from"), L("cycling.fearow_spotted_you_first"))
trainer(18, south, keeper, L("cycling.evan"), 46,26, 2,4, {{85,34,50,228,31,161,99}},
    L("cycling.can_a_bird_outrun_a_bike"), L("cycling.dodrio_would_rather_run_than_fly"))
trainer(19, south, keeper, L("cycling.ivo"), 48,24, 2,4, {{21,26,51,43,31,228,332}, {21,26,51,43,31,228,332}, {22,26,51,45,43,31,228}, {21,26,51,43,31,228,332}},
    L("cycling.listen_for_the_leader_of_my"), L("cycling.one_low_call_and_three_high"))

-- The tree, like the other Kanto shortcuts, stays cut in this save.
actors.place {zone = north, id = "cutRoute16", sprite = moves.cutTreeSprite, x = 55, z = 201, dir = 1,
    when = function() return not state.cutRoute16 end,
    talk = function(actor)
        if moves.cut() and actor:Despawn() then state.cutRoute16 = true end
    end}

local function resident(zone, id, sprite, x, z, dir, text)
    actors.place {zone = zone, id = id, sprite = sprite, x = x, z = z, dir = dir,
        talk = function() Q.say(text) end}
end
actors.place {zone = 537, id = "fly-fearow", sprite = 4118, x = 10, z = 5, dir = 2,
    talk = function()
        Mod.Game.PlayCry(22)
        Q.say(L("cycling.fearow_spreads_its_wings_fwee_ow"))
    end}
actors.place {zone = 537, id = "fly-pilot", sprite = 14, x = 5, z = 5, dir = 3,
    talk = function()
        if not state.gotHM02 and not Q.player:hasItem(items.hm02) then
            Q.say(L("cycling.you_found_my_little_hideaway_fearow"))
            if not Q.player:receiveItem(items.hm02) then Q.say(L("cycling.make_room_in_your_bag_for")) return end
            state.gotHM02 = true
            Q.say(L("cycling.you_received_hm02_it_teaches_fly"))
            Q.reward(items.hm02, L("cycling.hm02_fly"), L("cycling.route_16"))
        end
        if not moves.canUseFieldMove(19) then
            Q.say(L("cycling.youll_need_the_thunder_badge_from"))
        else
            Q.say(L("cycling.pick_fly_in_the_pok_mon"))
        end
    end}

-- Both gates face east. Seal the entire west approach, including the edges
-- off the carpet. Keep the exit clear for a stranded rider coming from the west.
local P = require("mods.progression-kit.progression")
local riding = P.define("cycling.bicycle", {{label=L("cycling.bring_a_bicycle"), test=function()
    return Q.player:hasItem(items.bicycle)
end}})
local function gate(zone, first, last)
    local map = Q.map(zone)
    local west
    local function closed() return not west and not riding() end
    local barrier = World.line(5, first, last-first+1, true, closed)
    actors.onEnter(zone, function()
        local pos = Q.player:position()
        if not pos then return false end
        west = pos.x < 6
        return barrier()
    end)
    local function check()
        if Q.player:hasItem(items.bicycle) then
            Q.say(L("cycling.youve_got_your_bicycle_keep_an"))
        else
            Q.say(L("cycling.cycling_road_is_for_bicycles_only"))
        end
    end
    if zone == 543 then
        actors.onTalk(map:npc(0), check)
    else
        actors.place {zone = zone, id = "cycling-guard", sprite = 72, x = 7, z = 9, dir = 1, talk = check}
    end
    local guard = zone == 543 and map:npc(0) or "cycling-guard"
    local function stop() speak(guard, check) end
    for z = first, last do map:onInteract(5, z, stop, closed) end
    map:onStep(function(e)
        if e.x ~= 6 or e.z < first or e.z > last then return end
        if west then
            west = false
            barrier()
        elseif closed() then
            Q.run("cycling-check", stop)
        end
    end)
end
gate(538, 9, 13)
gate(543, 4, 11) -- Bookshelves close the passage at (5,3).
resident(538, "cycling-walker", 44, 8, 4, 2, L("cycling.the_north_path_is_open_to"))
resident(718, "cycling-boy", 8, 7, 5, 2, L("cycling.my_girlfriend_and_i_have_matching"))
resident(718, "cycling-girl", 9, 5, 6, 3, L("cycling.were_taking_our_new_bikes_down"))
actors.place {zone = 720, id = "cycling-trader", sprite = 12, x = 9, z = 6, dir = 2,
    talk = function()
        if state.tradedMarc then Q.say(L("cycling.my_new_friend_loves_the_river")) return end
        if Q.ask(L("cycling.would_you_trade_a_golduck_or")) ~= 1 then return end
        local mon = Q.choosePokemon(L("cycling.choose_a_golduck_or_slowbro"), function(m)
            return L("cycling.1_lv_2", (m:Name() or L("cycling.pok_mon")), m.level)
        end)
        if not mon then return end
        if mon.species ~= 80 and mon.species ~= 55 then Q.say(L("cycling.i_need_a_golduck_or_slowbro")) return end
        if not mon:Trade {wanted = mon.species, species = 108, trainer = L("cycling.toby"), trainerId = 50720,
            female = false, nickname = "MARC"} then
            Q.say(L("cycling.the_trade_didnt_go_through_check"))
            return
        end
        state.tradedMarc = true
        Q.say(L("cycling.you_received_marc_a_lickitung"))
    end}

local groundItem = require("systems.field.pickup")
local function hidden(x, z, flag, item, name)
    groundItem(slope, flag, x, z + origin[slope], item, name, {
        hidden = true, location = L("cycling.cycling_road"), message = L("cycling.you_found_a_1_by_the", name),
    })
end
hidden(37, 14, "cyclingCandy", 50, L("cycling.rare_candy"))
hidden(27, 45, "cyclingRestore", 23, L("cycling.full_restore"))
hidden(42, 72, "cyclingPPUp", 51, L("cycling.pp_up"))
hidden(25, 91, "cyclingRevive", 29, L("cycling.max_revive"))
hidden(30, 121, "cyclingElixir", 41, L("cycling.max_elixir"))

local function sign(zone, x, z, text)
    Q.map(zone):onInteract(x, z + origin[zone], function() Q.say(text) end)
end
sign(north, 28, 47, L("cycling.cycling_road_follow_route_17_south"))
sign(south, 13, 7, L("cycling.route_18_north_to_cycling_road"))
sign(south, 39, 17, L("cycling.end_of_cycling_road_walk_your"))
sign(south, 54, 17, L("cycling.route_18_fuchsia_city_is_just"))
sign(slope, 34, 47, L("cycling.route_17_celadon_city_to_fuchsia"))
sign(slope, 34, 62, L("cycling.trainer_tips_even_two_pok_mon"))
sign(slope, 34, 77, L("cycling.trainer_tips_pull_over_to_the"))
sign(slope, 34, 92, L("cycling.keep_the_road_clean_throw_pok"))
sign(slope, 34, 111, L("cycling.end_of_the_slope_ahead_watch"))

local observe = require("zones.routes.lookout")
local function view(zone, x, scene, text)
    Q.map(zone):onInteract(x, 3, function() observe(scene, text) end)
end
view(718, 4, "store", L("cycling.celadon_department_store"))
view(718, 8, "road", L("cycling.cycling_road_stretches_south"))
view(720, 6, "pallet", L("cycling.the_rooftops_of_pallet_town"))
view(720, 11, "swim", L("cycling.swimmers_are_heading_out_to_sea"))

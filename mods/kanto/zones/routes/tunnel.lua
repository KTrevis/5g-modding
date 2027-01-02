local L = require("campaign.kanto_text")
local World = require("mods.world-kit.world")
local effects = require("mods.visual-effects.field")
local Trainer = require("systems.trainers.trainer")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local state, actors = Q.data, require("characters.actors")
local FLOOR, LOWER = 512, 513

local lights = {
    [FLOOR] = {radius=36, falloff=41, edge=0x101b33},
    [LOWER] = {radius=32, falloff=40, edge=0x080e21},
}
local moves = require("systems.field.field_moves")

local function offerLight()
    if state.tunnelLit then return end
    if not moves.flash(L("tunnel.use_flash_to_light_both_floors")) then return end
    state.tunnelLit = true
end

-- Keep the light across ladders and saves, but never across separate visits.
local floors = {FLOOR, LOWER}
local inside = World.group(floors, function() state.tunnelLit = nil end)
for _, zone in ipairs(floors) do
    Q.map(zone):onEnter(function(from)
        effects.radialLight(not state.tunnelLit and lights[zone] or nil)
        if not inside(from) and not state.tunnelLit then
            Q.run("tunnel-flash", offerLight)
        end
    end)
end

actors.place {zone = FLOOR, id = "tunnelGuide", sprite = 67, x = 27, z = 16, dir = 2,
    talk = function()
        Q.say(L("tunnel.the_first_ladder_is_east_keep"))
        if not state.tunnelLit and not moves.flashUser() then
            Q.say(L("tunnel.with_tm70_and_the_boulder_badge"))
        else
            offerLight()
        end
    end}
Q.map(FLOOR):onInteract(22, 45, function()
    Q.say(L("tunnel.south_entrance_follow_route_10_downhill"))
    offerLight()
end)

local hiker, scout, researcher = {64, 74}, {15, 3}, {73, 52}
local function trainer(zone, index, kind, name, x, z, dir, range, party, before, defeat, after)
    Trainer.place {zone = zone, id = "beatTunnel" .. index,
        x = x, z = z, dir = dir, sight = range, sprite = kind[1],
        name = name, class = kind[2], party = party,
        before = before, after = after, defeat = defeat}
end

trainer(FLOOR, 1, researcher, L("tunnel.eli"), 32, 21, 3, 3, {{104,23,69,125,29,43,116}, {79,23,12,33,45,55,93}},
    L("tunnel.hear_that_tapping_cubone_is_counting"), L("tunnel.we_lost_count"), L("tunnel.try_tapping_twice_the_echo_answers"))
trainer(FLOOR, 2, hiker, L("tunnel.flint"), 50, 18, 3, 3, {{74,21,69,222,88,300,111}, {75,21,69,222,88,300,111}},
    L("tunnel.which_of_these_boulders_can_roll"), L("tunnel.both_rolled_right_back"), L("tunnel.the_ladder_behind_me_goes_down"))
trainer(FLOOR, 3, hiker, L("tunnel.cairn"), 12, 17, 3, 3, {{95,20,69,103,20,88,106}, {95,20,69,103,20,88,106}, {74,20,69,111,300,88,222}},
    L("tunnel.wait_that_ledge_is_my_onixs"), L("tunnel.hes_tucked_it_in_now"), L("tunnel.onix_sleeps_in_a_spiral_to"))
trainer(FLOOR, 4, hiker, L("tunnel.alden"), 17, 23, 3, 3, {{74,19,69,111,300,88,222}, {66,19,62,43,116,2,69}, {74,19,69,111,300,88,222}, {74,19,69,111,300,88,222}},
    L("tunnel.were_hauling_spare_rungs_how_strong"), L("tunnel.you_could_carry_the_whole_ladder"), L("tunnel.our_next_repair_is_southeast_of"))
trainer(FLOOR, 5, scout, L("tunnel.pia"), 51, 36, 2, 4, {{69,22,34,35,79,77,78}, {35,22,56,47,3,266,107}},
    L("tunnel.my_partners_dance_when_the_wind"), L("tunnel.the_wind_changed"), L("tunnel.feel_that_draft_it_comes_from"))
trainer(FLOOR, 6, scout, L("tunnel.jill"), 39, 41, 2, 3, {{52,20,53,10,45,44,6}, {43,20,34,230,77,78,79}, {16,20,51,28,16,98,18}},
    L("tunnel.did_you_drop_a_coin_meowth"), L("tunnel.all_yours_oh_its_a_pebble"), L("tunnel.even_a_pebble_glitters_down_here"))
trainer(FLOOR, 7, scout, L("tunnel.bea"), 23, 46, 3, 3, {{16,19,51,28,16,98,18}, {19,19,50,33,39,98,158}, {19,19,50,33,39,98,158}, {69,19,34,35,79,77,78}},
    L("tunnel.lets_race_the_last_stretch"), L("tunnel.you_made_it_first"), L("tunnel.lavender_town_is_just_down_the"))

trainer(LOWER, 8, scout, L("tunnel.reed"), 43, 41, 2, 2, {{39,21,56,111,1,50,205}, {16,21,51,28,16,98,18}, {52,21,53,10,45,44,6}},
    L("tunnel.shh_jigglypuff_is_testing_the_acoustics"), L("tunnel.what_a_finale"), L("tunnel.the_long_way_around_starts_to"))
trainer(LOWER, 9, hiker, L("tunnel.cliff"), 29, 49, 3, 3, {{66,20,62,43,116,2,69}, {95,20,69,103,20,88,106}},
    L("tunnel.this_seam_runs_for_miles_lets"), L("tunnel.you_struck_gold"), L("tunnel.the_seam_turns_north_at_the"))
trainer(LOWER, 10, researcher, L("tunnel.ivo"), 34, 42, 3, 3, {{79,25,12,45,55,93,50}},
    L("tunnel.i_timed_slowpokes_last_attack_care"), L("tunnel.thirty_seconds_to_spare"), L("tunnel.i_think_its_still_deciding_what"))
trainer(LOWER, 11, researcher, L("tunnel.jules"), 51, 30, 2, 3, {{4,22,66,45,52,232,108}, {104,22,69,125,29,43,116}},
    L("tunnel.look_at_the_shadows_our_team"), L("tunnel.that_one_looked_like_a_dragon"), L("tunnel.a_tiny_flame_makes_a_huge"))
trainer(LOWER, 12, hiker, L("tunnel.wade"), 39, 20, 3, 3, {{74,21,69,222,88,300,111}, {74,21,69,222,88,300,111}, {75,21,69,222,88,300,111}},
    L("tunnel.stand_clear_here_comes_my_rolling"), L("tunnel.stopped_cold"), L("tunnel.a_few_steps_north_and_youre"))
trainer(LOWER, 13, researcher, L("tunnel.bert"), 32, 25, 2, 2, {{79,20,12,33,45,55,93}, {79,20,12,33,45,55,93}, {79,20,12,33,45,55,93}},
    L("tunnel.three_slowpoke_and_not_one_of"), L("tunnel.now_theyre_all_awake"), L("tunnel.walk_west_then_skirt_the_wall"))
trainer(LOWER, 14, scout, L("tunnel.ada"), 19, 26, 2, 3, {{43,22,34,230,77,78,79}, {1,22,65,22,77,79,75}},
    L("tunnel.im_taking_these_two_out_for"), L("tunnel.time_for_a_picnic"), L("tunnel.the_last_ladder_is_in_the"))
trainer(LOWER, 15, hiker, L("tunnel.rory"), 12, 19, 2, 2, {{74,25,69,222,88,300,111}},
    L("tunnel.last_stop_for_a_battle_below"), L("tunnel.up_you_go"), L("tunnel.at_the_top_head_south_until"))

local specialists = require("characters.move_specialists")
actors.place {zone=LOWER, id="tunnel-rock-slide", sprite=0x312A, x=12, z=48, dir=1,
    talk=specialists.tutor("taughtRockSlide", 157, L("tunnel.rock_slide"),
        L("tunnel.a_shower_of_rocks_can_make"), specialists.machine(157))}

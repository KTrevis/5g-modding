local L = require("campaign.kanto_text")
local Trainer = require("systems.trainers.trainer")
local Q = require("mods.scenario-kit.quest")
local state, actors = Q.data, require("characters.actors")
local moves = require("systems.field.field_moves")
local items = require("data.items")
local classes = require("data.classes")
local road, river = Q.map(514), Q.map(509)

-- The fence funnels both approaches onto a single tile east of Cerulean.
actors.place {zone = 514, id = "route9Tree", x = 195, z = 81, sprite = moves.cutTreeSprite, dir = 1,
    when = function() return not state.cutRoute9 end,
    talk = function(actor)
        if moves.cut() and actor:Despawn() then state.cutRoute9 = true end
    end}

road:onInteract(222, 80, function()
    Q.say(L("east.route_9_cerulean_city_to_the"))
end)
river:onInteract(272, 94, function()
    Q.say(L("east.rock_tunnel_north_entrance_bring_flash"))
end)
river:onInteract(269, 145, function()
    Q.say(L("east.rock_tunnel_south_entrance_both_trails"))
end)

local groundItem = require("systems.field.pickup")
local function treasure(map, flag, x, z, item, name, visible)
    groundItem(map == road and 514 or 509, flag, x, z, item, name, {
        hidden = not visible, location = map == road and L("east.route_9") or L("east.route_10"),
    })
end
treasure(road, "route9Teleport", 206, 90, items.tm30, L("east.tm30_teleport"), true)
treasure(road, "route9Ether", 215, 78, 38, L("east.an_ether"))
treasure(river, "route10SuperPotion", 269, 94, 26, L("east.a_super_potion"))
treasure(river, "route10MaxEther", 266, 147, 39, L("east.a_max_ether"))

-- Positions here are local to the two plans in matrix 281. Stop each
-- sight line before the next ledge, fence, building or other trainer.
local function trainer(route, index, kind, name, x, z, dir, range, party, before, after)
    local zone = route == 9 and 514 or 509
    x, z = x + (route == 9 and 192 or 256), z + 64
    Trainer.place {zone = zone, id = "beatRoute" .. route .. "Trainer" .. index,
        x = x, z = z, dir = dir, sight = range, sprite = kind[1],
        name = name, class = kind[2], party = party,
        before = before, after = after}
end

local girl, boy, hiker, bug, scientist = {31,49}, {30,50}, {64,74}, {0x3129,classes.bugCatcher}, {73,52}

trainer(9, 1, girl, L("east.ivy"), 15,18, 2,3, {{43,18,34,230,77,78,79}, {69,18,34,74,35,79,77}, {43,18,34,230,77,78,79}, {69,18,34,74,35,79,77}},
    L("east.my_team_grows_in_pairs_can"), L("east.next_time_ill_mix_up_the"))
trainer(9, 2, boy, L("east.ashby"), 22,23, 2,3, {{58,21,22,46,52,43,316}, {4,21,66,45,52,232,108}},
    L("east.these_two_kept_our_camp_warm"), L("east.theres_a_ball_below_the_ledge"))
trainer(9, 3, boy, L("east.dale"), 24,26, 3,2, {{19,19,50,33,39,98,158}, {27,19,8,10,111,28,40}, {23,19,22,35,43,40,44}, {27,19,8,10,111,28,40}},
    L("east.four_sets_of_tracks_and_only"), L("east.digletts_trail_is_the_easy_one"))
trainer(9, 4, girl, L("east.cleo"), 27,16, 3,2, {{52,23,53,10,45,44,6}},
    L("east.meowth_keeps_digging_around_the_ledges"), L("east.try_searching_the_west_end_of"))
trainer(9, 5, hiker, L("east.flint"), 35,20, 2,3, {{66,20,62,43,116,2,69}, {95,20,69,103,20,88,106}},
    L("east.steady_feet_show_me_your_stance"), L("east.take_the_path_above_the_ledges"))
trainer(9, 6, hiker, L("east.bert"), 39,23, 2,3, {{74,20,69,111,300,88,222}, {66,20,62,43,116,2,69}, {74,20,69,111,300,88,222}},
    L("east.i_brought_two_rocks_and_a"), L("east.my_turn_to_carry_the_packs"))
trainer(9, 7, bug, L("east.wes"), 44,17, 2,2, {{15,19,68,31,116}, {15,19,68,31,116}},
    L("east.hear_that_hum_both_of_them"), L("east.they_sound_louder_when_they_fly"))
trainer(9, 8, hiker, L("east.doug"), 55,16, 0,2, {{74,21,69,222,88,300,111}, {95,21,69,106,88,20,103}},
    L("east.i_train_on_the_steepest_part"), L("east.keep_east_along_the_top_the"))
trainer(9, 9, bug, L("east.pip"), 58,10, 1,2, {{10,20,19,33,81}, {13,20,19,40,81}, {48,20,14,193,48,93,77}},
    L("east.one_of_my_bugs_can_see"), L("east.venonat_spots_every_little_light_in"))

trainer(10, 1, scientist, L("east.watts"), 27,54, 2,4, {{111,29,31,23,31,184,350}, {108,29,20,111,282,23,35}},
    L("east.my_meter_just_spiked_lets_test"), L("east.even_here_i_can_hear_the"))
trainer(10, 2, hiker, L("east.glen"), 9,82, 0,2, {{74,21,69,222,88,300,111}, {95,21,69,106,88,20,103}},
    L("east.how_about_one_last_climb_before"), L("east.i_can_see_the_tower_from"))
trainer(10, 3, scientist, L("east.reed"), 2,86, 0,4, {{104,20,69,39,125,29,43}, {79,20,12,33,45,55,93}},
    L("east.ive_timed_every_echo_on_this"), L("east.even_slowpoke_heard_that"))
trainer(10, 4, girl, L("east.luz"), 14,20, 2,3, {{25,20,9,86,98,104,21}, {35,20,56,227,47,3,266}},
    L("east.pikachu_lights_the_path_clefairy_sets"), L("east.need_a_rest_the_pok_mon"))
trainer(10, 5, hiker, L("east.gran"), 14,36, 0,3, {{95,19,69,103,20,88,106}, {75,19,69,111,300,88,222}},
    L("east.lets_see_how_you_handle_a"), L("east.flash_helps_in_the_tunnel_ask"))
trainer(10, 6, girl, L("east.wren"), 10,91, 3,3, {{16,21,51,28,16,98,18}, {17,21,51,28,16,98,18}},
    L("east.my_birds_always_race_me_to"), L("east.follow_their_shadows_south_youre_almost"))

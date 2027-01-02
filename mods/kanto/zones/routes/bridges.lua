local L = require("campaign.kanto_text")
local classes = require("data.classes")
local Trainer = require("systems.trainers.trainer")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local state, actors = Q.data, require("characters.actors")
local items = require("data.items")
local moves = require("systems.field.field_moves")

-- Zone and origin of each outdoor plan in the Kanto matrix.
local routes = {
    [12] = {524,256,192}, [13] = {527,192,320},
    [14] = {530,192,352}, [15] = {533,128,352},
}
local fisher, camper, rocker = {12574,29}, {0x312A,classes.camper}, {56,30}
local keeper, girl, beauty, biker = {30,50}, {31,49}, {84,65}, {62,72}

local function trainer(route, index, kind, name, x, z, dir, range, party, before, after)
    local origin = routes[route]
    x, z = x + origin[2], z + origin[3]
    Trainer.place {zone = origin[1], id = "beatRoute" .. route .. "Trainer" .. index,
        x = x, z = z, dir = dir, sight = range, sprite = kind[1],
        name = name, class = kind[2], party = party,
        before = before, after = after}
end

trainer(12,1,fisher,L("bridges.ned"), 15,25, 2,4, {{118,22,33,39,346,48,30}, {60,22,11,145,95,55,3}, {118,22,33,39,346,48,30}},
    L("bridges.watch_the_float_a_tiny_tug"), L("bridges.three_bites_in_one_morning_i"))
trainer(12,2,fisher,L("bridges.hank"), 6,39, 0,4, {{118,27,33,346,48,30,175}},
    L("bridges.one_cast_one_catch_one_battle"), L("bridges.a_single_fish_kept_me_busy"))
trainer(12,3,camper,L("bridges.glen"), 15,97, 2,3, {{32,29,38,24,40,30,270}, {33,29,38,24,40,30,270}},
    L("bridges.mind_the_spikes_when_you_walk"), L("bridges.the_little_one_chewed_through_my"))
trainer(12,4,rocker,L("bridges.lars"), 13,87, 2,5, {{100,29,43,103,49,209,120}, {101,29,43,103,49,209,120}},
    L("bridges.can_you_hear_my_amp_from"), L("bridges.one_spark_and_the_whole_thing"))
trainer(12,5,fisher,L("bridges.neil"), 15,43, 1,3, {{129,24,33,150,33}, {129,24,33,150,33}},
    L("bridges.two_fish_jumped_right_into_my"), L("bridges.think_theyll_ever_learn_to_do"))
trainer(12,6,fisher,L("bridges.finn"), 7,48, 3,4, {{60,21,11,145,95,55,3}, {90,21,75,33,110,333,48}, {118,21,33,39,346,48,30}, {116,21,33,145,108,43}},
    L("bridges.i_try_a_different_bait_on"), L("bridges.horsea_went_for_the_bit_of"))
trainer(12,7,fisher,L("bridges.chip"), 13,105, 3,4, {{72,24,29,40,48,132,51}, {118,24,33,346,48,30,175}},
    L("bridges.my_line_snagged_on_something_soft"), L("bridges.those_tentacles_nearly_tied_my_rod"))

trainer(13,1,keeper,L("bridges.perry"), 76,14, 3,5, {{16,29,51,16,98,18,17}, {17,29,51,16,98,18,17}},
    L("bridges.watch_my_birds_skim_the_water"), L("bridges.their_wings_barely_touched_the_waves"))
trainer(13,2,girl,L("bridges.maya"), 71,15, 3,3, {{16,24,51,28,16,98,18}, {52,24,53,10,45,44,6}, {19,24,50,39,98,158,116}, {25,24,9,86,98,104,21}, {52,24,53,10,45,44,6}},
    L("bridges.everyone_picked_a_different_way_through"), L("bridges.counting_tails_is_easier_than_counting"))
trainer(13,3,girl,L("bridges.gail"), 40,10, 2,4, {{60,30,11,95,55,3,240}, {60,30,11,95,55,3,240}},
    L("bridges.i_can_tell_my_twins_apart"), L("bridges.the_sleepy_one_always_yawns_first"))
trainer(13,4,girl,L("bridges.jo"), 39,12, 2,3, {{16,27,51,16,98,18,17}, {52,27,53,45,44,6,185}, {16,27,51,16,98,18,17}, {17,27,51,16,98,18,17}},
    L("bridges.my_cat_thinks_it_belongs_in"), L("bridges.it_waits_for_the_others_to"))
trainer(13,5,girl,L("bridges.lena"), 88,9, 1,5, {{118,28,33,346,48,30,175}, {60,28,11,95,55,3,240}, {116,28,33,145,108,43,55}},
    L("bridges.i_brought_a_little_bit_of"), L("bridges.the_tide_is_coming_in_i"))
trainer(13,6,keeper,L("bridges.reed"), 9,8, 3,5, {{21,25,51,43,31,228,332}, {16,25,51,16,98,18,17}, {16,25,51,16,98,18,17}, {21,25,51,43,31,228,332}, {21,25,51,43,31,228,332}},
    L("bridges.a_whistle_brings_the_whole_flock"), L("bridges.it_took_weeks_to_teach_them"))
trainer(13,7,beauty,L("bridges.vera"), 46,12, 3,4, {{19,27,50,98,158,116,228}, {25,27,9,98,104,21,85}, {19,27,50,98,158,116,228}},
    L("bridges.keep_an_eye_on_the_tail"), L("bridges.the_zigzag_gives_it_away"))
trainer(13,8,beauty,L("bridges.faye"), 54,12, 3,4, {{35,29,56,266,107,111,118}, {52,29,53,45,44,6,185}},
    L("bridges.one_likes_moonlight_the_other_likes"), L("bridges.we_go_looking_for_treasure_after"))
trainer(13,9,biker,L("bridges.bert"), 9,10, 3,4, {{109,28,26,108,124,123,139}, {109,28,26,108,124,123,33}, {109,28,26,108,124,123,33}},
    L("bridges.you_followed_that_trail_of_smoke"), L("bridges.i_promise_my_bike_runs_clean"))
trainer(13,10,keeper,L("bridges.ari"), 9,16, 3,5, {{16,26,51,16,98,18,17}, {17,26,51,28,16,98,18}, {21,26,51,43,31,228,332}, {22,26,51,45,43,31,228}},
    L("bridges.two_pairs_of_wings_against_two"), L("bridges.they_race_each_other_all_the"))

trainer(14,1,keeper,L("bridges.sol"), 11,3, 1,4, {{16,28,51,16,98,18,17}, {84,28,50,228,31,161,99}, {17,28,51,16,98,18,17}},
    L("bridges.the_early_bird_gets_the_first"), L("bridges.weve_been_up_since_dawn"))
trainer(14,2,keeper,L("bridges.ed"), 18,5, 1,4, {{16,26,51,16,98,18,17}, {21,26,51,43,31,228,332}, {16,26,51,16,98,18,17}, {22,26,51,45,43,31,228}},
    L("bridges.do_you_hear_four_different_calls"), L("bridges.two_voices_sound_almost_the_same"))
trainer(14,3,keeper,L("bridges.cal"), 12,8, 1,4, {{17,29,51,16,98,18,17}, {22,29,51,45,43,31,228}},
    L("bridges.which_beak_looks_sharper"), L("bridges.a_strong_wing_matters_just_as"))
trainer(14,4,keeper,L("bridges.ray"), 16,14, 0,4, {{21,28,51,43,31,228,332}, {84,28,50,228,31,161,99}, {22,28,51,45,43,31,228}},
    L("bridges.try_running_into_a_headwind"), L("bridges.doduo_runs_faster_than_i_can"))
trainer(14,5,keeper,L("bridges.lee"), 21,16, 2,5, {{83,33,51,31,282,210,14}},
    L("bridges.that_stalk_is_a_sword_in"), L("bridges.we_look_for_a_fresh_stalk"))
trainer(14,6,keeper,L("bridges.ben"), 6,24, 0,4, {{21,29,51,43,31,228,332}, {22,29,51,45,43,31,228}},
    L("bridges.this_bend_is_perfect_for_a"), L("bridges.the_wind_changes_just_above_the"))
trainer(14,7,biker,L("bridges.mac"), 9,18, 1,4, {{109,26,26,108,124,123,33}, {109,26,26,108,124,123,33}, {88,26,1,103,107,124,50}, {109,26,26,108,124,123,33}},
    L("bridges.youre_on_our_practice_track"), L("bridges.we_ride_single_file_around_that"))
trainer(14,8,biker,L("bridges.dale"), 10,13, 3,3, {{88,28,1,103,107,124,50}, {88,28,1,103,107,124,50}, {109,28,26,108,124,123,33}},
    L("bridges.my_tires_keep_sticking_together"), L("bridges.i_should_keep_grimer_out_of"))
trainer(14,9,biker,L("bridges.rick"), 19,19, 2,5, {{109,29,26,108,124,123,33}, {89,29,1,103,107,124,50}},
    L("bridges.bet_you_cant_get_past_my"), L("bridges.all_clear_take_the_road_west"))
trainer(14,10,biker,L("bridges.hugh"), 11,15, 3,2, {{109,29,26,108,124,123,33}, {88,29,1,103,107,124,50}},
    L("bridges.a_little_dirt_never_hurt_a"), L("bridges.maybe_a_little_less_next_time"))

trainer(15,1,girl,L("bridges.nora"), 43,19, 1,3, {{44,28,34,77,78,79,51}, {43,28,34,77,78,79,51}, {43,28,34,77,78,79,51}},
    L("bridges.i_picked_a_shady_spot_for"), L("bridges.their_leaves_perk_up_at_sunset"))
trainer(15,2,girl,L("bridges.amy"), 58,20, 2,4, {{25,29,9,98,104,21,85}, {26,29,9,84,39,98,85}},
    L("bridges.my_partners_can_light_the_road"), L("bridges.they_like_to_flash_their_cheeks"))
trainer(15,3,keeper,L("bridges.will"), 31,22, 0,3, {{17,26,51,28,16,98,18}, {83,26,51,43,31,282,210}, {84,26,50,228,31,161,99}, {16,26,51,16,98,18,17}},
    L("bridges.four_birds_and_five_heads_want"), L("bridges.one_always_looks_the_other_way"))
trainer(15,4,keeper,L("bridges.jay"), 35,22, 0,3, {{85,28,50,228,31,161,99}, {84,28,50,228,31,161,99}, {84,28,50,228,31,161,99}},
    L("bridges.my_runners_are_ready_are_you"), L("bridges.three_heads_make_for_a_noisy"))
trainer(15,5,beauty,L("bridges.ivy"), 53,22, 0,3, {{17,29,51,16,98,18,17}, {40,29,56,47,50,111,3}},
    L("bridges.feel_how_soft_their_feathers_and"), L("bridges.we_spend_hours_brushing_out_the"))
trainer(15,6,beauty,L("bridges.rose"), 41,18, 3,4, {{1,29,65,77,79,75,230}, {2,29,65,77,79,75,230}},
    L("bridges.see_that_big_bud_its_nearly"), L("bridges.i_wonder_what_color_the_flower"))
trainer(15,7,biker,L("bridges.dan"), 50,19, 1,3, {{109,25,26,108,124,123,33}, {109,25,26,108,124,123,33}, {110,25,26,108,124,123,33}, {109,25,26,108,124,123,33}, {88,25,1,107,124,50,1}},
    L("bridges.you_made_it_through_the_haze"), L("bridges.i_should_give_the_others_a"))
trainer(15,8,biker,L("bridges.phil"), 46,22, 0,3, {{109,28,26,108,124,123,33}, {88,28,1,103,107,124,50}, {110,28,26,108,124,123,33}},
    L("bridges.think_you_can_handle_the_last"), L("bridges.the_rest_is_downhill_to_the"))
trainer(15,9,girl,L("bridges.beth"), 37,13, 3,4, {{35,33,56,107,111,118,322}},
    L("bridges.its_so_quiet_up_here_we"), L("bridges.clefairy_needs_a_little_more_practice"))
trainer(15,10,girl,L("bridges.tess"), 20,22, 0,3, {{69,29,34,79,77,78,51}, {43,29,34,77,78,79,51}, {114,29,34,74,77,22,20}},
    L("bridges.watch_your_ankles_in_the_tall"), L("bridges.the_vines_curl_around_anything_that"))

actors.place {zone = 714, id = "bridge-watch", sprite = 72, x = 6, z = 8, dir = 3,
    talk = function() Q.say(L("bridges.take_the_stairs_for_a_view")) end}
local function fuchsiaWatch()
    Q.say(L("bridges.filling_out_your_pok_dex_professor"))
end
actors.onTalk(Q.map(716):npc(0), fuchsiaWatch)
Q.map(716):onInteract(7, 5, fuchsiaWatch)
local observe = require("zones.routes.lookout")
local function binoculars(zone, x, z, scene, text)
    Q.map(zone):onInteract(x, z, function() observe(scene, text) end)
end
binoculars(715, 5,4, "fish", L("bridges.a_huge_bite_on_silence_bridge"))
binoculars(715, 9,4, "tower", L("bridges.pok_mon_tower_in_lavender_town"))
binoculars(717, 5,3, "bird", L("bridges.a_blue_bird_over_the_sea"))
binoculars(717, 9,3, "island", L("bridges.an_island_in_the_southern_sea"))
local function view(zone, x, z, text)
    Q.map(zone):onInteract(x, z, function() Q.say(text) end)
end
view(524, 271,199, L("bridges.route_12_lavender_town_to_the"))
view(524, 269,255, L("bridges.silence_bridge_please_keep_quiet_angler"))
view(527, 259,335, L("bridges.route_13_north_to_silence_bridge"))
view(527, 211,335, L("bridges.trainer_tips_check_the_ground_just"))
view(527, 255,329, L("bridges.trainer_tips_a_winding_path_can"))
view(527, 239,337, L("bridges.route_14_leads_south_then_west"))
view(533, 165,371, L("bridges.route_15_fuchsia_city_is_just"))

local function give(flag, item, name, subtitle)
    if not Q.player:receiveItem(item) then
        Q.say(L("bridges.your_bag_is_full_come_back"))
        return false
    end
    state[flag] = true
    Q.say(L("bridges.you_received_the_1", name))
    Q.reward(item, name, subtitle, items.keyItemJingle)
    return true
end
actors.place {zone = 715, id = "bridge-swift", sprite = 31, x = 5, z = 7, dir = 1, talk = function()
    if not state.gotTM39 then
        Q.say(L("bridges.i_come_here_to_look_at"))
        if not give("gotTM39", items.tm39, L("bridges.tm39"), L("bridges.swift")) then return end
    end
    Q.say(L("bridges.swift_sends_out_a_shower_of"))
end}
-- Each Magikarp keeps its length when it levels up or changes owners.
-- The field API exposes personality, not individual values.
local function measure()
    local record = state.magikarpRecord or 0
    local prompt = record == 0 and L("bridges.i_keep_a_fishing_log") or L("bridges.my_record_is_1_mm", record)
    if Q.ask(L("bridges.1_shall_we_measure_a_magikarp", prompt)) ~= 1 then return end
    local fish, why = Q.choosePokemon(L("bridges.which_magikarp"), function(mon)
        if mon.isEgg == 0 and mon.species == 129 then return L("bridges.1_lv_2", mon:Name(), mon.level) end
    end)
    if why == "empty" then return Q.say(L("bridges.bring_a_magikarp_in_your_party")) end
    if not fish then return end
    local size = 600 + ((fish.personality ~ (fish.personality >> 16)) % 601)
    Q.say(L("bridges.from_its_nose_to_the_tip", size))
    if size == record then return Q.say(L("bridges.an_exact_tie_can_you_reel")) end
    if size < record then return Q.say(L("bridges.just_1_mm_short_keep_fishing", (record - size))) end
    if not Q.player:receiveItem(6) then return Q.say(L("bridges.your_bag_is_full_bring_that")) end
    state.magikarpRecord = size
    Q.say(L("bridges.a_new_record_heres_a_net"))
    Q.reward(6, L("bridges.net_ball"), L("bridges.fishing_record"))
end

actors.place {zone = 525, id = "bridge-angler", sprite = 12574, x = 4, z = 6, dir = 1, talk = function()
    if not state.gotSuperRod and not Q.player:hasItem(items.superRod) then
        if Q.ask(L("bridges.my_brothers_and_i_fish_all")) ~= 1 then
            Q.say(L("bridges.you_can_still_enjoy_the_view"))
            return
        end
        Q.say(L("bridges.try_my_spare_rod_it_can"))
        if not give("gotSuperRod", items.superRod, L("bridges.super_rod"), L("bridges.route_12")) then return end
        return Q.say(L("bridges.face_the_water_to_cast_bring"))
    end
    measure()
end}
actors.place {zone = 717, id = "bridge-aide", sprite = 12576, x = 4, z = 6, dir = 1, talk = function()
    if not state.gotExpShare then
        if Q.ask(L("bridges.im_professor_oaks_aide_have_you")) ~= 1 then return end
        local count = 0
        for species = 1, 151 do
            local caught = G.DexCaught(species)
            if caught ~= 0 and caught ~= 1 then Q.say(L("bridges.i_cant_read_the_records_right")) return end
            count = count + caught
        end
        if count < 50 then
            Q.say(L("bridges.youve_caught_1_species_only_2", count, (50 - count)))
            return
        end
        Q.say(L("bridges.1_different_species_professor_oak_asked", count))
        if not give("gotExpShare", items.expShare, L("bridges.exp_share"), L("bridges.route_15")) then return end
    end
    Q.say(L("bridges.let_a_pok_mon_hold_it"))
end}

local groundItem = require("systems.field.pickup")
local function treasure(zone, x, z, flag, item, name, hidden)
    groundItem(zone, flag, x, z, item, name, {
        hidden = hidden, location = hidden and L("bridges.hidden_item") or L("bridges.kanto"),
    })
end
treasure(524, 272,223, "gotTM16", items.tm16, L("bridges.tm16_pay_day"))
treasure(524, 262,286, "route12Iron", 47, L("bridges.an_iron"))
treasure(533, 141,368, "gotTM20", items.tm20, L("bridges.tm20_rage"))
treasure(524, 258,255, "route12Potion", 25, L("bridges.a_hyper_potion"), true)
treasure(527, 210,335, "route13Calcium", 49, L("bridges.a_calcium"), true)
treasure(527, 201,337, "route13PPUp", 51, L("bridges.a_pp_up"), true)

local function tree(zone, flag, x, z)
    actors.place {zone = zone, id = flag, sprite = moves.cutTreeSprite, x = x, z = z, dir = 1,
        when = function() return not state[flag] end,
        talk = function(actor)
            if moves.cut(L("bridges.use_cut_on_this_tree")) and actor:Despawn() then state[flag] = true end
        end}
end
tree(524, "cutRoute12Iron", 264,286)
tree(524, "cutRoute12Grass", 267,297)
-- Two approaches to the narrow corner of the upper ledge, one from each side.
tree(533, "cutRoute15", 142,368)
tree(533, "cutRoute15North", 141,367)

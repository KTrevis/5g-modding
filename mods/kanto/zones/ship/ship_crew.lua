local L = require("campaign.kanto_text")
local classes = require("data.classes")
local Trainer = require("systems.trainers.trainer")
local gentleman, boy, lass = {44,76}, {0x312B,classes.youngster}, {15,3}
local fisher, sailor = {12574,29}, {12571,require("data.classes").sailor}
local function trainer(index, zone, x, z, dir, kind, name, party, before, after)
    local flag = "shipTrainer" .. index
    Trainer.place {id = flag, zone = zone, x = x, z = z, dir = dir, sprite = kind[1],
        sight = 2, stationary = true, native = true, name = name, class = kind[2],
        party = party, before = before, after = after}
end

trainer(1,652,3,5,3,gentleman,L("ship_crew.thomas"),{{58,18,22,44,46,52,43}, {58,18,22,44,46,52,43}},
    L("ship_crew.excuse_me_this_is_a_private"), L("ship_crew.a_spirited_pair_my_growlithe_they"))
trainer(2,653,6,5,2,gentleman,L("ship_crew.arthur"),{{32,19,38,64,116,24,40}, {29,19,38,10,39,24,40}},
    L("ship_crew.i_travel_alone_apart_from_these"), L("ship_crew.i_met_both_of_them_on"))
trainer(3,656,3,5,3,boy,L("ship_crew.tyler"),{{32,21,38,116,24,40,30}},
    L("ship_crew.my_nidoran_came_all_the_way"), L("ship_crew.its_horn_can_poison_you_careful"))
trainer(4,656,6,6,2,lass,L("ship_crew.ann"),{{16,18,51,33,28,16,98}, {29,18,38,10,39,24,40}},
    L("ship_crew.were_sailing_around_the_world"), L("ship_crew.i_wish_i_could_take_all"))
trainer(5,668,3,6,3,gentleman,L("ship_crew.brooks"),{{25,23,9,86,98,104,21}},
    L("ship_crew.ive_trained_this_little_fellow_for"), L("ship_crew.a_thunder_stone_no_i_like"))
trainer(6,668,7,7,2,fisher,L("ship_crew.dale"),{{118,17,33,39,346,48,30}, {72,17,29,40,48,132}, {118,17,33,39,346,48,30}},
    L("ship_crew.i_had_three_bites_before_breakfast"), L("ship_crew.theres_a_fishing_guru_back_in"))
trainer(7,670,3,6,3,gentleman,L("ship_crew.lamar"),{{58,17,22,44,46,52,43}, {77,17,50,98,45,39,52}},
    L("ship_crew.my_partners_like_the_heat_how"), L("ship_crew.ponyta_needs_more_room_to_run"))
trainer(8,670,7,7,2,lass,L("ship_crew.dawn"),{{19,18,50,33,39,98,158}, {25,18,9,39,86,98,104}},
    L("ship_crew.have_you_seen_my_little_friends"), L("ship_crew.i_can_tell_which_one_is"))
trainer(9,662,3,6,3,sailor,L("ship_crew.duncan"),{{116,17,33,145,108,43}, {90,17,75,33,110,333,48}, {72,17,29,40,48,132}},
    L("ship_crew.you_there_show_me_what_you"), L("ship_crew.a_shellders_shell_is_harder_than"))
trainer(10,662,7,7,2,sailor,L("ship_crew.leonard"),{{90,21,75,33,110,333,48}},
    L("ship_crew.my_whole_crew_came_out_of"), L("ship_crew.ever_tried_fishing_off_the_pier"))
trainer(11,664,3,6,3,sailor,L("ship_crew.dylan"),{{116,17,33,145,108,43}, {116,17,33,145,108,43}, {116,17,33,145,108,43}},
    L("ship_crew.three_little_jets_of_water_coming"), L("ship_crew.i_can_tell_my_horsea_apart"))
trainer(12,663,3,6,3,sailor,L("ship_crew.huey"),{{72,18,29,40,48,132}, {120,18,35,106,55,229,105}},
    L("ship_crew.i_caught_these_in_a_net"), L("ship_crew.a_staryu_can_grow_back_a"))
trainer(13,665,3,6,3,sailor,L("ship_crew.phillip"),{{66,20,62,43,116,2,69}},
    L("ship_crew.machop_and_i_just_finished_loading"), L("ship_crew.that_was_quite_a_workout"))
trainer(14,665,7,7,2,fisher,L("ship_crew.barny"),{{72,17,29,40,48,132}, {120,17,30,106,55,229,105}, {90,17,75,33,110,333,48}},
    L("ship_crew.quiet_youll_scare_off_the_fish"), L("ship_crew.the_best_catches_come_to_those"))
trainer(15,675,20,18,1,sailor,L("ship_crew.trevor"),{{66,17,62,67,43,116,2}, {72,17,29,40,48,132}},
    L("ship_crew.got_your_sea_legs_yet"), L("ship_crew.keep_your_eyes_on_the_horizon"))
trainer(16,675,12,20,0,sailor,L("ship_crew.edmond"),{{66,18,62,67,43,116,2}, {90,18,75,33,110,333,48}},
    L("ship_crew.nothing_beats_a_battle_in_the"), L("ship_crew.the_captains_still_in_his_cabin"))

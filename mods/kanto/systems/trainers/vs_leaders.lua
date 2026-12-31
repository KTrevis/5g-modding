local L = require("campaign.kanto_text")
-- One row per Gym Leader, in badge order. `face` is the portrait of the
-- versus screens (a/1/8/0), with its palette 22 members later. `intro` is the
-- native class whose versus screen shows the face. `around` replaces `leave`
-- when the player stands below. `last` waits until the other seven are beaten.
local classes = require("data.classes")
return {
    {id = "vs-brock", name = L("vs_leaders.brock"), beaten = "beatBrock", face = 4, hue = 0xb08c48,
        zone = 456, place = L("vs_leaders.mt_moon_b1f"), x = 50, z = 15, dir = 1, sprite = 12545, class = classes.brock,
        before = L("vs_leaders.you_made_it_no_gym_rules"),
        defeat = L("vs_leaders.even_the_sandstorm_couldnt_wear_you"),
        lost = L("vs_leaders.now_thats_rock_hard_defense_let"),
        after = L("vs_leaders.im_going_back_to_train_at"),
        leave = {{"right", 1}, {"down", 1}, {"right", 2}},
        level = 80, item = 321, prize = L("vs_leaders.protector"), party = {
            {248, 78, 45, 444, 242, 89, 446, item = 283}, -- Tyranitar, Smooth Rock
            {208, 78, 5, 231, 89, 157, 103},              -- Steelix
            {139, 78, 75, 57, 58, 246, 414},              -- Omastar
            {141, 78, 4, 453, 157, 163, 14},              -- Kabutops
            {142, 79, 46, 157, 332, 89, 242, item = 158}, -- Aerodactyl
            {464, 80, 116, 444, 89, 224, 398, item = 275}, -- Rhyperior, Focus Sash
        }},
    {id = "vs-misty", name = L("vs_leaders.misty"), beaten = "beatMisty", face = 6, hue = 0x3084e8,
        zone = 469, place = L("vs_leaders.route_25_cape"), x = 232, z = 34, dir = 1, sprite = 12546, class = classes.misty,
        before = L("vs_leaders.misty_no_pool_walls_out_here"),
        defeat = L("vs_leaders.misty_you_swam_right_through_my"),
        lost = L("vs_leaders.misty_swept_away_huh_ill_dry"),
        after = L("vs_leaders.misty_that_was_a_blast_ill"),
        leave = {{"down", 2}, {"left", 8}}, around = {{"up", 3}, {"left", 8}},
        level = 80, item = 270, prize = L("vs_leaders.life_orb"), party = {
            {186, 78, 2, 57, 58, 95, 195, item = 285},    -- Politoed, Drizzle, Damp Rock
            {230, 78, 33, 57, 406, 58, 434},              -- Kingdra, Swift Swim
            {171, 78, 10, 87, 57, 109, 324},              -- Lanturn, Volt Absorb
            {131, 78, 93, 156, 57, 58, 87},               -- Lapras, Hydration and Rest
            {130, 79, 22, 349, 127, 423, 340, item = 158}, -- Gyarados, Sitrus Berry
            {121, 80, 30, 56, 87, 58, 94, item = 270},    -- Starmie, Life Orb
        }},
    {id = "vs-ltsurge", name = L("vs_leaders.lt_surge"), beaten = "beatSurge", face = 8, hue = 0xecb820,
        zone = 511, place = L("vs_leaders.power_plant"), x = 21, z = 27, dir = 1, sprite = 12544, class = classes.surge, double = true,
        before = L("vs_leaders.lt_surge_ten_hut_champion_full"),
        defeat = L("vs_leaders.lt_surge_you_blew_every_fuse"),
        lost = L("vs_leaders.lt_surge_lights_out_kid_let"),
        after = L("vs_leaders.lt_surge_now_thats_what_i"),
        leave = {{"down", 1}, {"left", 8}}, around = {{"up", 1}, {"left", 6}},
        level = 80, item = 322, prize = L("vs_leaders.electirizer"), party = {
            {101, 78, 43, 113, 86, 521, 153, item = 269}, -- Electrode, Soundproof, Light Clay
            {462, 78, 5, 85, 430, 86, 393, item = 234},   -- Magnezone, Sturdy, Leftovers
            {135, 78, 10, 85, 247, 98, 86},               -- Jolteon, Volt Absorb
            {181, 78, 9, 85, 408, 324, 86},               -- Ampharos
            {466, 79, 78, 9, 8, 238, 7, item = 268},      -- Electivire, Motor Drive, Expert Belt
            {26, 80, 31, 344, 252, 411, 231, item = 275}, -- Raichu, Lightning Rod, Focus Sash
        }},
    {id = "vs-erika", name = L("vs_leaders.erika"), beaten = "beatErika", face = 9, hue = 0x48b058,
        zone = 442, place = L("vs_leaders.viridian_forest"), x = 20, z = 18, dir = 1, sprite = 12555, class = classes.erika,
        before = L("vs_leaders.erika_what_a_lovely_clearing_my"),
        defeat = L("vs_leaders.erika_even_my_brightest_flowers_must"),
        lost = L("vs_leaders.erika_oh_my_did_you_doze"),
        after = L("vs_leaders.erika_i_havent_had_this_much"),
        leave = {{"down", 2}, {"right", 6}}, around = {{"up", 1}, {"right", 6}},
        level = 80, item = 234, prize = L("vs_leaders.leftovers"), party = {
            {38, 78, 70, 53, 261, 412, 109, item = 284},  -- Ninetales, Drought, Heat Rock
            {3, 78, 34, 76, 188, 79, 74},                 -- Venusaur, Chlorophyll
            {71, 78, 34, 348, 389, 398, 14},              -- Victreebel, Chlorophyll
            {103, 78, 34, 76, 94, 121, 95},               -- Exeggutor, Chlorophyll
            {465, 79, 34, 438, 89, 157, 79, item = 158},  -- Tangrowth, Chlorophyll, Sitrus Berry
            {45, 80, 34, 76, 188, 236, 78, item = 275},   -- Vileplume, Chlorophyll, Focus Sash
        }},
    {id = "vs-koga", name = L("vs_leaders.koga"), beaten = "beatKoga", face = 7, hue = 0xa050c0,
        zone = 530, place = L("vs_leaders.route_14"), x = 204, z = 373, dir = 1, sprite = 12562, class = classes.koga,
        before = L("vs_leaders.koga_fwahahaha_you_walked_right_past"),
        defeat = L("vs_leaders.koga_hmph_you_found_the_way"),
        lost = L("vs_leaders.koga_the_poison_was_too_swift"),
        after = L("vs_leaders.koga_a_ninja_never_fights_twice"),
        leave = {{"down", 2}, {"left", 5}}, around = {{"up", 1}, {"left", 5}},
        level = 80, item = 272, prize = L("vs_leaders.toxic_orb"), party = {
            {110, 78, 26, 390, 261, 53, 188, item = 281}, -- Weezing, Levitate, Black Sludge
            {49, 78, 110, 483, 405, 79, 94},              -- Venomoth, Tinted Lens
            {89, 78, 1, 441, 425, 8, 7},                  -- Muk, Stench
            {454, 78, 87, 398, 409, 389, 14},             -- Toxicroak, Dry Skin
            {452, 79, 97, 440, 400, 89, 14, item = 232},  -- Drapion, Sniper, Scope Lens
            {169, 80, 39, 413, 440, 369, 269, item = 158}, -- Crobat, Inner Focus, Sitrus Berry
        }},
    {id = "vs-sabrina", name = L("vs_leaders.sabrina"), beaten = "beatSabrina", face = 11, hue = 0xe85890,
        zone = 508, place = L("vs_leaders.pok_mon_tower_7f"), x = 14, z = 10, dir = 1, sprite = 12558, class = classes.sabrina,
        before = L("vs_leaders.sabrina_i_foresaw_you_climbing_these"),
        defeat = L("vs_leaders.sabrina_my_vision_never_showed_me"),
        lost = L("vs_leaders.sabrina_it_ended_as_i_foresaw"),
        after = L("vs_leaders.sabrina_the_future_changes_whenever_you"),
        leave = {{"down", 8}, {"left", 1}, {"down", 1}}, around = {{"right", 1}, {"down", 8}, {"left", 2}, {"down", 1}},
        level = 80, item = 297, prize = L("vs_leaders.choice_specs"), party = {
            {122, 78, 111, 433, 94, 113, 85, item = 269}, -- Mr. Mime, Filter, Light Clay
            {80, 78, 20, 433, 57, 94, 53, item = 234},    -- Slowbro, Own Tempo, Leftovers
            {437, 78, 26, 433, 360, 89, 157},             -- Bronzong, Levitate
            {199, 78, 20, 57, 94, 126, 247},              -- Slowking, Own Tempo
            {196, 79, 156, 94, 247, 347, 447, item = 158}, -- Espeon, Magic Bounce, Sitrus Berry
            {65, 80, 98, 94, 411, 247, 347, item = 270},  -- Alakazam, Magic Guard, Life Orb
        }},
    {id = "vs-blaine", name = L("vs_leaders.blaine"), beaten = "beatBlaine", face = 12, hue = 0xe45430,
        zone = 735, place = L("vs_leaders.pok_mon_mansion_1f"), x = 14, z = 23, dir = 1, sprite = 12557, class = classes.blaine,
        before = L("vs_leaders.blaine_pop_quiz_whats_hotter_than"),
        defeat = L("vs_leaders.blaine_correct_answer_im_burned_out"),
        lost = L("vs_leaders.blaine_wrong_answer_let_me_cool"),
        after = L("vs_leaders.blaine_full_marks_i_need_time"),
        leave = {{"down", 5}}, around = {{"right", 1}, {"down", 4}, {"left", 1}, {"down", 1}},
        level = 80, item = 323, prize = L("vs_leaders.magmarizer"), party = {
            {324, 78, 73, 446, 281, 436, 261, item = 234}, -- Torkoal, White Smoke, Leftovers
            {78, 78, 49, 394, 340, 528, 224},             -- Rapidash, Flame Body
            {229, 78, 18, 417, 53, 399, 188},             -- Houndoom, Flash Fire
            {6, 78, 66, 126, 403, 411, 337},              -- Charizard, Blaze
            {467, 79, 49, 126, 85, 94, 411, item = 268},  -- Magmortar, Flame Body, Expert Belt
            {59, 80, 22, 394, 245, 370, 528, item = 270}, -- Arcanine, Intimidate, Life Orb
        }},
    {id = "vs-giovanni", name = L("vs_leaders.giovanni"), beaten = "beatGiovanniGym", face = 10, hue = 0x966c40, last = true,
        zone = 765, place = L("vs_leaders.cerulean_cave_basement"), x = 20, z = 6, dir = 1, sprite = 12556, class = classes.giovanni,
        before = L("vs_leaders.giovanni_seven_leaders_fell_and_the"),
        defeat = L("vs_leaders.giovanni_magnificent_i_have_nothing_lef"),
        lost = L("vs_leaders.giovanni_is_that_all_a_champion"),
        after = L("vs_leaders.giovanni_you_remind_me_why_i"),
        leave = {{"down", 1}, {"left", 3}, {"down", 3}}, around = {{"left", 3}, {"down", 4}},
        level = 85, item = 1, prize = L("vs_leaders.master_ball"), party = {
            {53, 82, 101, 252, 369, 332, 389, item = 158}, -- Persian, Technician, Sitrus Berry
            {51, 82, 71, 89, 157, 389, 446, item = 275},  -- Dugtrio, Arena Trap, Focus Sash
            {31, 83, 125, 414, 188, 58, 53, item = 234},  -- Nidoqueen, Sheer Force, Leftovers
            {115, 83, 113, 252, 216, 389, 89},            -- Kangaskhan, Scrappy
            {34, 84, 125, 414, 85, 58, 126, item = 270},  -- Nidoking, Sheer Force, Life Orb
            {464, 85, 116, 89, 444, 224, 8, item = 220},  -- Rhyperior, Solid Rock, Choice Band
        }},
}

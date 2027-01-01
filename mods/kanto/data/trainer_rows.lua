local L = require("campaign.kanto_text")
-- Keys identify the old battle profiles, never the ID passed to the game.
-- Copy the source slots (including difficulty and held items) before the
-- scene supplies its team. Speech keys are the game's in-battle triggers.
local profiles = {
    [1] = {source = 1, slots = {1}, lines = {
        [1] = L("trainer_rows.hey_i_wanted_to_win_that"),
    }},
    [11] = {source = 11, slots = {1, 2}, lines = {
        [17] = L("trainer_rows.thats_a_solid_hit"),
        [19] = L("trainer_rows.stand_firm_we_can_take_it"),
        [1] = L("trainer_rows.you_broke_through_my_defense"),
    }},
    [12] = {source = 12, slots = {1, 2}, lines = {
        [17] = L("trainer_rows.hey_watch_the_splash"),
        [19] = L("trainer_rows.time_to_turn_the_tide"),
        [1] = L("trainer_rows.you_swept_me_away"),
    }},
    [13] = {source = 24, slots = {1, 2, 3, 3}, lines = {
        [17] = L("trainer_rows.so_thats_your_strategy"),
        [19] = L("trainer_rows.i_still_have_one_last_move"),
        [1] = L("trainer_rows.how_could_i_lose_to_a"),
    }},
    [21] = {source = 21, slots = {1, 2, 1, 2}, lines = {
        [17] = L("trainer_rows.you_saw_through_that_trick"),
        [19] = L("trainer_rows.one_last_trick_up_my_sleeve"),
        [1] = L("trainer_rows.a_fine_display_of_skill"),
    }},
    [22] = {source = 22, slots = {1, 2, 3}, lines = {
        [17] = L("trainer_rows.now_were_getting_charged_up"),
        [19] = L("trainer_rows.give_it_everything_youve_got"),
        [1] = L("trainer_rows.you_blew_a_fuse_in_my"),
    }},
    [23] = {source = 23, slots = {1, 2, 3}, lines = {
        [17] = L("trainer_rows.what_a_clever_move"),
        [19] = L("trainer_rows.we_can_still_bloom"),
        [1] = L("trainer_rows.that_was_a_lovely_battle"),
    }},
    [24] = {source = 24, slots = {1, 2, 3}, lines = {
        [17] = L("trainer_rows.you_have_some_nerve"),
        [19] = L("trainer_rows.lets_settle_this_here"),
        [1] = L("trainer_rows.i_underestimated_you"),
    }},
    [25] = {source = 25, slots = {1, 2, 3, 3}, lines = {
        [17] = L("trainer_rows.i_sensed_that_move"),
        [19] = L("trainer_rows.the_outcome_is_still_unclear"),
        [1] = L("trainer_rows.i_didnt_foresee_this_defeat"),
    }},
    [26] = {source = 26, slots = {1}, lines = {
        [1] = L("trainer_rows.you_got_me"),
    }},
    [33] = {source = 33, slots = {1, 2}, lines = {
        [1] = L("trainer_rows.i_thought_i_had_you"),
    }},
    [34] = {source = 34, slots = {1, 2, 3}, lines = {
        [1] = L("trainer_rows.you_really_know_how_to_battle"),
    }},
    [42] = {source = 42, slots = {1, 2, 3, 4}, lines = {
        [1] = L("trainer_rows.you_got_past_my_whole_team"),
    }},
    [53] = {source = 53, slots = {1}, lines = {
        [17] = L("trainer_rows.lets_see_what_you_can_do"),
        [20] = L("trainer_rows.im_still_in_this"),
        [1] = L("trainer_rows.what_i_picked_the_wrong_one"),
    }},
    [90] = {source = 90, slots = {1, 2, 3, 4}, lines = {
        [17] = L("trainer_rows.where_did_you_learn_that_move"),
        [20] = L("trainer_rows.dont_get_cocky"),
        [1] = L("trainer_rows.you_beat_me_again"),
    }},
    [91] = {source = 91, slots = {1, 2, 3, 4, 4}, lines = {
        [17] = L("trainer_rows.i_know_that_trick"),
        [20] = L("trainer_rows.i_can_still_turn_this_around"),
        [1] = L("trainer_rows.how_do_you_keep_doing_that"),
    }},
    [131] = {source = 25, slots = {1, 2, 3, 3}, intro = 54, lines = {
        [17] = L("trainer_rows.now_thats_a_fiery_attack"),
        [19] = L("trainer_rows.turn_up_the_heat"),
        [1] = L("trainer_rows.my_fire_went_out"),
    }},
    [228] = {source = 228, slots = {1, 2, 3, 4, 4}, lines = {
        [17] = L("trainer_rows.that_move_sent_a_chill_through"),
        [19] = L("trainer_rows.lets_put_this_battle_on_ice"),
        [20] = L("trainer_rows.stay_cool_we_can_still_win"),
        [1] = L("trainer_rows.you_broke_the_ice"),
    }},
    [229] = {source = 229, slots = {1, 2, 3, 4, 4}, lines = {
        [17] = L("trainer_rows.i_felt_that_one"),
        [19] = L("trainer_rows.show_them_our_strength"),
        [20] = L("trainer_rows.dig_deep_one_more_push"),
        [1] = L("trainer_rows.all_that_training_and_i_lost"),
    }},
    [230] = {source = 230, slots = {1, 2, 3, 4, 4}, lines = {
        [17] = L("trainer_rows.clever_very_clever"),
        [19] = L("trainer_rows.lets_give_them_a_scare"),
        [20] = L("trainer_rows.dont_count_us_out_yet"),
        [1] = L("trainer_rows.ha_youve_got_spirit"),
    }},
    [231] = {source = 231, slots = {1, 2, 3, 4, 4}, lines = {
        [17] = L("trainer_rows.a_bold_move"),
        [19] = L("trainer_rows.show_them_the_power_of_dragons"),
        [20] = L("trainer_rows.hold_on_theres_still_a_chance"),
        [1] = L("trainer_rows.youve_earned_my_respect"),
    }},
    [434] = {source = 434, slots = {1, 2, 3, 4, 5, 6}, lines = {
        [1] = L("trainer_rows.i_gave_it_everything_i_had"),
    }},
    -- Red uses the same basic AI and no items in the forest and on the ship.
    [89] = {source = 89, slots = {1, 2, 3}, intro = 38, lines = {
        [17] = "...!", [20] = "...!", [1] = "...",
    }},
    [491] = {source = 89, slots = {1, 2, 3, 4}, intro = 38, lines = {
        [17] = "...!",
        [20] = "...!",
        [1] = "...",
    }},
    [575] = {source = 575, slots = {1, 2, 3, 4, 5}, lines = {
        [1] = L("trainer_rows.thats_quite_a_team"),
    }},
    -- Manoir. Six adversaires, IA avancée et aucune potion dans le sac de Red.
    [594] = {source = 591, slots = {1, 2, 3, 4, 5, 6}, intro = 38, lines = {
        [17] = "...!", [19] = "...", [20] = "...!", [1] = "...",
    }},
    [591] = {source = 591, slots = {1, 2, 3, 4, 5, 6}, lines = {
        [17] = L("trainer_rows.i_knew_youd_try_that"),
        [19] = L("trainer_rows.im_still_the_champion"),
        [20] = L("trainer_rows.i_wont_give_up_my_title"),
        [1] = L("trainer_rows.i_just_became_champion"),
    }},
}

local rows = {}
return function(key, name)
    local profile = assert(profiles[key], "Unknown trainer profile")
    if not rows[key] then rows[key] = {} end
    if not rows[key][name] then
        rows[key][name] = assert(Mod.Game.CopyTrainer(name, profile.source, profile.slots,
            profile.lines, profile.intro, key))
    end
    return rows[key][name]
end

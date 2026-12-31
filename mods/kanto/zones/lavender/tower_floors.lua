local L = require("campaign.kanto_text")
local healParty = require("systems.services.heal_party")
local Trainer = require("systems.trainers.trainer")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local state, actors = Q.data, require("characters.actors")
local items = require("data.items")
local THIRD, FOURTH, FIFTH, SIXTH = 504, 505, 506, 507
local MEDIUM, PSYCHIC = 12570, 36

local function channeler(zone, index, name, x, z, dir, range, level, species, count, before, after)
    local party = {}
    for i = 1, count do
        -- Levitate, Spite, Curse, Night Shade, Confuse Ray.
        party[i] = {species, level, 26, 180, 174, 101, 109}
    end
    Trainer.place {id = "beatChanneler" .. index, zone = zone, sprite = MEDIUM,
        x = x, z = z, dir = dir, sight = range, name = name, class = PSYCHIC, party = party,
        fieldText = true, before = name .. ": " .. before, after = name .. ": " .. after}
end

local groundItem = require("systems.field.pickup")
local function pickup(zone, flag, x, z, item, label)
    groundItem(zone, flag, x, z, item, label, {full = L("tower_floors.your_bag_is_full")})
end

channeler(THIRD, 1, L("tower_floors.hope"), 15, 7, 2, 2, 23, 92, 1,
    L("tower_floors.stay_back_something_just_grabbed_my"), L("tower_floors.its_gone_i_can_move_my"))
channeler(THIRD, 2, L("tower_floors.carly"), 12, 11, 1, 3, 24, 92, 1,
    L("tower_floors.whose_shadow_is_creeping_up_the"), L("tower_floors.a_gastly_can_slip_right_through"))
channeler(THIRD, 3, L("tower_floors.patricia"), 13, 17, 1, 2, 22, 92, 1,
    L("tower_floors.i_hear_footsteps_behind_you"), L("tower_floors.i_think_it_followed_you_down"))
pickup(THIRD, "towerRope", 16, 6, 78, L("tower_floors.an_escape_rope"))

channeler(FOURTH, 4, L("tower_floors.paula"), 7, 14, 3, 2, 24, 92, 1,
    L("tower_floors.the_voices_keep_calling_my_name"), L("tower_floors.thank_you_i_can_hear_myself"))
channeler(FOURTH, 5, L("tower_floors.laurel"), 20, 10, 1, 2, 23, 92, 2,
    L("tower_floors.two_spirits_are_fighting_over_me"), L("tower_floors.the_air_feels_lighter_up_here"))
channeler(FOURTH, 6, L("tower_floors.jody"), 18, 16, 2, 2, 22, 92, 1,
    L("tower_floors.that_cold_breath_on_my_neck"), L("tower_floors.a_silph_scope_can_show_you"))
pickup(FOURTH, "towerElixir", 15, 12, 40, L("tower_floors.an_elixir"))
pickup(FOURTH, "towerAwakening", 11, 12, 21, L("tower_floors.an_awakening"))
pickup(FOURTH, "towerHpUp", 13, 18, 45, L("tower_floors.an_hp_up"))

channeler(FIFTH, 7, L("tower_floors.tammy"), 21, 10, 2, 2, 23, 93, 1,
    L("tower_floors.a_pair_of_hands_is_floating"), L("tower_floors.haunter_gave_us_quite_a_scare"))
channeler(FIFTH, 8, L("tower_floors.ruth"), 14, 8, 2, 3, 22, 92, 1,
    L("tower_floors.i_cant_stop_laughing_help_me"), L("tower_floors.that_spirit_was_playing_tricks_on"))
channeler(FIFTH, 9, L("tower_floors.karina"), 10, 14, 3, 2, 24, 92, 1,
    L("tower_floors.something_is_pulling_me_away_from"), L("tower_floors.step_onto_the_purified_ground_to"))
channeler(FIFTH, 10, L("tower_floors.janae"), 14, 19, 3, 2, 22, 92, 1,
    L("tower_floors.the_candles_went_out_all_at"), L("tower_floors.we_light_them_to_guide_the"))
pickup(FIFTH, "towerNugget", 9, 19, items.nugget, L("tower_floors.a_nugget"))

actors.place {id = "towerHealer", zone = FIFTH, x = 15, z = 11, sprite = MEDIUM, dir = 1,
    talk = function()
        Q.say(L("tower_floors.i_purified_the_four_tiles_to"))
    end}
local function purified(x, z)
    return (x == 13 or x == 14) and (z == 12 or z == 13)
end
-- A white memorial flame for the first healing on each visit to 5F.
local function candle()
    local palette = {
        ["."] = "\0\0\0\0", k = "\55\38\91\255", v = "\136\103\202\255",
        b = "\109\214\243\255", w = "\255\255\245\255",
        g = "\245\169\63\255", y = "\255\229\134\255",
    }
    local rows = {
        L("tower_floors.v"), L("tower_floors.vbv"), L("tower_floors.y_vwbv"),
        L("tower_floors.ywy_vbwbv"), L("tower_floors.y_vbwwwbv"), L("tower_floors.vbwwwbv_y"),
        L("tower_floors.vbwwwbv_ywy"), L("tower_floors.vbybv_y"), L("tower_floors.vkv"),
        L("tower_floors.kkkkkkkk"), L("tower_floors.kwwwwwwwvk"), L("tower_floors.kwywwwyvvk"),
        L("tower_floors.kwwywvyvvk"), L("tower_floors.kwwywvvgvk"), L("tower_floors.kwwwwvvvvk"),
        L("tower_floors.kkwwwwvvvvkk"), L("tower_floors.kyyyyyyyyyyggk"), L("tower_floors.kggggggggggk"),
        L("tower_floors.kkkkkkkkkk"),
    }
    local bytes = {}
    for i, row in ipairs(rows) do
        local line = row:gsub(".", function(c) return palette[c]:rep(3) end)
        bytes[i] = line:rep(3)
    end
    return {width = #rows[1] * 3, height = #rows * 3, rgba = table.concat(bytes)}
end
local inside, lit = false, false
local shrine = Q.map(FIFTH)
groundItem(FIFTH, "towerHiddenElixir", 8, 15, 40, L("tower_floors.an_elixir_tucked_behind_the_headstone"),
    {hidden = true, title = L("tower_floors.elixir"), full = L("tower_floors.your_bag_is_full")})

shrine:onEnter(function()
    local pos = G.GetPlayer().position
    inside = pos and purified(pos.x, pos.z) or false
    lit = inside
end)
shrine:onStep(function(e)
    local wasInside = inside
    inside = purified(e.x, e.z)
    if inside and not wasInside then
        Q.run("tower-shrine", function()
            if lit then
                healParty()
            else
                Q.player:heal()
                lit = true
                Q.reward(candle(), L("tower_floors.purified_ground"), L("tower_floors.pok_mon_tower_5f"), 1300) -- SEQ_ME_ASA
            end
            Q.say(L("tower_floors.the_warm_glow_of_the_candles"))
        end)
    end
end)

channeler(SIXTH, 11, L("tower_floors.angelica"), 17, 13, 3, 3, 22, 92, 3,
    L("tower_floors.theyre_closing_in_from_all_sides"), L("tower_floors.three_gastly_at_once_no_wonder"))
channeler(SIXTH, 12, L("tower_floors.emilia"), 12, 9, 1, 3, 24, 92, 1,
    L("tower_floors.a_voice_keeps_telling_me_to"), L("tower_floors.the_spirit_by_the_stairs_sounds"))
channeler(SIXTH, 13, L("tower_floors.jennifer"), 21, 9, 2, 2, 24, 92, 1,
    L("tower_floors.do_you_hear_that_terrible_wail"), L("tower_floors.i_heard_a_cubone_lost_its"))
pickup(SIXTH, "towerCandy", 6, 17, 50, L("tower_floors.a_rare_candy"))
pickup(SIXTH, "towerAccuracy", 18, 19, 60, L("tower_floors.an_x_accuracy"))

return {purified = purified}

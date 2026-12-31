local L = require("campaign.kanto_text")
local Gym = require("mods.gym-kit.gym")
local classes = require("data.classes")
local region = require("campaign.region")
local registry = require("mods.regions.registry")
local Trainer = require("systems.trainers.trainer")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local state, actors = Q.data, require("characters.actors")
local moves, items = require("systems.field.field_moves"), require("data.items")
local GYM, RAINBOW = 576, 3
local gym = Q.map(GYM)

actors.place {id = "celadon-gym-tree", zone = 575, x = 81, z = 211, sprite = moves.cutTreeSprite, dir = 1,
    when = function() return not state.cutCeladonGym end,
    talk = function(actor)
        if moves.cut(L("garden.use_cut_on_this_tree")) and actor:Despawn() then
            state.cutCeladonGym = true
            Q.say(L("garden.the_path_into_the_garden_is"))
        end
    end}

actors.place {id = "celadon-guide", zone = GYM, x = 8, z = 44, sprite = 82, dir = 2,
    talk = function()
        Q.say(state.beatErika and L("garden.that_rainbow_badge_looks_great_on")
            or L("garden.erikas_pok_mon_can_put_your"))
    end}

local function trainer(index, x, z, dir, range, sprite, name, class, party, before, after)
    Trainer.place {zone = GYM, id = "beatGarden" .. index,
        x = x, z = z, dir = dir, sight = range, sprite = sprite,
        name = name, class = class, party = party,
        before = name .. ": " .. before, after = name .. ": " .. after, leader = "beatErika"}
end

trainer(1, 4, 42, 3, 3, 15, L("garden.fern"), 3, {{69,23,34,79,77,78,51}, {70,23,34,35,79,77,78}},
    L("garden.watch_those_roots_my_bellsprout_planted"), L("garden.up_ahead_stay_on_the_path"))
trainer(2, 10, 29, 2, 2, 17, L("garden.viola"), 42, {{43,21,34,230,77,78,79}, {69,21,34,35,79,77,78}, {43,21,34,230,77,78,79}, {69,21,34,35,79,77,78}},
    L("garden.i_planted_two_rows_of_flowers"), L("garden.the_ones_in_the_pots_are"))
trainer(3, 11, 14, 2, 2, 37, L("garden.dawn"), 25, {{1,24,65,22,77,79,75}, {2,24,65,22,77,79,75}},
    L("garden.see_that_bud_opening_we_trained"), L("garden.ivysaur_turns_to_catch_the_light"))
trainer(4, 3, 14, 3, 2, 17, L("garden.rose"), 42, {{69,24,34,79,77,78,51}, {69,24,34,79,77,78,51}},
    L("garden.my_two_partners_sway_in_perfect"), L("garden.they_both_started_swaying_when_you"))
trainer(5, 11, 10, 2, 2, 15, L("garden.daisy"), 3, {{43,23,34,77,78,79,51}, {44,23,34,230,77,78,79}},
    L("garden.i_grew_up_in_this_garden"), L("garden.gloom_smells_sweet_to_me_you"))
trainer(6, 3, 10, 3, 2, 17, L("garden.hazel"), 42, {{102,24,34,95,115,73,93}},
    L("garden.i_count_six_on_my_team"), L("garden.six_faces_but_they_make_every"))
trainer(7, 9, 6, 2, 2, 31, L("garden.laurel"), 49, {{69,22,34,35,78,77,74}, {43,22,34,77,78,71,230}, {70,22,34,22,78,77,74}, {44,22,34,71,78,77,230}, {2,22,65,75,79,22,73}},
    L("garden.i_tend_the_toughest_patch_in"), L("garden.erika_is_right_beside_me_watch"))

local function explainGigaDrain()
    Q.say(L("garden.erika_giga_drain_restores_half_the"))
end

actors.place {id = "erika", zone = GYM, x = 7, z = 4, dir = 1, sprite = 12555,
    when = require("systems.trainers.vs_seeker").home(4),
    talk = Gym.leader {
        id = "beatErika", badge = RAINBOW, region = region, receiveBadge = registry.receiveBadge,
        challenge = function(actor)
            local info = actor:Inspect()
            if not info then return end
            Q.say(L("garden.erika_welcome_to_my_garden_can"))
            return Trainer.fight(gym:npc(info.object), L("garden.erika"), classes.erika, {{71,29,34,78,51,77,202}, {114,24,34,77,132,275,202}, {45,29,34,79,51,78,202}})
        end,
        victory = function()
            Q.say(L("garden.erika_what_a_lovely_battle_you"))
        end,
        retry = L("garden.erika_please_speak_to_me_again"),
        earned = function()
            Q.say(L("garden.you_received_the_rainbow_badge"))
            Q.say(L("garden.erika_once_a_partner_learns_strength"))
        end,
        prize = {
            flag = "gotTM21", item = items.tm21, title = L("garden.tm21"), caption = L("garden.giga_drain"), jingle = items.keyItemJingle,
            full = L("garden.erika_your_bag_is_full_ill"),
            received = function()
                Q.say(L("garden.you_received_tm21_giga_drain"))
                explainGigaDrain()
            end,
        },
        after = explainGigaDrain,
    }}

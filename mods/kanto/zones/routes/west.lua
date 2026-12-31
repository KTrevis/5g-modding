local L = require("campaign.kanto_text")
local Trainer = require("systems.trainers.trainer")
local Q = require("mods.scenario-kit.quest")
local state, actors = Q.data, require("characters.actors")
local moves = require("systems.field.field_moves")
local road = Q.map(495)

road:onInteract(198, 171, function()
    Q.say(L("west.route_8_take_the_stairs_inside"))
end)
Q.map(518):onInteract(129, 180, function()
    Q.say(L("west.route_7_celadon_city_lies_to"))
end)
actors.place {zone = 705, id = "west-shopper", sprite = 31, x = 8, z = 6, dir = 2,
    talk = function()
        Q.say(L("west.im_taking_the_tunnel_to_the"))
    end}
actors.place {zone = 704, id = "west-hiker", sprite = 44, x = 8, z = 6, dir = 2,
    talk = function()
        Q.say(L("west.i_could_hear_snoring_all_the"))
    end}

local groundItem = require("systems.field.pickup")
local function hiddenItem(x, z, flag, item, name)
    groundItem(706, flag, x, z, item, name, {
        hidden = true, location = L("west.underground_path"), message = L("west.you_found_1_under_a_loose", name),
    })
end
hiddenItem(20, 3, "westTunnelNugget", require("data.items").nugget, L("west.a_nugget"))
hiddenItem(44, 3, "westTunnelElixir", 40, L("west.an_elixir"))

-- Only the fenced grass requires Cut. The path around it stays open.
local function tree(flag, x, z)
    actors.place {zone = 495, id = flag, sprite = moves.cutTreeSprite, x = x, z = z, dir = 1,
        when = function() return not state[flag] end,
        talk = function(actor)
            if moves.cut(L("west.use_cut_on_this_tree")) and actor:Despawn() then state[flag] = true end
        end}
end
tree("cutRoute8West", 215, 181)
tree("cutRoute8East", 229, 178)

-- Trainer coordinates are local to the Route 8 plan.
local function trainer(index, kind, name, x, z, dir, range, party, before, after)
    x, z = x + 160, z + 160
    Trainer.place {zone = 495, id = "beatRoute8Trainer" .. index,
        x = x, z = z, dir = dir, sight = range, sprite = kind[1],
        name = name, class = kind[2], party = party,
        before = before, after = after}
end

local researcher, gentleman, girl = {73,52}, {44,76}, {31,49}
trainer(1, researcher, L("west.vic"), 32,12, 3,3, {{100,20,43,49,103,33,268}, {109,20,26,124,123,33,139}, {100,20,43,49,103,33,268}, {81,20,42,49,48,84,33}},
    L("west.my_detector_keeps_buzzing_can_we"), L("west.it_was_picking_up_magnemite_the"))
trainer(2, gentleman, L("west.cyril"), 37,20, 0,4, {{60,22,11,145,95,55,3}, {60,22,11,145,95,55,3}, {61,22,11,145,95,55,3}},
    L("west.which_way_do_the_spirals_turn"), L("west.you_spotted_the_one_that_turns"))
trainer(3, researcher, L("west.emil"), 73,15, 0,4, {{88,22,1,106,50,124,107}, {89,22,1,106,50,124,107}, {88,22,1,106,50,124,107}},
    L("west.i_took_three_samples_from_a"), L("west.i_think_we_owe_the_city"))
trainer(4, girl, L("west.iris"), 61,10, 2,3, {{29,23,38,24,40,44,270}, {30,23,38,39,24,40,44}},
    L("west.these_two_can_hear_footsteps_over"), L("west.they_heard_you_coming_before_i"))
trainer(5, researcher, L("west.otis"), 61,11, 3,3, {{109,26,26,124,108,123,120}},
    L("west.which_way_is_the_wind_blowing"), L("west.keep_koffing_out_of_the_tunnel"))
trainer(6, girl, L("west.nell"), 61,12, 2,3, {{52,24,53,10,45,44,6}, {52,24,53,10,45,44,6}, {52,24,53,10,45,44,6}},
    L("west.three_hungry_mouths_and_only_one"), L("west.maybe_i_can_buy_a_few"))
trainer(7, girl, L("west.faye"), 61,13, 3,3, {{16,19,51,28,16,98,18}, {19,19,50,33,39,98,158}, {32,19,38,64,116,24,40}, {52,19,53,10,45,44,6}, {25,19,9,39,86,98,104}},
    L("west.my_friends_each_picked_a_partner"), L("west.five_partners_five_different_ways_to"))
trainer(8, gentleman, L("west.roy"), 81,20, 1,3, {{58,24,22,46,52,43,316}, {37,24,18,46,98,261,109}},
    L("west.two_warm_tails_are_all_i"), L("west.we_keep_well_away_from_the"))
trainer(9, girl, L("west.lily"), 86,16, 2,4, {{35,22,56,47,3,266,107}, {35,22,56,47,3,266,107}},
    L("west.my_clefairy_found_each_other_under"), L("west.take_the_path_above_the_fence"))

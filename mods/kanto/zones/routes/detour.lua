local L = require("campaign.kanto_text")
local classes = require("data.classes")
local Trainer = require("systems.trainers.trainer")
local Q = require("mods.scenario-kit.quest")
local state, actors = Q.data, require("characters.actors")
local items = require("data.items")
local moves = require("systems.field.field_moves")
local road, lookout = Q.map(521), Q.map(523)

local caught = require("systems.services.kanto_caught")

local function aide(zone, x, flag, threshold, item, name, subtitle, tip, dir)
    actors.place {id = flag, sprite = 12576, zone = zone, x = x, z = 6, dir = dir or 1, talk = function()
        if state[flag] then Q.say(tip) return end
        if zone == 441 and not state.clearedRoute2Door then
            Q.say(L("detour.could_you_clear_the_small_tree"))
            return
        end
        if Q.ask(L("detour.im_professor_oaks_aide_may_i", name, threshold)) ~= 1 then return end
        local count = caught()
        if not count then Q.say(L("detour.i_cant_read_the_records_try")) return end
        if count < threshold then
            Q.say(L("detour.youve_caught_1_so_far_just", count, (threshold - count)))
            return
        end
        Q.say(L("detour.1_kanto_species_ill_send_your", count))
        local alreadyOwned = Q.player:hasItem(item)
        if not alreadyOwned and not Q.player:receiveItem(item) then
            Q.say(L("detour.make_some_room_in_your_bag"))
            return
        end
        state[flag] = true
        if not alreadyOwned then
            Q.say(flag == "gotFlash" and L("detour.received_flash", name) or L("detour.received", name))
            Q.reward(item, name, subtitle, items.keyItemJingle)
        end
        Q.say(tip)
    end}
end
aide(441, 4, "gotFlash", 10, 397, L("detour.tm70"), L("detour.flash"),
    L("detour.keep_it_in_your_bag_with"), 3)
aide(523, 5, "gotItemfinder", 30, 471, L("detour.dowsing_mchn"), L("detour.route_11"),
    L("detour.the_dowsing_mchn_helps_you_look"))

-- Route 2 starts at (32, 64). Keep the existing save flag for the aide.
local function cutTree(id, flag, x, z)
    actors.place {id = id, zone = 440, sprite = moves.cutTreeSprite, x = x, z = z, dir = 1,
        when = function() return not state[flag] end,
        talk = function(actor)
            if moves.cut(L("detour.use_cut_on_this_tree")) and actor:Despawn() then
                state[flag] = true
                Q.say(L("detour.the_path_is_clear"))
            end
        end}
end
cutTree("route2-north", "clearedRoute2North", 46, 94)
cutTree("route2-tree", "clearedRoute2Door", 53, 106)
cutTree("route2-grass", "clearedRoute2Grass", 48, 141)
cutTree("route2-south", "clearedRoute2South", 48, 149)

local function trader(zone, flag, wanted, offer, species, partner, nickname, owner, dir)
    actors.place {id = flag, zone = zone, sprite = 10, x = 10, z = 6, dir = dir, talk = function()
        if state[flag] then Q.say(L("detour.hows_1_my_2_has_settled", nickname, offer)) return end
        if Q.ask(L("detour.would_you_trade_your_1_for", offer, partner, nickname)) ~= 1 then return end
        local mon = Q.choosePokemon(L("detour.choose_1", offer), function(p)
            return L("detour.1_lv_2", (p:Name() or L("detour.pok_mon")), p.level)
        end)
        if not mon then return end
        if mon.species ~= wanted then Q.say(L("detour.im_still_looking_for_1", offer)) return end
        if not mon:Trade {wanted = wanted, species = species, trainer = owner, trainerId = 50000 + zone,
            female = species == 30, nickname = nickname} then
            Q.say(L("detour.the_trade_didnt_go_through_check"))
            return
        end
        state[flag] = true
        Q.say(L("detour.you_traded_1_for_2_a", offer, nickname, partner))
    end}
end
trader(441, "tradedMarcel", 63, L("detour.abra"), 122, L("detour.mr_mime"), L("detour.marcel"), L("detour.kai"), 2)
trader(523, "tradedTerry", 33, L("detour.nidorino"), 30, L("detour.nidorina"), L("detour.terry"), L("detour.sam"), 0)

local observe = require("zones.routes.lookout")
lookout:onInteract(4, 2, function()
    if state.clearedRoute12Snorlax then observe("pier", L("detour.the_anglers_are_back_on_route"))
    else observe("sleep", L("detour.snorlax_is_asleep_on_route_12")) end
end)
lookout:onInteract(8, 2, function()
    observe("cave", L("detour.the_path_to_digletts_cave"))
end)
actors.place {id = "route11-guide", zone = 522, sprite = 15, x = 4, z = 4, dir = 1, talk = function()
    Q.say(L("detour.head_upstairs_for_the_view_a"))
end}
actors.place {id = "diglett-south", zone = 642, sprite = 67, x = 14, z = 16, dir = 1, talk = function()
    Q.say(L("detour.diglett_dug_all_the_way_to"))
end}
actors.place {id = "diglett-north", zone = 640, sprite = 69, x = 14, z = 16, dir = 1, talk = function()
    Q.say(L("detour.i_got_lost_in_the_dark"))
end}
road:onInteract(167, 271, function() Q.say(L("detour.route_11_vermilion_city_to_the")) end)
road:onInteract(173, 271, function() Q.say(L("detour.digletts_cave_underground_passage_to_ro")) end)
local groundItem = require("systems.field.pickup")
groundItem(521, "route11Rope", 226, 271, 78, L("detour.escape_rope"), {
    hidden = true, location = L("detour.route_11"), message = L("detour.you_found_an_escape_rope_buried"),
})

-- Road coordinates are local to the map plan. Its origin in the matrix is (160, 256).
local function trainer(index, x, z, dir, range, sprite, class, name, party, before, after)
    x, z = 160 + x, 256 + z
    Trainer.place {zone = 521, id = "beatRoute11Trainer" .. index,
        x = x, z = z, dir = dir, sight = range, sprite = sprite,
        name = name, class = class, party = party,
        before = before, after = after}
end
trainer(1, 26, 11, 3, 3, 44, 76, L("detour.hal"), {{60,18,11,145,95,55}, {116,18,33,145,108,43}},
    L("detour.heads_i_lead_with_poliwag_tails"), L("detour.that_coin_always_lands_on_heads"))
trainer(2, 39, 12, 2, 3, 44, 76, L("detour.len"), {{69,18,34,74,35,79,77}, {43,18,34,230,77,78,79}},
    L("detour.i_picked_my_team_on_a"), L("detour.next_time_ill_try_fishing"))
trainer(3, 32, 16, 3, 3, 11, 2, L("detour.bo"), {{23,21,22,43,40,44,137}},
    L("detour.watch_where_you_step_thats_my"), L("detour.it_likes_the_warm_stones"))
trainer(4, 40, 18, 3, 3, 67, 44, L("detour.gus"), {{81,21,42,84,48,49,86}},
    L("detour.my_compass_spins_whenever_i_send"), L("detour.i_should_stick_to_the_signs"))
trainer(5, 26, 20, 3, 4, 0x312B, classes.youngster, L("detour.tim"), {{27,19,8,10,111,28,40}, {41,19,39,141,310,48,44}},
    L("detour.ive_been_training_underground"), L("detour.zubat_misses_the_dark"))
trainer(6, 48, 10, 3, 3, 44, 76, L("detour.oli"), {{100,18,43,268,33,103,49}, {81,18,42,33,84,48,49}},
    L("detour.i_bet_youll_get_a_shock"), L("detour.i_think_my_hair_is_standing"))
trainer(7, 58, 11, 2, 3, 44, 76, L("detour.vic"), {{58,18,22,44,46,52,43}, {37,18,18,39,46,98,261}},
    L("detour.two_fire_types_on_a_sunny"), L("detour.time_for_a_cool_drink"))
trainer(8, 55, 16, 2, 4, 11, 2, L("detour.kit"), {{19,17,50,33,39,98,158}, {19,17,50,33,39,98,158}, {20,17,50,33,39,98,158}},
    L("detour.three_sets_of_teeth_count_them"), L("detour.my_shoelaces_never_last_long"))
trainer(9, 48, 23, 3, 3, 67, 44, L("detour.dex"), {{81,18,42,33,84,48,49}, {81,18,42,33,84,48,49}, {82,18,42,33,84,48,49}},
    L("detour.i_built_a_whole_circuit_out"), L("detour.one_loose_connection_and_it_all"))
trainer(10, 59, 25, 2, 4, 0x312B, classes.youngster, L("detour.jay"), {{32,18,38,64,116,24,40}, {33,18,38,64,116,24,40}},
    L("detour.my_two_partners_sharpen_their_horns"), L("detour.look_closely_you_can_see_the"))

-- Both pickups sit along the eastern path, clear of the gaps in the ledges.
local function pickup(flag, z, item, name)
    groundItem(440, flag, 55, z, item, name)
end
pickup("route2HpUp", 116, 45, L("detour.an_hp_up"))
pickup("route2MoonStone", 128, 81, L("detour.a_moon_stone"))

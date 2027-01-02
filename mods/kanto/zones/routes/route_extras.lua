local L = require("campaign.kanto_text")
local actors, Trainer = require("characters.actors"), require("systems.trainers.trainer")
local Q = require("mods.scenario-kit.quest")
local caught = require("systems.services.kanto_caught")
local classes = require("data.classes")

local function resident(zone, id, sprite, x, z, dir, text)
    actors.place {zone=zone, id=id, sprite=sprite, x=x, z=z, dir=dir,
        talk=type(text) == "function" and text or function() Q.say(text) end}
end

resident(440, "forest-evolution", 14, 37, 89, 3,
    L("route_extras.my_caterpie_started_to_glow_i"))
resident(453, "moon-boxes", 8, 9, 15, 2,
    L("route_extras.my_team_was_full_when_i"))
resident(510, "tunnel-rumor", 10, 9, 15, 2,
    L("route_extras.a_friend_in_lavender_says_the"))
resident(522, "gate-name", 72, 10, 4, 1,
    L("route_extras.i_named_both_my_pidgey_pip"))
resident(522, "gate-detour", 72, 10, 8, 0,
    function()
        Q.say(Q.data.clearedRoute12Snorlax and L("route_extras.the_pier_is_clear_follow_the")
            or L("route_extras.a_giant_pok_mon_is_blocking"))
    end)
resident(469, "cape-stroller", 30, 236, 30, 1,
    L("route_extras.walking_the_cape_on_your_own"))

local function aide(flag, minimum, item, name, tip)
    return function()
        if Q.data[flag] then return Q.say(tip) end
        if Q.ask(L("route_extras.professor_oak_sent_me_to_find", minimum)) ~= 1 then return end
        local n = caught()
        if not n then return Q.say(L("route_extras.i_cant_read_that_page_lets")) end
        if n < minimum then
            return Q.say(L("route_extras.youve_caught_1_kinds_come_back", n, (minimum - n)))
        end
        if not Q.player:receiveItem(item) then return Q.say(L("route_extras.free_up_some_space_in_your")) end
        Q.data[flag] = true
        Q.say(L("route_extras.thats_1_kinds_heres_your_2", n, name))
        Q.reward(item, name, L("route_extras.professor_oaks_aide"))
        Q.say(tip)
    end
end
resident(510, "tunnel-aide", 12576, 5, 16, 3, aide("gotEverstone", 20, 229, L("route_extras.everstone"),
    L("route_extras.give_it_to_a_pok_mon")))
resident(718, "cycling-aide", 12576, 11, 6, 2, aide("gotAmuletCoin", 40, 223, L("route_extras.amulet_coin"),
    L("route_extras.let_the_holder_join_a_trainer")))

local function solo(zone, id, sprite, class, name, x, z, party, before, after)
    Trainer.place {zone=zone, id=id, sprite=sprite, class=class, name=name,
        x=x, z=z, dir=1, sight=2, party=party, before=before, after=after}
end

solo(442, "forestLeaf", 0x3129, classes.bugCatcher, L("route_extras.ashwin"), 53,22, {{10,7,19,33,81}, {10,8,19,33,81}},
    L("route_extras.which_bug_got_to_that_leaf"), L("route_extras.look_theyve_eaten_the_finish_line"))
solo(442, "forestSilk", 0x3129, classes.bugCatcher, L("route_extras.cory"), 21,21, {{11,7,61,106}, {10,7,19,33,81}, {11,7,61,106}},
    L("route_extras.i_followed_a_silk_thread_all"), L("route_extras.i_can_follow_the_same_thread"))
solo(495, "route8Spark", 73, 52, L("route_extras.ren"), 211,169, {{88,24,1,106,50,124,107}, {88,24,1,106,50,124,107}},
    L("route_extras.my_grimer_crawled_out_of_a"), L("route_extras.maybe_we_should_both_take_a"))
solo(495, "route8Smog", 73, 52, L("route_extras.jules"), 237,182, {{109,22,26,124,123,33,139}, {109,22,26,124,123,33,139}, {88,23,1,107,124,50,1}},
    L("route_extras.my_air_filter_is_ready_for"), L("route_extras.i_forgot_to_plug_it_in"))
solo(735, "mansionScout", 11, 2, L("route_extras.jack"), 8,19, {{23,33,22,44,137,103,51}, {23,33,22,44,137,103,51}, {20,34,50,98,158,184,228}},
    L("route_extras.did_you_hear_that_click_someones"), L("route_extras.now_which_doors_did_i_leave"))

-- Both partners stay together. The second uses the same victory flag and
-- challenge callback, so either one can start it.
local function pair(zone, id, x, z, left, right, class, name, party, hello, reply, after)
    local _, challenge = Trainer.place {id=id, zone=zone, x=x, z=z, dir=1, sight=2, stationary=true,
        sprite=left, class=class, name=name, double=true, party=party, before=hello, after=after}
    local partner = id .. "-partner"
    local function talk(actor) challenge(actor, reply) end
    resident(zone, partner, right, x+1, z, 1, talk)
    Trainer.watch(Q.map(zone), partner, x+1, z, 1, 2, talk, function() return Q.data[id] end, true, right)
end

pair(495, "pair8", 209,182, 9,9,16, L("route_extras.eve_flo"), {{35,22,56,47,3,266,107}, {39,22,56,111,1,50,205}},
    L("route_extras.two_beats_on_the_tambourine_means"), L("route_extras.i_take_the_high_notes_eve"), L("route_extras.we_missed_a_beat"))
pair(524, "pair12", 271,242, 11,0x312B,2, L("route_extras.bo_gil"), {{32,24,38,24,40,30,270}, {29,24,38,24,40,44,270}},
    L("route_extras.we_came_here_on_a_date"), L("route_extras.two_hearts_two_pok_mon_one"), L("route_extras.we_still_make_a_good_pair"))
pair(530, "pair14", 210,375, 30,30,50, L("route_extras.cal_kit"), {{4,29,66,52,232,108,184}, {7,29,67,55,44,229,182}},
    L("route_extras.i_picked_fire_so_my_sister"), L("route_extras.we_always_finish_each_others_battles"), L("route_extras.fire_and_water_still_get_along"))
pair(533, "pair15", 150,370, 9,9,16, L("route_extras.pia_pip"), {{107,29,51,183,9,8,7,item=241}, {106,29,7,26,280,116,136,item=241}},
    L("route_extras.my_sister_taught_me_how_to"), L("route_extras.and_my_brother_taught_me_how"), L("route_extras.we_need_more_sparring_practice"))
pair(536, "pair16", 39,197, 62,62,63, L("route_extras.max_mo"), {{78,29,50,39,52,23,83}, {38,29,18,52,98,109,219}},
    L("route_extras.its_a_relay_ill_take_the"), L("route_extras.pass_me_the_baton_here_we"), L("route_extras.you_crossed_the_line_first"))
-- One tile of water separates them from the sandbar. Any closer, their
-- sprites cover the sand behind them.
pair(740, "pair19", 90,424, 40,40,84, L("route_extras.kai_kim"), {{118,30,33,48,30,175,31}, {119,30,33,48,30,175,31}},
    L("route_extras.weve_got_time_for_a_match"), L("route_extras.my_brother_thinks_he_can_race"), L("route_extras.back_to_the_shallows"))
pair(725, "pair21", 42,311, 63,63,29, L("route_extras.al_lou"), {{117,33,38,108,43,55,239}, {121,33,35,229,105,129,109}},
    L("route_extras.ill_cast_upstream_you_cast_down"), L("route_extras.mind_the_splash_two_catches_coming"), L("route_extras.thats_quite_a_catch"))
pair(753, "pairVictory", 8,14, 31,31,49, L("route_extras.sol_rae"), {{31,45,38,276,34,24,40}, {34,45,38,224,37,24,40}},
    L("route_extras.you_moved_the_boulders_now_try"), L("route_extras.we_trained_together_on_every_floor"), L("route_extras.theres_room_at_the_top_for"))

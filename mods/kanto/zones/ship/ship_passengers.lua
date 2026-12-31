local L = require("campaign.kanto_text")
-- The cabins use Kenon's numbering. Leave the rival's escape path and
-- the trainers' two-tile sight lines clear.
local Q, actors = require("mods.scenario-kit.quest"), require("characters.actors")
local heal = require("systems.services.heal_party")
local function passenger(zone, id, sprite, x, z, dir, dialogue)
    actors.place {zone=zone, id="ship-" .. id, sprite=sprite, x=x, z=z, dir=dir,
        talk=type(dialogue) == "function" and dialogue or function() Q.say(dialogue) end}
end

passenger(651, "waiter", 42, 17, 10, 3, L("ship_passengers.bonjour_im_your_waiter_what_will"))
passenger(654, "tourist", 24, 6, 5, 2, L("ship_passengers.a_cruise_is_so_elegant_yet"))
passenger(654, "child", 9, 3, 5, 1, L("ship_passengers.i_always_travel_with_wigglytuff"))
passenger(654, "wigglytuff", 4137, 3, 7, 3, function()
    Mod.Game.PlayCry(40)
    Q.say(L("ship_passengers.wigglytuff_puup_pupuu"))
end)
passenger(655, "pie", 15, 6, 6, 2, function()
    if Q.ask(L("ship_passengers.oh_are_you_taking_dessert_orders")) == 1 then
        local order = Mod.Game.GetPlayer().sex == 1 and L("ship_passengers.miss_one_slice_of_cherry_pie") or L("ship_passengers.sir_one_slice_of_cherry_pie")
        Q.say(L("ship_passengers.1_wait_is_that_a_pok", order))
    else
        Q.say(L("ship_passengers.another_passenger_if_you_find_the"))
    end
end)
passenger(656, "family", 26, 3, 7, 0, L("ship_passengers.were_sailing_around_the_world_my"))
passenger(657, "rest", 51, 6, 5, 2, function()
    if Q.ask(L("ship_passengers.its_a_long_voyage_would_you")) ~= 1 then
        return Q.say(L("ship_passengers.come_back_whenever_you_need_a"))
    end
    heal()
    Q.say(L("ship_passengers.all_rested_enjoy_the_rest_of"))
end)
passenger(658, "agent", 83, 3, 6, 3, L("ship_passengers.shh_im_a_global_police_agent"))

passenger(659, "cook-rush", 66, 4, 7, 3, L("ship_passengers.out_of_the_way_mon_petit"))
passenger(659, "cook-ball", 65, 7, 9, 2, L("ship_passengers.someone_threw_a_strange_ball_in"))
passenger(659, "cook-dizzy", 66, 8, 6, 3, L("ship_passengers.im_so_busy_im_getting_dizzy"))
passenger(659, "cook-spuds", 65, 11, 7, 2, L("ship_passengers.hum_de_hum_i_peel_spuds"))
passenger(659, "cook-snorlax", 66, 12, 10, 3, L("ship_passengers.have_you_heard_of_snorlax_all"))
passenger(659, "cook-onions", 65, 15, 9, 2, L("ship_passengers.sniff_they_always_give_me_the"))
local dishes = {
    L("ship_passengers.salmon_du_salad_the_guests_may"),
    L("ship_passengers.eels_au_barbecue_i_fear_the"),
    L("ship_passengers.prime_beef_steak_now_do_i"),
}
passenger(659, "chef", 66, 11, 4, 1, function()
    Q.say(L("ship_passengers.i_am_le_chef_tonights_main", dishes[math.random(#dishes)]))
end)

passenger(661, "cargo", 19, 3, 6, 3, L("ship_passengers.my_buddy_machoke_is_strong_enough"))
passenger(661, "machoke", 4164, 6, 6, 2, function()
    Mod.Game.PlayCry(67)
    Q.say(L("ship_passengers.machoke_gwoh_goggoh"))
end)
passenger(666, "steward", 42, 11, 15, 3, L("ship_passengers.at_every_port_we_hold_a"))
passenger(667, "snorlax", 44, 3, 6, 3, function()
    Q.say(L("ship_passengers.in_all_my_travels_ive_never"))
    Q.dexPage(143)
    if Mod.Game.DexSighting then Mod.Game.DexSighting(143) end
end)
passenger(669, "surf", 44, 3, 6, 3, L("ship_passengers.ive_seen_pok_mon_ferry_people"))
passenger(669, "cut", 69, 6, 6, 2, L("ship_passengers.with_hm01_a_pok_mon_that"))
passenger(671, "father", 24, 3, 6, 3, L("ship_passengers.have_you_visited_the_safari_zone"))
passenger(671, "son", 8, 6, 6, 2, L("ship_passengers.dad_and_i_love_the_safari"))
passenger(672, "captain-hint", 15, 3, 6, 3, L("ship_passengers.the_captain_looked_so_pale_when"))
passenger(672, "seasick", 21, 6, 6, 2, L("ship_passengers.i_hear_even_experienced_sailors_get"))
passenger(674, "swordsman", 67, 11, 5, 1, L("ship_passengers.our_captain_is_a_master_swordsman"))
passenger(675, "party", 19, 19, 23, 2, L("ship_passengers.the_partys_over_well_be_leaving"))
passenger(675, "scrub", 67, 13, 18, 1, L("ship_passengers.scrubbing_the_deck_is_hard_work"))
passenger(675, "air", 18, 10, 24, 2, L("ship_passengers.urf_i_came_out_here_for"))

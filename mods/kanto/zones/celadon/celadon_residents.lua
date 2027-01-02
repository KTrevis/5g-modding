local L = require("campaign.kanto_text")
local Q = require("mods.scenario-kit.quest")
local actors, items, rocket = require("characters.actors"), require("data.items"), require("characters.rocket")
local Shop = require("mods.shop-kit.shop")(Q)

local function resident(zone, id, sprite, x, z, dir, dialogue, when)
    actors.place {zone=zone, id="celadon-" .. id, sprite=sprite, x=x, z=z, dir=dir, when=when,
        talk=type(dialogue) == "function" and dialogue or function() Q.say(dialogue) end}
end

-- Kanto already uses all 27 extra machine slots. Use FireRed's tutor and
-- the two compatible Kanto species from Red's TM41 list.
local softboiled = require("characters.move_specialists").tutor("taughtSoftboiled", 135, L("celadon_residents.soft_boiled"),
    L("celadon_residents.soft_boiled_restores_half_of_the"),
    function(mon) return mon.species == 113 or mon.species == 151 end)

resident(575, "koffing", 154, 78, 198, 3, L("celadon_residents.i_caught_a_koffing_on_cinnabar"))
resident(575, "gym-fan", 28, 79, 211, 0, L("celadon_residents.i_came_to_watch_a_gym"))
resident(575, "reputation", 21, 88, 201, 2, L("celadon_residents.all_those_flowers_and_people_only"))
resident(575, "lost-coins", 28, 98, 205, 0, L("celadon_residents.i_shouldve_traded_my_coins_for"))
resident(575, "softboiled", 69, 96, 204, 0, softboiled)
resident(575, "fisher", 12574, 109, 194, 2, L("celadon_residents.meet_my_partner_poliwrath_one_water"))
resident(575, "poliwrath", 4159, 107, 194, 3, L("celadon_residents.poliwrath_ribbit_ribbit"))
-- FireRed removes the two grunts and the Silph employee after Giovanni leaves.
local function occupied() return not Q.data.beatHideoutBoss end
resident(575, "grunt-south", rocket.male[1], 106, 211, 2, L("celadon_residents.what_are_you_staring_at"), occupied)
resident(575, "grunt-east", rocket.male[1], 117, 194, 2, L("celadon_residents.keep_out_of_team_rockets_way"), occupied)
resident(575, "tea", 14, 99, 193, 0, L("celadon_residents.i_burned_my_tongue_on_some"))
resident(575, "scientist", 73, 112, 201, 2, L("celadon_residents.someone_stole_the_silph_scope_from"), occupied)

-- The restaurant's first native customer gives the Coin Case in celadon.lua.
actors.onTalk(Q.map(597):npc(1), function() Q.say(L("celadon_residents.my_pok_mon_get_tired_so")) end)
resident(597, "cook", 66, 6, 4, 3, L("celadon_residents.the_kitchens_closed_for_a_little"))
resident(597, "basement", 24, 4, 5, 3, L("celadon_residents.psst_did_you_know_theres_a"))
resident(597, "diner", 63, 10, 5, 1, L("celadon_residents.munch_that_fellow_at_the_next"))
actors.onTalk(Q.map(598):npc(0), function() Q.say(L("celadon_residents.whatever_you_do_dont_touch_the")) end)
resident(598, "chief", 44, 5, 6, 3, L("celadon_residents.hear_that_jingling_those_slot_machines"))
resident(598, "shipment", rocket.male[1], 6, 5, 2, L("celadon_residents.chief_we_just_shipped_two_thousand"))
resident(599, "hotel-desk", 29, 6, 6, 1, L("celadon_residents.pok_mon_this_hotel_is_for"))
resident(599, "tourist", 17, 10, 7, 2, L("celadon_residents.im_here_with_my_brother_and"))
resident(599, "boyfriend", 19, 12, 7, 2, L("celadon_residents.i_thought_it_was_just_the"))
resident(599, "brother", 8, 12, 4, 2, L("celadon_residents.my_sister_promised_wed_go_to"))

resident(595, "manager", 29, 7, 12, 2, function()
    if Q.data.leagueChampion then return Q.say(L("celadon_residents.daisy_taught_me_to_brush_meowth")) end
    if Q.data.gaveSaffronDrink or Q.data.teaFlask then return Q.say(L("celadon_residents.the_guards_at_the_gates_share")) end
    if Q.ask(L("celadon_residents.taking_the_road_to_saffron_could")) ~= 1 then return end
    Q.data.teaFlask = true
    Q.say(L("celadon_residents.you_tucked_a_flask_of_tea"))
end)
resident(595, "meowth", 4149, 4, 11, 3, L("celadon_residents.meowth_meow"))
resident(595, "clefairy", 4132, 4, 15, 3, L("celadon_residents.clefairy_pi_pippippi"))
resident(595, "nidoran", 4126, 8, 10, 2, L("celadon_residents.nidoran_kya_kyaoo"))
resident(593, "programmer", 73, 7, 10, 1, L("celadon_residents.im_the_programmer_see_that_little"))
resident(593, "artist", 28, 7, 13, 0, L("celadon_residents.im_the_graphic_artist_hold_still"))
resident(593, "writer", 25, 13, 12, 0, L("celadon_residents.i_wrote_the_story_my_favorite"))
resident(591, "hiker", 64, 9, 7, 2, L("celadon_residents.i_know_everything_about_pok_mon"))

local function clerk(zone, id, x, z, offers)
    resident(zone, id, 77, x, z, 1, Shop.counter {
        prompt=L("celadon_residents.what_would_you_like"), offers=offers, success=L("celadon_residents.thank_you_come_again"),
        funds=L("celadon_residents.you_dont_have_enough_money"), failed=L("celadon_residents.check_the_space_in_your_bag"),
    })
end

resident(582, "receptionist", 80, 8, 14, 1, L("celadon_residents.welcome_to_celadon_department_store_tra"))
clerk(581, "supplies", 6, 8, {
    {item=3, label=L("celadon_residents.great_ball"), price=600}, {item=26, label=L("celadon_residents.super_potion"), price=700},
    {item=28, label=L("celadon_residents.revive"), price=1500}, {item=76, label=L("celadon_residents.super_repel"), price=500},
    {item=18, label=L("celadon_residents.antidote"), price=100}, {item=19, label=L("celadon_residents.burn_heal"), price=250},
    {item=20, label=L("celadon_residents.ice_heal"), price=250}, {item=21, label=L("celadon_residents.awakening"), price=250},
    {item=22, label=L("celadon_residents.paralyze_heal"), price=200},
})
clerk(581, "machines", 12, 8, {
    {item=items.tm32, label=L("celadon_residents.double_team"), price=1000}, {item=360, label=L("celadon_residents.reflect"), price=1000},
    {item=items.tm37, label=L("celadon_residents.egg_bomb"), price=2000}, {item=items.tm01, label=L("celadon_residents.mega_punch"), price=3000},
    {item=664, label=L("celadon_residents.mega_kick"), price=3000}, {item=items.tm09, label=L("celadon_residents.take_down"), price=3000},
    {item=663, label=L("celadon_residents.submission"), price=3000},
})
resident(581, "repel", 25, 6, 12, 2, L("celadon_residents.super_repel_keeps_weaker_pok_mon"))
resident(581, "revive", 15, 7, 15, 0, L("celadon_residents.going_on_a_long_trip_pick"))
resident(580, "trainer-id", 9, 5, 11, 3, L("celadon_residents.check_a_pok_mons_summary_to"))
resident(580, "kangaskhan", 12, 5, 8, 3, L("celadon_residents.my_friends_trading_me_a_kangaskhan"))
resident(580, "graveler", 13, 7, 8, 2, L("celadon_residents.i_collect_graveler_wait_the_one"))
resident(580, "trade-id", 11, 8, 15, 0, L("celadon_residents.different_trainer_id_that_pok_mon"))
clerk(579, "gifts", 10, 8, {
    {item=items.pokeDoll, label=L("celadon_residents.pok_doll"), price=1000}, {item=82, label=L("celadon_residents.fire_stone"), price=2100},
    {item=83, label=L("celadon_residents.thunder_stone"), price=2100}, {item=84, label=L("celadon_residents.water_stone"), price=2100},
    {item=85, label=L("celadon_residents.leaf_stone"), price=2100}, {item=items.linkCable, label=L("celadon_residents.link_cable"), price=2100},
    {item=140, label=L("celadon_residents.thanks_mail"), price=50},
})
resident(579, "boyfriend-gift", 19, 5, 10, 3, L("celadon_residents.i_came_to_buy_my_girlfriend"))
resident(579, "doll", 153, 11, 12, 0, L("celadon_residents.if_a_wild_pok_mon_corners"))
clerk(578, "battle", 6, 8, {
    {item=60, label=L("celadon_residents.x_accuracy"), price=950}, {item=55, label=L("celadon_residents.guard_spec"), price=700},
    {item=56, label=L("celadon_residents.dire_hit"), price=650}, {item=57, label=L("celadon_residents.x_attack"), price=500},
    {item=58, label=L("celadon_residents.x_defend"), price=550}, {item=59, label=L("celadon_residents.x_speed"), price=350},
    {item=61, label=L("celadon_residents.x_special"), price=350},
})
clerk(578, "vitamins", 12, 8, {
    {item=45, label=L("celadon_residents.hp_up"), price=9800}, {item=46, label=L("celadon_residents.protein"), price=9800},
    {item=47, label=L("celadon_residents.iron"), price=9800}, {item=48, label=L("celadon_residents.carbos"), price=9800},
    {item=49, label=L("celadon_residents.calcium"), price=9800}, {item=52, label=L("celadon_residents.zinc"), price=9800},
})
resident(578, "calcium", 44, 5, 12, 1, L("celadon_residents.calcium_helps_special_attack_for_speed"))
resident(578, "protein", 68, 11, 13, 3, L("celadon_residents.protein_for_attack_iron_for_defense"))
resident(577, "brother-roof", 18, 13, 9, 0, L("celadon_residents.my_little_sisters_a_trainer_youd"))

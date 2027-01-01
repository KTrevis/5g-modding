local L = require("campaign.kanto_text")
-- Shops share the Center's ground floor in Black. Leave the nurse, the two
-- sales counters and the upstairs services under native control.
local actors = require("characters.actors")
local Q = require("mods.scenario-kit.quest")
-- Visitors look at what they talk about: the shop counter, the magazine rack,
-- the PC, the nurse or each other. Avoid sharing a sprite within one Center.
local function visitor(zone, id, sprite, x, z, line, dir)
    actors.place {zone=zone, id=id, sprite=sprite, x=x, z=z, dir=dir or 1,
        talk=type(line) == "function" and line or function() Q.say(line) end}
end

-- The Black Center template gives object 7 a line about White Forest.
-- Bind it even on maps that omit the backpacker. This never spawns an NPC.
local registry = require("mods.regions.registry")
local function backpacker()
    local id = registry.GetRegion()
    local name = id and L("region." .. id)
    if not name or name == "region." .. id then return Q.say(L("center_visitors.free_healing")) end
    Q.say(L("viridian.theres_a_pok_mon_center_in", name))
end
for zone in pairs(assert(Mod.ReadTable("kanto_centers"))) do
    if zone > 0 then actors.onTalk(Q.map(zone):npc(7), backpacker) end
end

-- The parcel quest owns both Viridian clerks.
visitor(439, "viridian-pc", 44, 3, 12, L("center_visitors.the_receptionist_showed_me_how_to"), 3)
visitor(439, "viridian-antidote", 11, 9, 15, L("center_visitors.i_always_buy_antidotes_before_walking"), 3)
visitor(439, "viridian-shopper", 31, 5, 16, function()
    Q.say(Q.data.chenParcel == "delivered" and L("center_visitors.theyve_got_potions_in_stock_again")
        or L("center_visitors.no_potions_left_on_the_shelf"))
end, 3)

visitor(447, "pewter-phone", 44, 3, 12, L("center_visitors.what_team_rockets_at_mt_moon"), 2)
visitor(447, "pewter-jigglypuff", 4136, 11, 12, function()
    Mod.Game.PlayCry(39)
    Q.say(L("center_visitors.jigglypuff_puu_pupuu"))
end, 2)
visitor(447, "pewter-buyer", 11, 9, 17, L("center_visitors.an_old_man_sold_me_a"), 3)
visitor(447, "pewter-collector", 73, 5, 16, L("center_visitors.even_a_weak_pok_mon_can"), 3)

visitor(453, "moon-belt", 11, 3, 12, L("center_visitors.see_the_six_pok_balls_on"))
visitor(453, "moon-phenomena", 26, 13, 13, L("center_visitors.rustling_grass_dust_clouds_in_caves"))
visitor(453, "moon-news", 44, 10, 13, L("center_visitors.team_rocket_struck_again_in_cerulean"), 2)

visitor(463, "cerulean-collector", 73, 3, 12, L("center_visitors.they_say_bill_will_do_anything"), 2)
visitor(463, "cerulean-bill", 44, 11, 12, L("center_visitors.people_call_bill_a_pok_maniac"), 2)
visitor(463, "cerulean-repel", 31, 9, 15, L("center_visitors.using_repel_put_your_strongest_pok"), 3)
visitor(463, "cerulean-candy", 15, 5, 16, L("center_visitors.have_you_ever_found_a_rare"), 3)

visitor(547, "vermilion-stats", 63, 3, 12, L("center_visitors.two_pok_mon_at_the_same"), 3)
visitor(547, "vermilion-poison", 67, 11, 12, L("center_visitors.my_pok_mon_got_poisoned_at"), 2)
visitor(547, "vermilion-rocket", 18, 9, 15, L("center_visitors.team_rocket_sells_stolen_pok_mon"), 3)
visitor(547, "vermilion-trust", 69, 5, 16, L("center_visitors.is_a_pok_mon_good_or"), 3)

visitor(510, "tunnel-types", 44, 3, 12, L("center_visitors.every_type_has_strengths_and_weaknesses"), 2)
visitor(510, "tunnel-nugget", 63, 10, 13, L("center_visitors.i_nearly_threw_away_a_nugget"))

visitor(497, "lavender-gold", 44, 3, 12, L("center_visitors.team_rocket_would_do_anything_for"), 3)
visitor(497, "lavender-witness", 14, 11, 12, L("center_visitors.i_saw_cubones_mother_trying_to"), 2)
visitor(497, "lavender-battle", 30, 9, 15, L("center_visitors.im_looking_for_x_attack_and"), 3)
visitor(497, "lavender-shopper", 31, 5, 16, function()
    Q.say(Q.data.rescuedFuji and L("center_visitors.i_found_a_nugget_in_the")
        or L("center_visitors.a_revive_gets_a_fainted_pok"))
end, 3)

visitor(596, "celadon-flute", 44, 3, 12, L("center_visitors.the_pok_flute_can_wake_up"), 3)
visitor(596, "celadon-cyclist", 30, 10, 13, L("center_visitors.i_rode_all_the_way_up"), 2)

visitor(492, "saffron-growth", 18, 3, 12, L("center_visitors.my_pok_mon_train_together_but"), 3)
visitor(492, "saffron-silph", 44, 11, 12, L("center_visitors.everyones_heard_of_silph_co_no"))
visitor(492, "saffron-repel", 73, 9, 15, L("center_visitors.max_repel_lasts_longer_than_super"), 3)
visitor(492, "saffron-revive", 15, 5, 17, L("center_visitors.revives_cost_a_lot_but_theyre"), 0)

visitor(625, "fuchsia-training", 18, 3, 12, L("center_visitors.i_used_to_rely_on_one"), 2)
visitor(625, "fuchsia-league", 28, 11, 12, L("center_visitors.a_little_trail_west_of_viridian"))
visitor(625, "fuchsia-flags", 24, 9, 15, L("center_visitors.do_you_have_any_safari_zone"), 3)
visitor(625, "fuchsia-speed", 26, 5, 16, L("center_visitors.try_an_x_speed_in_battle"), 3)

visitor(727, "cinnabar-evolution", 26, 3, 12, L("center_visitors.want_your_pok_mon_to_stay"), 3)
visitor(727, "cinnabar-trades", 73, 11, 12, L("center_visitors.pok_mon_you_get_in_trades"), 2)

-- HeartGold's nurse says this one. Black keeps its own nurse.
visitor(978, "silver-climber", 32, 5, 16, L("center_visitors.trainers_who_want_to_grow_stronger"), 3)

local L = require("campaign.kanto_text")
local actors = require("characters.actors")
local Q = require("mods.scenario-kit.quest")

local function visitor(zone, id, sprite, x, z, talk, dir)
    actors.place {zone=zone, id=id, sprite=sprite, x=x, z=z, dir=dir or 1, talk=talk}
end

visitor(439, "viridian-rest", 30, 3, 15, function()
    Q.say(L("early_visitors.my_partner_used_up_every_move"))
end, 0)

visitor(447, "pewter-nap", 19, 10, 12, function()
    Q.say(L("early_visitors.i_stayed_up_all_night_to"))
end, 3)
visitor(447, "pewter-club", 26, 9, 14, function()
    if Q.data.berryBulletin then
        Q.say(L("early_visitors.show_our_bulletin_to_the_editor"))
    elseif Q.ask(L("early_visitors.i_run_the_berry_club_want")) == 1 then
        Q.data.berryBulletin = true
        Q.say(L("early_visitors.berry_club_issue_one_a_ripe"))
    else
        Q.say(L("early_visitors.ill_keep_a_copy_for_you"))
    end
end, 2)
visitor(447, "pewter-trade-moon", 15, 3, 14, function()
    Q.say(L("early_visitors.i_caught_two_clefairy_my_friend"))
end, 3)
visitor(447, "pewter-trade-spark", 30, 4, 14, function()
    Q.say(L("early_visitors.im_sending_pikachu_home_with_my"))
end, 2)

visitor(463, "cerulean-boxes", 11, 3, 15, function()
    Q.say(L("early_visitors.bill_spent_weeks_looking_for_one"))
end, 2)
visitor(463, "cerulean-upstairs", 26, 10, 13, function()
    Q.say(L("early_visitors.the_stairs_lead_to_the_communication"))
end, 3)

visitor(547, "vermilion-types", 31, 3, 15, function()
    if Q.ask(L("early_visitors.can_you_pick_a_good_type")) == 1 then
        Q.say(L("early_visitors.my_pick_is_ground_even_a"))
    else
        Q.say(L("early_visitors.electric_attacks_cant_touch_ground_type"))
    end
end, 2)

actors.place {zone=437, id="viridian-customer", sprite=30, x=4, z=6, dir=3,
    talk=function() Q.say(L("early_visitors.i_came_for_potions_looks_like")) end}

actors.place {zone=501, id="lavender-battle-items", sprite=25, x=9, z=6, dir=1,
    talk=function() Q.say(L("early_visitors.im_looking_for_x_attack_and")) end}

actors.place {zone=501, id="lavender-revive", sprite=30, x=4, z=8, dir=3,
    talk=function() Q.say(L("early_visitors.i_always_pack_a_revive_for")) end}

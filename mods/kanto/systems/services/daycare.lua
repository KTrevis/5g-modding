local L = require("campaign.kanto_text")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game

local function compatibility(first, route5)
    local score = first.compatibility
    if score == 70 then return Q.say(L("daycare.they_really_seem_to_like_each")) end
    if score == 50 then return Q.say(L("daycare.the_two_seem_to_get_along")) end
    if score == 20 then
        return Q.say(route5 and L("daycare.they_might_have_an_egg_but")
            or L("daycare.they_dont_seem_to_like_each"))
    end
    if route5 then return Q.say(L("daycare.these_two_wont_have_an_egg")) end
    return Q.say(L("daycare.they_prefer_playing_with_other_pok"))
end

local function label(mon)
    return L("daycare.1_lv_2", (mon.name or L("daycare.pok_mon")), mon.level)
end

local function offerEgg()
    if Q.ask(L("daycare.your_pok_mon_had_an_egg")) ~= 1 then
        -- Cancelling a menu must never throw an Egg away.
        local choice = Q.choose(L("daycare.if_i_keep_it_you_cant"),{L("daycare.take_the_egg"),L("daycare.let_him_keep_it"),L("daycare.decide_later")})
        if choice == 2 then
            if G.DeclineDaycareEgg() then return Q.say(L("daycare.thank_you_ill_take_good_care")) end
            return Q.say(L("daycare.give_me_a_moment_please_ask"))
        end
        if choice ~= 1 then return end
    end
    if not G.ReceiveDaycareEgg() then return Q.say(L("daycare.make_room_in_your_party_and")) end
    Q.say(L("daycare.you_received_the_egg_your_pok"))
end

local function attendant()
    if G.DaycareEggReady() then return offerEgg() end
    local first = G.GetDaycare(true)
    if not first then return Q.say(L("daycare.im_the_day_care_man_talk")) end
    local second = G.GetDaycare(true, 2)
    if not second then return Q.say(L("daycare.1_is_doing_fine", label(first))) end
    Q.say(L("daycare.1_and_2_are_doing_fine", label(first), label(second)))
    return compatibility(first)
end

local function withdraw(mon, index)
    local name = label(mon)
    if Q.ask(L("daycare.1_grew_2_levels_pick_it", name, mon.gained, mon.price)) ~= 1 then return end
    local slot, why = G.WithdrawDaycare(mon.personality,mon.price,true,index)
    if slot then return Q.say(L("daycare.1_is_back_with_you", name)) end
    if why == "funds" then return Q.say(L("daycare.you_dont_have_enough_money")) end
    if why == "full" then return Q.say(L("daycare.make_room_in_your_party_first")) end
    Q.say(L("daycare.check_your_party_and_try_again"))
end

local function deposit()
    if G.PartyCount() < 2 then return Q.say(L("daycare.keep_at_least_one_healthy_pok")) end
    local mon, slot = Q.choosePokemon(L("daycare.who_should_stay_at_the_day"),function(m) return m:Name() end)
    if not mon then return end
    local id = mon.personality
    if Q.ask(L("daycare.leave_1_here_its_100_plus", mon:Name())) ~= 1 then return end
    local ok, why = G.DepositDaycare(slot,id,true)
    if ok then Q.say(L("daycare.well_raise_your_pok_mon_while")) return true end
    if why == "occupied" then return Q.say(L("daycare.were_already_looking_after_two_pok")) end
    if why == "last" then return Q.say(L("daycare.keep_a_healthy_pok_mon_with")) end
    if why == "egg" then return Q.say(L("daycare.we_cant_board_eggs")) end
    Q.say(L("daycare.please_check_your_party_and_try"))
end

local function desk(route5)
    if G.DaycareEggReady() then
        if route5 then return offerEgg() end
        return Q.say(L("daycare.my_husband_was_looking_for_you"))
    end
    local first, reason = G.GetDaycare(true)
    if not first then
        if reason ~= "empty" then return Q.say(L("daycare.please_give_me_a_moment_to")) end
        local welcome = route5 and L("daycare.i_can_raise_two_pok_mon")
            or L("daycare.we_can_raise_two_pok_mon")
        if Q.ask(welcome) ~= 1 then return end
        if deposit() and G.PartyCount() > 1 and Q.ask(L("daycare.we_can_look_after_one_more")) == 1 then deposit() end
        return
    end
    local second = G.GetDaycare(true,2)
    if second then
        if route5 then compatibility(first, true) end
        local choice = Q.choose(L("daycare.pick_up_which_pok_mon"),{label(first),label(second),L("daycare.cancel")})
        if choice == 1 then return withdraw(first,1) end
        if choice == 2 then return withdraw(second,2) end
        return
    end
    local choice = Q.choose(L("daycare.day_care"), {L("daycare.withdraw_1", label(first)), L("daycare.leave_another_pok_mon"), L("daycare.cancel")})
    if choice == 1 then return withdraw(first,1) end
    if choice == 2 then deposit() end
end

return {
    route5 = function() return desk(true) end,
    desk = function() return desk(false) end,
    attendant = attendant,
}

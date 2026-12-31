local L = require("campaign.kanto_text")
local World = require("mods.world-kit.world")
local Q = require("mods.scenario-kit.quest")
local battles = require("systems.trainers.battles")
local state, player = Q.data, Q.player
local items, actors = require("data.items"), require("characters.actors")
local route, city = Q.map(429), Q.map(434)
local P = require("mods.progression-kit.progression")
local delivered = P.define("viridian.north", {{label=L("viridian.deliver_oaks_parcel"), test=Q.completed("parcel")}})

-- Route 1. Leave the sample available when the bag refuses it.
local function sample()
    if state.route1Potion then
        Q.say(L("viridian.we_also_carry_pok_balls_for"))
        return
    end
    Q.say(L("viridian.hi_i_work_at_a_pok"))
    Q.say(L("viridian.i_know_ill_give_you_a"))
    if not player:receiveItem(items.potion) then
        Q.say(L("viridian.you_have_too_much_stuff_with"))
        return
    end
    state.route1Potion = true
    Q.reward(items.potion, L("viridian.potion"), L("viridian.medicine"), 1302)
    Q.say(L("viridian.you_got_a_potion"))
end

actors.place {id = "sample", behavior = "still", zone = 429, sprite = 77, x = 42, z = 235, dir = 3, talk = sample}
actors.place {id = "ledges", behavior = "horizontal", zone = 429, sprite = 11, x = 53, z = 217, dir = 2, talk = function()
    Q.say(L("viridian.see_those_ledges_along_the_road"))
    Q.say(L("viridian.you_can_get_back_to_pallet"))
end}
route:onInteract(45, 236, function() Q.say(L("viridian.route_1_pallet_town_to_viridian")) end)

local moves, groundItem = require("systems.field.field_moves"), require("systems.field.pickup")
actors.place {id = "viridianTree", zone = 434, sprite = moves.cutTreeSprite, x = 41, z = 164, dir = 1,
    when = function() return not state.viridianTreeCut end,
    talk = function(actor)
        if moves.cut(L("viridian.use_cut_on_this_tree")) and actor:Despawn() then
            state.viridianTreeCut = true
        end
    end}
groundItem(434, "viridianPotion", 40, 164, items.potion, L("viridian.a_potion"), {location = L("viridian.medicine")})

-- Viridian's north exit has two paved lanes and two grass tiles.
-- Guard all four tiles as a fallback for saves made behind the old man or a blocked return step.
local function sleepy()
    Q.say(L("viridian.you_cant_go_through_here_this"))
end

local gymOpen = P.define("viridian.gym", P.badges(require("campaign.region").badgeNames, 7))
local function gymLocked() return not gymOpen() end

city:onInteract(56, 168, function()
    Q.say(L("viridian.the_gyms_doors_are_locked"))
end, gymLocked)

city:onStep(function(e)
    if e.dir == 0 and e.z == 166 and (e.x == 43 or e.x == 44) and not delivered() then
        Q.run("privateProperty", function()
            sleepy()
            player:walkTo(e.x, e.z + 1)
        end)
    end
end)

local northExit = World.line(42, 161, 4, false, function() return not delivered() end)
actors.onEnter(434, function()
    return World.block(56, 168, gymLocked()) and northExit()
end)

actors.place {id = "sleepy", zone = 434, sprite = 69, x = 43, z = 165, dir = 1,
    when = function() return not delivered() end, talk = sleepy}
actors.place {id = "coffee", zone = 434, sprite = 69, x = 42, z = 163, dir = 3,
    when = delivered, talk = function()
        if state.beatBrock then
            Q.say(L("viridian.a_boulder_badge_remember_our_catching"))
        else
            Q.say(L("viridian.ahh_ive_had_my_coffee_now"))
        end
        if Q.ask(L("viridian.are_you_in_a_hurry")) == 1 then
            Q.say(L("viridian.time_is_money_go_along_then"))
            return
        end
        Q.say(L("viridian.i_see_youre_using_a_pok"))
        Q.say(L("viridian.watch_closely_ill_use_one_of"))
        -- Skin 6 shares Black's throw animation, without a partner or a Bag menu.
        if not Q.wildBattle(13, 5, battles.lesson) then
            return Q.say(L("viridian.looks_like_the_pok_mon_got"))
        end
        Q.say(L("viridian.got_it_if_a_pok_mon"))
    end}
actors.place {id = "granddaughter", zone = 434, sprite = 14, x = 42, z = 166, dir = 3, talk = function()
    Q.say(delivered() and L("viridian.when_i_go_shop_in_pewter")
        or L("viridian.oh_grandpa_dont_be_so_mean"))
end}

city:onInteract(42, 174, function() Q.say(L("viridian.viridian_city_the_eternally_green_parad")) end)
city:onInteract(50, 169, function() Q.say(L("viridian.viridian_city_pok_mon_gym")) end)
city:onInteract(42, 187, function()
    Q.say(L("viridian.trainer_tips_the_battle_moves_of"))
    Q.say(L("viridian.to_replenish_pp_rest_your_tired"))
end)
city:onInteract(45, 162, function()
    Q.say(L("viridian.trainer_tips_catch_pok_mon_and"))
end)

-- Local interiors reuse the residents already placed in Kenon.
local house, school = Q.map(435), Q.map(436)
actors.onTalk(house:npc(0), function()
    Q.say(L("viridian.coming_up_with_nicknames_is_fun"))
end)
actors.onTalk(house:npc(1), function() Q.say(L("viridian.my_daddy_loves_pok_mon_too")) end)
actors.onTalk(Q.map(437):npc(0), function() Q.say(L("viridian.the_pok_mart_in_the_pok")) end)
actors.onTalk(Q.map(439):npc(7), function()
    Q.say(L("viridian.theres_a_pok_mon_center_in"))
end)

actors.onTalk(school:npc(0), function() Q.say(L("viridian.okay_be_sure_to_read_the")) end)
actors.onTalk(school:npc(1), function() Q.say(L("viridian.whew_im_trying_to_memorize_all")) end)
local function caterpillars()
    if Q.ask(L("viridian.you_want_to_know_about_the")) == 1 then
        Q.say(L("viridian.caterpie_has_no_poison_but_weedle"))
    else
        Q.say(L("viridian.oh_ok_then"))
    end
end
actors.onTalk(school:npc(2), caterpillars)
actors.place {id = "viridian-bugs", zone = 434, sprite = 12, x = 57, z = 183, dir = 2, talk = caterpillars}
actors.place {id = "viridian-boy", zone = 434, sprite = 11, x = 41, z = 179, dir = 1,
    talk = function()
        Q.say(L("viridian.those_pok_balls_at_your_waist"))
    end}
actors.place {id = "viridian-elder", zone = 434, sprite = 69, x = 59, z = 169, dir = 2,
    talk = function()
        Q.say(gymOpen() and L("viridian.viridian_gyms_leader_has_returned")
            or L("viridian.this_pok_mon_gym_is_always"))
    end}

-- Black teaches Dream Eater with its native TM85, not Kanto's TM42.
local dreamEater = 412
actors.place {id = "viridian-dreamer", zone = 434, sprite = 63, x = 36, z = 183, dir = 1,
    talk = function()
        if not state.gotDreamEater then
            Q.say(L("viridian.yawn_i_must_have_dozed_off"))
            Q.say(L("viridian.where_did_this_tm_come_from"))
            if not player:receiveItem(dreamEater) then return Q.say(L("viridian.you_have_too_much_stuff_already")) end
            state.gotDreamEater = true
            Q.reward(dreamEater, L("viridian.tm85"), L("viridian.dream_eater"), items.keyItemJingle)
        end
        Q.say(L("viridian.tm85_contains_dream_eater_snore"))
    end}
actors.place {id = "viridian-speary", zone = 435, sprite = 4117, x = 9, z = 8, dir = 2,
    talk = function()
        Mod.Game.PlayCry(21)
        Q.say(L("viridian.speary_tetweet"))
    end}
house:onInteract(7, 3, function() Q.say(L("viridian.spearow_named_speary")) end)

school:onInteract(5, 7, function()
    Q.say(L("viridian.you_looked_at_the_notebook"))
    Q.say(L("viridian.first_page_pok_balls_are_used"))
    Q.say(L("viridian.people_who_raise_and_make_pok"))
    if Q.ask(L("viridian.turn_the_page")) ~= 1 then return end
    Q.say(L("viridian.second_page_a_healthy_pok_mon"))
    Q.say(L("viridian.poison_burns_and_other_damage_are"))
    if Q.ask(L("viridian.turn_the_page")) ~= 1 then return end
    Q.say(L("viridian.third_page_pok_mon_trainers_seek"))
    Q.say(L("viridian.battles_are_constantly_fought_at_pok"))
    if Q.ask(L("viridian.turn_the_page")) ~= 1 then return end
    Q.say(L("viridian.fourth_page_the_goal_for_pok"))
    Q.say(L("viridian.do_so_to_earn_the_right"))
    Q.say(L("viridian.girl_hey_dont_look_at_my"))
end)

local function blackboard()
    local topics = {L("viridian.sleep"), L("viridian.poison"), L("viridian.paralysis"), L("viridian.burn"), L("viridian.frozen"), L("viridian.exit")}
    local notes = {
        L("viridian.a_pok_mon_cant_attack_if"),
        L("viridian.when_poisoned_a_pok_mons_health"),
        L("viridian.paralysis_could_make_pok_mon_moves"),
        L("viridian.a_burn_reduces_power_it_also"),
        L("viridian.if_frozen_a_pok_mon_becomes"),
    }
    Q.say(L("viridian.the_blackboard_describes_pok_mon_status"))
    while true do
        local index = Q.choose(L("viridian.which_heading_do_you_want_to"), topics)
        if not notes[index] then return end
        Q.say(notes[index])
    end
end
-- The board hangs on the wall north of the last walkable row.
for x = 6, 7 do
    school:onInteract(x, 2, blackboard)
end

require("characters.early_visitors")

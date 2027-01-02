local L = require("campaign.kanto_text")
local keys = require("zones.sevii.sevii_items")
local tradeGift = require("systems.services.trade_gift")
-- Cerulean and Vermilion share the two halves of the Bike Voucher quest.
local Q, actors = require("mods.scenario-kit.quest"), require("characters.actors")
local state, items = Q.data, require("data.items")
local function line(text)
    return function() Q.say(text) end
end
local function resident(zone, id, sprite, x, z, dir, talk)
    actors.place {zone=zone, id=id, sprite=sprite, x=x, z=z, dir=dir, talk=talk}
end
local function cry(species, text)
    return function()
        Mod.Game.PlayCry(species)
        Q.say(text)
    end
end

-- Red/Blue trades. Keep the requested Pokémon in the party until Trade succeeds.
local function exchange(key, wanted, request, species, offer, nickname, owner, trainerId, female)
    return function()
        if state[key] then return Q.say(L("harbor_residents.hows_1_my_2_is_settling", nickname, request)) end
        if Q.ask(L("harbor_residents.would_you_trade_your_1_for", request, offer, nickname)) ~= 1 then
            return Q.say(L("harbor_residents.maybe_another_time_then"))
        end
        local mon, why = Q.choosePokemon(L("harbor_residents.choose_your_1", request), function(p)
            return L("harbor_residents.1_lv_2", p:Name(), p.level)
        end)
        if why == "empty" then return Q.say(L("harbor_residents.bring_a_1_along_next_time", request)) end
        if not mon then return end
        if mon.isEgg == 1 or mon.species ~= wanted then return Q.say(L("harbor_residents.im_looking_for_a_1", request)) end
        if not mon:Trade {wanted=wanted, species=species, trainer=owner, trainerId=trainerId,
            female=female, nickname=nickname} then
            return Q.say(L("harbor_residents.the_trade_didnt_go_through_check"))
        end
        state[key] = true
        tradeGift(why, species)
        Q.say(L("harbor_residents.you_traded_1_for_2_a", request, nickname, offer))
    end
end

local reactions = {L("harbor_residents.slowbro_took_a_snooze"), L("harbor_residents.slowbro_is_loafing_around"), L("harbor_residents.slowbro_turned_away"), L("harbor_residents.slowbro_ignored_orders")}
-- Reuse the trainer and officer sprites across town. Extra sprites made the last
-- two residents render as shadows while the rival and thief were both here.
local function slowbro()
    Mod.Game.PlayCry(80)
    Q.say(reactions[math.random(#reactions)])
end
resident(458, "cerulean-trainer", 11, 180, 85, 1, line(L("harbor_residents.youre_a_trainer_too_collecting_battling")))
resident(458, "cerulean-path", 8, 171, 85, 2, function()
    Q.say(state.gotSSTicket and L("harbor_residents.slowbro_finally_moved_turns_out_it")
        or L("harbor_residents.i_thought_that_slowbro_was_going"))
end)
resident(458, "cerulean-dex", 14, 155, 81, 3, line(L("harbor_residents.youre_writing_an_encyclopedia_about_pok")))
resident(458, "cerulean-cyclist", 14, 155, 92, 3, line(L("harbor_residents.i_want_a_bright_red_bicycle")))
local commands = {
    L("harbor_residents.slowbro_use_sonic_boom_come_on"),
    L("harbor_residents.slowbro_punch_no_thats_the_wrong"),
    L("harbor_residents.slowbro_withdraw_oh_dear_it_takes"),
}
local function coach() Q.say(commands[math.random(#commands)]) end
-- Reposition the pair on the next visit, once Bill has issued the ticket.
local function practice(id, sprite, x, dir, talk)
    actors.place {zone=458, id=id, sprite=sprite, x=x, z=93, dir=dir, talk=talk,
        when=function() return not state.gotSSTicket end}
    actors.place {zone=458, id=id .. "-shade", sprite=sprite, x=x, z=92, dir=dir, talk=talk,
        when=function() return state.gotSSTicket end}
end
practice("cerulean-slowbro", 4177, 175, 1, slowbro)
practice("cerulean-coach", 14, 176, 2, coach)
resident(465, "bike-shopper", 26, 9, 7, 2, line(L("harbor_residents.a_city_bike_suits_me_just")))
resident(465, "bike-admirer", 10, 5, 9, 2, function()
    Q.say((state.gotBicycle or Q.player:hasItem(items.bicycle)) and L("harbor_residents.wow_your_bicycle_is_really_cool")
        or L("harbor_residents.these_bikes_look_great_but_have"))
end)

local badges = {
    L("harbor_residents.brocks_boulder_badge_lets_you_use"),
    L("harbor_residents.mistys_cascade_badge_lets_you_use"),
    L("harbor_residents.lt_surges_thunder_badge_lets_you"),
    L("harbor_residents.erikas_rainbow_badge_lets_you_use"),
    L("harbor_residents.kogas_soul_badge_lets_you_surf"),
    L("harbor_residents.sabrina_awards_the_marsh_badge_at"),
    L("harbor_residents.blaine_awards_the_volcano_badge_youll"),
    L("harbor_residents.the_earth_badge_is_the_last"),
}
local names = require("campaign.region").badgeNames
local garden = Q.map(459)
actors.onTalk(garden:npc(0), function()
    while true do
        local i = Q.choose(L("harbor_residents.which_badge_would_you_like_to"), names)
        if not badges[i] then return end
        Q.say(badges[i])
        if Q.ask(L("harbor_residents.would_you_like_to_hear_about")) ~= 1 then return end
    end
end)
actors.onTalk(garden:npc(1), line(L("harbor_residents.the_back_door_leads_to_our")))
actors.onTalk(Q.map(460):npc(0), line(L("harbor_residents.go_north_across_nugget_bridge_and")))
actors.onTalk(Q.map(462):npc(0), line(L("harbor_residents.my_bike_is_still_in_the")))
-- A local newsletter connects the club in Pewter with the two workshops.
local oran = 155
resident(462, "berry-editor", 44, 5, 8, 3, function()
    if not state.berryBulletin then return Q.say(L("harbor_residents.i_edit_the_berry_club_bulletin")) end
    if state.berryIssueClaimed then return Q.say(L("harbor_residents.take_an_oran_berry_to_the")) end
    if Q.ask(L("harbor_residents.a_reader_quick_quiz_is_a")) ~= 1 then
        return Q.say(L("harbor_residents.have_another_look_at_the_first"))
    end
    if not Q.player:receiveItem(oran) then return Q.say(L("harbor_residents.your_bag_is_full_ill_save")) end
    state.berryIssueClaimed = true
    Q.reward(oran, L("harbor_residents.oran_berry"), L("harbor_residents.berries"))
    Q.say(L("harbor_residents.you_got_it_show_this_sample"))
end)
actors.onTalk(Q.map(467):npc(0), function()
    -- The jar stays at the mill so no extra Key Item slot is needed.
    if state.berryPowder == nil then
        Q.say(L("harbor_residents.ive_set_aside_a_jar_for"))
        state.berryPowder = 0
    end
    if state.berryPowder == 0 then
        if not Q.player:hasItem(oran) then return Q.say(L("harbor_residents.need_a_berry_the_editor_in")) end
        if Q.ask(L("harbor_residents.grind_one_oran_berry_for_your")) ~= 1 then return Q.say(L("harbor_residents.come_back_when_your_berry_is")) end
        if not Q.player:handOverItem(oran) then return Q.say(L("harbor_residents.i_couldnt_find_that_berry_in")) end
        state.berryPowder = 1
        Q.say(L("harbor_residents.the_millstones_spin_your_jar_fills"))
    end
    if Q.ask(L("harbor_residents.trade_the_powder_in_your_jar")) ~= 1 then return Q.say(L("harbor_residents.ill_keep_your_jar_here")) end
    if not Q.player:receiveItem(items.potion) then return Q.say(L("harbor_residents.make_some_room_in_your_bag")) end
    state.berryPowder = 0
    Q.reward(items.potion, L("harbor_residents.potion"), L("harbor_residents.medicine"))
end)
local tradeHouse = Q.map(466)
actors.onTalk(tradeHouse:npc(0), line(L("harbor_residents.my_husband_loves_trading_pok_mon")))
actors.onTalk(tradeHouse:npc(1), exchange("tradedLola", 61, L("harbor_residents.poliwhirl"), 124, L("harbor_residents.jynx"), L("harbor_residents.lola"), L("harbor_residents.don"), 50466, false))

resident(545, "verm-water", 21, 125, 269, 2, line(L("harbor_residents.we_keep_the_harbor_clean_grimer")))
resident(545, "verm-watcher", 69, 135, 272, 2, function()
    Q.say(state.shipLeft and L("harbor_residents.the_s_s_anne_has_sailed")
        or L("harbor_residents.did_you_see_the_s_s"))
end)
resident(545, "verm-builder", 28, 146, 269, 3, line(L("harbor_residents.im_putting_up_a_building_here")))
resident(545, "verm-machop", 4163, 149, 269, 1, cry(66, L("harbor_residents.machop_guoh_gogogoh_machop_is_stomping")))
resident(545, "verm-sailor", 12571, 140, 280, 2, function()
    Q.say(state.shipLeft and L("harbor_residents.the_s_s_anne_has_left")
        or L("harbor_residents.the_s_s_anne_is_a"))
end)
-- The town and the port share a field. A bridge leads south to the east
-- pier, where the sailor checks passes and walks the player aboard. The
-- purser asks for the destination on deck.
resident(545, "verm-ferry", 12571, 139, 273, 1, function()
    if not state.shipLeft then return Q.say(L("harbor_residents.welcome_to_the_s_s_anne")) end
    if not state.seviiTrip then return Q.say(L("harbor_residents.youll_need_a_tri_pass_meet")) end
    Q.say(L("harbor_residents.the_sevii_ferry_boards_at_the"))
end)
local gangway = require("mods.world-kit.world").warp {zone=828, x=23, z=4, dir=1,
    retry=require("systems.field.scene_retry")(16)}
local function embark()
    local p = Q.player:position()
    if p and p.x ~= 164 then Q.player:walkTo(164, p.z) end
    -- The native gangway takes over on arrival and ends this scene.
    Q.player:walkTo(164, 326)
    return gangway()
end
actors.place {zone=650, id="verm-pier", sprite=12571, x=165, z=323, dir=2,
    when=function() return state.shipLeft end, talk=function()
    if not state.seviiTrip then return Q.say(L("harbor_residents.youll_need_a_tri_pass_meet")) end
    if not keys.migrate() or not keys.hasPass() then return Q.say(L("harbor_residents.please_bring_your_tri_pass_or")) end
    if state.mysticTicket and not state.shownMystic and Q.player:hasItem(items.mysticTicket) then
        Q.say(L("harbor_residents.a_mysticticket_we_can_take_you"))
        state.shownMystic = true
    end
    if state.auroraTicket and not state.shownAurora and Q.player:hasItem(items.auroraTicket) then
        Q.say(L("harbor_residents.an_auroraticket_well_take_you_to"))
        state.shownAurora = true
    end
    if Q.ask(L("harbor_residents.the_sevii_ferry_is_boarding_show")) ~= 1 then
        return Q.say(L("harbor_residents.well_be_here_when_youre_ready"))
    end
    Q.say(L("harbor_residents.welcome_aboard_the_purser_will_announce"))
    if not embark() then Q.say(L("harbor_residents.the_gangway_is_blocked_lets_try")) end
end}
actors.place {zone=545, id="verm-aide", sprite=69, x=148, z=279, dir=2,
    when=function() return not state.spokeToPortAide end, talk=function(actor)
        Q.say(state.gotFlash and L("harbor_residents.did_flash_help_you_find_your")
            or L("harbor_residents.one_of_professor_oaks_aides_is"))
        state.spokeToPortAide = true
        actor:Despawn()
    end}
resident(549, "verm-dux", 9, 5, 5, 1, exchange("tradedDux", 21, L("harbor_residents.spearow"), 83, L("harbor_residents.farfetchd"), L("harbor_residents.dux"), L("harbor_residents.lea"), 50549, true))
resident(550, "verm-letter", 12, 7, 5, 2, line(L("harbor_residents.im_sending_a_letter_to_saffron")))
resident(550, "verm-pidgey", 4112, 4, 6, 3, cry(16, L("harbor_residents.pidgey_kurukkoo")))
resident(550, "verm-post", 14, 9, 8, 2, line(L("harbor_residents.pidgey_always_flies_north_i_wonder")))
local function letter()
    Q.say(L("harbor_residents.dear_pippi_i_hope_to_see"))
end
Q.map(550):onInteract(5, 5, letter)
Q.map(550):onInteract(6, 5, letter)
resident(552, "verm-harbor", 67, 5, 6, 3, line(L("harbor_residents.from_my_window_i_can_see")))

-- Each boast changes the other fan's next line, including after a save.
resident(548, "fan-pikachu-owner", 20, 11, 8, 2, function()
    if state.pikachuBoast then
        state.pikachuBoast = false
        return Q.say(L("harbor_residents.humph_my_pikachu_is_twice_as"))
    end
    state.seelBoast = true
    Q.say(L("harbor_residents.isnt_my_pikachus_tail_adorable"))
end)
resident(548, "fan-seel-owner", 22, 3, 8, 3, function()
    if state.seelBoast then
        state.seelBoast = false
        return Q.say(L("harbor_residents.oh_dear_my_seel_is_far"))
    end
    state.pikachuBoast = true
    Q.say(L("harbor_residents.i_love_my_seel_it_squeals"))
end)
resident(548, "fan-pikachu", 4121, 11, 9, 2, cry(25, L("harbor_residents.pikachu_chu_pikachu")))
resident(548, "fan-seel", 4183, 3, 9, 3, cry(86, L("harbor_residents.seel_kyuoo")))
resident(548, "fan-reception", 80, 9, 4, 1, function()
    Q.say(state.leagueChampion and L("harbor_residents.daisy_in_pallet_town_gave_a")
        or L("harbor_residents.our_chairman_loves_to_talk_about"))
end)

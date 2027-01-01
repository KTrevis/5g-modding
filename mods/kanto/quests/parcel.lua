local L = require("campaign.kanto_text")
local Patrol = require("mods.actors.patrol")
local actors = require("characters.actors")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local player, state, move = Q.player, Q.data, Patrol.Move
local oak = require("data.npcs").oak
local items, names = require("data.items"), require("zones.pallet.intro")

-- Black's upstairs receptionists check this flag separately from the Pokédex.
local wirelessClub = 0x73
local function unlockWirelessClub()
    if G.Flag(wirelessClub) == 0 then G.FlagSet(wirelessClub, 1) end
end

-- The desk owns the collision. Move only the two devices out of view.
local function clearDesk()
    for x = 7, 8 do G.MoveProp(x, 2.5, x, 64) end
end

actors.onEnter(433, function()
    if state.chenParcel == "delivered" then clearDesk() end
end)

local function navdexItem()
    local packet = Mod.Published and Mod.Published("navdex.item")[1]
    return packet and tonumber(packet.data)
end

local function publishHandover()
    if Mod.Publish then Mod.Publish("navdex.handover", state.navdexPending and "433" or nil) end
end

local lab = Q.map(433)
local aide = lab:npc(3)
lab:onStep(function(e)
    -- Cover sideways approaches as well as all three lanes of the exit.
    if not state.navdexPending or e.z ~= 11 or e.x < 6 or e.x > 8 then return end
    local item = navdexItem()
    if not item or player:hasItem(item) then
        state.navdexPending = nil
        publishHandover()
        return
    end
    Q.run("navdex", function()
        local home = aide:position()
        aide:face(3)
        Q.say(L("parcel.oaks_aide_wait_up_1", names.player()))
        aide:walkTo(e.x - 1, 11)
        for _ = 1, 24 do
            if G.GetPlayerFacing() == 2 then break end
            G.HoldDirections(2)
            coroutine.yield()
        end
        G.HoldDirections()
        Q.say(L("parcel.prof_oak_forgot_to_give_you"))
        local received = player:receiveItem(item, L("parcel.navdex"), L("parcel.key_items"), items.keyItemJingle)
        -- Release the lab even on failure. NavDex retries automatically when the field is idle.
        state.navdexPending = nil
        publishHandover()
        if received then
            Q.say(L("parcel.the_navdex_helps_you_find_pok"))
        else
            print("NavDex handover failed. The automatic gift will retry.")
            Q.say(L("parcel.navdex_later"))
        end
        if home then
            aide:walkTo(home.x, home.z)
            if home.dir then aide:face(home.dir) end
        end
    end)
end)

-- The original lab actor has left after the duel. Use the same sprite for
-- the visit, without changing its visibility rule or the battle state.
local function handover()
    local item = navdexItem()
    if item and not player:hasItem(item) then
        state.navdexPending = true
        publishHandover()
    end
    unlockWirelessClub()
    Q.say(L("parcel.you_delivered_oaks_parcel"))
    Q.say(L("parcel.oak_ah_this_is_the_custom"))
    local rival = names.rival()
    local blue = Patrol.SpawnNPC({id = "dexRival", zone = 433, sprite = 12548, x = 6, z = 11, dir = 0})
    Q.say(L("parcel.1_gramps", rival))
    if blue then Q.walk(blue, {move.up(7)}, 600) end
    Q.say(L("parcel.1_what_did_you_call_me", rival))
    Q.say(L("parcel.oak_oh_right_i_have_a"))
    Q.say(L("parcel.on_the_desk_there_is_my"))
    Q.say(L("parcel.it_automatically_records_data_on_pok"))
    Q.say(L("parcel.oak_1_and_2_take_these", names.player(), rival))
    clearDesk()
    Q.say(L("parcel.oak_to_make_a_complete_guide"))
    Q.say(L("parcel.but_im_too_old_i_cant"))
    Q.say(L("parcel.1_alright_gramps_leave_it_all", rival))
    Q.say(L("parcel.i_know_ill_borrow_a_town", names.player()))
    if blue then
        local pos = blue:Inspect()
        if pos and pos.z < 11 then Q.walk(blue, {move.down(11 - pos.z)}, 600) end
        blue:Stop()
    end
end

Q.define {
    id = "parcel", title = L("parcel.a_visit_to_viridian_city"), requires = {"blue"},
    description = L("parcel.visit_the_pok_mart_inside_the"),
    start = {
        zone = 439,
        scene = function()
            Q.say(L("parcel.clerk_hey_you_came_from_pallet"))
            -- A save loaded inside the Center can be far from the entrance.
            local pos = player:position()
            if pos and pos.x == 7 and pos.z >= 17 then player:walkTo(9, 16) end
        end,
        give = {item = items.parcel, title = L("parcel.oaks_parcel"), caption = L("parcel.key_items"), jingle = items.keyItemJingle},
        full = {L("parcel.clerk_your_bag_is_full_come")},
        dialogue = {
            L("parcel.clerk_you_know_prof_oak_right"),
        },
        after = {L("parcel.you_got_oaks_parcel"), L("parcel.clerk_okay_say_hi_to_prof")},
    },
    objectives = {{id = "parcel", kind = "deliverItem", text = L("parcel.return_to_prof_oak_after_visiting"), item = items.parcel}},
    turnIn = oak,
    remindWhen = Q.completed("starter"),
    missing = {L("parcel.oak_i_havent_received_my_order")},
    incomplete = {L("parcel.oak_route_1_leads_to_viridian")},
    beforeTurnIn = function()
        Q.say(L("parcel.oak_oh_1_how_is_my", names.player()))
        Q.say(L("parcel.well_it_seems_to_like_you"))
        Q.say(L("parcel.what_you_have_something_for_me"))
    end,
    reward = {kind = "pokedex", title = L("parcel.kanto_pok_dex"), caption = L("parcel.kanto_region"), jingle = items.keyItemJingle},
    failure = {L("parcel.oak_my_pok_dex_isnt_ready")},
    onGranted = handover,
    after = {L("parcel.you_got_a_pok_dex_from"), L("parcel.oak_get_moving_you_two_this")},
    read = function()
        if state.chenParcel == "carrying" then return "ACTIVE" end
        if state.chenParcel == "delivered" then return "REWARDED" end
    end,
    write = function(phase) state.chenParcel = phase == "ACTIVE" and "carrying" or "delivered" end,
}

-- Return both counters to the native shop after the delivery.
for id = 5, 6 do
    actors.onTalk(Q.map(439):npc(id), function()
        Q.say(L("parcel.clerk_okay_say_hi_to_prof"))
    end, function() return state.chenParcel == "carrying" end)
end

-- Old saves only recorded "carrying". Repair the bag once the field is ready.
Q.onReady(function()
    publishHandover()
    if state.chenParcel == "delivered" then unlockWirelessClub() end
    if state.chenParcel == "carrying" and not player:hasItem(items.parcel) and not player:receiveItem(items.parcel) then
        state.chenParcel = nil
        Q.run("full", function() Q.say(L("parcel.your_bag_is_full_return_to")) end)
    end
end)

-- The quest owns the conversation until the handover is complete.
local caught, Challenge = require("systems.services.kanto_caught"), require("quests.oak_challenge")
-- One appraisal for each ten-species bracket, including 150 and 151.
local ratings = {
    L("parcel.start_by_looking_in_the_tall"),
    L("parcel.youre_on_the_right_track_my"),
    L("parcel.try_catching_some_different_species_hav"),
    L("parcel.good_work_ask_my_aide_on"),
    L("parcel.looking_good_visit_my_aide_on"),
    L("parcel.fifty_species_already_be_sure_to"),
    L("parcel.your_collection_keeps_getting_better"),
    L("parcel.very_good_try_fishing_for_pok"),
    L("parcel.wonderful_do_you_collect_other_things"),
    L("parcel.im_impressed_that_must_have_taken"),
    L("parcel.a_hundred_species_already_i_cant"),
    L("parcel.youve_even_found_evolved_forms_of"),
    L("parcel.excellent_try_trading_with_friends_to"),
    L("parcel.outstanding_youve_become_a_real_pro"),
    L("parcel.what_can_i_teach_you_now"),
    L("parcel.youve_completed_my_dream_what_a"),
}
actors.onTalk(oak, function()
    if Challenge.talk(oak) then return end
    local count = caught()
    if not count then return Q.say(L("parcel.oak_let_me_check_your_pok")) end
    if count < 2 and not state.oakBalls then
        if state.beatRoute22Early and not player:hasItem(4) then
            if not G.GetInventory():Add(4, 5) then
                return Q.say(L("parcel.oak_make_room_in_your_bag"))
            end
            state.oakBalls = true
            Q.say(L("parcel.oak_you_beat_1_with_just", names.rival()))
            return Q.say(L("parcel.you_received_five_pok_balls_from"))
        end
        return Q.say(L("parcel.oak_come_back_and_show_me"))
    end
    Q.say(L("parcel.oak_lets_see_how_your_pok", count))
    Q.say(L("parcel.oak_1", ratings[1 + count // 10]))
    -- The lab can extend the native Pokédex. Kanto rewards still count
    -- only local species, even if an older save already has this upgrade.
    if not state.leagueChampion or G.NationalDex() ~= 0 then return end
    if count < 60 then
        return Q.say(L("parcel.oak_bring_me_records_of_60"))
    end
    if state.seviiTrip ~= 3 then
        return Q.say(L("parcel.oak_finish_your_trip_to_one"))
    end
    if Q.ask(L("parcel.oak_ready_to_add_pages_for")) ~= 1 then
        return Q.say(L("parcel.oak_come_back_when_youre_ready"))
    end
    if G.NationalDexSet() ~= 0 then return Q.say(L("parcel.oak_the_update_failed_lets_try")) end
    Q.reward("pokedex", L("parcel.national_pok_dex"), L("parcel.new_regions"), items.keyItemJingle)
    Q.say(L("parcel.oak_there_you_can_keep_your"))
end, function() return state.chenParcel == "delivered" end)

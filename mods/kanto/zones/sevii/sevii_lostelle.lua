local L = require("campaign.kanto_text")
local speak = require("mods.actors.speaker")
local keys = require("zones.sevii.sevii_items")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local actors, Patrol = require("characters.actors"), require("mods.actors.patrol")
local World, Trainer = require("mods.world-kit.world"), require("systems.trainers.trainer")
local fx, items = require("mods.visual-effects.field"), require("data.items")
local M, state = Patrol.Move, Q.data
local corner, town = Q.map(835), Q.map(812)
local ASKED, DISPUTE, CLEAR, RETURNING, HOME = 1, 2, 3, 4, 5
local function stage() return state.lostelleStage or 0 end
local function visit() return state.seviiTrip == 1 end
local function wait(n) for _ = 1, n do coroutine.yield() end end
local function face(dir)
    for _ = 1, 16 do
        if G.GetPlayerFacing() == dir then break end
        G.HoldDirections(dir)
        coroutine.yield()
    end
    G.HoldDirections()
end
local function place(zone, id, sprite, x, z, dir, when, talk)
    actors.place {zone=zone, id=id, sprite=sprite, x=x, z=z, dir=dir, when=when, talk=talk}
end
local function give(id, label, key)
    if not Q.player:receiveItem(id) then return Q.say(L("sevii_lostelle.your_bag_is_full_ill_keep", label)) end
    state[key] = true
    Q.reward(id, label, L("sevii_lostelle.sevii_islands"), items.keyItemJingle)
end

local function father()
    if stage() < HOME then
        if visit() then return Q.say(L("sevii_lostelle.please_look_for_my_daughter_lostelle")) end
        return Q.say(L("sevii_lostelle.im_expecting_a_delivery_from_bill"))
    end
    if visit() then
        Q.say(L("sevii_lostelle.whats_that_youre_carrying_a_meteorite"))
        if not keys.migrate() then return Q.say(L("sevii_lostelle.make_some_room_in_your_bag")) end
        if not keys.exchange({items.meteorite}) then return end
        state.seviiTrip = 2
        Q.say(L("sevii_lostelle.you_handed_over_the_meteorite_bill"))
    end
    if not state.lostelleStone then return give(81, L("sevii_lostelle.moon_stone"), "lostelleStone") end
    Q.say(L("sevii_lostelle.i_put_bills_meteorite_on_the"))
end
place(835, "lostelle-dad", 24, 8, 6, 1, nil, father)
local function daughter()
    Q.say(L("sevii_lostelle.lostelle_daddy_and_i_packed_two"))
end
place(835, "lostelle-back", 9, 7, 6, 3, function()
    return stage() >= RETURNING and state.seviiTrip ~= 3
end, daughter)
place(837, "lostelle-home", 9, 10, 8, 1, function()
    return state.seviiTrip == 3 and stage() == HOME
end, daughter)

local function lunch(dad)
    Q.walk(dad, {M.left(2), M.right(2)})
    Q.say(L("sevii_lostelle.wheres_lostelle_she_always_brings_me"))
    dad:Face(1)
    wait(16)
    local p = Q.player:position()
    if p and p.z == 9 then
        if p.x ~= 7 then Q.player:walkTo(7, 9) end
        Q.walk(dad, {M.down(3)})
        dad:Face(2)
        face(3)
    end
    Q.say(L("sevii_lostelle.do_you_know_my_daughter_she"))
    G.PlaySound(1365)
    if p and p.z == 9 then Q.player:walkTo(6, 9) wait(15) face(3) end
    local rider = Patrol.SpawnNPC {id="lostelle-visitor", zone=835, sprite=62, x=7, z=9, dir=0}
    if rider then
        Q.walk(rider, {M.up(1)})
        for _, dir in ipairs({2,3,0}) do rider:Face(dir) wait(15) end
    end
    Q.say(L("sevii_lostelle.biker_hey_wheres_the_rest_of"))
    Q.say(L("sevii_lostelle.wrong_stop_this_is_two_island"))
    if rider then
        rider:Face(1)
        wait(12)
        Q.walk(rider, {M.down(1)})
        rider:Despawn()
    end
    G.PlaySound(1365)
    wait(18)
    Q.say(L("sevii_lostelle.tire_marks_all_the_way_to"))
    state.lostelleStage = ASKED
    local info = dad:Inspect()
    if info and info.z == 9 then Q.walk(dad, {M.up(3)}) dad:Face(1) end
end
-- Wait for the placement callbacks after a door transition or an escort warp.
corner:onIdle(function()
    if not visit() then return end
    if stage() == 0 then
        local dad = Patrol.GetNPC("lostelle-dad")
        if dad then Q.run("lostelle-lunch", function() lunch(dad) end) end
    elseif stage() == RETURNING then
        local girl, dad = Patrol.GetNPC("lostelle-back"), Patrol.GetNPC("lostelle-dad")
        if not (girl and dad) then return end
        Q.run("lostelle-reunion", function()
            face(0)
            dad:Face(2)
            Q.say(L("sevii_lostelle.lostelle_im_so_sorry_i_thought"))
            girl:Face(3)
            Q.say(L("sevii_lostelle.lostelle_its_all_right_daddy_i"))
            girl:Face(1)
            Q.say(L("sevii_lostelle.lostelle_did_you_want_to_show"))
            state.lostelleStage = HOME
        end)
    end
end)

Q.map(812):onEnter(function()
    if visit() then state.seviiDetour = true end
end)
place(812, "lostelle-port", 26, 123, 74, 2, nil, function()
    if stage() >= RETURNING then return Q.say(L("sevii_lostelle.they_found_lostelle_the_whole_harbor")) end
    if stage() >= CLEAR then return Q.say(L("sevii_lostelle.the_last_bike_is_aboard_now")) end
    Q.say(L("sevii_lostelle.a_gang_of_bikers_just_rode"))
end)

local teams = {
    {{109,37,26,114,108,124,33}, {88,37,1,151,103,107,124}},
    {{109,38,26,114,108,124,33}},
    {{88,38,1,124,107,103,151}},
    {{110,39,26,120,124,108,114}, {89,39,1,124,107,103,151}},
}
local names = {L("sevii_lostelle.mack"), L("sevii_lostelle.len"), L("sevii_lostelle.joss"), L("sevii_lostelle.paxton")}
local lines = {
    L("sevii_lostelle.mack_better_count_your_cash_now"),
    L("sevii_lostelle.len_youre_from_kanto_too_whose"),
    L("sevii_lostelle.joss_the_boss_came_here_for"),
    L("sevii_lostelle.paxton_my_crew_is_my_responsibility"),
}
local function rider(i) return Patrol.GetNPC("lostelle-bike-" .. i) end
local function moveAcross(actor, from, to, vertical, back)
    local steps = {}
    if back then steps[#steps+1] = M.up(vertical) end
    if from ~= to then steps[#steps+1] = (from < to and M.right or M.left)(math.abs(to-from)) end
    if not back then steps[#steps+1] = M.down(vertical) end
    return Q.walk(actor, steps)
end
local function accuse()
    Q.say(L("sevii_lostelle.resident_you_tore_up_our_gardens"))
    Q.say(L("sevii_lostelle.paxton_me_were_on_vacation_if"))
    Q.say(L("sevii_lostelle.resident_were_searching_for_a_lost"))
    state.lostelleStage = DISPUTE
end
local function challenge(x)
    if stage() == ASKED then accuse() end
    if stage() ~= DISPUTE then return end
    local entry = x
    local first = rider(1)
    if not first then return end
    -- The outer lanes face stationary riders. Meet in the clear central aisle.
    if x and (x < 119 or x > 123) then
        local lane = math.max(119, math.min(123, x))
        if Q.player:walkTo(lane, 68) then x = lane else x = nil end
    end
    local approached = x and moveAcross(first, 121, x, 1)
    if speak(first, Q.ask, L("sevii_lostelle.mack_you_want_us_off_this")) ~= 1 then
        if entry then Q.player:walkTo(x or entry, 69) end
        if approached then moveAcross(first, x, 121, 1, true) end
        first:Face(2)
        return
    end
    for i, team in ipairs(teams) do
        local actor = rider(i)
        if not actor then return end
        if i == 4 and x then
            if x == 121 then Q.walk(first, {M.left(1)}) end
            moveAcross(actor, 121, x, 2)
        end
        if i == 3 then
            for j=5,7 do
                local watcher = rider(j)
                if watcher then watcher:Face(j == 5 and 3 or 2) end
            end
        end
        speak(actor, Q.say, lines[i])
        if not Trainer.fight(town:npc(actor:Inspect().object), names[i], 72, team, {id="lostelle-duel-" .. i}) then return end
        if i == 1 and approached then moveAcross(first, x, 121, 1, true) end
    end
    speak(rider(4), Q.say, L("sevii_lostelle.paxton_you_win_were_heading_back"))
    state.lostelleStage = CLEAR
    local function clear()
        for i=1,7 do local actor = rider(i) if actor then actor:Despawn() end end
    end
    if not fx.run(36, function(t, rect)
        rect(-256, 0, 896, 216, 0, math.min(255, t*17, (37-t)*17))
        if t == 18 then clear() end
    end) then clear() end
end
local function present() return visit() and stage() < CLEAR end
local spots = {{121,66}, {118,66}, {124,66}, {121,65}, {118,65}, {124,65}, {125,66}}
for i, pos in ipairs(spots) do
    place(812, "lostelle-bike-" .. i, 12573, pos[1], pos[2], 2, present, function()
        if i == 7 then return Q.say(L("sevii_lostelle.see_that_road_it_belongs_to")) end
        if stage() == 0 then return Q.say(L("sevii_lostelle.were_waiting_for_our_boss_one")) end
        challenge()
    end)
end
local function remaining() return visit() and stage() < RETURNING end
place(812, "lostelle-defender", 24, 117, 65, 3, remaining, function()
    if stage() < CLEAR then return Q.say(L("sevii_lostelle.those_tires_crushed_every_flower_we")) end
    if state.lostelleRestore then return Q.say(L("sevii_lostelle.the_road_is_quiet_at_last")) end
    if Q.ask(L("sevii_lostelle.you_stood_up_for_all_of")) == 1 then
        give(23, L("sevii_lostelle.full_restore"), "lostelleRestore")
    end
end)
place(812, "lostelle-guide", 14, 117, 66, 3, remaining, function()
    if stage() < CLEAR then return Q.say(L("sevii_lostelle.they_wont_let_anyone_search_the")) end
    Q.say(L("sevii_lostelle.follow_the_road_north_then_cross"))
end)
town:onStep(function(e)
    if not present() or stage() == 0 or e.x < 117 or e.x > 126 then return end
    if e.z == 69 and stage() == ASKED then Q.run("lostelle-dispute", accuse)
    elseif e.z == 68 and e.dir ~= 1 then Q.run("lostelle-duels", function() challenge(e.x) end) end
end)

local escort = World.warp {zone=835, x=7, z=7, dir=0, retry=require("systems.field.scene_retry")(16),
    accepted=function() state.lostelleStage = RETURNING end}
place(887, "lostelle-forest", 9, 8, 14, 1, function()
    return visit() and stage() == CLEAR
end, function(girl)
    if not state.lostelleEscorted then
        local before = girl:Inspect()
        Q.say(L("sevii_lostelle.lostelle_dont_move_every_time_i"))
        girl:ApproachPlayer(1, before.dir)
        girl:Face(2)
        wait(16)
        girl:Face(3)
        wait(8)
        girl:Face(2)
        Q.say(L("sevii_lostelle.lostelle_there_it_is_again_its"))
        G.PlayCry(97)
        local outcome = Q.wildBattle(97, 30)
        if outcome ~= G.OUTCOME_WIN and outcome ~= G.OUTCOME_CAUGHT and outcome ~= G.OUTCOME_FLED then return end
        girl:Face(before.dir)
        if Q.player:receiveItem(163) then
            Q.reward(163, L("sevii_lostelle.iapapa_berry"), L("sevii_lostelle.berry_forest"), items.keyItemJingle)
        else
            Q.say(L("sevii_lostelle.lostelle_i_picked_this_iapapa_berry"))
        end
        Q.say(L("sevii_lostelle.lostelle_whats_your_name_1_im", G.GetPlayer().name))
        state.lostelleEscorted = true
    end
    if not escort() then Q.say(L("sevii_lostelle.lostelle_can_we_try_the_path")) end
end)

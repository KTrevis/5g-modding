local L = require("campaign.kanto_text")
local World = require("mods.world-kit.world")
local Patrol = require("mods.actors.patrol")
local Trainer = require("systems.trainers.trainer")
local Q = require("mods.scenario-kit.quest")
local state, M = Q.data, Patrol.Move
local actors, rocket, items = require("characters.actors"), require("characters.rocket"), require("data.items")
local TOWN, HOME, TOP = 496, 498, 508
local tower = Q.map(TOP)

-- The aisle narrows to x=13..15 by the foot of the stairs. Step around a
-- player directly south of the guard, or go south first to avoid crossing them.
local function leave(actor)
    local p, a = Q.player:position(), actor:Inspect()
    if p and a then
        local inward = a.x <= 14 and M.right or M.left
        local steps = p.x == a.x and {inward(1), M.down(17 - a.z)}
            or {M.down(1), inward(1), M.down(16 - a.z)}
        local x = a.x <= 14 and a.x + 1 or a.x - 1
        if x ~= 13 then steps[#steps + 1] = M.left(x - 13) end
        steps[#steps + 1] = M.down(1)
        actors.leave(actor, steps, "stairs")
    end
end

local function guard(n, x, z, kind, team, before, after)
    local id = "towerRocket" .. n
    local function present() return not state[id] and not state.rescuedFuji end
    local function challenge(actor)
        local a = actor:Inspect()
        if not a or not present() then return end
        Q.say(before)
        if not Trainer.fight(tower:npc(a.object), L("tower_fuji.grunt"), kind[2], team, {id = id}) then return end
        state[id] = true
        Q.say(after)
        leave(actor)
    end
    actors.place {zone = TOP, id = id, x = x, z = z, dir = x == 12 and 3 or 2,
        sprite = kind[1], talk = challenge, when = present}
    Trainer.watch(tower, id, x, z, x == 12 and 3 or 2, 4, challenge, function() return not present() end, false, kind[1])
end

guard(1, 12, 13, rocket.male, {{41,25,39,310,48,44,17}, {41,25,39,310,48,44,17}, {42,25,39,310,48,44,17}},
    L("tower_fuji.this_floor_is_off_limits_who"),
    L("tower_fuji.fine_im_going_the_old_man"))
guard(2, 16, 11, rocket.female, {{109,26,26,123,120,124,108}, {96,26,15,50,93,29,139}},
    L("tower_fuji.fuji_wont_stop_asking_us_to"),
    L("tower_fuji.theres_money_in_those_skulls_try"))
guard(3, 12, 9, rocket.male, {{41,23,39,310,48,44,17}, {19,23,50,39,98,158,116}, {20,23,50,39,98,158,184}, {41,23,39,310,48,44,17}},
    L("tower_fuji.youll_have_to_get_past_me"),
    L("tower_fuji.the_boss_will_hear_about_this"))

local escortHome = World.warp {
    zone=HOME, x=7, z=8, dir=0, accepted=function() state.rescuedFuji = true end,
}

local function rescue()
    if not (state.towerRocket1 and state.towerRocket2 and state.towerRocket3) then
        Q.say(L("tower_fuji.mr_fuji_please_help_me_drive"))
        return
    end
    Q.say(L("tower_fuji.mr_fuji_you_came_looking_for"))
    Q.say(L("tower_fuji.mr_fuji_marowak_can_rest_now"))
    Q.say(L("tower_fuji.mr_fuji_come_home_with_me"))
    if not escortHome() then
        Q.say(L("tower_fuji.mr_fuji_lets_catch_our_breath"))
    end
end
actors.place {zone = TOP, id = "tower-fuji", x = 14, z = 7, sprite = 12572, dir = 1,
    when = function() return not state.rescuedFuji end, talk = rescue}

local function flute()
    if state.gotPokeFlute then
        Q.say(L("tower_fuji.mr_fuji_has_the_flute_helped"))
        return
    end
    Q.say(L("tower_fuji.mr_fuji_a_pok_dex_can"))
    Q.say(L("tower_fuji.mr_fuji_i_want_you_to"))
    if not Q.player:hasItem(items.pokeFlute) and not Q.player:receiveItem(items.pokeFlute) then
        Q.say(L("tower_fuji.mr_fuji_make_room_in_your"))
        return
    end
    state.gotPokeFlute = true
    Q.reward(items.pokeFlute, L("tower_fuji.pok_flute"), L("tower_fuji.key_items"), items.keyItemJingle)
    Q.say(L("tower_fuji.you_received_the_pok_flute_from"))
    Q.say(L("tower_fuji.mr_fuji_play_a_tune_beside"))
end
actors.place {zone = HOME, id = "home-fuji", x = 5, z = 5, sprite = 12572, dir = 1,
    when = function() return state.rescuedFuji end, talk = flute}

local function resident(zone, id, x, z, sprite, dir, talk)
    actors.place {zone = zone, id = id, x = x, z = z, sprite = sprite, dir = dir, talk = talk}
end
resident(HOME, "fuji-helper", 4, 7, 13, 3, function()
    Q.say(state.rescuedFuji and L("tower_fuji.mr_fuji_went_all_that_way")
        or L("tower_fuji.mr_fuji_missed_feeding_time_hes"))
end)
resident(HOME, "fuji-girl", 11, 6, 154, 1, function()
    Q.say(state.rescuedFuji and L("tower_fuji.psyduck_feels_so_warm_when_i")
        or L("tower_fuji.mr_fuji_shares_his_house_with"))
end)
resident(HOME, "fuji-psyduck", 11, 7, 4151, 0, function() Q.say(L("tower_fuji.psyduck_gwaaa")) end)
resident(HOME, "fuji-nidorino", 3, 6, 4130, 3, function() Q.say(L("tower_fuji.nidorino_grrraoh")) end)
Q.map(HOME):onInteract(7, 7, function()
    Q.say(L("tower_fuji.pok_mon_monthly_is_open_to"))
end)

-- Lavender Town starts at (256,160) on the shared field matrix.
resident(TOWN, "lavender-girl", 275, 175, 9, 2, function()
    if Q.ask(L("tower_fuji.do_you_think_ghosts_live_in")) == 1 then
        Q.say(L("tower_fuji.oh_good_i_thought_i_was"))
    else
        Q.say(L("tower_fuji.then_i_wont_tell_you_about"))
    end
end)
resident(TOWN, "lavender-mourner", 268, 175, 30, 1, function()
    Q.say(L("tower_fuji.people_bring_flowers_to_the_tower"))
end)
resident(TOWN, "lavender-boy", 265, 172, 10, 2, function()
    Q.say(L("tower_fuji.i_heard_the_ghosts_in_the"))
end)
local function sign(x, z, line)
    Q.map(TOWN):onInteract(256 + x, 160 + z, function() Q.say(line) end)
end
sign(10, 10, L("tower_fuji.silph_co_presents_the_silph_scope"))
sign(19, 13, L("tower_fuji.pok_mon_tower_may_our_dear"))
sign(5, 17, L("tower_fuji.lavender_volunteer_pok_mon_house"))
sign(13, 17, L("tower_fuji.lavender_town_a_town_of_violet"))

resident(HOME, "fuji-volunteer", 10, 8, 12, 2, function()
    Q.say(state.rescuedFuji and L("tower_fuji.mr_fujis_back_ill_finish_feeding")
        or L("tower_fuji.mr_fuji_looks_after_pok_mon"))
end)
resident(500, "lavender-cubone", 9, 6, 4201, 2, function()
    Mod.Game.PlayCry(104)
    Q.say(L("tower_fuji.cubone_kyarugoo"))
end)
resident(500, "lavender-caretaker", 5, 5, 26, 3, function()
    Q.say(state.rescuedFuji and L("tower_fuji.the_ghost_in_pok_mon_tower")
        or L("tower_fuji.poor_cubone_its_mother_died_trying"))
end)

local function rateName()
    if Q.ask(L("tower_fuji.hello_hello_im_the_name_rater")) ~= 1 then
        return Q.say(L("tower_fuji.come_back_any_time"))
    end
    local mon, why = Q.choosePokemon(L("tower_fuji.which_pok_mon_shall_i_look"), function(member)
        if member.isEgg == 0 then return member:Name() end
    end)
    if not mon then
        return Q.say(why == "empty" and L("tower_fuji.bring_me_a_pok_mon_after") or L("tower_fuji.come_back_any_time"))
    end
    local old = mon:Name()
    if not old then return end
    if Q.ask(L("tower_fuji.1_is_it_thats_a_fine", old)) ~= 1 then
        return Q.say(L("tower_fuji.take_good_care_of_1", old))
    end
    local name = Q.textInput(L("tower_fuji.new_nickname"), 10)
    if not name or not name:find("%S") or name == old then return Q.say(L("tower_fuji.1_it_is_then", old)) end
    -- Rename checks the original Trainer's identity and rejects stale party slots.
    if not mon:Rename(name) then
        return Q.say(L("tower_fuji.i_cant_change_that_name_only"))
    end
    Q.say(L("tower_fuji.there_your_pok_mon_is_now", name))
end
resident(499, "lavender-name-rater", 7, 5, 28, 1, rateName)

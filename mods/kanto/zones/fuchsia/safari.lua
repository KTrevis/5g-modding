local L = require("campaign.kanto_text")
local World = require("mods.world-kit.world")
local Patrol = require("mods.actors.patrol")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local state, player = Q.data, Q.player
local actors, items = require("characters.actors"), require("data.items")
local fieldMoves = require("systems.field.field_moves")
local gate = Q.map(623)
local enterPark = World.warp {zone=680, x=79, z=100, dir=0}

local ticket = require("mods.adventure.safari_visit")(state, "safariSteps", "safariBalls")
local playing, clear, expired = ticket.active, ticket.clear, ticket.expired

-- A failed return leaves the ticket intact. Both the keeper and the
-- turnstile can retry it without billing for another visit.
local function leave()
    if Q.ask(L("safari.you_still_have_1_steps_end", state.safariSteps)) ~= 1 then
        if not enterPark() then
            Q.say(L("safari.the_gate_is_stuck_your_ticket"))
        end
        return
    end
    clear()
    Q.say(L("safari.ill_take_the_spare_safari_balls"))
    player:walkTo(6, 7)
end

local function admit()
    if playing() then return leave() end
    local balance = G.Money() or 0
    if Q.ask(L("safari.a_safari_costs_500_you_get")) ~= 1 then
        Q.say(L("safari.come_back_whenever_youre_ready"))
    elseif balance < 500 then
        Q.say(L("safari.youll_need_500_for_a_ticket"))
    else
        -- No movement is charged for the trip through the gate.
        Q.say(L("safari.here_are_30_safari_balls_head"))
        if ticket.admit(500, 500, 30, enterPark) then return end
        Q.say(L("safari.the_gate_is_stuck_please_try"))
    end
    player:walkTo(6, 7)
end

actors.place {zone = 623, id = "safari-keeper", sprite = 72, x = 5, z = 5, dir = 3, talk = admit}
actors.onEnter(623, function() return World.block(6, 3, true) end)
gate:onInteract(6, 3, admit)
gate:onStep(function(e)
    if e.x == 6 and e.z == 4 and e.dir == 0 then Q.run("safari-ticket", admit) end
end)
gate:onEnter(function()
    if playing() then Q.run("safari-exit", leave) else clear() end
end)

local returnToGate = World.warp {
    zone=623, x=6, z=7, dir=1, retry=require("systems.field.scene_retry")(30), accepted=clear,
}

local function finish(message)
    Q.say(L("safari.ding_dong_1_your_safari_is", message))
    returnToGate()
    if expired() then Q.say(L("safari.the_gate_is_stuck_take_a")) end
end

local grass = require("safari_grass")

local function tallGrass(zone, e)
    local spans = grass[zone][e.z]
    if spans then
        for i = 1, #spans, 2 do
            if e.x >= spans[i] and e.x <= spans[i+1] then return true end
        end
    end
    return false
end

local slots = {
    [680] = {{32,22},{111,25},{48,22},{102,24},{33,31},{102,25},{30,31},{47,30},{123,23},{113,23}},
    [681] = {{32,24},{84,26},{46,22},{102,25},{33,33},{102,23},{29,24},{47,25},{115,25},{123,28}},
    [682] = {{32,22},{111,26},{46,23},{102,25},{33,30},{102,27},{30,30},{49,32},{113,26},{128,28}},
    [683] = {{32,25},{84,26},{48,23},{102,24},{33,33},{102,26},{29,25},{49,31},{128,26},{115,28}},
}

local battle = require("zones.fuchsia.safari_battle")
local function afterBattle()
    if state.safariBalls == 0 then finish(L("safari.that_was_your_last_safari_ball")) end
end

local rollEncounter = require("mods.adventure.encounters")
local searches = require("mods.adventure.searches")
local limits = {20,40,55,65,75,85,90,95,99,100}
local function encounter(zone)
    battle(rollEncounter(slots[zone], limits))
    afterBattle()
end
for zone = 680, 683 do
    searches.list(zone, "grass", slots[zone], limits)
    Q.map(zone):onEnter(searches.publish)
    Q.map(zone):onIdle(function()
        if not playing() or Q.active() then return end
        local species, level, traits = searches.take(zone)
        if not species then return end
        Q.run("safari-wild", function()
            battle(species, level, nil, traits)
            afterBattle()
        end)
    end)
end

Mod.On("encounter.wild", function(e)
    if not slots[e.zone] then return end
    if searches.active() then return true end
    -- Rustling grass keeps its own table but plays by the Safari's rules.
    -- Refusing the native battle also clears the spot.
    if e.method == G.ENCOUNTER_SHAKING and playing() and not Q.active() and (e.species or 0) ~= 0 then
        local species, level = e.species, e.level
        Q.run("safari-wild", function()
            battle(species, level)
            afterBattle()
        end)
        return true
    end
    -- Grass rolls are scripted. Only the Bag's fishing event may own a
    -- native encounter, and it must use the current visit's Safari Balls.
    if e.method ~= G.ENCOUNTER_FISHING or not playing() or Q.active()
        or not e.species or e.species == 0 then return true end
    return not battle(e.species, e.level, afterBattle)
end)
local function retryExit()
    if expired() then Q.run("safari-return", returnToGate) end
end
for zone = 680, 688 do
    local map = Q.map(zone)
    map:onEnter(retryExit)
    map:onStep(function(e)
        if not playing() then return retryExit() end
        if zone > 683 or Q.active() then return end
        if not ticket.step() then
            Q.run("safari-time", function() finish(L("safari.times_up")) end)
        elseif tallGrass(zone, e) and not searches.active() and math.random(256) <= 30 then
            Q.run("safari-wild", function() encounter(zone) end)
        end
    end)
end

local groundItem = require("systems.field.pickup")
local function showPickup(item, label)
    Q.reward(item, label, L("safari.found_on_the_ground"))
    Q.say(L("safari.you_found_1", label))
end
local function pickup(zone, x, z, flag, id, label)
    groundItem(zone, flag, x, z, id, label, {found = showPickup, when = zone ~= 622 and playing or nil})
end

pickup(680, 79, 86, "safariNugget", items.nugget, L("safari.nugget"))
pickup(681, 125, 78, "safariFullRestore", 23, L("safari.full_restore"))
pickup(681, 106, 74, "safariEastPotion", 24, L("safari.max_potion"))
pickup(681, 122, 84, "safariCarbos", 48, L("safari.carbos"))
pickup(681, 117, 70, "safariTM37", items.tm37, L("safari.tm37_egg_bomb"))
pickup(682, 80, 36, "safariProtein", 46, L("safari.protein"))
pickup(682, 69, 51, "safariTM40", items.tm40, L("safari.tm40_skull_bash"))
pickup(683, 40, 84, "safariWestPotion", 24, L("safari.max_potion"))
pickup(683, 29, 74, "safariTM32", items.tm32, L("safari.tm32_double_team"))
pickup(683, 52, 85, "safariMaxRevive", 29, L("safari.max_revive"))
pickup(683, 46, 73, "gotGoldTeeth", items.goldTeeth, L("safari.gold_teeth"))

for index, hint in ipairs({
    L("safari.take_the_eastern_trail_the_bridge"),
    L("safari.bait_keeps_pok_mon_nearby_but"),
    L("safari.the_western_trail_leads_south_the"),
    L("safari.the_warden_lost_his_teeth_just"),
}) do
    actors.place {zone = 683 + index, id = "safari-guide-" .. index, sprite = 15,
        x = 8, z = 7, dir = index % 2 == 0 and 2 or 1, talk = function()
            Q.say(hint)
            if playing() then Q.say(L("safari.1_steps_and_2_safari_balls", state.safariSteps, state.safariBalls)) end
        end}
end

local function machine(id, flag, number, name)
    if not player:receiveItem(id) then return Q.say(L("safari.make_room_in_your_bag_ill")) end
    state[flag] = true
    Q.reward(id, number, name, items.keyItemJingle)
    Q.say(L("safari.you_received_1_2", number, name))
end

actors.place {zone = 688, id = "safari-host", when = playing, sprite = 69, x = 8, z = 7, dir = 1,
    talk = function()
        if state.gotHM03 then return Q.say(L("safari.with_hm03_and_the_soul_badge")) end
        Q.say(L("safari.you_found_the_secret_house_youve"))
        machine(items.hm03, "gotHM03", L("safari.hm03"), L("safari.surf"))
    end}

actors.place {zone = 622, id = "warden", sprite = 69, x = 6, z = 7, dir = 1,
    talk = function()
        if state.gotHM04 then return Q.say(L("safari.the_rainbow_badge_lets_your_pok")) end
        if not state.gaveGoldTeeth then
            if not player:hasItem(items.goldTeeth) then
                return Q.say(L("safari.mmph_fhafari_teef_the_warden_points"))
            end
            if Q.ask(L("safari.give_the_gold_teeth_to_the")) ~= 1 then return end
            if not player:handOverItem(items.goldTeeth) then return end
            state.gaveGoldTeeth = true
            Q.say(L("safari.ah_my_teeth_i_can_talk"))
        end
        Q.say(L("safari.take_this_as_a_thank_you"))
        machine(items.hm04, "gotHM04", L("safari.hm04"), L("safari.strength"))
    end}

-- The cabinet and planter enclose the candy on three sides. Push north
-- from the south wall to open the remaining side of the alcove.
pickup(622, 2, 8, "wardenCandy", 50, L("safari.rare_candy"))
actors.place {zone = 622, id = "warden-rock", sprite = 206, x = 3, z = 8, dir = 1,
    talk = function(actor)
        local p, rock = player:position(), actor:Inspect()
        if not p or not rock or rock.z ~= 8 or p.x ~= 3 or p.z ~= 9 then return Q.say(L("safari.theres_no_room_to_push_it")) end
        if fieldMoves.strength(L("safari.use_strength_to_push_the_boulder"), L("safari.a_pok_mon_could_push_this"),
            L("safari.you_need_the_rainbow_badge_to"), L("safari.youll_need_hm04_and_a_pok")) then
            Q.walk(actor, {Patrol.Move.up(1)}, 120)
        end
    end}

actors.place {zone = 623, id = "safari-instructor", x = 7, z = 6, sprite = 24, dir = 2,
    talk = function()
        if Q.ask(L("safari.is_this_your_first_visit_to")) ~= 1 then
            return Q.say(L("safari.a_regular_eh_good_luck_out"))
        end
        Q.say(L("safari.for_500_you_get_30_safari"))
        Q.say(L("safari.throw_a_safari_ball_to_catch"))
    end}

local function guest(zone, id, x, z, sprite, text, dir)
    actors.place {zone = zone, id = "safari-" .. id, x = x, z = z, sprite = sprite, dir = dir or 1,
        talk = function() Q.say(text) end}
end
guest(684, "sara", 5, 6, 26, L("safari.sara_have_you_seen_erik_we"), 3)
guest(684, "gifts", 12, 4, 10, L("safari.im_catching_pok_mon_to_take"))
guest(685, "count", 5, 6, 24, L("safari.how_many_did_you_catch_im"), 2)
guest(685, "chansey", 12, 4, 19, L("safari.i_caught_a_chansey_that_made"), 2)
guest(686, "collector", 5, 6, 0x312B, L("safari.you_can_keep_anything_you_find"), 3)
guest(686, "eevee", 12, 4, 44, L("safari.my_eevee_evolved_into_flareon_my"), 2)
guest(687, "bait", 5, 6, 63, L("safari.i_throw_bait_if_a_pok"), 2)
guest(687, "hiker", 12, 4, 28, L("safari.i_walked_all_that_way_and"))

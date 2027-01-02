local L = require("campaign.kanto_text")
local speak = require("mods.actors.speaker")
local tradeGift = require("systems.services.trade_gift")
local World = require("mods.world-kit.world")
local Trainer = require("systems.trainers.trainer")
local classes = require("data.classes")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local state, actors = Q.data, require("characters.actors")
local north, south = Q.map(471), Q.map(515)

north:onInteract(183, 130, function()
    Q.say(L("passages.underground_path_follow_the_stairs_east"))
end)
south:onInteract(148, 229, function()
    Q.say(L("passages.underground_path_north_to_cerulean_city"))
end)

local groundItem = require("systems.field.pickup")
local function hiddenItem(x, z, flag, item, name)
    groundItem(701, flag, x, z, item, name, {
        hidden = true, location = L("passages.underground_path"),
        full = L("passages.theres_no_room_in_your_bag", name),
        message = item == 61 and L("passages.found_an", name) or L("passages.found_a", name),
    })
end
hiddenItem(14, 5, "tunnelFullRestore", 23, L("passages.full_restore"))
hiddenItem(16, 48, "tunnelXSpecial", 61, L("passages.x_special"))

-- The north and east checkpoints are outdoor exits. The other two have
-- gatehouses. Block every lane, including approaches from the sides.
local drinks = {{30, L("passages.fresh_water")}, {31, L("passages.soda_pop")}, {32, L("passages.lemonade")}}
local P = require("mods.progression-kit.progression")
local open = P.define("saffron.gates", {P.flag(state, "gaveSaffronDrink", L("passages.give_a_drink_to_a_guard"))})
local function gate(zone, x, z, dx, dz, width, guardX, guardZ, direction, detour, gatehouse)
    local map = Q.map(zone)
    local function closed() return not open() end
    local barriers = World.line(x, z, width, dx ~= 0, closed)
    actors.onEnter(zone, barriers)

    local function check()
        if not closed() then
            Q.say(L("passages.youre_on_the_list_all_four"))
            return
        end
        if state.teaFlask then
            state.teaFlask, state.gaveSaffronDrink = nil, true
            if G.Zone() == zone then barriers() end
            return Q.say(L("passages.tea_from_celadon_theres_enough_for"))
        end
        local bag = G.GetInventory()
        for _, drink in ipairs(drinks) do
            if bag:Count(drink[1]) > 0 then
                if not bag:Remove(drink[1]) then
                    Q.say(L("passages.hold_on_to_that_drink_for"))
                    return
                end
                state.gaveSaffronDrink = true
                if G.Zone() == zone then barriers() end
                Q.say(L("passages.thanks_for_the_1_ill_radio", drink[2]))
                return
            end
        end
        Q.say(L("passages.the_waters_off_in_the_guardhouse", detour))
    end
    -- The Route 5 and 8 offices also have a native desk attendant.
    -- The outdoor checkpoint already controls every incoming lane.
    if gatehouse then actors.onTalk(Q.map(gatehouse):npc(0), check) end
    if zone == 710 or zone == 712 then
        map:npc(0):visibleWhen(function() return false end)
    end
    local guard = "saffron-gate-" .. zone
    local function stop() speak(guard, check) end
    actors.place {id = guard, zone = zone, sprite = 72,
        x = guardX, z = guardZ, dir = direction, talk = check}
    for lane = 0, width - 1 do
        map:onInteract(x + lane * math.abs(dz), z + lane * math.abs(dx), stop, closed)
    end
    map:onStep(function(e)
        if not closed() then return end
        local u, v = e.x + dx - x, e.z + dz - z
        if dx == 0 and v == 0 and u >= 0 and u < width
            or dz == 0 and u == 0 and v >= 0 and v < width then
            Q.run("saffron-gate", function()
                stop()
                if closed() then Q.player:walkTo(e.x - dx, e.z - dz) end
            end)
        end
    end)
end
gate(471, 175, 130, 0, 1, 4, 174, 129, 3, L("passages.the_tunnel_to_route_6_is"), 795)
gate(710, 7, 3, 0, -1, 1, 4, 5, 1, L("passages.the_tunnel_on_route_6_leads"))
gate(712, 12, 6, 1, 0, 3, 7, 4, 1, L("passages.take_the_tunnel_on_route_7"))
gate(495, 188, 175, -1, 0, 3, 190, 174, 1, L("passages.the_tunnel_on_route_8_leads"), 796)

local function label(mon)
    return L("passages.1_lv_2", (mon:Name() or L("passages.pok_mon")), mon.level)
end

actors.place {id = "route5-daycare", zone = 472, sprite = 69, x = 6, z = 5, dir = 1, talk = require("systems.services.daycare").route5}

local function trade()
    if state.tradedSpot then
        Q.say(L("passages.my_new_partner_loves_the_echo"))
        return
    end
    if Q.ask(L("passages.my_nidoran_is_called_spot_would")) ~= 1 then return end
    local mon, slot = Q.choosePokemon(L("passages.choose_a_nidoran"), label)
    if not mon then return end
    if mon.species ~= 32 then
        Q.say(L("passages.im_looking_for_a_nidoran_ill"))
        return
    end
    if not mon:Trade {wanted = 32, species = 29, trainer = L("passages.lina"), trainerId = 50700,
        female = true, nickname = "SPOT"} then
        Q.say(L("passages.the_trade_didnt_go_through_check"))
        return
    end
    state.tradedSpot = true
    tradeGift(slot, 29)
    Q.say(L("passages.you_traded_nidoran_for_spot_a"))
end
actors.place {id = "route5-trade", zone = 700, sprite = 9, x = 8, z = 6, dir = 2, talk = trade}
actors.place {id = "route6-guide", zone = 702, sprite = 15, x = 8, z = 6, dir = 2, talk = function()
    Q.say(L("passages.see_that_glint_between_the_tiles"))
end}

-- Route 6 starts at (128, 192) in matrix 281. The pair by the bend
-- only battle when spoken to. All four sight lines stay on dry land.
local function trainer(index, x, z, dir, range, sprite, class, name, party, before, after)
    Trainer.place {zone = 515, id = "beatRoute6Trainer" .. index,
        x = x, z = z, dir = dir, sight = range, sprite = sprite,
        name = name, class = class, party = party,
        before = before, after = after}
end
trainer(1, 133, 233, 3, 0, 30, 50, L("passages.finn"), {{7,20,67,145,110,55,44}},
    L("passages.were_comparing_moves_want_to_see"), L("passages.a_strong_shell_can_only_take"))
trainer(2, 134, 233, 2, 0, 31, 49, L("passages.mia"), {{19,16,50,33,39,98,158}, {25,16,9,39,86,98,104}},
    L("passages.finn_counts_on_defense_i_like"), L("passages.you_read_my_opening_move_perfectly"))
trainer(3, 129, 227, 3, 4, 0x3129, classes.bugCatcher, L("passages.roy"), {{13, 16, 19, 40, 81}, {10, 16, 19, 33, 81}, {13, 16, 19, 40, 81}},
    L("passages.i_found_a_whole_team_in"), L("passages.my_team_could_use_some_time"))
trainer(4, 140, 246, 2, 3, 30, 50, L("passages.max"), {{21,16,51,64,45,43,31}, {20,16,50,33,39,98,158}},
    L("passages.race_you_to_the_harbor_first"), L("passages.i_can_hear_the_ship_from"))
trainer(5, 140, 245, 2, 3, 31, 49, L("passages.tess"), {{16,16,51,33,28,16,98}, {16,16,51,33,28,16,98}, {16,16,51,33,28,16,98}},
    L("passages.my_three_pidgey_fly_in_formation"), L("passages.well_practice_our_landings_next"))
trainer(6, 147, 239, 2, 3, 0x3129, classes.bugCatcher, L("passages.nico"), {{12,20,14,77,78,79,48}},
    L("passages.butterfree_spotted_you_from_across_the"), L("passages.the_flowers_by_the_shore_are"))

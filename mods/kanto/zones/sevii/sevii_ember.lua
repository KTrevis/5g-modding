local L = require("campaign.kanto_text")
local keys, items = require("zones.sevii.sevii_items"), require("data.items")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local actors, Patrol = require("characters.actors"), require("mods.actors.patrol")
local World, moves = require("mods.world-kit.world"), require("systems.field.field_moves")
local Trainer, rocket = require("systems.trainers.trainer"), require("characters.rocket").male
local fx, rivalMusic = require("mods.visual-effects.field"), require("systems.trainers.rival_music")
local s, M = Q.data, Patrol.Move
local function stage() return s.seviiNetwork or 0 end

local function vanish(group)
    local function remove()
        for _, actor in ipairs(group) do actor:Despawn() end
    end
    if not fx.run(26, function(t, rect)
        rect(-256, 0, 896, 216, 0, math.min(255, t*26, (27-t)*26))
        if t == 13 then remove() end
    end) then remove() end
end

local function fight(actor, zone, id, party, defeat)
    local info = actor:Inspect()
    if not info then return false end
    return Trainer.fight(Q.map(zone):npc(info.object), L("sevii_ember.grunt"), rocket[2], party, {id=id, defeat=defeat})
end

-- The two guards stand diagonally across the entrance, leaving the summit path open.
-- Nobody stands right below the opening: a sprite leans back and its head would sink into it.
local function guards() return stage() < 2 and not (s.emberBones and s.emberClaws) end
local function password()
    if stage() ~= 1 or s.seviiPassword1 then return end
    local left, right = Patrol.GetNPC("emberBones"), Patrol.GetNPC("emberClaws")
    if not left or not right then return end
    left:Face(3)
    right:Face(2)
    Q.say(L("sevii_ember.grunt_thats_the_last_of_the"))
    Q.say(L("sevii_ember.grunt_two_passwords_the_first_is"))
    left:Face(1)
    right:Face(1)
    Q.say(L("sevii_ember.grunt_hold_it_weve_got_company"))
    s.seviiPassword1 = true
end
Q.map(870):onStep(function(e)
    if e.x == 39 and (e.z == 25 or e.z == 26) and stage() == 1 and not s.seviiPassword1 then
        Q.run("ember-password", password)
    end
end)
local function guard(id, x, z, dir, party, before, after)
    actors.place {zone=870, id=id, sprite=rocket[1], x=x, z=z, dir=dir, when=guards,
        talk=function(actor)
            if stage() ~= 1 then return Q.say(L("sevii_ember.were_digging_a_test_shaft_stay")) end
            if s[id] then return Q.say(after) end
            password()
            Q.say(before)
            if not fight(actor, 870, id, party, after) then return end
            s[id] = true
            if guards() then return end
            Q.say(L("sevii_ember.grunt_both_of_us_forget_the"))
            vanish({Patrol.GetNPC("emberBones"), Patrol.GetNPC("emberClaws")})
        end}
end
guard("emberBones", 41, 25, 3, {{104,37,69,155,99,206,37}, {105,37,69,43,116,155,99}},
    L("sevii_ember.ill_keep_you_out_of_this"), L("sevii_ember.that_stone_is_more_trouble_than"))
guard("emberClaws", 42, 26, 2, {{19,35,50,158,116,228,162}, {20,35,50,98,158,184,228}, {27,35,8,28,40,163,129}, {28,35,8,28,40,163,129}},
    L("sevii_ember.you_heard_the_password_now_we"), L("sevii_ember.i_knew_we_should_have_written"))

actors.place {zone=880, id="ember-boulder", sprite=206, x=14, z=17, dir=1,
    when=function() return not s.emberStrength end,
    talk=function(actor)
        if not moves.strength(L("sevii_ember.push_this_boulder_into_the_crack")) then return end
        local p = Q.player:position()
        if not p or not Q.walk(actor, {p.x > 14 and M.left(1) or M.right(1)}) then return end
        if actor:Despawn() then
            Mod.Game.PlaySound(1370) -- SEQ_SE_WALL_HIT
            s.emberStrength = true
            Q.say(L("sevii_ember.the_boulder_dropped_through_the_floor"))
        end
    end}

-- Raised dot numbers are legible with the game's Latin font.
local cells = {"1","12","14","145","15","124","1245","125","24","245","13","123","134","1345",
    "135","1234","12345","1235","234","2345","136","1236","2456","1346","13456","1356"}
local function alphabet(first)
    return function()
        local batch = {}
        for i=first,math.min(first+2,26) do batch[#batch+1] = string.char(64+i) .. " = " .. cells[i] end
        Q.say(L("sevii_ember.braille_number_the_left_column_1"))
        Q.say(table.concat(batch, "    "))
    end
end
for row = 0,3 do
    for col, x in ipairs({11,15}) do Q.map(881):onInteract(x, 15+row*2, alphabet(1+row*6+(col-1)*3)) end
end
Q.map(881):onInteract(18, 15, alphabet(25))
Q.map(881):onInteract(18, 17, function() Q.say(L("sevii_ember.a_question_mark_has_raised_dots")) end)
Q.map(882):onInteract(15, 10, function()
    Q.say(L("sevii_ember.the_inscription_reads_two_distant_place"))
end)
actors.place {zone=882, id="ember-ruby", sprite=110, x=15, z=15, dir=1,
    when=function() return stage() == 1 and not guards() and s.emberStrength end,
    talk=function(actor)
        if stage() ~= 1 or not keys.give(items.ruby) then return end
        s.seviiNetwork = 2
        actor:Despawn()
        keys.show(items.ruby)
        Q.say(L("sevii_ember.you_lifted_the_ruby_from_its"))
        Q.say(L("sevii_ember.celio_is_waiting_at_the_network"))
    end}

local function rivalWaiting() return stage() >= 3 and not s.seviiRivalFour and not s.seviiRivalSix end
-- Surf can launch onto blocked water. Keep the two launch tiles on land
-- closed until Blue leaves, with the central ferry lane always open.
local pier = World.barrier({{17,49}, {19,49}}, rivalWaiting)
actors.onEnter(813, pier)
local function rival(actor)
    if not rivalWaiting() then return end
    local restore = rivalMusic()
    local p = Q.player:position()
    if p and p.z == 42 then
        Q.walk(actor, {M.right(p.x-16), M.down(2)})
    end
    Q.say(L("sevii_ember.1_still_counting_badges_ive_already", (s.rivalName or L("character.blue"))))
    Q.say(L("sevii_ember.i_bet_you_walked_right_past"))
    s.seviiRivalFour = true
    pier()
    actors.leave(actor, {M.right(2), M.down(1)}, "fade")
    restore()
end
actors.place {zone=813, id="ember-rival", sprite=12548, x=16, z=39, dir=3, when=rivalWaiting, talk=rival}
Q.map(813):onStep(function(e)
    if e.z == 42 and e.x >= 17 and e.x <= 19 and rivalWaiting() then
        local actor = Patrol.GetNPC("ember-rival")
        if actor then Q.run("four-rival", function() rival(actor) end) end
    end
end)

-- Icefall's fragile tiles already drop the player to B1F. The western
-- ladder leads back above the ledge. Black's original Waterfall is HM05.
require("systems.field.pickup")(884, "icefallMachine", 9, 15, 424, L("sevii_ember.hm05_waterfall"),
    {key={title=L("sevii_ember.hm05_waterfall"), location=L("sevii_ember.icefall_cave")}})
local barrier = World.line(16, 28, 5, false, function() return not s.icefallClimbed end)
actors.onEnter(883, barrier)
local function climb()
    local p = Q.player:position()
    if not p or p.z ~= 29 then return end
    local mon, slot = moves.user(127)
    if mon then
        ---@cast slot integer
        if moves.use(mon, slot, L("sevii_ember.waterfall"), L("sevii_ember.ride_up_the_falls_with_waterfall")) then
            s.icefallClimbed = true
            barrier()
            -- A forced dismount at the lip can interrupt the last Surf step.
            if not Q.player:walkTo(p.x, 27) and not G.Warp(883, p.x, 27, 0) then
                s.icefallClimbed = nil
                barrier()
            end
        end
        return
    end
    Q.say(s.icefallMachine and L("sevii_ember.youll_need_a_pok_mon_that") or
        L("sevii_ember.a_powerful_current_blocks_the_way"))
end
for x=16,20 do Q.map(883):onInteract(x, 28, climb, function() return not s.icefallClimbed end) end

local function raid() return stage() == 3 end
local function poachers()
    if not raid() then return end
    local olga, one, two, three = Patrol.GetNPC("ice-lorelei"), Patrol.GetNPC("ice-one"),
        Patrol.GetNPC("ice-two"), Patrol.GetNPC("ice-three")
    if not olga or not one or not two or not three then return end
    local player = Q.player
    if not player:walkTo(15,24) then return end
    Q.say(L("sevii_ember.lorelei_put_those_nets_down_these"))
    Q.say(L("sevii_ember.grunt_youre_outnumbered_whos_going_to"))
    olga:Face(1)
    Q.say(L("sevii_ember.lorelei_good_timing_take_the_one"))
    olga:Play(M.sequence({M.left(1)}))
    three:Play(M.sequence({M.left(2), M.down(2)}))
    player:walkTo(15,21)
    Q.waitForWalk(olga)
    Q.waitForWalk(three)
    olga:Face(0)
    Q.say(L("sevii_ember.grunt_youre_getting_tangled_in_the"))
    if not fight(three, 886, "ice-poacher", {{41,38,39,17,109,314,212}, {41,38,39,17,109,314,212}, {42,38,39,44,17,109,314}},
        L("sevii_ember.all_right_ill_drop_the_net")) then return end
    Q.say(L("sevii_ember.lorelei_where_were_you_taking_these"))
    Q.say(L("sevii_ember.grunt_2"))
    Q.say(L("sevii_ember.lorelei_lapras_how_about_we_freeze"))
    G.PlayCry(131)
    Q.say(L("sevii_ember.grunt_wait_our_warehouse_is_on"))
    player:walkTo(14,22)
    player:walkTo(14,23)
    olga:Face(1)
    three:Play(M.sequence({M.down(6)}))
    one:Play(M.sequence({M.right(1), M.down(6)}))
    two:Play(M.sequence({M.wait(30), M.left(1), M.down(4)}))
    Q.waitForWalk(three)
    Q.waitForWalk(one)
    Q.waitForWalk(two)
    vanish({one, two, three})
    Q.walk(olga, {M.right(1), M.down(3)})
    olga:Face(2)
    Q.say(L("sevii_ember.lorelei_thank_you_i_grew_up"))
    Q.say(L("sevii_ember.ill_check_the_ice_before_i"))
    s.seviiNetwork = 4
    actors.leave(olga, {M.down(3)}, "fade")
end
local function member(id, sprite, x, z, dir)
    actors.place {zone=886, id=id, sprite=sprite, x=x, z=z, dir=dir, when=raid, talk=poachers}
end
member("ice-lorelei", 12559, 15,20,0)
member("ice-one", rocket[1], 14,17,1)
member("ice-two", rocket[1], 16,17,1)
member("ice-three", rocket[1], 17,18,1)
Q.map(886):onStep(function(e)
    if raid() and e.z == 24 and e.x >= 14 and e.x <= 16 then Q.run("ice-raid", poachers) end
end)
actors.place {zone=849, id="ice-home", sprite=12559, x=4, z=8, dir=2,
    when=function() return stage() >= 4 and stage() < 7 end,
    talk=function()
        Q.say(L("sevii_ember.lorelei_my_first_pok_mon_came"))
        Q.say(L("sevii_ember.these_dolls_i_take_one_home"))
    end}

local L = require("campaign.kanto_text")
local keys, items = require("zones.sevii.sevii_items"), require("data.items")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local actors, Patrol = require("characters.actors"), require("mods.actors.patrol")
local World, moves = require("mods.world-kit.world"), require("systems.field.field_moves")
local Trainer, rocket = require("systems.trainers.trainer"), require("characters.rocket")
local fx, rivalMusic = require("mods.visual-effects.field"), require("systems.trainers.rival_music")
local s, M = Q.data, Patrol.Move
local function stage() return s.seviiNetwork or 0 end
local function wait(n) for _ = 1, n do coroutine.yield() end end
local function face(dir)
    for _ = 1, 16 do
        if G.GetPlayerFacing() == dir then break end
        G.HoldDirections(dir)
        coroutine.yield()
    end
    G.HoldDirections()
end

local depot = Q.map(967)
local function occupied() return not s.depotClear and stage() < 6 end
local function grunt(zone, id, pair, x, z, dir, party, before, after)
    Trainer.place {zone=zone, id=id, sprite=pair[1], class=pair[2], x=x, z=z, dir=dir,
        when=occupied, stationary=true, sight=2, name=L("sevii_sapphire.grunt"), party=party, before=before, after=after}
end
grunt(814, "meadowWest", rocket.male, 87,69,3,
    {{19,48,50,116,228,162,283}, {88,48,1,107,103,151,188}, {89,48,60,107,103,151,188}},
    L("sevii_sapphire.this_meadow_belongs_to_our_delivery"), L("sevii_sapphire.our_cargo_comes_from_four_island"))
grunt(814, "meadowSouth", rocket.male, 88,73,0,
    {{109,49,26,262,114,108,124}, {110,49,26,114,108,124,120}},
    L("sevii_sapphire.well_signal_the_ship_with_a"), L("sevii_sapphire.looks_like_the_wind_changed"))
grunt(814, "meadowEast", rocket.female, 90,72,2,
    {{23,48,22,254,256,255,114}, {44,48,34,79,51,236,80}, {44,48,34,79,51,236,80}},
    L("sevii_sapphire.the_boss_pays_me_to_keep"), L("sevii_sapphire.id_quit_but_he_still_owes"))
grunt(967, "depotHounds", rocket.female, 6,5,3,
    {{228,49,48,316,185,53,242}, {228,49,18,316,185,53,242}},
    L("sevii_sapphire.my_hounds_can_pick_out_a"), L("sevii_sapphire.how_am_i_going_to_feed"))
grunt(967, "depotLifters", rocket.male, 15,11,1,
    {{66,48,62,233,66,238,184}, {66,48,62,233,66,238,184}, {67,48,62,279,233,66,238}},
    L("sevii_sapphire.we_lift_crates_all_day_want"), L("sevii_sapphire.those_cages_weigh_a_ton"))
grunt(967, "depotSleep", rocket.male, 17,15,3,
    {{97,49,15,96,94,244,207}, {97,49,15,96,94,244,207}},
    L("sevii_sapphire.one_little_nap_and_youll_wake"), L("sevii_sapphire.i_could_use_a_nap_myself"))

-- The console occupies the easternmost tile. Leave the aisle beside it free.
Trainer.place {zone=967, id="depotSwitch", sprite=rocket.female[1], class=rocket.female[2],
    x=26, z=16, dir=1, stationary=true, sight=3, when=occupied, name=L("sevii_sapphire.admin"),
    party={{89,52,60,188,103,107,317}, {24,53,22,188,44,89,231}, {45,54,34,188,202,79,78}},
    before=L("sevii_sapphire.youve_made_it_this_far_lets"),
    defeat=L("sevii_sapphire.i_owe_you_a_fair_shot"), after=L("sevii_sapphire.the_two_arrows_by_the_east"),
    onVictory=function()
        local admin = Patrol.GetNPC("depotSwitch")
        if admin then admin:Face(3) end
        wait(20)
        Q.say(L("sevii_sapphire.click_the_two_panels_in_the"))
    end}

local function office()
    return World.block(22,10,occupied()) and World.block(23,10,occupied())
end
actors.onEnter(967, office)
local function release()
    for _, id in ipairs({"depotHounds","depotLifters","depotSleep","depotSwitch","depotChief"}) do
        local actor = Patrol.GetNPC(id)
        if actor then actor:Despawn() end
    end
    office()
end
local function duel(actor, name, class, id, party)
    local info = actor:Inspect()
    return info and Trainer.fight(depot:npc(info.object), name, class, party, {id=id})
end
local function chief(actor)
    if not s.depotSwitch then return Q.say(L("sevii_sapphire.the_floor_manager_hasnt_cleared_you")) end
    Q.say(L("sevii_sapphire.no_one_leaves_with_our_shipment"))
    if not duel(actor, L("sevii_sapphire.admin"), rocket.male[2], "depotChief",
        {{42,53,39,109,188,314,247}, {110,54,26,188,85,153,247}, {229,55,18,53,242,231,247}}) then return end
    Q.say(L("sevii_sapphire.that_earth_badge_giovanni_gave_it"))
    Q.say(L("sevii_sapphire.open_the_cages_were_leaving_ill"))
    s.depotClear = true
    if not fx.run(36, function(t, rect)
        rect(-256, 0, 896, 216, 0, math.min(255, t*17, (37-t)*17))
        if t == 18 then release() end
    end) then release() end
    G.PlayCry(86)
    Q.say(L("sevii_sapphire.the_last_pok_mon_slipped_out"))
end
actors.place {zone=967, id="depotChief", sprite=rocket.male[1], x=24, z=11, dir=2, when=occupied, talk=chief}
depot:onStep(function(e)
    if occupied() and s.depotSwitch and e.z == 11 and (e.x == 22 or e.x == 23) then
        local actor = Patrol.GetNPC("depotChief")
        if actor then Q.run("depotChief", function() face(3) chief(actor) end) end
    end
end)
actors.place {zone=967, id="depotGideon", sprite=73, x=27, z=4, dir=2,
    when=function() return stage() >= 5 end,
    talk=function(actor)
        if stage() >= 7 then return Q.say(L("sevii_sapphire.gideon_i_once_saw_giovannis_child")) end
        if stage() == 6 then return Q.say(L("sevii_sapphire.gideon_celio_thinks_that_stone_will")) end
        if occupied() then return Q.say(L("sevii_sapphire.gideon_im_waiting_for_the_boss")) end
        if not s.seviiGideonWon then
            Q.say(L("sevii_sapphire.gideon_they_left_without_paying_me"))
            if not duel(actor, L("sevii_sapphire.gideon"), 52, "depotGideon",
                {{100,46,9,129,103,209,49}, {101,46,43,209,49,103,268}, {81,46,42,103,129,209,86}, {82,46,42,161,209,86,49}, {137,46,36,161,160,105,60}}) then return end
            s.seviiGideonWon = true
        end
        Q.say(L("sevii_sapphire.gideon_all_right_take_it_i"))
        if not keys.give(items.sapphire) then return end
        s.seviiNetwork, s.seviiGideonWon = 6, nil
        keys.show(items.sapphire)
        Q.say(L("sevii_sapphire.you_recovered_the_sapphire_bring_it"))
    end}
local function cage()
    if occupied() then Q.say(L("sevii_sapphire.a_frightened_pok_mon_is_scratching"))
    else Q.say(L("sevii_sapphire.theres_a_tuft_of_fur_on")) end
end
for _, x in ipairs({7,8,9,10,11,12}) do depot:onInteract(x,2,cage) end
for _, x in ipairs({7,8,10,11}) do depot:onInteract(x,4,cage) end
local function report()
    Q.say(L("sevii_sapphire.research_log_exposure_to_the_radio"))
end
for z=10,12 do depot:onInteract(26,z,report) end

-- Coordinate strings start at x=1 and z=8 in the warehouse plan.
local belts = {
    L("sevii_sapphire.vv"),
    L("sevii_sapphire.vv"),
    L("sevii_sapphire.v_vv"),
    L("sevii_sapphire.o_vv_vvv"),
    L("sevii_sapphire.v_v_voo"),
    L("sevii_sapphire.v_v_v_v"),
    L("sevii_sapphire.o_v_v"),
    L("sevii_sapphire.v_v_v"),
    L("sevii_sapphire.v_v_v"),
    L("sevii_sapphire.v_v_v_o"),
    L("sevii_sapphire.v_v_v_2"),
    L("sevii_sapphire.v_o_v_oo_oo"),
    L("sevii_sapphire.ov_vv_vv"),
    L("sevii_sapphire.o_v_oo_oo"),
    ".^..........^.<.<<<........",
    L("sevii_sapphire.o_o"),
    "...........................",
    L("sevii_sapphire.o"),
}
local directions = {["^"]={0,-1}, v={0,1}, ["<"]={-1,0}, [">"]={1,0}}
local function panel(x,z)
    if s.depotSwitch and z == 20 and (x == 26 or x == 27) then return "^" end
    local row = belts[z-7]
    if row and x > 0 and x <= #row then return row:sub(x,x) end
end
depot:onStep(function(e)
    local x,z = e.x,e.z
    local d = directions[panel(x,z)]
    if not d then return end
    Q.run("depot-belts", function()
        while d do
            repeat x,z = x+d[1],z+d[2] until panel(x,z) ~= "."
            if not panel(x,z) or not Q.player:spinTo(x,z) then break end
            d = directions[panel(x,z)]
        end
    end)
end)

-- The warehouse leaf is its own prop (maps/plans/sevii-island-5.json).
-- It slides east, behind the wall of the cut facade.
local leafX, openX, leafZ = 88.5, 88.5+136/256, 65.5
local function slideLeaf()
    local x = leafX
    for i=1,30 do
        local nextX = leafX + (openX-leafX)*i/30
        nextX = math.floor(nextX*256+0.5)/256
        if G.MoveProp(x,leafZ,nextX,leafZ) then x = nextX end
        coroutine.yield()
    end
end
-- Field blocks reload as the player walks, which puts the leaf back.
local function keepOpen()
    if s.depotDoor then G.MoveProp(leafX,leafZ,openX,leafZ) end
end
actors.onEnter(814,keepOpen)
Q.map(814):onStep(keepOpen)
Q.map(814):onIdle(keepOpen)

local function lock(zone,x,z,key,attempt,sound)
    local function closed() return not s[key] end
    actors.onEnter(zone, function() return World.block(x,z,closed()) end)
    Q.map(zone):onInteract(x,z,function()
        if attempt() and World.block(x,z,false) then
            s[key] = true
            if sound then sound() end
            Q.say(L("sevii_sapphire.the_door_slid_open"))
        end
    end,closed)
end
lock(814,88,66,"depotDoor",function()
    if not s.seviiPassword1 then return Q.say(L("sevii_sapphire.a_speaker_crackles_two_passwords_requir")) end
    Q.say(L("sevii_sapphire.goldeen_need_log_first_password_accepte"))
    if stage() < 5 then return Q.say(L("sevii_sapphire.second_password_required_the_door_stays")) end
    Q.say(L("sevii_sapphire.yes_nah_chansey_second_password_accepte"))
    wait(60)
    return true
end,function()
    G.PlaySound(1365) -- SEQ_SE_OPEN2
    slideLeaf()
    G.PlaySound(1367) -- SEQ_SE_BEEP, the latch clicks.
    wait(30)
end)
actors.place {zone=815,id="dottedGuard",sprite=73,x=65,z=196,dir=0,
    when=function() return stage() < 4 end,
    talk=function() Q.say(L("sevii_sapphire.im_tracing_these_dots_stand_back")) end}
lock(815,65,194,"dottedDoor",function()
    if stage() < 4 then return false end
    Q.say(L("sevii_sapphire.a_row_of_raised_dots_spells"))
    return moves.cut(L("sevii_sapphire.use_cut_on_the_seam_in"))
end)
local function sealed() return stage() < 5 end
actors.onEnter(921,function() return World.block(21,16,sealed()) end)
Q.map(921):onInteract(21,16,function() Q.say(L("sevii_sapphire.the_ladder_is_hooked_up_from")) end,sealed)
for index, direction in ipairs({L("sevii_sapphire.up"),L("sevii_sapphire.left"),L("sevii_sapphire.right"),L("sevii_sapphire.down")}) do
    local map = Q.map(921+index)
    local function hint() Q.say(L("sevii_sapphire.the_dots_around_the_landing_spell", direction)) end
    map:onEnter(function() Q.run("dotted-hint",hint) end)
    map:onInteract(15,15,hint)
end

-- Snap one tile at a time, with no walking animation, like FireRed's fall-in slide.
-- The drop starts above the north wall, whose collision is opened for its duration.
local function fall(x, top, bottom)
    local function wall(mode) for z = top, bottom do G.SetTileCollision(x, z, mode) end end
    wall("open")
    local thief = Patrol.SpawnNPC {id="dottedThief",zone=926,sprite=73,x=x,z=top,dir=1}
    if thief then
        G.PlaySound(1374) -- SEQ_SE_DANSA
        for z = top+1, bottom do
            thief:Teleport(x, z)
            wait(2)
        end
        G.PlaySound(1459) -- SEQ_SE_W088_01, a heavy impact.
    end
    wall("default")
    return thief
end
-- Half-tile jolts: reverse the pan before the camera reaches its target.
local function quake(p)
    for i = 1, 12 do
        G.FocusCamera(p.x, p.z + (i%2 == 0 and 1 or -1), 8)
        wait(3)
    end
    G.FocusCamera(p.x, p.z, 4)
    wait(5)
    G.FollowPlayer()
end

-- Fall on the free side, then skirt the player if they stand on the exit route.
local function steal(stone)
    G.PlaySound(items.keyItemJingle)
    Q.say(L("sevii_sapphire.a_blue_stone_shines_in_the"))
    local p = Q.player:position()
    local x = p.x == 14 and 16 or 14
    local thief = fall(x, 9, 14)
    if not thief then return end
    face(x < p.x and 2 or 3)
    quake(p)
    wait(20)
    Q.walk(thief,{M.down(2)})
    thief:Face(x==14 and 3 or 2)
    Q.say(L("sevii_sapphire.gideon_fufu_fufufufu_i_guessed_right"))
    stone:Despawn()
    s.seviiNetwork = 5
    face(x < p.x and 2 or 3)
    Q.say(L("sevii_sapphire.gideon_i_knew_there_was_a"))
    Q.say(L("sevii_sapphire.gideon_d_dont_glare_at_me"))
    Q.say(L("sevii_sapphire.gideon_ill_even_tell_you_one"))
    Q.say(L("sevii_sapphire.gideon_im_done_dont_think_badly"))
    local exit
    if p.x == 16 then exit = {M.run(0,1),M.run(3,3),M.run(1,1)}
    elseif p.z == 15 then exit = {M.run(1,1),M.run(3,3),M.run(0,1)}
    elseif p.z == 17 then exit = {M.run(0,1),M.run(3,3),M.run(1,1)}
    else exit = {M.run(3,3)} end
    face(3)
    actors.leave(thief,exit,"fade",function(actor)
        G.PlaySound(1369) -- SEQ_SE_KAIDAN
        return actor:Despawn()
    end)
    wait(35)
end
actors.place {zone=926,id="dottedSapphire",sprite=110,x=15,z=16,dir=1,
    when=function() return stage()==4 end,talk=steal}

local function rivalHere() return stage() >= 3 and not s.seviiRivalSix end
local function rival(actor)
    local p = Q.player:position()
    local restore = rivalMusic()
    actor:Face(1)
    Q.say(L("sevii_sapphire.blue_hey_you_made_it_out"))
    if p.z >= 17 then Q.walk(actor,{M.down(p.z-15)}) end
    actor:Face(p.x < 7 and 2 or p.x > 7 and 3 or 1)
    face(0)
    Q.say(L("sevii_sapphire.blue_i_spent_three_days_checking"))
    Q.say(L("sevii_sapphire.blue_one_trainer_cant_search_the"))
    s.seviiRivalSix = true
    local side = p.x <= 7 and 3 or 2
    Q.walk(actor,{side==3 and M.right(1) or M.left(1)})
    face(side)
    if p.z <= 18 then Q.walk(actor,{M.down(20-p.z)}) end
    face(1)
    actor:Despawn()
    restore()
end
actors.place {zone=858,id="blueSix",sprite=12548,x=7,z=14,dir=0,when=rivalHere,talk=rival}
Q.map(858):onIdle(function()
    if not rivalHere() then return end
    local actor,p = Patrol.GetNPC("blueSix"),Q.player:position()
    if actor and p and p.z>=17 and p.x>=6 and p.x<=8 then Q.run("blueSix",function() rival(actor) end) end
end)

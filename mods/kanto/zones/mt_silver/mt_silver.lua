local L = require("campaign.kanto_text")
-- Route 28 and Mt. Silver, west of the Pokémon League gate. The two outdoor
-- zones share a matrix: Route 28 starts 32 tiles east of the mountain.
local Q, actors = require("mods.scenario-kit.quest"), require("characters.actors")
local World, moves = require("mods.world-kit.world"), require("systems.field.field_moves")
local P = require("mods.progression-kit.progression")
local pickup, rock = require("systems.field.pickup"), require("zones.sevii.sevii_rocks")
local fx = require("mods.visual-effects.field")
local state, G = Q.data, Mod.Game
local GATE, MOUNTAIN, ROUTE = 749, 968, 969
local EAST = 32

-- The League keeps the road to the mountain closed to everyone but Champions.
local open = P.define("mt-silver.road", {P.flag(state, "leagueChampion", L("mt_silver.enter_the_hall_of_fame"))})
local function closed() return not open() end
local function turnBack()
    Q.say(L("mt_silver.officer_this_road_leads_to_mt"))
end
actors.place {id="silver-guard", zone=GATE, x=3, z=8, sprite=72, dir=3, when=closed, talk=turnBack}
actors.onEnter(GATE, function() return World.block(3, 9, closed()) end)
Q.map(GATE):onInteract(3, 9, turnBack, closed)

Q.map(ROUTE):onInteract(EAST+50, 10, function() Q.say(L("mt_silver.route_28_mt_silver_to_the")) end)
Q.map(MOUNTAIN):onInteract(10, 6, function() Q.say(L("mt_silver.mt_silver_cave_only_the_strongest")) end)
actors.place {id="silver-tree", zone=ROUTE, sprite=moves.cutTreeSprite, x=EAST+8, z=11, dir=1,
    when=function() return not state.silverTreeCut end,
    talk=function(actor)
        if moves.cut(L("mt_silver.use_cut_on_this_tree")) and actor:Despawn() then state.silverTreeCut = true end
    end}
-- The house belongs to a retired idol. In HeartGold she gives away TM47, which
-- holds another move in Black, so she teaches Steel Wing herself. These are the
-- species HeartGold lets learn it.
local steelWing = {}
for _, species in ipairs({6,16,17,18,21,22,41,42,83,84,85,123,142,144,145,146,149,151,163,164,169,176,177,178,193,
    198,207,212,227,249,250,276,277,278,279,329,330,333,334,357,373,380,381,395,396,397,398,430,441,468,469,472,
    487}) do steelWing[species] = true end
local teach = require("characters.move_specialists").tutor("silverSteelWing", 211, L("mt_silver.steel_wing"),
    L("mt_silver.my_first_stage_costume_was_modeled"),
    function(mon) return steelWing[mon.species] == true end)
actors.place {id="silver-idol", zone=980, sprite=12568, x=5, z=5, dir=1, talk=function()
    if not state.silverSteelWing then
        Q.say(L("mt_silver.oh_you_found_me_i_got"))
        Q.say(L("mt_silver.huh_youre_not_from_a_tv"))
    end
    teach()
end}
actors.place {id="silver-fearow", zone=980, sprite=4118, x=2, z=5, dir=1, talk=function()
    G.PlayCry(22)
    Q.say(L("mt_silver.fearow_kyuuun"))
end}

-- Cameron travels around with his camera: Wednesday at the foot of the
-- mountain, Thursday in the cave.
local function photograph()
    if Q.ask(L("mt_silver.im_cameron_the_photographer_a_trainer")) ~= 1 then
        return Q.say(L("mt_silver.oh_too_bad_the_light_was"))
    end
    Q.say(L("mt_silver.stand_with_your_pok_mon_ready"))
    G.PlaySound(1367) -- SEQ_SE_BEEP, the shutter clicks.
    fx.run(24, function(t, rect) rect(-256, 0, 896, 216, 0xffffff, 255 - t*10) end)
    for _, mon in ipairs(G.GetParty()) do
        if mon.isEgg == 0 then G.PlayCry(mon.species) break end
    end
    Q.say(L("mt_silver.perfect_that_ones_going_on_my"))
end
for _, stop in ipairs({{MOUNTAIN, 20, 15, 3}, {970, 12, 40, 4}}) do
    local zone, x, z, day = table.unpack(stop)
    actors.place {id="silver-photographer-"..zone, zone=zone, sprite=12567, x=x, z=z, dir=1, talk=photograph,
        when=function() return G.ClockWeekday ~= nil and G.ClockWeekday() == day end}
end

-- HeartGold's night tables, from 8 p.m. to 4 a.m. The maps hold the day ones.
-- Only these grass and cave slots differ, always at the same level.
local night = {
    [968] = {[8]=215, [9]=215, [10]=215, [11]=215},
    [969] = {[6]=215, [7]=215, [8]=78, [9]=78, [10]=78, [11]=78},
    [971] = {[3]=200, [7]=200},
    [973] = {[0]=200, [2]=200},
    [974] = {[6]=200, [7]=200},
    [975] = {[6]=200, [7]=200},
    [976] = {[6]=200, [7]=200},
}
Mod.On("encounter.wild", function(e)
    local slots = night[e.zone]
    if not slots or e.method ~= G.ENCOUNTER_GRASS or not slots[e.slot] then return end
    local hour = G.ClockHour()
    if hour and (hour >= 20 or hour < 4) then e.species = slots[e.slot] end
end)

-- HeartGold climbs these walls with Rock Climb, which Black does not have.
-- Strength takes its place. One use opens every wall of the floor until the
-- player leaves, and nobody needs it to come back down.
local walls = {
    -- x, z, length, vertical, then the tile next to the wall's upper end.
    [970] = {{16,34,3,false, 15,34}, {18,41,3,true, 18,40}, {44,54,5,true, 44,53}},
    [971] = {{10,42,2,true, 10,41}, {14,42,2,true, 14,41}, {19,42,2,true, 19,41}, {23,42,2,true, 23,41},
        {12,46,2,true, 12,45}, {16,46,2,true, 16,45}, {20,46,2,true, 20,45}, {23,46,2,true, 23,45},
        {20,50,2,true, 20,49}, {29,50,2,true, 29,49}},
    [974] = {{3,12,6,false, 2,12}, {12,12,6,false, 18,12}},
    [976] = {{13,4,10,true, 13,3}},
}
local climbing
local function reset() climbing = nil end
Mod.On("route.change", reset)
Mod.On("game.new", reset)
Mod.On("save.load", reset)
for zone, list in pairs(walls) do
    local barriers = {}
    local function shut() return climbing ~= zone end
    local function apply()
        for _, barrier in ipairs(barriers) do
            if not barrier() then return false end
        end
        return true
    end
    for _, wall in ipairs(list) do
        local x, z, length, vertical, topX, topZ = table.unpack(wall)
        barriers[#barriers+1] = World.line(x, z, length, vertical, shut)
        local function climb()
            local p = Q.player:position()
            if not p then return end
            if p.x == topX and p.z == topZ then
                if Q.ask(L("mt_silver.the_rock_face_is_steep_climb")) ~= 1 then return end
            elseif not moves.strength(L("mt_silver.the_rock_face_has_good_handholds"),
                L("mt_silver.a_strong_pok_mon_could_carry")) then
                return
            end
            climbing = zone
            apply()
        end
        for i = 0, length-1 do
            Q.map(zone):onInteract(x + (vertical and 0 or i), z + (vertical and i or 0), climb, shut)
        end
    end
    actors.onEnter(zone, function()
        local p = Q.player:position()
        if not p then return false end
        -- A save made halfway up a wall must not trap the player on it.
        for _, wall in ipairs(list) do
            local dx, dz = p.x - wall[1], p.z - wall[2]
            local along, across = wall[4] and dz or dx, wall[4] and dx or dz
            if across == 0 and along >= 0 and along < wall[3] then climbing = zone end
        end
        return apply()
    end)
end

rock(975, "silver-1", 38, 3, false)
rock(975, "silver-2", 37, 2, false)
rock(975, "silver-3", 3, 18, false)
rock(975, "silver-4", 3, 19, false)
rock(975, "silver-5", 2, 20, false)

-- Same places and contents as HeartGold.
local found = 0
local function item(zone, x, z, id, label, hidden)
    found = found + 1
    pickup(zone, "silverItem" .. found, x, z, id, label, {hidden=hidden})
end
item(ROUTE, EAST+33, 8, 362, L("mt_silver.tm35_flamethrower"))
item(MOUNTAIN, 8, 21, 325, L("mt_silver.a_reaper_cloth"))
item(970, 54, 15, 23, L("mt_silver.a_full_restore"))
item(971, 31, 40, 320, L("mt_silver.a_pure_incense"))
item(971, 10, 40, 109, L("mt_silver.a_dawn_stone"))
item(972, 27, 46, 78, L("mt_silver.an_escape_rope"))
item(972, 15, 45, 403, L("mt_silver.tm76_struggle_bug"))
item(973, 5, 4, 268, L("mt_silver.an_expert_belt"))
item(975, 17, 11, 41, L("mt_silver.a_max_elixir"))
item(975, 17, 37, 49, L("mt_silver.a_calcium"))
item(975, 37, 17, 46, L("mt_silver.a_protein"))
item(975, 25, 7, 29, L("mt_silver.a_max_revive"))
item(ROUTE, EAST+42, 6, 50, L("mt_silver.a_rare_candy"), true)
item(MOUNTAIN, 27, 7, 23, L("mt_silver.a_full_restore"), true)
item(970, 45, 45, 56, L("mt_silver.a_dire_hit"), true)
item(970, 10, 39, 2, L("mt_silver.an_ultra_ball"), true)
item(970, 45, 17, 28, L("mt_silver.a_revive"), true)
item(971, 28, 41, 50, L("mt_silver.a_rare_candy"), true)
item(971, 23, 12, 39, L("mt_silver.a_max_ether"), true)
item(971, 20, 40, 25, L("mt_silver.a_hyper_potion"), true)
item(974, 18, 1, 2, L("mt_silver.an_ultra_ball"), true)
item(974, 2, 1, 25, L("mt_silver.a_hyper_potion"), true)
item(975, 2, 19, 24, L("mt_silver.a_max_potion"), true)
item(975, 38, 2, 47, L("mt_silver.an_iron"), true)
item(976, 24, 2, 29, L("mt_silver.a_max_revive"), true)

-- Red faces the mountain until the Champion speaks to him.
local rivalMusic, duelRed = require("systems.trainers.rival_music"), require("zones.mt_silver.red_duel")
local wait = require("mods.cutscene-kit.cutscene").wait
local summit = Q.map(977)
local function challenge(red)
    local restore = rivalMusic("red")
    local won = duelRed("summit", summit:npc(red:Inspect().object), nil, restore)
    if won == false then return end -- The duel restored the music before whiteout.
    if won then
        wait(36)
        red:Face(0)
        wait(48)
        -- Cover his departure with a gust of snow.
        local function leave()
            state.beatRedSummit = true
            red:Despawn()
        end
        if not fx.run(84, function(t, rect)
            rect(-256, 0, 896, 216, 0xf3faff, math.min(255, t*7, (85-t)*7))
            if t == 42 then leave() end
        end) then leave() end
    end
    restore()
end
actors.place {id="silver-red", zone=977, x=30, z=11, dir=0, sprite=require("data.rival_sprites").red.sprite,
    when=function() return open() and not state.beatRedSummit end, talk=challenge}

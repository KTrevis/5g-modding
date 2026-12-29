-- Route 28 and Mt. Silver, west of the Pokémon League gate. The two outdoor
-- zones share a matrix: Route 28 starts 32 tiles east of the mountain.
local Q, actors = require("mods.scenario-kit.quest"), require("actors")
local World, moves = require("mods.world-kit.world"), require("field_moves")
local P = require("mods.progression-kit.progression")
local pickup, rock = require("pickup"), require("sevii_rocks")
local fx = require("mods.visual-effects.field")
local state, G = Q.data, Mod.Game
local GATE, MOUNTAIN, ROUTE = 749, 968, 969
local EAST = 32

-- The League keeps the road to the mountain closed to everyone but Champions.
local open = P.define("mt-silver.road", {P.flag(state, "leagueChampion", "Enter the Hall of Fame")})
local function closed() return not open() end
local function turnBack()
    Q.say("Officer: This road leads to Mt. Silver. The Pokémon there are fierce, so only a League Champion may pass.")
end
actors.place {id="silver-guard", zone=GATE, x=3, z=8, sprite=72, dir=3, when=closed, talk=turnBack}
actors.onEnter(GATE, function() return World.block(3, 9, closed()) end)
Q.map(GATE):onInteract(3, 9, turnBack, closed)

Q.map(ROUTE):onInteract(EAST+50, 10, function() Q.say("Route 28 - Mt. Silver to the west. Pokémon League Gate to the east.") end)
Q.map(MOUNTAIN):onInteract(10, 6, function() Q.say("Mt. Silver Cave - Only the strongest Trainers go beyond this point.") end)
actors.place {id="silver-tree", zone=ROUTE, sprite=moves.cutTreeSprite, x=EAST+8, z=11, dir=1,
    when=function() return not state.silverTreeCut end,
    talk=function(actor)
        if moves.cut("Use Cut on this tree?") and actor:Despawn() then state.silverTreeCut = true end
    end}
-- The house belongs to a retired idol. In HeartGold she gives away TM47, which
-- holds another move in Black, so she teaches Steel Wing herself. These are the
-- species HeartGold lets learn it.
local steelWing = {}
for _, species in ipairs({6,16,17,18,21,22,41,42,83,84,85,123,142,144,145,146,149,151,163,164,169,176,177,178,193,
    198,207,212,227,249,250,276,277,278,279,329,330,333,334,357,373,380,381,395,396,397,398,430,441,468,469,472,
    487}) do steelWing[species] = true end
local teach = require("move_specialists").tutor("silverSteelWing", 211, "Steel Wing",
    "My first stage costume was modeled on Steel Wing. I retired years ago, and people still come looking for me!",
    function(mon) return steelWing[mon.species] == true end)
actors.place {id="silver-idol", zone=980, sprite=12568, x=5, z=5, dir=1, talk=function()
    if not state.silverSteelWing then
        Q.say("Oh... You found me. I got tired of the spotlight, so I moved out here to live in peace.")
        Q.say("Huh? You're not from a TV station? You're a fan? You should have said so! Hehe... Keep this place a secret, and I'll share the move from my debut song.")
    end
    teach()
end}
actors.place {id="silver-fearow", zone=980, sprite=4118, x=2, z=5, dir=1, talk=function()
    G.PlayCry(22)
    Q.say("Fearow: Kyuuun!")
end}

-- Cameron travels around with his camera: Wednesday at the foot of the
-- mountain, Thursday in the cave.
local function photograph()
    if Q.ask("I'm Cameron, the photographer! A Trainer who makes it to Mt. Silver deserves a picture. May I take yours?") ~= 1 then
        return Q.say("Oh, too bad. The light was just right!")
    end
    Q.say("Stand with your Pokémon. Ready? Say cheese!")
    G.PlaySound(1367) -- SEQ_SE_BEEP, the shutter clicks.
    fx.run(24, function(t, rect) rect(-256, 0, 896, 216, 0xffffff, 255 - t*10) end)
    for _, mon in ipairs(G.GetParty()) do
        if mon.isEgg == 0 then G.PlayCry(mon.species) break end
    end
    Q.say("Perfect! That one's going on my wall. See you on the road!")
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
                if Q.ask("The rock face is steep. Climb down?") ~= 1 then return end
            elseif not moves.strength("The rock face has good handholds. Climb it with Strength?",
                "A strong Pokémon could carry you up this rock face.") then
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
item(ROUTE, EAST+33, 8, 362, "TM35 Flamethrower")
item(MOUNTAIN, 8, 21, 325, "a Reaper Cloth")
item(970, 54, 15, 23, "a Full Restore")
item(971, 31, 40, 320, "a Pure Incense")
item(971, 10, 40, 109, "a Dawn Stone")
item(972, 27, 46, 78, "an Escape Rope")
item(972, 15, 45, 403, "TM76 Struggle Bug")
item(973, 5, 4, 268, "an Expert Belt")
item(975, 17, 11, 41, "a Max Elixir")
item(975, 17, 37, 49, "a Calcium")
item(975, 37, 17, 46, "a Protein")
item(975, 25, 7, 29, "a Max Revive")
item(ROUTE, EAST+42, 6, 50, "a Rare Candy", true)
item(MOUNTAIN, 27, 7, 23, "a Full Restore", true)
item(970, 45, 45, 56, "a Dire Hit", true)
item(970, 10, 39, 2, "an Ultra Ball", true)
item(970, 45, 17, 28, "a Revive", true)
item(971, 28, 41, 50, "a Rare Candy", true)
item(971, 23, 12, 39, "a Max Ether", true)
item(971, 20, 40, 25, "a Hyper Potion", true)
item(974, 18, 1, 2, "an Ultra Ball", true)
item(974, 2, 1, 25, "a Hyper Potion", true)
item(975, 2, 19, 24, "a Max Potion", true)
item(975, 38, 2, 47, "an Iron", true)
item(976, 24, 2, 29, "a Max Revive", true)

-- Red faces the mountain until the Champion speaks to him.
local rivalMusic, duelRed = require("rival_music"), require("red_duel")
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
actors.place {id="silver-red", zone=977, x=30, z=11, dir=0, sprite=require("rival_sprites").red.sprite,
    when=function() return open() and not state.beatRedSummit end, talk=challenge}

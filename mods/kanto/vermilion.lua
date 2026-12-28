local cutscene = require("mods.cutscene-kit.cutscene")
local classes = require("classes")
local onEnd = require("mods.scenario-kit.scene").onEnd
local region = require("region")
local registry = require("mods.regions.registry")
local Trainer = require("trainer")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local state, actors = Q.data, require("actors")
local items = require("items")
local ZONE, THUNDER, TM24 = 551, 2, 351
local gym = Q.map(ZONE)

local function open()
    return state.vermilionLocks == 2 or state.beatSurge
end

local function status()
    if open() then
        Q.say("The power is off. You can walk through the middle now.")
    elseif state.vermilionLocks == 1 then
        Q.say("One electric fence is still up. Try a bin right next to the first switch.")
    else
        Q.say("Two electric fences block the aisle. Search the fifteen bins for a hidden switch.")
    end
end

-- HeartGold land 313. Each electric screen spans the three centre tiles.
-- Keep their pivots distinct while parked beyond the southern camera limit.
local function barrier(index, powered)
    local z = index == 1 and 10 or 8
    for x=5,7 do G.SetTileBlocked(x, z, powered) end
    local here, away = z + .25, z + 32
    if powered then
        G.MoveProp(6.5, away, 6.5, here)
    else
        G.MoveProp(6.5, here, 6.5, away)
    end
end

for index,z in ipairs({10,8}) do
    local function powered()
        return not open() and (state.vermilionLocks or 0) < index
    end
    actors.onEnter(ZONE, function() barrier(index, powered()) end)
    for x=5,7 do gym:onInteract(x, z, status, powered) end
end

local function switch(unlocked, sound)
    local player = Q.player:position()
    local camera = player and cutscene.camera(6, 9, 14, onEnd)
    if camera then cutscene.wait(32) end
    G.PlaySound(sound)
    state.vermilionLocks = unlocked
    if unlocked == 0 then barrier(1, true) else barrier(unlocked, false) end
    if camera then
        cutscene.wait(36)
        camera.pan(player.x, player.z, 14)
        cutscene.wait(28)
        camera.release()
    end
end

-- Row-major, one-based. Draw from the actual neighbours even on corners.
local function wireBins()
    local first = math.random(15)
    local adjacent = {}
    if first > 5 then adjacent[#adjacent+1] = first-5 end
    if first <= 10 then adjacent[#adjacent+1] = first+5 end
    if first % 5 ~= 1 then adjacent[#adjacent+1] = first-1 end
    if first % 5 ~= 0 then adjacent[#adjacent+1] = first+1 end
    state.vermilionFirst, state.vermilionSecond = first, adjacent[math.random(#adjacent)]
end

actors.onEnter(ZONE, function()
    if open() or state.vermilionFirst then return end
    if state.vermilionLocks == 1 then
        -- Preserve the clue given to players who saved mid-puzzle before the update.
        state.vermilionFirst, state.vermilionSecond = 8, 9
    else
        wireBins()
    end
end)

local function inspectBin(x, z)
    local index = (z-12)//2*5 + x//2
    if open() then
        Q.say("Both electric fences are off.")
    elseif state.vermilionLocks == 1 then
        if index == state.vermilionSecond then
            switch(2, 1369)
            Q.say("Click! Both fences are off. The path is clear!")
        else
            switch(0, 1370)
            wireBins()
            Q.say("Buzz! Both fences are back on. The switches moved!")
        end
    elseif index == state.vermilionFirst then
        switch(1, 1365)
        Q.say("Click! One fence down. Try a bin next to this one!")
    else
        Q.say("Just trash. No switch under this lid.")
    end
end

for z = 12, 16, 2 do
    for x = 2, 10, 2 do
        gym:onInteract(x, z, function() inspectBin(x, z) end)
    end
end

actors.place {id = "verm-guide", zone = ZONE, x = 9, z = 20, sprite = 12554, dir = 2,
    talk = function()
        if state.beatSurge then Q.say("The whole port heard that last hit!") return end
        Q.say("The crew hid two switches under the bin lids. A wrong second pick resets both locks.")
        status()
    end}

local function trainer(flag, x, z, dir, range, sprite, name, class, party, before, after)
    Trainer.place {zone = ZONE, id = flag,
        x = x, z = z, dir = dir, sight = range, sprite = sprite,
        name = name, class = class, party = party,
        before = before, after = after, leader = "beatSurge"}
end

local function pikachu(level) return {25, level, 9, 84, 98, 86} end
local function voltorb(level) return {100, level, 43, 209, 49, 103} end

trainer("beatVermilionWorker", 1, 17, 3, 3, 67, "Finn", 44, {pikachu(21), pikachu(21)},
    "Finn: My two partners light up the docks at night. Let's see what they can do indoors!",
    "Finn: Try the bins beside the first switch. Diagonals don't count.")
trainer("beatVermilionMusician", 5, 15, 2, 2, 56, "Kit", 30,
    {{100,21,43,33,103,49,209}, {81,21,42,84,48,49,86}},
    "Kit: My amp just blew a fuse. Want to hear the acoustic version?",
    "Kit: Hear that hum? Each lock you open cuts out one note.")
trainer("beatVermilionGentleman", 11, 11, 2, 3, 44, "Hugh", 76, {pikachu(23)},
    "Hugh: One small spark can start a mighty engine. Shall I demonstrate?",
    "Hugh: A wrong guess rewires the whole grid. Even the first switch moves!")

local surge = gym:npc(0)
surge:visibleWhen(require("vs_seeker").home(3))
actors.onTalk(surge, function()
    if not open() then status() return end
    if not state.beatSurge then
        Q.say("Lt. Surge: You cut the power to my Gym. Now let's see you stop my Raichu!")
        if not Trainer.fight(surge, "Lt. Surge", classes.surge, {
            voltorb(21), pikachu(18), {26, 24, 9, 85, 98, 45},
        }) then return end
        state.beatSurge = true
        Q.say("Lt. Surge: Quick on your feet, cool under fire. You earned this!")
    end
    local granted, received = registry.receiveBadge(region, THUNDER)
    if not granted then return Q.say("Lt. Surge: Give me a moment. Come back for your Badge.") end
    if received then
        Q.say("You received the Thunder Badge!")
        Q.say("Lt. Surge: That's your clearance to use Fly outside battle once you learn it.")
    end
    if not state.gotTM24 then
        if not Q.player:receiveItem(TM24) then
            Q.say("Lt. Surge: Free up some space in your Bag. I'll hold on to your TM.")
            return
        end
        state.gotTM24 = true
        Q.reward(TM24, "TM24", "Thunderbolt", items.keyItemJingle)
        Q.say("You received TM24, Thunderbolt!")
    end
    Q.say("Lt. Surge: Thunderbolt can paralyze its target. That's your chance to take the lead!")
end)

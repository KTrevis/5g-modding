local Patrol = require("mods.actors.patrol")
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
        Q.say("One light is still on. Look one bin east of the first switch.")
    else
        Q.say("Two locks keep the power on. Start at the very center of the fifteen bins.")
    end
end

-- The two technicians occupy the outer tiles of the narrow passage.
-- The marshal steps out of the middle once both switches have tripped.
actors.place {id = "verm-west", zone = ZONE, x = 5, z = 8, sprite = 67, dir = 1, talk = status}
actors.place {id = "verm-east", zone = ZONE, x = 7, z = 8, sprite = 155, dir = 1, talk = status}
local marshal = {id = "verm-marshal", zone = ZONE, sprite = 68, dir = 1, talk = status}
actors.onEnter(ZONE, function()
    marshal.x, marshal.z = 6, 8
    if open() then marshal.x, marshal.z = 9, 7 end
end)
actors.place(marshal)

local function clearPassage()
    local guard = Patrol.GetNPC("verm-marshal")
    if not guard then return end
    local camera = G.FocusCamera(6, 8, 18)
    if camera then
        for _ = 1, 90 do
            local view = G.GetCameraTarget()
            if not view or view.remaining == 0 then break end
            coroutine.yield()
        end
    end
    local M = Patrol.Move
    Q.walk(guard, {M.up(1), M.right(3)}, 180)
    local pos = guard:Inspect()
    if pos and pos.z == 8 then
        guard:Despawn()
    elseif pos then
        guard:Face(1)
    end
    Q.say("All clear! Take the center aisle to Lt. Surge.")
    if camera then G.FollowPlayer() end
end

local function inspectBin(x, z)
    if open() then
        Q.say("The panel is dark. Both locks are open.")
    elseif state.vermilionLocks == 1 then
        if x == 8 and z == 14 then
            state.vermilionLocks = 2
            G.PlaySound(1369) -- SEQ_SE_KAIDAN
            Q.say("Click! The second light goes out. The humming stops.")
            clearPassage()
        else
            state.vermilionLocks = 0
            G.PlaySound(1370) -- SEQ_SE_WALL_HIT
            Q.say("Buzz! Both lights come back on. Start again in the center.")
        end
    elseif x == 6 and z == 14 then
        state.vermilionLocks = 1
        G.PlaySound(1365) -- SEQ_SE_OPEN2
        Q.say("Click! The first light goes out. An arrow points one bin to the east.")
    else
        Q.say("A wire runs from here to the bin in the very center.")
    end
end

for z = 12, 16, 2 do
    for x = 2, 10, 2 do
        gym:onInteract(x, z, function() inspectBin(x, z) end)
    end
end

actors.place {id = "verm-guide", zone = ZONE, x = 9, z = 20, sprite = 135, dir = 2,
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
    "Finn: The first switch sits where the middle row and the middle column meet.")
trainer("beatVermilionMusician", 5, 15, 2, 2, 205, "Kit", 30,
    {voltorb(20), {81, 20, 42, 84, 48, 49}, voltorb(20)},
    "Kit: My amp just blew a fuse. Want to hear the acoustic version?",
    "Kit: Hear that hum? Each lock you open cuts out one note.")
trainer("beatVermilionGentleman", 11, 11, 2, 3, 44, "Hugh", 76, {pikachu(23)},
    "Hugh: One small spark can start a mighty engine. Shall I demonstrate?",
    "Hugh: East is to your right when you face the Leader.")

local surge = gym:npc(0)
actors.onTalk(surge, function()
    if not open() then status() return end
    if not state.beatSurge then
        Q.say("Lt. Surge: You cut the power to my Gym. Now let's see you stop my Raichu!")
        if not Trainer.fight(surge, "Lt. Surge", 20, {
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

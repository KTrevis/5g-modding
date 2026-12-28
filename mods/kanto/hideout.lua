local World = require("mods.world-kit.world")
local classes = require("classes")
local Patrol = require("mods.actors.patrol")
local Trainer = require("trainer")
local rocket = require("rocket")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local state, actors = Q.data, require("actors")
local M = Patrol.Move
local items = require("items")
local casino, b1, b2, b3, b4 = 584, 586, 587, 588, 589

-- Guard the lift approaches. The panel checks the key again inside the cabin.
local function shutter(zone, x, z, closed, hint)
    local function refresh() return World.block(x, z, closed()) end
    actors.onEnter(zone, refresh)
    Q.map(zone):onInteract(x, z, function() Q.say(hint) end, closed)
    return refresh
end
-- Native transitions take priority over collision on the warp tile itself.
-- Close the approach instead. The casino stair also has a walkable back row.
local function hidden() return not state.hideoutOpen end
local notice = "A wire runs under the floor to the poster on the back wall."
local stairs = shutter(casino, 17, 5, hidden, notice)
local backRow = shutter(casino, 17, 4, hidden, notice)
-- Kenon's draw_z shifts this stair 3/8 tile toward the back wall.
-- Only move its model. The warp stays behind the two blocked tiles.
local stairX, stairZ = 19, 5.125
local function hideStairs()
    if hidden() then G.MoveProp(stairX, stairZ, 0, 64) end
end
actors.onEnter(casino, hideStairs)
local function needsKey() return not Q.player:hasItem(items.liftKey) end
local locked = "The lift needs a key. The mechanic took the stairs to B4."
local function lift(zone, x, z)
    shutter(zone, x-1, z, needsKey, locked)
    shutter(zone, x+1, z, needsKey, locked)
    shutter(zone, x, z+1, needsKey, locked)
end
lift(b1, 26, 28)
lift(b2, 28, 19)
local function sealed() return not (state.hideoutRocket11 and state.hideoutRocket12) end
local lockA = shutter(b4, 19, 13, sealed, "Two security lights. Each guard controls one.")
local lockB = shutter(b4, 20, 13, sealed, "Two security lights. Each guard controls one.")

local function pan(x, z, frames)
    if not G.FocusCamera(x, z, frames) then return false end
    for _ = 1, 90 do
        local target = G.GetCameraTarget()
        if not target or target.remaining == 0 then break end
        G.HoldDirections()
        coroutine.yield()
    end
    return true
end

Q.map(casino):onInteract(9, 3, function()
    if state.hideoutOpen then Q.say("The stairs to the east are open.") return end
    if not state.hideoutRocket1 then Q.say("A Rocket is watching the poster.") return end
    if Q.ask("There's a switch behind the poster. Press it?") ~= 1 then return end
    local player = Q.player:position()
    G.PlaySound(1365) -- SEQ_SE_OPEN2
    local camera = player and pan(16, 6, 26)
    G.PlaySound(1369) -- SEQ_SE_KAIDAN
    -- Slide the steps out from the wall before unlocking the approach.
    local x, z = 0, 64
    for step = 0, 16 do
        local nextZ = stairZ - (1 - step / 16)^2
        if not G.MoveProp(x, z, stairX, nextZ) then
            G.MoveProp(x, z, stairX, stairZ)
            break
        end
        x, z = stairX, nextZ
        G.HoldDirections()
        coroutine.yield()
    end
    state.hideoutOpen = true
    stairs()
    backRow()
    Q.say("A hidden staircase appeared behind the slot machines!")
    if camera then
        pan(player.x, player.z, 20)
        G.FollowPlayer()
    end
end)

-- Replace a departing actor on its own tile. The drop is a separate interaction.
local function drop(flag, visible, x, z, item, name)
    local function put()
        if not state[visible] or state[flag] then return end
        local ball = Patrol.GetNPC(flag) or Patrol.SpawnNPC {id = flag, zone = b4, sprite = 110, dir = 1, x = x, z = z}
        if not ball then return false end
        local info = ball:Inspect()
        if not info then return false end
        Q.map(b4):npc(info.object):onTalk(function()
            if not Q.player:hasItem(item) and not Q.player:receiveItem(item) then
                Q.say("Your Bag is full. The item is still here.")
                return
            end
            state[flag] = true
            ball:Despawn()
            Q.say("You picked up the " .. name .. "!")
            Q.reward(item, name, "Key Items", items.keyItemJingle)
        end, function() return ball:IsValid() and not state[flag] end)
        return true
    end
    actors.onEnter(b4, put)
    return put
end
local key = drop("gotLiftKey", "liftKeyDropped", 12, 8, items.liftKey, "Lift Key")
local scope = drop("gotSilphScope", "beatHideoutBoss", 21, 11, items.silphScope, "Silph Scope")

local function trainer(n, zone, x, z, dir, distance, party, before, after)
    local grunt = n % 2 == 0 and rocket.female or rocket.male
    local flag = n == 13 and "beatHideoutBoss" or "hideoutRocket" .. n
    local map = Q.map(zone)
    local function present()
        if n == 10 then return not state.liftKeyDropped end
        return n ~= 1 and n ~= 13 or not state[flag]
    end
    local function challenge(actor)
        if state[flag] then
            if n == 10 then
                Q.say("Wait. Where's my lift key? I must have dropped it!")
                local a, p = actor:Inspect(), Q.player:position()
                local path = p.x == 13 and p.z == a.z and {M.down(18 - a.z)}
                    or {M.right(1), M.down(18 - a.z)}
                if actors.leave(actor, path) then state.liftKeyDropped = true key() end
            else Q.say(after) end
            return
        end
        if n == 13 and (needsKey() or sealed()) then Q.say("You need both guards' clearance.") return end
        local info = actor:Inspect()
        if not info then return end
        Q.say(before)
        local profile = n ~= 13 and {id = flag} or nil
        if not Trainer.fight(map:npc(info.object), n == 13 and "Giovanni" or "Grunt",
            n == 13 and classes.giovanni or grunt[2], party, profile) then return end
        -- Battles rebuild the field props without firing a zone entry.
        if n == 1 then
            hideStairs()
            stairs()
            backRow()
        end
        state[flag] = true
        Q.say(after)
        if n == 1 then
            local p = Q.player:position()
            local path = p.x == 10 and p.z == 4 and {M.down(1), M.right(4), M.down(9)}
                or {M.right(4), M.down(10)}
            actors.leave(actor, path)
        elseif n == 13 then
            local p = Q.player:position()
            local path = p.x == 20 and p.z == 11 and {M.down(1), M.left(2), M.down(8)}
                or {M.left(2), M.down(9)}
            actors.leave(actor, path)
            scope()
        elseif (n == 11 or n == 12) and not sealed() then
            lockA()
            lockB()
            Q.say("Both lights go out. The office is open!")
        end
    end
    actors.place {zone = zone, id = flag, sprite = n == 13 and 12556 or grunt[1],
        x = x, z = z, dir = dir, talk = challenge, when = present}
    Trainer.watch(map, flag, x, z, dir, distance, challenge, function() return not present() end, false, grunt[1])
end

trainer(1,casino,9,4,1,0,{{20,20,50,39,98,158,184}, {41,20,39,141,310,48,44}},
    "Back off! That poster is worth more than this whole casino.", "You win. Leave that poster alone!")
trainer(2,b1,15,9,3,3,{{96,21,15,50,93,29,139}, {66,21,62,43,116,2,69}},
    "You followed the wire down here?", "The lift is down the east hall.")
trainer(3,b1,6,16,3,2,{{20,21,50,39,98,158,184}, {20,21,50,39,98,158,184}},
    "Two sets of teeth, one intruder!", "No more chewing through the cables.")
trainer(4,b1,16,17,0,3,{{88,20,1,107,124,50,106}, {109,20,26,123,33,139}, {109,20,26,123,33,139}},
    "Nobody comes near our stock!", "That smell stays on your clothes.")
trainer(5,b1,24,28,2,2,{{19,19,50,33,39,98,158}, {20,19,50,33,39,98,158}, {20,19,50,33,39,98,158}, {19,19,50,33,39,98,158}},
    "Show me your pass!", "The lift key works on every floor.")
trainer(6,b1,15,28,2,2,{{88,22,1,107,124,50,106}, {109,22,26,124,123,33,139}},
    "How did you get behind the storage room?", "Those stairs take you back to the belts.")
trainer(7,b2,21,8,3,3,{{41,17,39,44,310,48,141}, {109,17,26,123,33,139}, {88,17,1,124,50,106,1}, {41,17,39,44,310,48,141}, {20,17,50,158,98,39,33}},
    "Five scouts have you surrounded!", "The gold squares stop the belts.")
trainer(8,b3,18,10,3,3,{{19,20,50,39,98,158,116}, {20,20,50,39,98,158,184}, {96,20,15,95,50,93,29}},
    "This is a restricted work area.", "Take the passage west to reach the belts.")
trainer(9,b3,15,24,3,2,{{66,21,62,43,116,2,69}, {66,21,62,43,116,2,69}},
    "We haul all the machines down here.", "The mechanic is down one more floor.")
trainer(10,b4,12,8,1,3,{{109,21,26,33,123,120,124}, {41,21,39,310,48,44,17}},
    "You want the key? Then face my team!", "I had it a moment ago. Let me check my pockets.")
trainer(11,b4,18,16,3,2,{{27,23,8,111,28,40,163}, {23,23,22,43,40,44,137}, {28,23,8,10,111,28,40}},
    "My switch keeps the office sealed.", "My half of the lock is off.")
trainer(12,b4,21,15,2,2,{{23,23,22,43,40,44,137}, {27,23,8,111,28,40,163}, {24,23,22,43,40,44,137}},
    "Nobody gets a meeting without my say!", "I've released my switch.")
trainer(13,b4,21,11,1,0,{{95,25,69,20,88,106,99}, {111,24,31,39,23,31,184}, {115,29,48,44,39,252,5}},
    "Giovanni: I built this place to keep our research private. Let's see what you can do.",
    "Giovanni: Take the Scope. You may find it useful in Lavender Town.")

-- Rows mirror the floor panels of the two Kenon plans, starting at column 1.
-- Only arrows start a ride. A gold square ("o") always returns control.
local function belts(zone, firstRow, rows)
    local directions = {["^"] = {0,-1}, v = {0,1}, ["<"] = {-1,0}, [">"] = {1,0}}
    local function panel(x, z)
        local row = rows[z - firstRow + 1]
        if row and x >= 1 and x <= #row then return row:sub(x, x) end
    end
    Q.map(zone):onStep(function(e)
        if not directions[panel(e.x, e.z)] then return end
        Q.run("rocket-belt", function()
            local x, z = e.x, e.z
            local dir = directions[panel(x, z)]
            while dir do
                repeat
                    x, z = x + dir[1], z + dir[2]
                until panel(x, z) ~= "."
                if not panel(x, z) or not Q.player:spinTo(x, z) then return end
                dir = directions[panel(x, z)]
            end
        end)
    end)
end
belts(b2, 6, {
    "o.<...<.<.<.....",
    "........^..v...<",
    "..>...o...^....<",
    "......^....>o...",
    "..........^...o.",
    "...>...v.v....^.",
    "..>...^.^...o...",
    "..^....o.>.>.v^.",
    "........>.>.^...",
    ".........v.<.o^.",
    "o.<...<.^..<....",
    "....o....o......",
    "................",
    "....^..v...<....",
    "......^....<....",
    "....^..o........",
    "........>...o...",
})
belts(b3, 11, {
    "...o.<.>.o..",
    "..........v.",
    "...>...o.^..",
    "............",
    ".......>...o",
    "......>.>.o^",
    ".....>.^....",
    "....>...v...",
    "...>...^....",
    ".....^......",
    "............",
    "........o...",
})

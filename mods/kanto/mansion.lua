local placeTrainer = require("trainer")
local Q, G = Mod.Quest(), Mod.Game
local state, actors = Q.data, require("actors")
local items = require("items")
local hall, library, attic, lab = 735, 736, 737, 738

actors.onEnter(726, function()
    state.mansionSwitch, state.mansionLatch = false, false
end)

local fx = require("scene_fx")
local gates = {}
-- Kenon's steel door pivots at its right edge. Sideways doors use both
-- faces and a crossbar that is visible when viewed edge-on.
local function shutter(zone, x, z, sideways, closed, inspect)
    local dx, dz = sideways and 0 or 1.25, sideways and 1.25 or 0
    local panels = sideways and {{x+.5, z+1.0625}, {x+.625, z-.0625}, {x+1.0625, z+.5}}
                            or {{x+1.0625, z+.5}}
    local gate = {x=x, z=z, closed=closed}
    -- The crossbar is wider than the wall. Park it beyond the room once
    -- retracted, keeping the original column unique for each shutter.
    local function offset(index, fraction)
        return index == 3 and fraction == 1 and 32 or dz*fraction
    end
    function gate.move(from, to)
        for i, p in ipairs(panels) do
            G.MoveProp(p[1]+dx*from, p[2]+offset(i, from), p[1]+dx*to, p[2]+offset(i, to))
        end
    end
    function gate.block()
        return G.SetTileBlocked(x, z, closed())
    end
    actors.onEnter(zone, function()
        if not gate.block() then return false end
        if not closed() then gate.move(0, 1) end
    end)
    Q.map(zone):onInteract(x, z, inspect, closed)
    return gate
end

local function gate(zone, x, z, openOn, sideways)
    gates[zone] = gates[zone] or {}
    table.insert(gates[zone], shutter(zone, x, z, sideways,
        function() return (state.mansionSwitch == true) ~= openOn end,
        function() Q.say("A steel shutter. The crest matches the statues.") end))
end
gate(hall, 13, 18, true)
gate(library, 15, 14, false, true)
gate(library, 15, 23, true, true)
gate(attic, 11, 18, true)
gate(lab, 12, 17, false)
gate(lab, 18, 22, true, true)

local function slide(doors)
    local frames = 30
    G.PlaySound(1369) -- Mechanical rattle
    for i = 1, frames do
        G.HoldDirections()
        for _, door in ipairs(doors) do
            local from, to = (i-1)/frames, i/frames
            if door.closed() then from, to = 1-from, 1-to end
            door.move(from, to)
        end
        coroutine.yield()
    end
    for _, door in ipairs(doors) do door.block() end
    G.PlaySound(1370) -- Stop at the end of the track
end

local function pause(frames)
    for _ = 1, frames do
        G.HoldDirections()
        coroutine.yield()
    end
end

local function statue(zone, x, z)
    local nearest, best = nil, math.huge
    for _, door in ipairs(gates[zone]) do
        local distance = (door.x-x)^2 + (door.z-z)^2
        if distance < best then nearest, best = door, distance end
    end
    Q.map(zone):onInteract(x, z, function()
        if Q.ask("One stone eye sinks under your thumb. Press it?") ~= 1 then return end
        local player = Q.player:position()
        local focused = player and G.FocusCamera(x, z, 12)
        G.PlaySound(1365)
        local on = not state.mansionSwitch
        fx.run(52, function(t, rect)
            G.HoldDirections()
            if not focused or t < 16 then return end
            local glow = math.min(1, (t-15)/12, (53-t)/12)
            local color = on and 0xff241a or 0x7ad4ee
            rect(-256, 0, 896, 216, 0x140e26, 78*glow)
            for _, dx in ipairs({-3,3}) do
                local cx, cy = 192+dx, 91
                rect(cx-5,cy-4,10,8,color,48*glow)
                rect(cx-3,cy-2,6,4,color,145*glow)
                rect(cx-1,cy-1,2,2,0xfffcde,255*glow)
            end
        end)
        if focused then G.FocusCamera(nearest.x, nearest.z, 22) pause(32) end
        state.mansionSwitch = on
        slide(gates[zone])
        if focused then
            pause(12)
            G.FocusCamera(player.x, player.z, 22)
            pause(32)
            G.FollowPlayer()
        end
        Q.say(on and "The shutters clatter into place." or "The shutters slide back.")
    end)
end
statue(hall, 11, 20)
statue(hall, 11, 16)
statue(library, 12, 12)
statue(library, 18, 12)
statue(attic, 9, 16)
statue(attic, 13, 20)
statue(lab, 10, 15)
statue(lab, 15, 20)
statue(lab, 21, 20)

-- The service corridor can only be opened from the landing.
local bolt
bolt = shutter(hall, 20, 24, true, function() return not state.mansionLatch end,
    function()
        if Q.player:position().x ~= 21 then Q.say("The bolt is on the other side.") return end
        state.mansionLatch = true
        slide({bolt})
        Q.say("You draw the bolt. The front hall is just ahead.")
    end)

Q.map(attic):onStep(function(e)
    if Q.active() or e.z ~= 23 then return end
    local deep = e.x >= 9 and e.x <= 12
    if not deep and e.x ~= 19 and e.x ~= 20 then return end
    Q.run("mansionFall", function()
        if Q.ask(deep and "You can see the ground floor through this gap. Jump down?"
            or "A bookcase pokes through the floor below. Jump down?") ~= 1 then return end
        if deep then G.Warp(hall, 23, 19, 1) else G.Warp(library, 21, 24, 1) end
    end)
end)

local function journal(zone, x, z, text)
    for dx = -1, 1 do Q.map(zone):onInteract(x + dx, z, function() Q.say(text) end) end
end
journal(library, 12, 9, "Diary, July 5. Guyana, South America. A new Pokémon has been discovered deep in the jungle.")
journal(library, 8, 23, "Diary, July 10. We named the newly discovered Pokémon Mew.")
journal(attic, 12, 10, "Diary, February 6. Mew gave birth today. We named its offspring Mewtwo.")
journal(lab, 14, 25, "Diary, September 1. Mewtwo is too powerful. All our efforts to control its violent impulses have failed...")

local groundItem = require("pickup")
local function pickup(index, zone, x, z, item, label, hidden)
    local flag = index == 0 and "gotSecretKey" or "mansionItem" .. index
    groundItem(zone, flag, x, z, item, label, {
        hidden = hidden, key = index == 0 and {title = "Secret Key", location = "Pokémon Mansion"},
        full = "Your Bag is full. You can come back for this.",
    })
end
pickup(1, hall, 7, 10, 78, "an Escape Rope")
pickup(2, hall, 24, 22, 48, "a Carbos")
pickup(3, library, 24, 16, 49, "a Calcium")
pickup(4, attic, 7, 24, 24, "a Max Potion")
pickup(5, attic, 24, 10, 47, "an Iron")
pickup(6, lab, 23, 10, 50, "a Rare Candy")
pickup(7, lab, 6, 25, 23, "a Full Restore")
pickup(8, lab, 16, 27, 341, "TM14 Blizzard")
pickup(9, lab, 22, 26, 349, "TM22 SolarBeam")
pickup(10, hall, 6, 24, 81, "a Moon Stone", true)
pickup(11, attic, 6, 14, 29, "a Max Revive", true)
pickup(12, lab, 6, 12, 50, "a Rare Candy", true)
pickup(0, lab, 23, 21, items.secretKey, "the Secret Key")

local scientist, burglar = {73, 52}, {61, 57}
local function trainer(index, zone, x, z, role, name, party, before, after)
    placeTrainer {zone = zone, id = "mansionTrainer" .. index,
        x = x, z = z, dir = 1, range = 2, sprite = role[1],
        name = name, class = role[2], party = party,
        before = before, after = after}
end
trainer(1, hall, 15, 13, scientist, "Ames", {{101,29,43,49,33,103},{110,29,26,124,33,108}},
    "Hold still! I'm measuring the charge in the walls.", "All the statues share one circuit.")
trainer(2, library, 8, 14, burglar, "Kit", {{4,34,66,52,10,43},{5,34,66,53,163,43}},
    "I found these books first!", "The shelves are full of field notes. No treasure here.")
trainer(3, attic, 8, 11, burglar, "Rook", {{38,38,18,53,98,109}},
    "Keep your voice down! The floor is paper thin.", "The wide gap goes all the way down to the service stairs.")
trainer(4, attic, 21, 14, scientist, "Ives", {{81,33,42,84,49,48},{82,33,42,209,49,48},{100,33,43,49,33,103}},
    "Did you trip the alarm?", "The narrow gap drops you back in the library.")
trainer(5, lab, 12, 22, burglar, "Ashby", {{58,34,22,44,52,46},{77,34,50,52,23,39}},
    "Hands off my haul!", "Try the statue between the two shutters.")
trainer(6, lab, 21, 12, scientist, "Lin", {{81,34,42,84,49,48},{101,34,43,209,49,103}},
    "Who let you into the specimen room?", "We kept the Gym key in the southeast vault.")

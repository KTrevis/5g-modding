local Q, G = Mod.Quest(), Mod.Game
local state, actors = Q.data, require("actors")
local items, fight = require("items"), require("pewter_npcs")
local hall, library, attic, lab = 735, 736, 737, 738

actors.onEnter(726, function()
    state.mansionSwitch, state.mansionLatch = false, false
end)

local gates = {}
local function gate(zone, x, z, openOn)
    local refresh = actors.place {zone = zone, id = "mansionGate" .. zone .. "-" .. x .. "-" .. z,
        x = x, z = z, sprite = 181, dir = 1,
        when = function() return (state.mansionSwitch == true) ~= openOn end,
        talk = function() Q.say("A steel shutter. The crest matches the statues.") end}
    gates[zone] = gates[zone] or {}
    table.insert(gates[zone], refresh)
end
gate(hall, 13, 18, true)
gate(library, 15, 14, false)
gate(library, 15, 23, true)
gate(attic, 11, 18, true)
gate(lab, 12, 17, false)
gate(lab, 18, 22, true)

local function statue(zone, x, z)
    Q.map(zone):onInteract(x, z, function()
        if Q.ask("One stone eye sinks under your thumb. Press it?") ~= 1 then return end
        state.mansionSwitch = not state.mansionSwitch
        for _, refresh in ipairs(gates[zone]) do refresh() end
        Q.say(state.mansionSwitch and "The eyes glow red. Shutters rattle through the house."
            or "The light fades. The shutters slide back.")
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
actors.place {zone = hall, id = "mansionBolt", x = 20, z = 24, sprite = 181, dir = 1,
    when = function() return not state.mansionLatch end,
    talk = function(actor)
        if Q.player:position().x ~= 21 then Q.say("The bolt is on the other side.") return end
        state.mansionLatch = true
        actor:Despawn()
        Q.say("You draw the bolt. The front hall is just ahead.")
    end}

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
journal(library, 12, 9, "July 5, Guyana. Something pink followed our canoe all morning. It left tiny tracks on my field notes.")
journal(library, 8, 23, "July 10. We named it Mew. It learned to undo the latch by watching me just once.")
journal(attic, 12, 10, "February 6. Mew gave birth today. We called the newborn Mewtwo. Every watch in the room stopped at the same instant.")
journal(lab, 14, 25, "September 1. Mewtwo bent the bars without touching them. I dropped the Gym key in the east wing. We have to leave.")

local function pickup(index, zone, x, z, item, label, hidden)
    local flag = index == 0 and "gotSecretKey" or "mansionItem" .. index
    local function available() return not state[flag] end
    local function take(actor)
        if not available() then return end
        if not (index == 0 and Q.player:hasItem(item)) and not Q.player:receiveItem(item) then
            Q.say("Your Bag is full. You can come back for this.")
            return
        end
        state[flag] = true
        if actor then actor:Despawn() end
        Q.say("You found " .. label .. "!")
        if index == 0 then Q.reward(item, "Secret Key", "Pokémon Mansion", items.keyItemJingle) end
    end
    if hidden then
        Q.map(zone):onInteract(x, z, function() take() end, available)
    else
        actors.place {zone = zone, id = flag, sprite = 110, dir = 1, x = x, z = z,
            when = available, talk = take}
    end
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
    local flag, map = "mansionTrainer" .. index, Q.map(zone)
    local function challenge(actor)
        if not state[flag] then
            local info = actor:Inspect()
            if not info then return end
            Q.say(before)
            if not fight(map:npc(info.object), name, role[2], party) then return end
            state[flag] = true
        end
        Q.say(after)
    end
    actors.place {zone = zone, id = flag, sprite = role[1], dir = 1, x = x, z = z, talk = challenge}
    map:onStep(function(e)
        if Q.active() or state[flag] or e.x ~= x or e.z <= z or e.z > z + 2 then return end
        local actor = G.GetNPC(flag)
        if actor then Q.run(flag, function() challenge(actor) end) end
    end)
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

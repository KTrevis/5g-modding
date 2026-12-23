local Patrol = require("mods.actors.patrol")
local Trainer = require("trainer")
local rocket = require("rocket")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local state, player, M = Q.data, Q.player, Patrol.Move
local actors, items = require("actors"), require("items")
local bridge, cape, cottage = Q.map(468), Q.map(469), Q.map(470)

local moves = {
    [10] = {19, 33, 81}, [13] = {19, 40, 81}, [16] = {51, 16, 28, 98},
    [19] = {50, 33, 39, 98}, [21] = {51, 64, 45, 43}, [23] = {22, 35, 43, 40},
    [27] = {8, 10, 28, 40}, [29] = {38, 45, 33, 10}, [32] = {38, 43, 33, 30},
    [41] = {39, 141, 48, 44}, [43] = {34, 71, 77}, [56] = {72, 10, 67, 2},
    [66] = {62, 2, 67, 43}, [74] = {69, 33, 111}, [79] = {12, 93, 50, 29},
    [95] = {69, 33, 103, 88},
}
local function team(level, ...)
    local party = {}
    for i, species in ipairs({...}) do
        party[i] = {species, level, table.unpack(moves[species])}
    end
    return party
end

local function watches(e, x, z, dir, range)
    if dir == 0 then return e.x == x and e.z < z and e.z >= z - range end
    if dir == 1 then return e.x == x and e.z > z and e.z <= z + range end
    if dir == 2 then return e.z == z and e.x < x and e.x >= x - range end
    return e.z == z and e.x > x and e.x <= x + range
end

local function trainer(route, index, x, z, dir, range, sprite, class, name, party, before, after)
    local zone = route == 24 and 468 or 469
    Trainer.place {zone = zone, id = "beatRoute" .. route .. "Trainer" .. index,
        x = x, z = z, dir = dir, sight = range, sprite = sprite,
        name = name, class = class, party = party,
        before = before, after = after}
end

-- The bridge has three walkable columns, from x = 167 to 169.
trainer(24, 1, 169, 54, 2, 2, 11, 2, "Bug Catcher", team(14, 10, 13),
    "Welcome to Nugget Bridge! I'm the first of five. Ready?", "Four more to go! Try to save some energy.")
trainer(24, 2, 167, 51, 3, 2, 15, 3, "Ali", team(14, 16, 29),
    "I'm number two. Let's see how you handle a flying start!", "You got past my Pidgey in a flash!")
trainer(24, 3, 169, 48, 2, 2, 11, 2, "Timmy", team(14, 19, 23, 41),
    "Third in line, with three Pokémon. See a pattern?", "I should have asked for the fifth spot!")
trainer(24, 4, 167, 45, 3, 2, 15, 3, "Reli", team(16, 16, 29),
    "I'm fourth! My team trains with Ali's every morning.", "Only one trainer stands between you and the prize now.")
trainer(24, 5, 169, 42, 2, 2, 30, 50, "Ethan", team(18, 56),
    "Last match! My Mankey has been itching for a fight.", "You beat all five of us! Go claim your prize.")
trainer(24, 6, 162, 44, 0, 4, 30, 50, "Shane", team(14, 19, 23),
    "I came here to train where the crowd can't see me.", "Someday I'll be up there on the bridge.")

local function recruit(actor, onBridge)
    if state.gotNugget then
        Q.say("Team Rocket could use a trainer like you.")
        return
    end
    local info = actor:Inspect()
    if not info then return end
    Q.say("You made it across! Here's the prize we promised.")
    if not player:receiveItem(items.nugget) then
        Q.say("Your Bag is full. Make room and come back for your Nugget.")
        if onBridge then player:walkTo(player:position().x, 39) end
        return
    end
    state.gotNugget = true
    Q.reward(items.nugget, "Nugget", "Nugget Bridge")
    Q.say("How about a job with Team Rocket? No? Then let's see how you do against me!")
    if Trainer.fight(bridge:npc(info.object), "Grunt", rocket.male[2], team(15, 23, 41), {id = "bridge-rocket"}) then
        state.beatBridgeRocket = true
        Q.say("You could run your own crew with a team like that!")
    end
end

-- The recruiter keeps his civilian disguise on the bridge.
actors.place {id = "bridge-rocket", zone = 468, sprite = 61, x = 169, z = 38, dir = 2,
    when = function() return state.billStage ~= "returned" end, talk = recruit}
bridge:onStep(function(e)
    if state.gotNugget or not watches(e, 169, 38, 2, 2) then return end
    local actor = Patrol.GetNPC("bridge-rocket")
    if actor then Q.run("bridge-prize", function() recruit(actor, true) end) end
end)

-- The routes meet at x = 192. Sight lines stop at the bushes.
trainer(25, 1, 199, 25, 1, 2, 11, 2, "Joey", team(15, 19, 21),
    "My dad took me up Mt. Moon. We trained the whole way!", "I still need to practice with Spearow.")
trainer(25, 2, 203, 27, 0, 2, 11, 2, "Dan", team(17, 79),
    "My Slowpoke takes a while to warm up.", "I think it's only just noticed you!")
trainer(25, 3, 209, 27, 1, 3, 30, 50, "Flint", team(14, 19, 23),
    "This stretch of the cape is my training ground!", "There's a shortcut through the bushes if you can use Cut.")
trainer(25, 4, 203, 31, 3, 2, 15, 3, "Kelsey", team(15, 32, 29),
    "My two Nidoran do everything together.", "Even their naps start at the same time!")
trainer(25, 5, 217, 27, 2, 4, 11, 2, "Chad", team(14, 23, 27),
    "I had a feeling someone would come this way.", "I didn't see that loss coming, though.")
trainer(25, 6, 223, 28, 1, 3, 15, 3, "Haley", team(13, 43, 16, 43),
    "Have you met Bill? He knows all about rare Pokémon.", "His cottage is just up ahead.")
trainer(25, 7, 192, 27, 3, 3, 64, 74, "Franklin", team(15, 66, 74),
    "A long hike calls for a short battle!", "I'm taking a breather here.")
trainer(25, 8, 208, 32, 0, 3, 64, 74, "Nob", team(13, 74, 74, 66, 74),
    "Guess how many Geodude I brought down from the mountain!", "Three! The fourth rock was just a rock.")
trainer(25, 9, 198, 30, 3, 2, 64, 74, "Wayne", team(17, 95),
    "My Onix can find its way through any maze.", "Good thing it knows the way home!")

local groundItem = require("pickup")
local function machine(zone, flag, x, z, item, number, move)
    groundItem(zone, flag, x, z, item, number, {
        full = "There's no room in your Bag.",
        found = function() Q.reward(item, number, move, items.keyItemJingle) end,
    })
end
machine(468, "gotTM45", 168, 27, items.tm45, "TM45", "Thunder Wave")
machine(469, "gotTM19", 207, 25, items.tm19, "TM19", "Seismic Toss")
cape:onInteract(229, 27, function() Q.say("Sea Cottage — Bill's Pokémon Research Lab") end)

-- Bill enters the right pod. The left one opens behind the PC desk.
local function askForHelp(actor)
    Q.say("Bill: Wait! I'm Bill. A test went wrong and now I'm sharing a body with a Pokémon!")
    if Q.ask("Will you help me get out of here?") ~= 1 then
        Q.say("Bill: Please! I can't even reach the keyboard with these paws.")
    end
    Q.say("Bill: I'll get into the right pod. Go to the blue computer on the table and start the Cell Separator.")
    local pos = player:position()
    if not pos then return end
    local steps = {M.up(2)}
    if pos.x == 12 and pos.z == 7 then steps = {M.right(1), M.up(2), M.left(1)} end
    if not Q.walk(actor, steps) then
        Q.say("Bill: Give me some room to reach the pod, then try again.")
        return
    end
    actor:Face(0)
    if actor:Despawn() then
        G.PlaySound(1366)
        state.billStage = "machine"
    end
end

local function ticket()
    if state.billStage == "returned" then
        Q.say("Bill: I've left my collection open on the computer. Take a look!")
        return
    end
    if not state.gotSSTicket then
        Q.say("Bill: Two arms, two legs... I'm back! Here, I'd like you to have my ticket.")
        if not player:receiveItem(items.ssTicket) then
            Q.say("Bill: Make a little space in your Bag. I'll hold on to the ticket for you.")
            return
        end
        state.gotSSTicket = true
        Q.reward(items.ssTicket, "S.S. Ticket", "Key Items", items.keyItemJingle)
    end
    Q.say("Bill: The S.S. Anne is docked in Vermilion City. Show them your ticket to get aboard!")
end

local function placeBill(x, z, transformed)
    local bill = Patrol.GetNPC("bill")
    if not bill then
        bill = Patrol.SpawnNPC {id = "bill", zone = 470, sprite = transformed and 4132 or 118,
            x = x, z = z, dir = 1}
    end
    if not bill then return nil end
    local info = bill:Inspect()
    if not info then return nil end
    actors.onTalk(cottage:npc(info.object), function()
        if transformed then askForHelp(bill) else ticket() end
    end, function() return bill:IsValid() end, bill)
    return bill
end

actors.onEnter(470, function()
    if state.billStage == "machine" then return end
    local x = state.billStage == "human" and 9 or 12
    return placeBill(x, 8, not state.billStage) ~= nil
end)
cape:onEnter(function()
    if state.gotSSTicket then state.billStage = "returned"
    elseif state.billStage == "machine" then state.billStage = nil end
end)

local function collection()
    local labels = {"Eevee", "Flareon", "Jolteon", "Vaporeon", "Exit"}
    local notes = {
        "Eevee can evolve in several different ways. A stone can change its future.",
        "Flareon stores heat in its thick fur. It fluffs up to cool down.",
        "Jolteon's fur stands on end when it builds up an electric charge.",
        "Vaporeon's fins help it swim. In clear water it almost disappears.",
    }
    while true do
        local index = Q.choose("Bill's collection", labels)
        if not notes[index] then return end
        Q.dexPage(({133, 136, 135, 134})[index])
        Q.say(notes[index])
    end
end

-- Center the cottage's overhead pipe before lighting it from right to left.
local fx = require("scene_fx")
local function separate()
    local focused = G.FocusCamera(9, 7, 24)
    G.PlaySound(1372) -- PC login
    local bill
    local function release()
        bill = placeBill(5, 6, false)
        if bill then G.PlaySound(1365) end
    end
    if not fx.run(154, function(t, rect)
        G.HoldDirections()
        if t == 31 then G.PlaySound(1709) end -- Teleport out
        if t == 96 then G.PlaySound(1721) end -- Teleport in
        if t == 114 then release() end
        if t == 130 and focused then G.FocusCamera(6, 8, 24) end
        if not focused or t < 30 or t >= 130 then return end

        local power = math.min(1, (t-30)/20, (130-t)/16)
        rect(-256, 0, 896, 216, 0x091238, 105*power)
        -- The two cylinders share a horizontal duct at screen height 42.
        for i = 0, 2 do
            local u = t-34-6*i
            if u >= 0 and u < 29 then
                fx.ring(rect, 249, 65-u*.84, 13-u*.24, .33, 0xffc7ea, 240*power)
            end
            if u >= 61 and u < 88 then
                fx.ring(rect, 114, 43+(u-61)*.93, 7+(u-61)*.31, .33, 0x95ffff, 250*power)
            end
        end
        for i = 0, 25 do
            local progress = (t-57-i*.7)/37
            if progress >= 0 and progress <= 1 then
                local x = 227-91*progress
                rect(x-1, 38, 3, 10, 0x89efff, 85-i*3)
                rect(x-1, 41, 3, 4, 0xbaffff, 245-i*9)
                if i%7 == 0 then fx.star(rect, x, 42, 4, 0xffffff, 255-i*9) end
            end
        end
        if t >= 106 then
            local radius = 4+(t-106)*1.25
            for i = 1, 12 do
                local a = i*math.pi/6
                fx.star(rect, 114+radius*math.cos(a), 68+radius*math.sin(a), 2, 0xfeffbc, 245*power)
            end
            rect(-256, 0, 896, 216, 0xe7ffff, 230-30*math.abs(t-122))
        end
    end) then release() end
    if focused then G.FollowPlayer() end
    return bill
end

cottage:onInteract(6, 7, function()
    if state.billStage == "returned" then collection() return end
    if state.billStage == "human" then
        if state.gotSSTicket then Q.say("Separation complete. Bill has signed off.")
        else Q.say("Separation complete. Bill is waiting to thank you!") end
        return
    end
    if state.billStage ~= "machine" then
        Q.say("Cell Separator — Waiting for a subject in the right pod.")
        return
    end
    Q.say("Cell Separator started. Transferring Bill to the left pod...")
    local bill = separate()
    if not bill then
        Q.say("The left pod is blocked. Try the computer again.")
        return
    end
    state.billStage = "human"
    Q.walk(bill, {M.right(3), M.down(2), M.right(1)})
    bill:Face(2)
end, function() return G.GetPlayerFacing() == 0 end)

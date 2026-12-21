local rocket = require("rocket")
local Q, G = Mod.Quest(), Mod.Game
local state, player, M = Q.data, Q.player, G.Move
local actors, fight, items = require("actors"), require("pewter_npcs"), require("items")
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
    local flag = "beatRoute" .. route .. "Trainer" .. index
    local zone = route == 24 and 468 or 469
    local map = Q.map(zone)
    local function challenge(actor)
        if state[flag] then Q.say(after) return end
        local info = actor:Inspect()
        if not info then return end
        Q.say(before)
        if fight(map:npc(info.object), name, class, party) then
            state[flag] = true
            Q.say(after)
        end
    end
    actors.place {id = flag, zone = zone, sprite = sprite, x = x, z = z, dir = dir, talk = challenge}
    map:onStep(function(e)
        if state[flag] or not watches(e, x, z, dir, range) then return end
        local actor = G.GetNPC(flag)
        if actor then Q.run(flag, function() challenge(actor) end) end
    end)
end

-- Le pont a trois colonnes praticables, de x = 167 à 169.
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
    if fight(bridge:npc(info.object), "Grunt", rocket.male[2], team(15, 23, 41)) then
        state.beatBridgeRocket = true
        Q.say("You could run your own crew with a team like that!")
    end
end

-- The recruiter keeps his civilian disguise on the bridge.
actors.place {id = "bridge-rocket", zone = 468, sprite = 61, x = 169, z = 38, dir = 2,
    when = function() return state.billStage ~= "returned" end, talk = recruit}
bridge:onStep(function(e)
    if state.gotNugget or not watches(e, 169, 38, 2, 2) then return end
    local actor = G.GetNPC("bridge-rocket")
    if actor then Q.run("bridge-prize", function() recruit(actor, true) end) end
end)

-- La matrice coupe les routes à x = 192. Les portées s'arrêtent aux buissons.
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

local function machine(zone, flag, x, z, item, number, move)
    actors.place {id = flag, zone = zone, sprite = 110, x = x, z = z,
        when = function() return not state[flag] end,
        talk = function(actor)
            if not player:receiveItem(item) then Q.say("There's no room in your Bag.") return end
            state[flag] = true
            actor:Despawn()
            Q.reward(item, number, move, items.keyItemJingle)
        end}
end
machine(468, "gotTM45", 168, 27, items.tm45, "TM45", "Thunder Wave")
machine(469, "gotTM19", 207, 25, items.tm19, "TM19", "Seismic Toss")
cape:onInteract(229, 27, function() Q.say("Sea Cottage — Bill's Pokémon Research Lab") end)

-- La cabine droite reçoit Léo. La gauche s'ouvre derrière la table du PC.
local function walk(actor, steps)
    if not actor:Play(M.sequence(steps)) then return false end
    for _ = 1, 240 do
        local pos = actor:Inspect()
        if not pos then return false end
        if pos.state ~= "playing" then return pos.state == "done" end
        G.HoldDirections()
        coroutine.yield()
    end
    return false
end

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
    if not walk(actor, steps) then
        Q.say("Bill: Give me some room to reach the pod, then try again.")
        return
    end
    actor:Face(0)
    if actor:Despawn() then state.billStage = "machine" end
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
    local bill = G.GetNPC("bill")
    if not bill then
        bill = G.SpawnNPC {id = "bill", zone = 470, sprite = transformed and 4132 or 118,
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
        Q.say(notes[index])
    end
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
    local bill = placeBill(5, 6, false)
    if not bill then
        Q.say("The left pod is blocked. Try the computer again.")
        return
    end
    state.billStage = "human"
    walk(bill, {M.right(3), M.down(2), M.right(1)})
    bill:Face(2)
end, function() return G.GetPlayerFacing() == 0 end)

local Q, G = Mod.Quest(), Mod.Game
local state, player, M = Q.data, Q.player, G.Move
local actors, fight, items = require("actors"), require("pewter_npcs"), require("items")
local CITY, DOCK, LOBBY, UPPER, OFFICE = 545, 650, 651, 666, 673

-- Carmin starts at (96,256). The boarding officer stands in the left lane.
local function canEnterDock()
    return state.shipLeft or player:hasItem(items.ssTicket)
end

local function checkTicket()
    if state.shipLeft then
        Q.say("Officer: The S.S. Anne has sailed. The Sevii ferry is on the east pier.")
    elseif not player:hasItem(items.ssTicket) then
        Q.say("Officer: Passengers only. You'll need an S.S. Ticket to go down to the dock.")
    else
        Q.say("Officer: That's a first-class ticket! Keep it with you. The gangway is straight ahead.")
    end
end

actors.place {id = "boarding-officer", zone = CITY, x = 137, z = 298, dir = 0, sprite = 75,
    talk = checkTicket}
-- Check southbound traffic only. Ferry passengers must be able to leave
-- the port for the city even if they never obtained the S.S. Ticket.
Q.map(CITY):onStep(function(e)
    if e.z ~= 297 or e.x < 137 or e.x > 139 or G.GetPlayerFacing() ~= 1 then return end
    Q.run("ship-ticket", function()
        local officer = G.GetNPC("boarding-officer")
        if officer then officer:Face(e.x == 137 and 0 or 3) end
        checkTicket()
        if not canEnterDock() then
            player:walkTo(e.x, 296)
        elseif e.x == 137 then
            player:walkTo(138, 297)
        end
    end)
end)

local starters = {
    {5, 20, 66, 10, 52, 43},    -- Charmeleon
    {8, 20, 67, 33, 55, 44},    -- Wartortle
    {2, 20, 65, 33, 73, 22},    -- Ivysaur
}

local function challenge(actor)
    local pos, p = actor:Inspect(), player:position()
    if not pos or not p or state.beatShipRival then return end
    local name = state.rivalName or "Blue"
    local steps = {}
    if pos.x ~= p.x and pos.z < p.z then
        steps[1] = (pos.x > p.x and M.left or M.right)(math.abs(p.x - pos.x))
    end
    if pos.z + 1 < p.z then steps[#steps + 1] = M.down(p.z - pos.z - 1) end
    if #steps > 0 then Q.walk(actor, steps) end
    if pos.z < p.z then actor:Face(1) end
    Q.say(name .. ": Hey! Did you come to see the captain too?")
    Q.say(name .. ": The deck keeps rocking, but my team hasn't missed a step. How about yours?")
    while not starters[state.starterChoice1g] do
        state.starterChoice1g = Q.choose("Which Pokémon did you choose in Pallet Town?",
            {"Bulbasaur", "Charmander", "Squirtle"})
    end
    if not fight(Q.map(UPPER):npc(pos.object), name, 103, {
        {17, 19, 51, 16, 28, 98}, {20, 16, 50, 33, 98, 44}, {64, 18, 28, 93, 50, 100},
        starters[state.starterChoice1g],
    }) then return end
    state.beatShipRival = true
    Q.say(name .. ": All right, you win. The captain's up those stairs. He knows Cut, but he's looking a little green.")
    Q.say(name .. ": I'm getting back on dry land before they cast off!")
    Q.walk(actor, {p.x == 32 and M.right(1) or M.left(1), M.down(6), M.left(7)})
    actor:Despawn()
end
actors.place {id = "ship-rival", zone = UPPER, x = 33, z = 5, sprite = 202, dir = 1,
    when = function() return not state.beatShipRival end, talk = challenge}
Q.map(UPPER):onStep(function(e)
    if e.z == 9 and e.x >= 32 and e.x <= 34 and not state.beatShipRival then
        local rival = G.GetNPC("ship-rival")
        if rival then Q.run("ship-rival", function() challenge(rival) end) end
    end
end)

local function captain(actor)
    local p = player:position()
    if p then actor:Face(p.z > 5 and 1 or p.z < 5 and 0 or p.x > 6 and 3 or 2) end
    if not state.helpedCaptain then
        Q.say("Captain: Even at anchor I can feel the swell. Could you rub my back for a moment?")
        Q.say("You rubbed the captain's back. His breathing steadied.")
        state.helpedCaptain = true
        Q.say("Captain: Ah, that's better! Here, I'll teach you a trick we use to clear the rigging.")
    end
    if not state.gotHM01 then
        if not player:hasItem(items.hm01) and not player:receiveItem(items.hm01) then
            Q.say("Captain: Your Bag's full. I'll keep this machine on my desk until you have room.")
            return
        end
        state.gotHM01 = true
        Q.reward(items.hm01, "HM01", "Cut", items.keyItemJingle)
        Q.say("You received HM01! Cut was added to the TMs & HMs Pocket.")
    end
    Q.say("Captain: Teach Cut to a Pokémon. With the Cascade Badge, you can clear small trees on land.")
    Q.say("Captain: We're sailing as soon as you step ashore. Take one last look around before you go.")
end
actors.place {id = "ship-captain", zone = OFFICE, x = 6, z = 5, dir = 0, sprite = 119, talk = captain}

-- The Sevii ferry shares this dock. Only the S.S. Anne gangway closes.
local retry = require("scene_retry")(30)
actors.onEnter(DOCK, function()
    return G.SetTileBlocked(32, 14, state.shipLeft or not player:hasItem(items.ssTicket))
end)
Q.map(DOCK):onEnter(function(from)
    if from ~= LOBBY or state.shipLeft then return end
    Q.run("ship-disembark", function()
        if not state.gotHM01 then
            Q.say("The ship is still taking passengers. You can go back aboard with your ticket.")
            return
        end
        Q.say("A whistle sounds. The crew prepares to pull in the gangway!")
        if not player:walkTo(32, 7) or not retry(G.SetTileBlocked, 32, 14, true) then
            Q.say("The ship is still moored. Go aboard and step ashore again when the gangway is clear.")
            return
        end
        state.shipLeft = true
        Q.say("The S.S. Anne sets sail. The captain waves from the bridge.")
        -- The three native exits at z=0 remain usable even if the escort fails.
        if not player:walkTo(32, 1) or not retry(G.Warp, CITY, 138, 297, 0) then
            Q.say("Follow the pier north to Vermilion City.")
        end
    end)
end)

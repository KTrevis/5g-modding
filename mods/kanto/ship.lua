local World = require("mods.world-kit.world")
local classes = require("classes")
local Patrol = require("mods.actors.patrol")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local startRivalMusic = require("rival_music")
local state, player, M = Q.data, Q.player, Patrol.Move
local actors, Trainer, items = require("actors"), require("trainer"), require("items")
local DOCK, LOBBY, UPPER, OFFICE = 650, 651, 666, 673

-- The dock starts at (96,288) on the same matrix as Vermilion City. The boarding officer stands in the left lane.
local P = require("mods.progression-kit.progression")
local boarding = P.define("ship.board", {
    P.flag(state, "shipLeft", "Ship still docked", false),
    {label="Bring the S.S. Ticket", test=function() return player:hasItem(items.ssTicket) end},
})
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

actors.place {id = "boarding-officer", zone = DOCK, x = 137, z = 298, dir = 0, sprite = 12571,
    talk = checkTicket}
-- Check southbound traffic only. Ferry passengers must be able to leave
-- the port for the city even if they never obtained the S.S. Ticket.
Q.map(DOCK):onStep(function(e)
    if e.z ~= 297 or e.x < 137 or e.x > 139 or G.GetPlayerFacing() ~= 1 then return end
    Q.run("ship-ticket", function()
        local officer = Patrol.GetNPC("boarding-officer")
        if officer then officer:Face(e.x == 137 and 0 or 3) end
        checkTicket()
        if not canEnterDock() then
            player:walkTo(e.x, 296)
        elseif e.x == 137 then
            player:walkTo(138, 297)
        end
    end)
end)

-- The first rival challenged on board owns the duel, even after a loss.
local duelRed = require("red_duel")
local function atBow()
    return not state.shipLeft and not state.beatShipRival and not state.challengedShipBlue
        and not state.gotHM01 and not state.foughtShipRed
end
actors.place {id = "ship-sailor", zone = LOBBY, sprite = 12571, x = 25, z = 10, dir = 2,
    talk = function()
        if atBow() then
            Q.say("Your friend in the red cap is out on the bow. The other one's upstairs by the captain's cabin.")
        else
            Q.say("The passengers are restless. Some of them might challenge you to a battle!")
        end
    end}
local function bowChallenge(actor)
    local restore = startRivalMusic("red")
    Q.say("Red: ...")
    if G.PartyCount() == 0 or Q.ask("Red holds up a Poké Ball. Battle him?") ~= 1 then
        return restore()
    end
    local won = duelRed("ship", Q.map(675):npc(actor:Inspect().object), "foughtShipRed", restore)
    if won == false then return end
    if won then
        Q.say("Red tips his cap. Then he turns back to the sea.")
        actor:Face(0)
        state.foughtShipRed = true
    end
    restore()
end
actors.place {id = "red-bow", zone = 675, x = 15, z = 16, dir = 0,
    sprite = require("rival_sprites").red.sprite, when = atBow, talk = bowChallenge}

local function blueWaiting()
    return not state.beatShipRival and not state.spokeShipBlue
end

local starters = {
    {5,20,66,45,52,232,108},
    {8,20,67,145,110,55,44},
    {2,20,65,73,22,77,79},
}

local function challenge(actor)
    local pos, p = actor:Inspect(), player:position()
    if not pos or not p or not blueWaiting() then return end
    local name = state.rivalName or "Blue"
    local steps = {}
    if pos.x ~= p.x and pos.z < p.z then
        steps[1] = (pos.x > p.x and M.left or M.right)(math.abs(p.x - pos.x))
    end
    if pos.z + 1 < p.z then steps[#steps + 1] = M.down(p.z - pos.z - 1) end
    if #steps > 0 then Q.walk(actor, steps) end
    if pos.z < p.z then actor:Face(1) end
    local restoreMusic = startRivalMusic()
    local function leave()
        actors.leave(actor, {p.x == 32 and M.right(1) or M.left(1), M.down(6), M.left(12)})
    end
    if state.foughtShipRed then
        Q.say(name .. ": So you battled Red on the bow? I asked him how it went.")
        Q.say(name .. ": He gave me a thumbs-up. Still no idea who won!")
        Q.say(name .. ": I'll catch you next time. The captain's up those stairs.")
        restoreMusic()
        leave()
        state.spokeShipBlue = true
        return
    end
    Q.say(name .. ": Hey! Did you come to see the captain too?")
    Q.say(name .. ": The deck keeps rocking, but my team hasn't missed a step. How about yours?")
    while not starters[state.starterChoice1g] do
        state.starterChoice1g = Q.choose("Which Pokémon did you choose in Pallet Town?",
            {"Bulbasaur", "Charmander", "Squirtle"})
    end
    state.challengedShipBlue = true
    local won = Trainer.fight(Q.map(UPPER):npc(pos.object), name, classes.blue, {
        {17,19,51,33,28,16,98}, {20,16,50,33,39,98,158}, {64,18,28,100,134,93,50},
        starters[state.starterChoice1g],
    })
    restoreMusic()
    if not won then return end
    state.beatShipRival = true
    Q.say(name .. ": All right, you win. The captain's up those stairs. He knows Cut, but he's looking a little green.")
    Q.say(name .. ": I'm getting back on dry land before they cast off!")
    leave()
end
actors.place {id = "ship-rival", zone = UPPER, x = 33, z = 5, sprite = 12548, dir = 1,
    when = blueWaiting, talk = challenge}
Q.map(UPPER):onStep(function(e)
    if e.z == 9 and e.x >= 32 and e.x <= 34 and blueWaiting() then
        local rival = Patrol.GetNPC("ship-rival")
        if rival then Q.run("ship-rival", function() challenge(rival) end) end
    end
end)

local function waitFrames(n)
    for _ = 1, n do
        G.HoldDirections()
        coroutine.yield()
    end
end

local function captain(actor)
    local function facePlayer()
        local p = player:position()
        if p then actor:Face(p.z > 5 and 1 or p.z < 5 and 0 or p.x > 6 and 3 or 2) end
    end
    if not state.helpedCaptain then
        -- FireRed: he keeps his back turned until the massage is over.
        Q.say("Captain: Even at anchor I can feel the swell. Could you rub my back for a moment?")
        local jingle = G.PlaySound(2110) -- PARTY_RESTORED
        Q.say("You rubbed the captain's back. Rub-rub… Rub-rub…")
        if jingle then waitFrames(26) end
        state.helpedCaptain = true
        facePlayer()
        Q.say("Captain: Ah, that's better! Here, I'll teach you a trick we use to clear the rigging.")
    end
    facePlayer()
    if not state.gotHM01 then
        if not player:hasItem(items.hm01) and not player:receiveItem(items.hm01) then
            Q.say("Captain: Your Bag's full. I'll keep this machine on my desk until you have room.")
            actor:Face(0)
            return
        end
        state.gotHM01 = true
        Q.reward(items.hm01, "HM01", "Cut", items.keyItemJingle)
        Q.say("You received HM01! Cut was added to the TMs & HMs Pocket.")
    end
    Q.say("Captain: Keep it in your Bag. With the Cascade Badge, a Pokémon that can learn Cut will clear small trees on land.")
    Q.say("Captain: We're sailing as soon as you step ashore. Take one last look around before you go.")
    actor:Face(0)
end
actors.place {id = "ship-captain", zone = OFFICE, x = 6, z = 5, dir = 0, sprite = 12553, noTurn = true, talk = captain}

-- The Sevii ferry shares this dock. Only the S.S. Anne gangway closes.
local retry = require("scene_retry")(30)
-- Royal Unova pivot in ss-anne-harbor, relative to (96, 288).
local berthX, berthZ = 140, 319.7
-- Keep the model out of view until this chunk unloads.
local function clearBerth(x, z)
    G.MoveProp(x, z, 0, 64)
end

local function setSail()
    -- VermilionDockSSAnneLeavesScript uses the surf theme while the ship leaves.
    local previous = G.FieldMusic()
    local sailing = previous and previous ~= 1013 and G.ChangeMusic(1013, 12, 12)
    local camera = G.FocusCamera(138, 318, 30)
    waitFrames(60)
    -- Clear the pier before picking up speed past the rocks to the west.
    local x, z = berthX, berthZ
    for frame = 1, 330 do
        -- Follow the stern briefly, then let the ship sail out of frame.
        if camera and frame == 48 then G.FocusCamera(137, 320, 96) end
        local t = frame / 330
        local nextX = berthX - 30 * t * t
        local nextZ = berthZ + 3.5 * t * t * (3 - 2 * t)
        if not G.MoveProp(x, z, nextX, nextZ) then break end
        x, z = nextX, nextZ
        waitFrames(1)
    end
    clearBerth(x, z)
    if sailing then
        retry(function() return G.MusicBusy() == false and G.ChangeMusic(previous, 30, 18) end)
    end
    if camera then
        G.FocusCamera(138, 313, 36)
        -- Camera updates can take two field ticks. Avoid snapping back halfway.
        for _ = 1, 90 do
            waitFrames(1)
            local target = G.GetCameraTarget()
            if not target or target.remaining == 0 then break end
        end
        G.FollowPlayer()
    end
end

actors.onEnter(DOCK, function()
    if not World.block(138, 314, not boarding()) then return false end
    if state.shipLeft then clearBerth(berthX, berthZ) end
end)
World.connection(Q, LOBBY, DOCK, function()
    if state.shipLeft then return end
    Q.run("ship-disembark", function()
        if not state.gotHM01 then
            Q.say("The ship is still taking passengers. You can go back aboard with your ticket.")
            return
        end
        Q.say("Sailor: All aboard! Stand clear of the gangway!")
        if not player:walkTo(138, 312) or not player:walkTo(138, 313) or not World.block(138, 314, true, retry) then
            Q.say("The ship is still moored. Go aboard and step ashore again when the gangway is clear.")
            return
        end
        setSail()
        state.shipLeft = true
        if not player:walkTo(138, 296) then
            Q.say("Follow the pier north to Vermilion City.")
        end
    end)
end)

require("ship_crew")

require("ship_passengers")

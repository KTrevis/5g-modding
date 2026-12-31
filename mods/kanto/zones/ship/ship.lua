local L = require("campaign.kanto_text")
local World = require("mods.world-kit.world")
local classes = require("data.classes")
local Patrol = require("mods.actors.patrol")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local startRivalMusic = require("systems.trainers.rival_music")
local state, player, M = Q.data, Q.player, Patrol.Move
local actors, Trainer, items = require("characters.actors"), require("systems.trainers.trainer"), require("data.items")
local DOCK, LOBBY, UPPER, OFFICE = 650, 651, 666, 673

-- The dock starts at (96,288) on the same matrix as Vermilion City. The boarding officer stands in the left lane.
local P = require("mods.progression-kit.progression")
local boarding = P.define("ship.board", {
    P.flag(state, "shipLeft", L("ship.ship_still_docked"), false),
    {label=L("ship.bring_the_s_s_ticket"), test=function() return player:hasItem(items.ssTicket) end},
})
local function canEnterDock()
    return state.shipLeft or player:hasItem(items.ssTicket)
end

local function checkTicket()
    if state.shipLeft then
        Q.say(L("ship.officer_the_s_s_anne_has"))
    elseif not player:hasItem(items.ssTicket) then
        Q.say(L("ship.officer_passengers_only_youll_need_an"))
    else
        Q.say(L("ship.officer_thats_a_first_class_ticket"))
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
local duelRed = require("zones.mt_silver.red_duel")
local function atBow()
    return not state.shipLeft and not state.beatShipRival and not state.challengedShipBlue
        and not state.gotHM01 and not state.foughtShipRed
end
actors.place {id = "ship-sailor", zone = LOBBY, sprite = 12571, x = 25, z = 10, dir = 2,
    talk = function()
        if atBow() then
            Q.say(L("ship.your_friend_in_the_red_cap"))
        else
            Q.say(L("ship.the_passengers_are_restless_some_of"))
        end
    end}
local function bowChallenge(actor)
    local restore = startRivalMusic("red")
    Q.say(L("ship.red"))
    if G.PartyCount() == 0 or Q.ask(L("ship.red_holds_up_a_pok_ball")) ~= 1 then
        return restore()
    end
    local won = duelRed("ship", Q.map(675):npc(actor:Inspect().object), "foughtShipRed", restore)
    if won == false then return end
    if won then
        Q.say(L("ship.red_tips_his_cap_then_he"))
        actor:Face(0)
        state.foughtShipRed = true
    end
    restore()
end
actors.place {id = "red-bow", zone = 675, x = 15, z = 16, dir = 0,
    sprite = require("data.rival_sprites").red.sprite, when = atBow, talk = bowChallenge}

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
    local name = state.rivalName or L("character.blue")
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
        Q.say(L("ship.1_so_you_battled_red_on", name))
        Q.say(L("ship.1_he_gave_me_a_thumbs", name))
        Q.say(L("ship.1_ill_catch_you_next_time", name))
        restoreMusic()
        leave()
        state.spokeShipBlue = true
        return
    end
    Q.say(L("ship.1_hey_did_you_come_to", name))
    Q.say(L("ship.1_the_deck_keeps_rocking_but", name))
    while not starters[state.starterChoice1g] do
        state.starterChoice1g = Q.choose(L("ship.which_pok_mon_did_you_choose"),
            {L("ship.bulbasaur"), L("ship.charmander"), L("ship.squirtle")})
    end
    state.challengedShipBlue = true
    local won = Trainer.fight(Q.map(UPPER):npc(pos.object), name, classes.blue, {
        {17,19,51,33,28,16,98}, {20,16,50,33,39,98,158}, {64,18,28,100,134,93,50},
        starters[state.starterChoice1g],
    })
    restoreMusic()
    if not won then return end
    state.beatShipRival = true
    Q.say(L("ship.1_all_right_you_win_the", name))
    Q.say(L("ship.1_im_getting_back_on_dry", name))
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
        Q.say(L("ship.captain_even_at_anchor_i_can"))
        local jingle = G.PlaySound(2110) -- PARTY_RESTORED
        Q.say(L("ship.you_rubbed_the_captains_back_rub"))
        if jingle then waitFrames(26) end
        state.helpedCaptain = true
        facePlayer()
        Q.say(L("ship.captain_ah_thats_better_here_ill"))
    end
    facePlayer()
    if not state.gotHM01 then
        if not player:hasItem(items.hm01) and not player:receiveItem(items.hm01) then
            Q.say(L("ship.captain_your_bags_full_ill_keep"))
            actor:Face(0)
            return
        end
        state.gotHM01 = true
        Q.reward(items.hm01, L("ship.hm01"), L("ship.cut"), items.keyItemJingle)
        Q.say(L("ship.you_received_hm01_cut_was_added"))
    end
    Q.say(L("ship.captain_keep_it_in_your_bag"))
    Q.say(L("ship.captain_were_sailing_as_soon_as"))
    actor:Face(0)
end
actors.place {id = "ship-captain", zone = OFFICE, x = 6, z = 5, dir = 0, sprite = 12553, noTurn = true, talk = captain}

-- The Sevii ferry shares this dock. Only the S.S. Anne gangway closes.
local retry = require("systems.field.scene_retry")(30)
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
            Q.say(L("ship.the_ship_is_still_taking_passengers"))
            return
        end
        Q.say(L("ship.sailor_all_aboard_stand_clear_of"))
        if not player:walkTo(138, 312) or not player:walkTo(138, 313) or not World.block(138, 314, true, retry) then
            Q.say(L("ship.the_ship_is_still_moored_go"))
            return
        end
        setSail()
        state.shipLeft = true
        if not player:walkTo(138, 296) then
            Q.say(L("ship.follow_the_pier_north_to_vermilion"))
        end
    end)
end)

require("zones.ship.ship_crew")

require("zones.ship.ship_passengers")

local L = require("campaign.kanto_text")
local Movement = require("mods.actors.movement")
local Patrol = require("mods.actors.patrol")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local startRivalMusic = require("systems.trainers.rival_music")
local retry = require("systems.field.scene_retry")(16)
local state, player, room = Q.data, Q.player, Q.map(760)
local plateau = require("zones.league.plateau")
local league = require("zones.league.league")
local names, actors, M = require("zones.pallet.intro"), require("characters.actors"), Patrol.Move

-- Player's choice in Pallet Town. Each row gives the last three opponents.
local teams = {
    {{103,59,34,202,121,79,113}, {130,61,22,56,82,44,37}, {6,63,66,126,332,163,83,item=158}},
    {{59,59,22,245,53,46,44}, {103,61,34,202,121,79,113}, {9,63,67,56,240,130,44,item=158}},
    {{130,59,22,56,82,44,37}, {59,61,22,245,53,46,44}, {3,63,65,76,235,241,74,item=158}},
}
local lead = {
    {18,59,51,332,297,28,18},
    {65,57,28,94,248,105,115},
    {112,59,31,36,89,317,184},
}

local rematches = {
    {{103,73,34,202,94,79,113}, {130,73,22,56,349,89,63}, {6,75,66,126,337,332,89,item=158}},
    {{59,73,22,245,315,332,231}, {103,73,34,202,94,79,113}, {9,75,67,56,58,89,240,item=158}},
    {{130,73,22,56,349,89,63}, {59,73,22,245,315,332,231}, {3,75,65,76,188,89,241,item=158}},
}
local rematchLead = {
    {214,72,68,224,89,68,317},
    {65,73,28,94,247,347,115},
    {248,72,45,242,89,85,332},
}

-- Blue's six-slot VS intro has a fixed name. Preserve custom names on old saves.
local copy, CLASS = require("data.trainer_rows"), require("data.classes").blue
local function row()
    local name = names.rival()
    return copy(name == L("character.blue") and 591 or 434, name)
end
Mod.On("battle.trainer_mon", function(e)
    if Q.active() ~= "maitre" or e.trainer_id ~= row() then return end
    local veteran = state.leagueChampion and state.seviiComplete
    local first, last = veteran and rematchLead or lead, veteran and rematches or teams
    local mon = first[e.index + 1] or last[state.starterChoice1g][e.index - 2]
    if not mon then return end
    e.species, e.level, e.ability = mon[1], mon[2], mon[3]
    e.form, e.item = 0, mon.item or 0
    e.move1, e.move2, e.move3, e.move4 = mon[4], mon[5], mon[6], mon[7] or 0
end)

local function pause(frames)
    for _ = 1, frames do
        G.HoldDirections()
        coroutine.yield()
    end
end

local function face(dir)
    for _ = 1, 24 do
        if G.GetPlayerFacing() == dir then break end
        G.HoldDirections(dir)
        coroutine.yield()
    end
    G.HoldDirections()
end

local function duel(rival)
    local name = names.rival()
    local restoreMusic = startRivalMusic()
    Q.say(L("champion.1_hey_2_you_came_after", name, names.player()))
    if state.seviiComplete and state.leagueChampion then
        Q.say(L("champion.1_i_spent_weeks_training_in", name))
    else
        Q.say(L("champion.i_beat_the_elite_four_know"))
        if state.foughtRedLeague and not state.leagueChampion then
            Q.say(L("champion.1_red_got_here_before_you", name))
        end
        Q.say(L("champion.that_means_im_the_most_powerful"))
    end
    while not teams[state.starterChoice1g] do
        state.starterChoice1g = Q.choose(L("champion.who_was_your_first_partner_in"),
            {L("champion.bulbasaur"), L("champion.charmander"), L("champion.squirtle")})
    end
    local info = rival:Inspect()
    if not info then restoreMusic() return false end
    local result = room:npc(info.object):battle(row(), name, CLASS)
    restoreMusic()
    if result == G.OUTCOME_WIN then
        if not league.winFinal() then return false end
        Q.say(L("champion.1_no_i_just_became_champion", name))
        return true
    end
    if result == G.OUTCOME_LOSS or result == G.OUTCOME_DRAW then
        Q.say(L("champion.1_ha_looks_like_im_still", name))
        plateau.defeat()
    end
    return false
end

local function escort(rival)
    local oak = retry(Patrol.SpawnNPC, {id = "maitre-oak", zone = 760, sprite = 12549, x = 5, z = 17, dir = 0})
    if not oak then return false end
    if not Q.walk(oak, {M.up(6)}) then return end
    oak:Face(3)
    face(2)
    pause(12)
    Q.say(L("champion.oak_1_congratulations_look_how_far", names.player()))
    if not Q.walk(oak, {M.up(1)}) then return false end
    oak:Face(3)
    rival:Face(2)
    face(0)
    pause(12)
    Q.say(L("champion.oak_1_im_disappointed_in_you", names.rival()))
    Q.say(L("champion.oak_do_you_know_why_you"))
    if not Q.walk(oak, {M.down(1)}) then return false end
    oak:Face(3)
    rival:Face(1)
    face(2)
    Q.say(L("champion.oak_1_you_know_you_didnt", names.player()))
    -- The arch has no door model. Open its tile until Oak has walked through.
    if not retry(G.SetTileCollision, 6, 3, "open") then return false end
    local left = Movement.escort {
        actor = oak, steps = {M.up(6), M.right(1), M.up(2)}, headStart = 24,
        waypoints = {{5, 11}, {5, 6}},
    }
    retry(G.SetTileCollision, 6, 3, "default")
    if not left then return end
    oak:Despawn()
    pause(16)
    return player:walkTo(6, 5) and player:walkTo(6, 3)
end

actors.place {id = "maitre-rival", zone = 760, sprite = 12548, x = 6, z = 10, dir = 1}
local pending
local function start()
    Q.run("maitre", function()
        pending = false
        if not league.finalRoom() then
            return plateau.defeat()
        end
        local rival = retry(Patrol.GetNPC, "maitre-rival")
        if rival and player:walkTo(6, 11) then
            if league.finished() or duel(rival) then
                if escort(rival) then return end
                local oak = Patrol.GetNPC("maitre-oak")
                if oak then oak:Despawn() end
            elseif league.idle() then return end
        end
        pending = true
        Q.say(L("champion.someone_is_on_the_way_take"))
    end)
end
room:onEnter(start)
room:onStep(function()
    if league.idle() then Q.run("maitre-return", plateau.returnToHall)
    elseif pending then start() end
end)

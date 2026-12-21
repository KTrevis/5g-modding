local Q, G = Mod.Quest(), Mod.Game
local retry = require("scene_retry")(16)
local state, player, room = Q.data, Q.player, Q.map(760)
local plateau = require("plateau")
local names, actors, M = require("intro"), require("actors"), G.Move

-- Player's choice in Pallet Town. Each row gives the last three opponents.
local teams = {
    {{103, 61, 34, 95, 140, 76}, {130, 63, 22, 56, 44, 82}, {6, 65, 66, 126, 163, 17}},
    {{59, 61, 18, 53, 44, 36}, {103, 63, 34, 95, 140, 76}, {9, 65, 67, 56, 59, 130}},
    {{130, 61, 22, 56, 44, 82}, {59, 63, 18, 53, 44, 36}, {3, 65, 65, 76, 75, 73}},
}
local lead = {{18, 61, 51, 17, 119, 98}, {65, 59, 28, 94, 105, 115}, {112, 61, 31, 89, 39, 31}}

-- Blue's six-slot VS intro has a fixed name. Preserve custom names on old saves.
local function row() return names.rival() == "Blue" and 591 or 434 end
Mod.On("battle.trainer_mon", function(e)
    if Q.active() ~= "maitre" or e.trainer_id ~= row() then return end
    local mon = lead[e.index + 1] or teams[state.starterChoice1g][e.index - 2]
    if not mon then return end
    e.species, e.level, e.ability = mon[1], mon[2], mon[3]
    e.form, e.item = 0, 0
    e.move1, e.move2, e.move3, e.move4 = mon[4], mon[5], mon[6], 0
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
    Q.say(name .. ": Hear that? I thought there'd be a crowd when I became Champion.")
    Q.say("All I could hear was my team catching their breath. Then I heard your footsteps.")
    Q.say("I've been waiting for this since we left the lab. Let's see who gets to stay!")
    while not teams[state.starterChoice1g] do
        state.starterChoice1g = Q.choose("Who was your first partner in Pallet Town?",
            {"Bulbasaur", "Charmander", "Squirtle"})
    end
    local info = rival:Inspect()
    if not info then return false end
    local result = room:npc(info.object):battle(row(), name, 103)
    if result == G.OUTCOME_WIN then
        state.leagueStage = 6
        Q.say(name .. ": I knew every move your team could make. How did I miss that last one?")
        return true
    end
    if result == G.OUTCOME_LOSS or result == G.OUTCOME_DRAW then
        Q.say(name .. ": I'll know those footsteps next time. See you back here!")
        plateau.defeat()
    end
    return false
end

local function escort(rival)
    local oak = retry(G.SpawnNPC, {id = "maitre-oak", zone = 760, sprite = 203, x = 7, z = 16, dir = 0})
    if not oak then return false end
    if not Q.walk(oak, {M.up(6)}) then return end
    oak:Face(3)
    face(2)
    pause(12)
    Q.say("Oak: " .. names.player() .. "! I came to see my grandson win. Instead, I saw you become Champion!")
    if not Q.walk(oak, {M.up(1)}) then return false end
    oak:Face(3)
    rival:Face(2)
    face(0)
    pause(12)
    Q.say("Oak: " .. names.rival() .. ", you watched every move across the field. Did you see your own team looking back at you?")
    Q.say(names.rival() .. ": I was already calling the next move. I should've given them a moment.")
    if not Q.walk(oak, {M.down(1)}) then return false end
    oak:Face(3)
    rival:Face(1)
    face(2)
    Q.say("Oak: Come with me, Champion. There's room for every one of your partners in the Hall of Fame.")
    if not oak:Play(M.sequence({M.up(6), M.right(1)})) then return end
    pause(24)
    if not player:walkTo(7, 10) or not player:walkTo(7, 5) or not Q.waitForWalk(oak) then return end
    oak:Face(0)
    pause(10)
    if oak:OpenDoor() then
        pause(20)
        if not Q.walk(oak, {M.up(1)}) then return false end
        pause(16)
    end
    oak:Despawn()
    return player:walkTo(8, 5) and player:walkTo(8, 3)
end

actors.place {id = "maitre-rival", zone = 760, sprite = 202, x = 8, z = 9, dir = 1}
local pending
local function start()
    Q.run("maitre", function()
        pending = false
        if (state.leagueStage ~= 5 and state.leagueStage ~= 6) or G.PartyCount() == 0 then
            return plateau.defeat()
        end
        local rival = retry(G.GetNPC, "maitre-rival")
        if rival and player:walkTo(8, 10) then
            if state.leagueStage == 6 or duel(rival) then
                if escort(rival) then return end
                local oak = G.GetNPC("maitre-oak")
                if oak then oak:Despawn() end
            elseif state.leagueStage == 0 then return end
        end
        pending = true
        Q.say("Someone is on the way. Take a step to try again.")
    end)
end
room:onEnter(start)
room:onStep(function()
    if state.leagueStage == 0 then Q.run("maitre-return", plateau.returnToHall)
    elseif pending then start() end
end)

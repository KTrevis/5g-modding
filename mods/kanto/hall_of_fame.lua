local World = require("mods.world-kit.world")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local state, hall = Q.data, Q.map(761)
local league = require("league")
local oak = hall:npc(0)
local toHall = World.warp {zone=755, x=16, z=13, dir=0}
local returnHome = World.warp {
    zone=428, x=44, z=261, dir=1, retry=require("scene_retry")(60),
    accepted=function() state.leagueReturn = nil end,
}
local queued, saving

local function confirm()
    state.leagueChampion = true
    league.reset()
    queued, saving = nil, nil
end

-- The native ending saves before the credits. Q.state serializes this
-- receipt on save.begin. Only a successful save can bring it back on disk.
Mod.On("game.cleared", function(e)
    if queued and e.team_count > 0 then state.leagueReturn = true end
end)
Mod.On("save.begin", function()
    saving = queued and state.leagueReturn
end)
Mod.On("save.done", function(e)
    -- Zero can also mean that the native write is still in progress.
    if saving and (e.ok == 1 or e.ok == true) then confirm() end
end)
Mod.On("game.new", function() queued, saving = nil, nil end)
Mod.On("save.load", function()
    queued, saving = nil, nil
    if state.leagueReturn then confirm() end
end)

local function home()
    if returnHome() then return end
    if G.Zone() == 761 then
        Q.say("Oak: Your team is registered. Talk to me again to return to Pallet Town.")
    else
        Q.say("The trip to Pallet Town was interrupted. Take a step to try again.")
    end
end

-- Recover script 4 can load the native bedroom (391) instead of 761.
Q.onReady(function()
    if state.leagueReturn and not queued then Q.run("pantheon-home", home) end
end)
Q.map(391):onStep(function()
    if state.leagueReturn and not queued then Q.run("pantheon-home", home) end
end)

local function register()
    if state.leagueReturn and not queued then return home() end
    if not league.finished() or queued then return end
    queued = G.StartGameClear()
    if queued then
        -- A rejected deferred event or a failed save may return to the
        -- field. Keep the attempt available and discard its unsaved receipt.
        repeat coroutine.yield() until G.FieldReady()
        if state.leagueReturn and not queued then return home() end
        state.leagueReturn, queued, saving = nil, nil, nil
    end
    Q.say("Oak: The recorder stopped. Talk to me when you're ready to try again.")
end

local function ceremony()
    if state.leagueReturn and not queued then return home() end
    if not league.finished() then
        toHall()
        return
    end
    World.block(7, 13, true)
    if not Q.player:walkTo(7, 8) then
        Q.say("Oak: Come stand beside me when you're ready.")
        return
    end
    oak:face(3)
    for _ = 1, 24 do
        if G.GetPlayerFacing() == 2 then break end
        G.HoldDirections(2)
        coroutine.yield()
    end
    G.HoldDirections()
    if state.leagueChampion then
        Q.say("Oak: Back again, Champion! Let's give this team a page of its own.")
    else
        Q.say("Oak: Do you remember how quiet the lab got when you chose your first partner?")
        Q.say("Oak: I was holding my breath. I wanted to know which of you would take the first step.")
    end
    Q.say("Oak: Look how far you've come together. Every Pokémon beside you has earned a place in the Hall of Fame.")
    Q.say("Oak: I'll record your team now. When you're home in Pallet Town, come tell me the parts the numbers leave out.")
    register()
end

hall:onEnter(function() Q.run("pantheon", ceremony) end)
require("actors").onTalk(oak, register, function()
    return not queued and (league.finished() or state.leagueReturn)
end)

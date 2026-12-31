local L = require("campaign.kanto_text")
local World = require("mods.world-kit.world")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local state, hall = Q.data, Q.map(761)
local league = require("zones.league.league")
local oak = hall:npc(0)
local toHall = World.warp {zone=755, x=6, z=21, dir=0}
local returnHome = World.warp {
    zone=428, x=44, z=261, dir=1, retry=require("systems.field.scene_retry")(60),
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
        Q.say(L("hall_of_fame.oak_your_team_is_registered_talk"))
    else
        Q.say(L("hall_of_fame.the_trip_to_pallet_town_was"))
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
    Q.say(L("hall_of_fame.oak_the_recorder_stopped_talk_to"))
end

local function ceremony()
    if state.leagueReturn and not queued then return home() end
    if not league.finished() then
        toHall()
        return
    end
    World.block(7, 13, true)
    if not Q.player:walkTo(7, 8) then
        Q.say(L("hall_of_fame.oak_come_stand_beside_me_when"))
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
        Q.say(L("hall_of_fame.oak_back_again_champion_lets_give"))
    else
        Q.say(L("hall_of_fame.oak_do_you_remember_how_quiet"))
        Q.say(L("hall_of_fame.oak_i_was_holding_my_breath"))
    end
    Q.say(L("hall_of_fame.oak_look_how_far_youve_come"))
    Q.say(L("hall_of_fame.oak_ill_record_your_team_now"))
    register()
end

hall:onEnter(function() Q.run("pantheon", ceremony) end)
require("characters.actors").onTalk(oak, register, function()
    return not queued and (league.finished() or state.leagueReturn)
end)

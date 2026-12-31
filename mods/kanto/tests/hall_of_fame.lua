package.preload["mods.actors.patrol"] = function() return Mod.Game end
-- Simulate the asynchronous native ending, including failed writes and reloads.
package.path = "mods/kanto/?.lua;" .. package.path
local hooks, state, hall, oak = {}, {}, {}, {}
local ready, accept, thread, dst, calls, blocked = true, false, nil, nil, 0
local function run(_, script)
    assert(not thread or coroutine.status(thread) == "dead")
    thread = coroutine.create(script)
    assert(coroutine.resume(thread))
end
local function resume() assert(coroutine.resume(thread)) end
local Q = {data = state, run = run, say = function(text) assert(#text > 0) end,
    player = {walkTo = function(_, x, z) return x == 7 and z == 8 end},
    map = function(id)
        if id == 391 then return {onStep = function(_, fn) hooks.step = fn end} end
        assert(id == 761) return hall
    end,
    onReady = function(fn) hooks.ready = fn end}
function hall:npc(id) assert(id == 0) return oak end
function hall:onEnter(fn) hooks.enter = fn end
function oak:face(dir) assert(dir == 3) end
function oak:onTalk(fn, when) hooks.retry, hooks.canRetry = fn, when end
function oak:position() return nil end
package.loaded["mods.scenario-kit.quest"] = Q
Mod = {On = function(k, fn) hooks[k] = fn end, Game = {
    HoldDirections = function() end,
    GetPlayer = function() return {name = "Ash"} end, GetPlayerFacing = function() return 2 end,
    SetTileBlocked = function(x, z, value) blocked = x == 7 and z == 13 and value end,
    StartGameClear = function() calls = calls + 1 return accept end,
    FieldReady = function() return ready end,
    Warp = function(zone, x, z, dir) dst = {zone, x, z, dir} return true end,
}}
require("zones.league.hall_of_fame")
hooks.enter()
assert(dst[1] == 755 and calls == 0)
state.leagueStage = 6
hooks.enter()
assert(calls == 1 and blocked and hooks.canRetry() and not state.leagueChampion)
accept = true
run("retry", hooks.retry)
assert(not hooks.canRetry())
resume() -- Event creation failed on the next tick.
assert(hooks.canRetry() and state.leagueStage == 6 and not state.leagueReturn)
local function start()
    ready = false
    hooks.enter()
    hooks["game.cleared"]({team_count = 3})
    assert(state.leagueReturn and state.leagueStage == 6)
    hooks["save.begin"]()
    hooks["save.done"]({ok = 0})
    resume()
end
start()
assert(not state.leagueChampion)
ready = true
resume() -- Failure returns to the field without a successful save.done.
assert(not state.leagueChampion and not state.leagueReturn and hooks.canRetry())
start()
assert(not state.leagueChampion)
hooks["save.done"]({ok = 1})
assert(state.leagueChampion and state.leagueStage == 0)
-- Q1 saved the pending receipt before save.done. Loading it confirms success.
thread, state.leagueChampion, state.leagueStage = nil, nil, 6
hooks["save.load"]()
hooks.ready()
assert(state.leagueChampion and state.leagueStage == 0 and not state.leagueReturn)
assert(table.concat(dst, ",") == "428,44,261,1")
dst = nil
hooks.ready()
assert(not dst)
state.leagueStage = 6
start()
ready = true
resume()
assert(state.leagueChampion and state.leagueStage == 6 and not state.leagueReturn)
start()
hooks["save.done"]({ok = true})
ready = true
resume()
assert(state.leagueChampion and state.leagueStage == 0 and dst[1] == 428)
-- A stalled return must release input without erasing the Hall of Fame receipt.
local G, attempts, held = Mod.Game, 0, 0
G.Zone = function() return 761 end
G.HoldDirections = function() held = held + 1 end
G.Warp = function() attempts = attempts + 1 return false, "unavailable" end
state.leagueReturn = true
hooks.ready()
for _ = 1, 59 do resume() end
assert(coroutine.status(thread) == "dead" and attempts == 60 and held == 59)
assert(state.leagueReturn and hooks.canRetry())
G.Warp = function() attempts = attempts + 1 return attempts == 63 end
run("home", hooks.retry)
resume()
resume()
assert(not state.leagueReturn and attempts == 63 and not hooks.canRetry())
-- A malformed destination is not transient. A later reload can start in 391.
G.Zone = function() return 391 end
G.Warp = function() return false, "destination" end
state.leagueReturn = true
hooks["save.load"]()
hooks.ready()
assert(coroutine.status(thread) == "dead" and state.leagueReturn)
G.Warp = function() return true end
hooks.step()
assert(not state.leagueReturn)
print("Hall of Fame OK")

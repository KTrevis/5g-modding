-- Two simultaneous actors run under the same scheduler and cleanup hook.
local frame, cleanup, visited, playerBlocked = 0, nil, {}, false
local S = {
    pause = function() frame = frame + 1 coroutine.yield() end,
    onEnd = function(fn) cleanup = fn end,
}
local Q = {player={walkTo=function(_, x, z)
    if playerBlocked then return false, "blocked" end
    visited[#visited+1] = {x, z, frame}
    S.pause()
    return true
end}}
package.loaded["mods.scenario-kit.scene"] = S
package.loaded["mods.scenario-kit.quest"] = Q
package.loaded["mods.actors.patrol"] = {Move={sequence=function(steps) return {steps=steps} end}}
local Movement = require("mods.actors.movement")
local function actor(duration)
    local ref = {}
    function ref:Play(plan)
        if self.reject then return false, "busy" end
        self.start, self.finish = frame, frame + duration
        assert(plan.steps[1] == "walk")
        return true
    end
    function ref:Inspect()
        if self.stale then return nil, "stale" end
        return {state=self.paused and "paused" or (frame >= self.finish and "done" or "playing")}
    end
    function ref:Pause() self.paused = true end
    return ref
end
local function run(fn)
    frame, visited, cleanup = 0, {}, nil
    local co = coroutine.create(fn)
    repeat
        local ok, result, why, index = coroutine.resume(co)
        assert(ok,result)
        if coroutine.status(co) == "dead" then
            cleanup()
            return result, why, index
        end
        assert(frame < 30)
    until false
end
local function route(a) return {actor=a, steps={"walk"}} end
local a, b = actor(3), actor(7)
assert(run(function()
    return Movement.parallel({route(a),route(b)}, function()
        assert(a.start == 0 and b.start == 0)
        S.pause()
    end)
end))
assert(frame == 7 and not a.paused and not b.paused)
local guide = actor(5)
assert(run(function()
    return Movement.escort {actor=guide, steps={"walk"}, headStart=2, waypoints={{5,8},{5,10}}}
end))
assert(frame == 5 and visited[1][3] == 2 and visited[2][2] == 10)
a, b = actor(5), actor(7)
local ok,why,index = run(function() return Movement.parallel({route(a),route(b)},nil,2) end)
assert(not ok and why=="timeout" and index==1 and frame==2 and a.paused and b.paused)
a, b = actor(5), actor(5)
b.reject=true
ok,why,index = run(function() return Movement.parallel({route(a),route(b)}) end)
assert(not ok and why=="busy" and index==2 and a.paused)
a,b=actor(8),actor(8)
ok,why,index = run(function()
    return Movement.parallel({route(a),route(b)},function() a.stale=true end)
end)
assert(not ok and why=="stale" and index==1 and b.paused)
a=actor(12)
playerBlocked=true
ok,why,index = run(function()
    return Movement.escort {actor=a, steps={"walk"}, waypoints={{1,2}}}
end)
assert(not ok and why=="blocked" and index==0 and a.paused)
playerBlocked=false
assert(run(function() return Movement.escort {optional=true, waypoints={{5,8}}} end))
a=actor(15)
local co=coroutine.create(function() Movement.parallel({route(a)}) end)
assert(coroutine.resume(co))
cleanup()
assert(a.paused)
coroutine.close(co)
print("Actors: synchronized starts, escort lead, timeouts, stale handles and cancellation OK")

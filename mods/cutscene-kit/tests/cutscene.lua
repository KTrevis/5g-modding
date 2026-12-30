-- No field scheduler, graphics library or campaign. The test owns its ticks.
local kit = require("mods.cutscene-kit.cutscene")
local holds, pans, releases, sounds, clear, available = 0, {}, 0, {}, 0, true
Mod = {Game={
    HoldDirections=function() holds = holds + 1 end,
    FocusCamera=function(x,z,frames)
        if not available then return false end
        table.insert(pans, {x,z,frames})
        return true
    end,
    FollowPlayer=function() releases = releases + 1 end,
    PlaySound=function(id) table.insert(sounds, id) end,
}}
local function run(fn)
    local task = coroutine.create(fn)
    local ticks = 0
    repeat
        local ok, err = coroutine.resume(task)
        assert(ok, err)
        if coroutine.status(task) == "dead" then return ticks end
        ticks = ticks + 1
        assert(ticks < 20)
    until false
end
local calls = 0
assert(run(function()
    kit.wait(0)
    kit.wait(2)
    assert(kit.animate(4, function(t, previous, current)
        assert(previous == (t-1)/4 and current == t/4)
    end))
    assert(kit.retry(3)(function(value)
        calls = calls + 1
        return calls == 3 and value
    end, 12) == 12)
end) == 8)
assert(holds == 8 and calls == 3)
local ok, reason = kit.retry(10)(function() return false, "destination" end)
assert(not ok and reason == "destination" and not pcall(kit.retry, 0))
local cleanup, draws = {}, {}
local function finish()
    for i = #cleanup, 1, -1 do cleanup[i]() end
    cleanup = {}
end
local spec = {
    frames=4, focus={x=10,z=16,frames=2}, back={x=6,z=11,at=3}, sound=7,
    cues={[2]=function() Mod.Game.PlaySound(8) end},
    onEnd=function(fn) table.insert(cleanup, fn) end,
    clear=function() clear = clear + 1 end,
    render=function(frames, draw)
        for t=1,frames do draw(t, function() end) coroutine.yield() end
        return true
    end,
}
local function shot()
    assert(kit.shot(spec, function(t, rect, focused)
        assert(focused == available and type(rect) == "function")
        draws[t] = #pans
    end))
end
assert(run(shot) == 4)
finish()
assert(releases == 1 and clear == 0 and draws[2] == 1 and draws[3] == 2)
assert(table.concat(pans[2], ",") == "6,11,2" and table.concat(sounds, ",") == "7,8")
available = false
assert(run(shot) == 4)
finish()
assert(releases == 1 and #pans == 2 and #sounds == 4)
available = true
local task = coroutine.create(shot)
assert(coroutine.resume(task))
finish()
assert(coroutine.close(task) and releases == 2 and clear == 1)
spec.cues[1] = function() error("interrupted cue") end
task = coroutine.create(shot)
assert(not coroutine.resume(task))
finish()
assert(releases == 3 and clear == 2)
spec.cues[5] = function() end
assert(not pcall(shot) and #pans == 4)
assert(not package.loaded["mods.scenario-kit.scene"] and not package.loaded["mods.visual-effects.field"])
print("Cutscene Kit OK")

-- All playback state is local to a call. No scheduler, storage or UI is
-- installed on import. Supply the active scene's cleanup hook when available.
local kit = {}

local function count(n)
    assert(math.type(n) == "integer" and n > 0, "expected a positive frame count")
    return n
end

function kit.animate(frames, update)
    for t = 1, count(frames) do
        Mod.Game.HoldDirections()
        if update and update(t, (t-1)/frames, t/frames) == false then return false end
        coroutine.yield()
    end
    return true
end

function kit.wait(frames)
    if frames ~= 0 then kit.animate(frames) end
end

-- Retry only actions whose refusal has no side effects. Destination errors
-- are permanent, while a busy field can accept the action on the next tick.
function kit.retry(attempts)
    count(attempts)
    return function(action, ...)
        for _ = 1, attempts - 1 do
            local result, reason = action(...)
            if result or reason == "destination" then return result, reason end
            kit.wait(1)
        end
        return action(...)
    end
end

function kit.camera(x, z, frames, onEnd)
    local G = Mod.Game
    local owned = G.FocusCamera(x, z, frames)
    if not owned then return nil end
    local camera = {}
    function camera.pan(px, pz, duration)
        return owned and G.FocusCamera(px, pz, duration)
    end
    function camera.release()
        if not owned then return end
        owned = false
        G.FollowPlayer()
    end
    if onEnd then onEnd(camera.release) end
    return camera
end

-- The renderer owns the frame loop and clears its drawing on normal return.
-- Cues fire before drawing, in frame order, even when the camera is busy.
function kit.shot(spec, draw)
    local frames = count(spec.frames)
    local G, cues = Mod.Game, spec.cues or {}
    for tick, cue in pairs(cues) do
        assert(math.type(tick) == "integer" and tick > 0 and tick <= frames
            and type(cue) == "function", "invalid cutscene cue")
    end
    assert(type(spec.render) == "function" and type(draw) == "function", "missing cutscene renderer")
    local target, back = spec.focus, spec.back
    if back then assert(target and count(back.at) <= frames, "invalid camera return") end
    local camera = target and kit.camera(target.x, target.z, target.frames, spec.onEnd)
    local drawing = false
    if spec.onEnd and spec.clear then
        spec.onEnd(function() if drawing then spec.clear() end end)
    end
    if spec.sound then G.PlaySound(spec.sound) end
    local shown = spec.render(frames, function(t, rect)
        drawing = true
        G.HoldDirections()
        if cues[t] then cues[t]() end
        if camera and back and t == back.at then
            camera.pan(back.x, back.z, back.frames or target.frames)
        end
        draw(t, rect, camera ~= nil)
    end)
    drawing = false
    if camera then camera.release() end
    return shown
end

return kit --[[@as CutsceneKit]]

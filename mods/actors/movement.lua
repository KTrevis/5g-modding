local Patrol = require("mods.actors.patrol")
local S = require("mods.scenario-kit.scene")
local Q = require("mods.scenario-kit.quest")
local Movement = {}

-- Start each finite route on the same tick, then run the foreground
-- action. Inspect all routes together under one shared join timeout.
function Movement.parallel(routes, during, timeout)
    timeout = timeout or 240
    assert(math.type(timeout) == "integer" and timeout > 0, "invalid movement timeout")
    local pending, seen = {}, {}
    for _, route in ipairs(routes) do
        assert(route.actor or route.optional, "missing actor")
        if route.actor then
            assert(not seen[route.actor], "duplicate actor")
            seen[route.actor] = true
        end
    end
    local function stop()
        for i, actor in pairs(pending) do
            local info = actor:Inspect()
            if info and info.state == "playing" then actor:Pause() end
            pending[i] = nil
        end
    end
    S.onEnd(stop)
    for i, route in ipairs(routes) do
        local actor = route.actor
        if actor then
            local ok, why = true, nil
            if route.steps then ok, why = actor:Play(Patrol.Move.sequence(route.steps), route.options) end
            if ok then pending[i] = actor
            elseif not route.optional then
                stop()
                return false, why, i
            end
        end
    end
    if during then
        local ok, why = during()
        if ok == false then
            stop()
            return false, why, 0
        end
    end
    while next(pending) do
        for i, route in ipairs(routes) do
            local actor = pending[i]
            if actor then
                local info, why = actor:Inspect()
                if not info or info.state ~= "playing" then
                    pending[i] = nil
                    if not route.optional and (not info or info.state ~= "done") then
                        stop()
                        return false, why or (info and info.state) or "absent", i
                    end
                elseif timeout == 0 then
                    actor:Pause()
                    pending[i] = nil
                    if not route.optional then
                        stop()
                        return false, "timeout", i
                    end
                end
            end
        end
        if next(pending) then
            S.pause("synchronized walk")
            timeout = timeout - 1
        end
    end
    return true
end

function Movement.escort(spec)
    local lead = spec.headStart or 0
    assert(math.type(lead) == "integer" and lead >= 0, "invalid escort head start")
    return Movement.parallel({spec}, function()
        for _ = 1, lead do S.pause("escort head start") end
        for _, point in ipairs(spec.waypoints) do
            local ok, why = Q.player:walkTo(point[1], point[2])
            if not ok then return false, why end
        end
        return true
    end, spec.timeout)
end

return Movement --[[@as ActorMovement]]

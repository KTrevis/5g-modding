-- Only retry operations whose refusal has no side effects. Run inside Q.run.
local G = Mod.Game
return function(attempts)
    return function(action, ...)
        for _ = 1, attempts - 1 do
            local result, reason = action(...)
            if result or reason == "destination" then return result, reason end
            G.HoldDirections()
            coroutine.yield()
        end
        return action(...)
    end
end

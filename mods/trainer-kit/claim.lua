-- A victory and its receipt are independent save fields. Keep the grant
-- synchronous and do all dialogue and animation in the caller afterwards.
local function claim(state, receipt, grant)
    if state[receipt] then return true, false end
    local function commit() state[receipt] = true end
    -- The sandbox has no pcall. Never resume an interrupted grant: the
    -- receipt determines whether the next interaction should try again.
    local task = coroutine.create(grant)
    local ok, result = coroutine.resume(task, commit)
    if coroutine.status(task) ~= "dead" then
        coroutine.close(task)
        ok, result = false, "reward callback yielded"
    end
    if ok and result == true then commit() end
    if not ok then print("Reward " .. receipt .. ": " .. tostring(result)) end
    if state[receipt] then return true, true end
    return false, false
end

return claim --[[@as ClaimReward]]

local Game, Move = Mod.Game, Mod.Game.Move

-- Edit the distance or pause and save to reload the patrol.
local distance = 3
local pauseTicks = 30

local route = Move.loop({
    Move.right(distance),
    Move.wait(pauseTicks),
    Move.left(distance),
    Move.wait(pauseTicks),
    Move.up(2),
    Move.down(2),
})

---@param zone integer
---@return boolean ready
local function startPatrol(zone)
    -- Stay south of Iris's route in the NPC V2 demo.
    local guard = Game.SpawnNPC({
        id = "patrol-1",
        zone = zone,
        sprite = 4,
        x = 3,
        z = 7,
    })
    if not guard then return false end

    if guard:Play(route, { onBlocked = "wait" }) then return true end
    guard:Stop()
    return false
end

Game.OnZoneEnter(391, startPatrol)

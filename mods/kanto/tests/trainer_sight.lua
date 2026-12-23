-- Run the real SDK coroutine with a simulated field that completes each
-- animation on the next frame. The player starts facing the wrong way.
local function encounter(dir, distance, interrupt)
    local tick, marks, steps, facing = 0, 0, 0, dir
    local x, z = 10, 10
    local game = {
        Zone = function() return 451 end,
        HoldDpad = function(d) if d then facing = d end end,
        Actor = function(op, token, arg, _, tx, tz)
            if op == 15 then return 0, facing end
            if op ~= 0 then assert(token == 42) end
            local status = 0
            if op == 18 then
                if interrupt == "stale" and marks > 0 then return 3 end
                if interrupt == "wall" and steps == 1 then return 1 end
                if distance < 1 or distance > arg then return 1 end
                return 0, distance
            elseif op == 19 then
                assert(steps == 0)
                marks, status = marks + 1, 5
            elseif op == 4 then
                assert(tick >= 31 and marks == 1 and distance > 1)
                assert(tx == x + ({0,0,-1,1})[dir+1] and tz == z + ({-1,1,0,0})[dir+1])
                steps, distance, x, z, status = steps + 1, distance - 1, tx, tz, 5
            else
                assert(op == 0 or op == 3 or op == 5)
            end
            return status, 42, 0x8000, dir, x, 0, z
        end,
    }
    local _, _, field = assert(loadfile("eidos/sdk/lua/objects.lua"))(game, {}, setmetatable)
    Mod = {Game=game, Field=field}
    package.loaded["mods.actors.patrol"] = nil
    local actor = assert(require("mods.actors.patrol").SpawnNPC {id="test", zone=451, sprite=11, x=x, z=z, dir=dir})
    local scene = coroutine.create(function() return actor:ApproachPlayer(4, dir) end)
    repeat
        local ok, result = coroutine.resume(scene)
        assert(ok, result)
        if coroutine.status(scene) == "dead" then
            if result then assert(facing == (dir ~ 1) and distance == 1 and tick >= 39) end
            return result, marks, steps
        end
        tick = tick + 1
        assert(tick < 100)
    until false
end

for dir = 0, 3 do
    for distance = 1, 4 do
        local ok, marks, steps = encounter(dir, distance)
        assert(ok and marks == 1 and steps == distance - 1)
    end
end
local ok, marks, steps = encounter(1, 5)
assert(not ok and marks == 0 and steps == 0)
ok, marks, steps = encounter(2, 4, "wall")
assert(not ok and marks == 1 and steps == 1)
ok, marks, steps = encounter(0, 3, "stale")
assert(not ok and marks == 1 and steps == 0)
print("Trainer sight: mark, delays, steps, facing, range, interruption OK")

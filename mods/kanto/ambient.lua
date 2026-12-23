local Patrol = require("mods.actors.patrol")
-- Only one tile is queued at a time. A scene or a conversation prevents
-- further decisions. The normal field collision check owns every step.
local Q = require("mods.scenario-kit.quest")
local dx, dz = {[0]=0, 0, -1, 1}, {[0]=-1, 1, 0, 0}
local behaviors = {turn=true, horizontal=true, vertical=true, wander=true}

return function(spec)
    local mode, radius = spec.behavior, spec.radius or 1
    assert(behaviors[mode] and math.type(radius) == "integer" and radius >= 1 and radius <= 4,
        "Invalid movement for " .. spec.id)
    local wait, dir, seed
    -- Local state keeps ambient choices independent of game and battle RNG.
    local function random(n)
        seed = (seed * 1664525 + 1013904223) & 0xffffffff
        return (seed >> 16) % n
    end
    Q.map(spec.zone):onEnter(function()
        seed = spec.x * 65537 + spec.z * 257 + spec.zone
        wait = 45 + random(60)
        dir = mode == "horizontal" and 2 or 0
    end)
    Q.map(spec.zone):onIdle(function()
        if wait > 0 then wait = wait - 1 return end
        wait = 45 + random(75)
        local actor = Patrol.GetNPC(spec.id)
        if not actor or (spec.when and not spec.when()) then return end
        local a, p = actor:Inspect(), Q.player:position()
        if not a or a.moving or a.state == "playing" or a.state == "paused" or not p then return end
        if math.abs(p.x - a.x) + math.abs(p.z - a.z) <= 1 then return end
        if mode == "turn" then
            actor:Face(((a.dir or 0) + 1 + random(3)) % 4)
            return
        end
        if mode == "wander" then dir = random(4)
        elseif a.state == "blocked" then dir = dir ~ 1 end
        local function outside(d)
            local x, z = a.x + dx[d], a.z + dz[d]
            return x < 0 or z < 0 or math.abs(x - spec.x) > radius or math.abs(z - spec.z) > radius
        end
        if outside(dir) then dir = dir ~ 1 end
        if outside(dir) then return end
        local step = ({[0]=Patrol.Move.up, Patrol.Move.down, Patrol.Move.left, Patrol.Move.right})[dir]
        actor:Play(Patrol.Move.sequence({step(1)}))
    end)
end

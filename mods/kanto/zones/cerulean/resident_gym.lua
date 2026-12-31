if not Mod.Game.PoseDecoration then return end

local Q = require("mods.scenario-kit.quest")
local Patrol = require("mods.actors.patrol")
local gym = Q.map(464)
local swimmers, tick
local sin, cos, floor = math.sin, math.cos, math.floor

-- The west lane is only two tiles deep. Leave the swimmer at (10,13)
-- and the statues at (7,16) and (11,16) outside both circuits.
local pools = {
    {x=6, z=11, rx=343, rz=80, dx=128, dz=166, phase=0},
    {x=13, z=13, rx=361, rz=448, dx=96, dz=-112, phase=2},
}

gym:onEnter(function()
    swimmers, tick = nil, 0
end)

gym:onIdle(function()
    if not swimmers then
        swimmers = {}
        for i, p in ipairs(pools) do
            swimmers[i] = Patrol.SpawnNPC {
                id="gym-staryu-"..i, zone=464, sprite=4217,
                x=p.x, z=p.z, dir=1, decoration=true,
            }
        end
    end
    for i, actor in pairs(swimmers) do
        local p = pools[i]
        local a = tick*2*math.pi/264 + p.phase
        local dx, dz = -p.rx*sin(a), p.rz*cos(a)
        local dir = math.abs(dx) > math.abs(dz) and (dx > 0 and 3 or 2) or (dz > 0 and 1 or 0)
        actor:Pose(dir, p.dx+floor(p.rx*cos(a)), floor(-158+33*sin(4*a)), p.dz+floor(p.rz*sin(a)), true)
    end
    tick = (tick+1)%264
end)

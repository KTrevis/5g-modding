if not Mod.Game.PoseDecoration then return end

local Q = require("mods.scenario-kit.quest")
local Patrol = require("mods.actors.patrol")
local lake = Q.map(746)
local floor, sin, pi = math.floor, math.sin, math.pi
local shells, tick

-- The last water row is two tiles south of the current. Stay clear of
-- the sign on shore and stagger the three shells along the bank.
local beds = {
    {x=19, dz=42, phase=0},
    {x=21, dz=-90, phase=52},
    {x=24, dz=32, phase=108},
}

lake:onEnter(function()
    shells, tick = nil, 0
end)

lake:onIdle(function()
    if not shells then
        shells = {}
        for i, bed in ipairs(beds) do
            shells[i] = Patrol.SpawnNPC {
                zone=746, id="seafoam-shellder-"..i, sprite=4187, decoration=true,
                x=bed.x, z=18, dir=0,
            }
        end
    end
    for i, shell in pairs(shells) do
        local bed = beds[i]
        local t = (tick+bed.phase)%240
        -- The rear pose hides the tongue. Swap poses while the shell
        -- dips into the water, then pop up with the tongue extended.
        local open = t >= 24 and t < 134
        local height = (open and -36 or -68) + 10*sin(pi*t/30)
        local dip = math.min(math.abs(t-24), math.abs(t-134))
        if dip < 12 then height = height - (12-dip)*7 end
        if t >= 24 and t < 52 then height = height + 72*sin(pi*(t-24)/28) end
        shell:Pose(open and 1 or 0, 0, floor(height), bed.dz, open)
    end
    tick = (tick+1)%240
end)

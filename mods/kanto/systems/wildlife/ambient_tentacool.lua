if not Mod.Game.PoseDecoration then return end

local Q = require("mods.scenario-kit.quest")
local onVisit = require("systems.wildlife.ambient_visit")
local Patrol = require("mods.actors.patrol")
local stagger, duration = 20, 111

-- Each group surfaces at most once per visit, facing the pier or beach.
local function shoal(zone, left, top, right, bottom, dir, school)
    local route = Q.map(zone)
    local tick, swimmers, rings
    local sign = dir == 2 and 1 or -1

    local function spawn(id, sprite, tile)
        return Patrol.SpawnNPC {id=id, zone=zone, sprite=sprite, x=tile[1], z=tile[2],
            dir=dir, decoration=true}
    end

    onVisit(route, function()
        tick, swimmers, rings = nil, {}, {}
    end, function()
        if not tick then
            local p = Q.player:position()
            if not p or p.x < left or p.x > right or p.z < top or p.z > bottom then return end
            tick = 0
        end
        if tick > duration + (#school-1)*stagger then return end
        for i, tile in ipairs(school) do
            local t = tick - (i-1)*stagger
            if t == 0 then swimmers[i] = spawn("tentacool-"..i, 4169, tile) end
            local body = swimmers[i]
            if body then
                if t < 96 then
                    -- Drift toward the pier with only the bell above the waterline.
                    local depth = math.max(0, 20-t, t-76)
                    local y = -230 + 22*math.sin(t*.16) - depth*15
                    body:Pose(dir, sign*(96-2*t), math.floor(y), 0, true)
                else
                    body:Despawn()
                    swimmers[i] = nil
                end
            end
            if t == 87 and body then
                rings[i] = spawn("tentacool-ring-"..i, 0x3702, tile)
            end
            local ring = rings[i]
            if ring then
                if t >= duration then
                    ring:Despawn()
                    rings[i] = nil
                else
                    ring:Pose(t < 94 and 1 or t < 102 and 2 or 3, -96*sign, -42, 0)
                end
            end
        end
        tick = tick+1
    end)
end

shoal(524, 269,252,269,254, 2, {{271,253}, {273,254}, {272,255}}) -- Route 12
shoal(527, 280,324,281,326, 2, {{283,325}, {284,326}})           -- Route 13
shoal(740, 92,390,96,392, 3, {{91,394}, {94,395}, {96,394}})    -- Route 19
shoal(545, 123,278,125,280, 3, {{121,278}, {120,280}})           -- Vermilion
shoal(726, 52,411,54,413, 2, {{57,412}, {58,414}, {57,415}})    -- Cinnabar
shoal(813, 12,44,15,46, 3, {{9,45}, {8,46}})                    -- Four Island

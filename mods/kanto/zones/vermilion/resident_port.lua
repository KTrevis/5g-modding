local G = Mod.Game
if not G.PoseDecoration or not G.MoveProp then return end

local Q = require("mods.scenario-kit.quest")
local Patrol = require("mods.actors.patrol")
local dock = Q.map(650)
local west, east, tick, pivot
-- The easternmost crate on the back row in ss-anne-harbor. Keep the
-- gangway and the two rows in front of the workers clear.
local origin, row = 167.5, 302.5

local function worker(id, x, dir)
    return Patrol.SpawnNPC {
        zone=650, id="port-machoke-"..id, sprite=4164,
        x=x, z=302, dir=dir, decoration=true,
    }
end

dock:onEnter(function()
    west, east, tick = nil, nil, 0
    pivot = pivot or origin
end)

dock:onIdle(function()
    local p = Q.player:position()
    if not p or p.x < 152 or p.z > 316 then
        if west then
            west:Despawn()
            east:Despawn()
            west, east, tick = nil, nil, 0
            if G.MoveProp(pivot, row, origin, row) then pivot = origin end
        end
        return
    end
    if not west then
        west = worker(1, 167, 3)
        if not west then return end
        east = worker(2, 169, 2)
        if not east then
            west:Despawn()
            west = nil
            return
        end
    end

    local t = tick%144
    local u = math.min(t/112, 1)
    if tick >= 144 then u = 1-u end
    local offset = math.floor(1280*u*u*(3-2*u)+.5)
    local x = origin+1+offset/256
    if not G.MoveProp(pivot, row, x, row) then
        -- A reloaded chunk restores the crate to its original pivot.
        if pivot == origin or not G.MoveProp(origin, row, x, row) then return end
    end
    pivot = x
    local moving = t < 112
    -- Lean in on each side and crouch briefly before reversing.
    local lift = -math.max(0, 12-math.abs(t-132))*3
    west:Pose(3, offset+64, lift, 82, moving)
    east:Pose(2, offset-64, lift, 82, moving)
    tick = (tick+1)%288
end)

-- Scope a line or an exchange to its actual speaker. Resolve named actors
-- at playback time because zone changes recycle their object slots.
local Patrol = require("mods.actors.patrol")
local Q = require("mods.scenario-kit.quest")

local function direction(dx, dz, original)
    if dx == 0 and dz == 0 then return original end
    local horizontal, vertical = dx < 0 and 2 or 3, dz < 0 and 0 or 1
    -- At 45 degrees keep either valid pose, otherwise prefer the vertical.
    if math.abs(dx) > math.abs(dz) or (math.abs(dx) == math.abs(dz) and original == horizontal) then
        return horizontal
    end
    return vertical
end

local function speak(speaker, talk, ...)
    if type(speaker) == "string" then speaker = Patrol.GetNPC(speaker) end
    if not speaker then return talk(...) end
    local inspect, face = speaker.Inspect or speaker.position, speaker.Face or speaker.face
    local before = inspect(speaker)
    if not before or before.dir == nil or before.moving then return talk(...) end
    local p = Q.player:position()
    local x, z, original = before.x, before.z, before.dir
    if not (p and p.x and p.z and x and z) then return talk(...) end
    local dir = direction(p.x - x, p.z - z, original)
    if dir == original or not face(speaker, dir) then return talk(...) end
    local result = table.pack(talk(...))
    local after = inspect(speaker)
    if after and after.x == x and after.z == z and after.dir == dir and not after.moving then
        face(speaker, original)
    end
    return table.unpack(result, 1, result.n)
end

return speak --[[@as ActorSpeaker]]

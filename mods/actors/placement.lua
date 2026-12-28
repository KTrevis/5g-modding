local Patrol = require("mods.actors.patrol")
-- The SDK accepts one entry callback per zone. Retry only pending placements
-- when the field is busy, keeping already spawned actors and their bindings.
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local actors, zones = {}, {}

-- Talk bindings hold the actor handles of the current zone. Drop them on the
-- way out, or every NPC ever met stays in memory. Entering binds them again.
local bound, home = {}, nil
local function release(zone)
    if zone == home then return end
    for npc, talk in pairs(bound) do
        if npc.talk == talk then npc.talk, npc.when = nil, nil end
    end
    bound, home = {}, zone
end

function actors.onEnter(zone, callback)
    if not zones[zone] then
        local callbacks = {}
        zones[zone] = callbacks
        G.OnZoneEnter(zone, function()
            release(zone)
            local ready = true
            for _, fn in ipairs(callbacks) do
                if fn(zone) == false then ready = false end
            end
            return ready
        end)
    end
    table.insert(zones[zone], callback)
end

-- Only direct conversations turn the speaker. Sight triggers and cutscenes
-- keep their own choreography. Native NPCs use quest controls, spawned NPCs
-- already have an actor handle and must not be acquired a second time.
function actors.onTalk(npc, talk, when, actor)
    local function inspect()
        if actor then return actor:Inspect() end
        return npc:position()
    end
    local function face(dir)
        if actor then return actor:Face(dir) end
        return npc:face(dir)
    end
    npc:onTalk(function()
        local before = inspect()
        if not before or before.dir == nil then return talk(actor) end
        local p = Q.player:position()
        if not p or not p.x or not p.z then return talk(actor) end
        local x, z, original = before.x, before.z, before.dir
        local dir
        if p.x == x and p.z ~= z then dir = p.z < z and 0 or 1
        elseif p.z == z and p.x ~= x then dir = p.x < x and 2 or 3 end
        if not dir or dir == original or not face(dir) then return talk(actor) end
        talk(actor)
        local after = inspect()
        if after and after.x == x and after.z == z and after.dir == dir and not after.moving then
            face(original)
        end
    end, when)
end

function actors.place(spec, fixed)
    local map = Q.map(spec.zone)
    local source = map.trackSource and map.trackSource()
    local function refresh()
        local actor = Patrol.GetNPC(spec.id)
        if spec.when and not spec.when() then
            if actor then return actor:Despawn() end
            return
        end
        if not actor then
            local reason
            actor, reason = Patrol.SpawnNPC(spec)
            if not actor then
                if reason == "busy" or reason == "blocked" then return false end
                error(spec.id .. ": " .. tostring(reason))
            end
        end
        if not spec.talk then return end
        local info = actor:Inspect()
        if not info then return false end
        -- Object slots can be recycled after a warp or a despawn.
        local npc = map:npc(info.object)
        local function available()
            return actor:IsValid() and (not spec.when or spec.when())
        end
        if fixed then
            npc:onTalk(function() spec.talk(actor) end, available)
        else
            actors.onTalk(npc, spec.talk, available, actor)
        end
        if source then npc.source=source end
        if npc.talk then bound[npc] = npc.talk end
    end
    actors.onEnter(spec.zone, refresh)
    return refresh
end

return actors --[[@as ActorPlacement]]

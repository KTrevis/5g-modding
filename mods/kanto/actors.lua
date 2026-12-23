-- The SDK accepts one entry callback per zone. Retry only pending placements
-- when the field is busy, keeping already spawned actors and their bindings.
local Q, G = Mod.Quest(), Mod.Game
local fx = require("scene_fx")
local actors, zones = {}, {}

function actors.onEnter(zone, callback)
    if not zones[zone] then
        local callbacks = {}
        zones[zone] = callbacks
        G.OnZoneEnter(zone, function()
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

local fixed = {
    [108] = true, [110] = true, [181] = true, [196] = true, [206] = true, -- scenery
    [123] = true, [4240] = true, -- Snorlax turns only when the flute wakes it.
}

function actors.place(spec)
    if spec.behavior and spec.behavior ~= "still" then
        assert(not fixed[spec.sprite], "Scenery cannot roam: " .. spec.id)
        require("ambient")(spec)
    end
    local function refresh()
        local actor = G.GetNPC(spec.id)
        if spec.when and not spec.when() then
            if actor then return actor:Despawn() end
            return
        end
        if not actor then
            local reason
            actor, reason = G.SpawnNPC(spec)
            if not actor then
                if reason == "busy" or reason == "blocked" then return false end
                error(spec.id .. ": " .. tostring(reason))
            end
        end
        if not spec.talk then return end
        local info = actor:Inspect()
        if not info then return false end
        -- Object slots can be recycled after a warp or a despawn.
        local npc = Q.map(spec.zone):npc(info.object)
        local function available()
            return actor:IsValid() and (not spec.when or spec.when())
        end
        if fixed[spec.sprite] then
            npc:onTalk(function() spec.talk(actor) end, available)
        else
            actors.onTalk(npc, spec.talk, available, actor)
        end
    end
    actors.onEnter(spec.zone, refresh)
    return refresh
end

-- Walk beyond the camera before releasing the model. Stairs and warp pads
-- stop NPCs at the threshold. Cover the transfer, also if a route is blocked.
function actors.leave(actor, steps, transition, finish)
    local walked = Q.walk(actor, steps, 540)
    local function release()
        if finish then return finish(actor) end
        return actor:Despawn()
    end
    if walked and not transition then return release() end
    local removed
    if not fx.run(26, function(t, rect)
        local alpha = math.min(255, t * 26, (27 - t) * 26)
        rect(-256, 0, 896, 216, transition == "warp" and 0xffffff or 0, alpha)
        if t == 13 then removed = release() end
    end) then return release() end
    return removed
end

function actors.challengeOnSight(npc, id, range, dir, challenge)
    if Q.active() or not npc:sightDistance(range, dir) then return end
    Q.run(id, function()
        if npc:approachPlayer(range, dir) then challenge() end
    end)
end

return actors

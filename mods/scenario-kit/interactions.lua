local vendored = ... == "scenario_kit.interactions"
local S = vendored and require("scenario_kit.scene") or require("mods.scenario-kit.scene")
---@cast S ScenarioScheduler
local D = vendored and require("scenario_kit.dialogue") or require("mods.scenario-kit.dialogue")
local combat = vendored and require("scenario_kit.combat") or require("mods.scenario-kit.combat")
local patrol
if vendored then
    patrol = require("scenario_kit.patrol")
elseif S.hasLibrary("actors") then
    patrol = require("mods.actors.patrol")
end
local function actors()
    return assert(patrol, "declare the actors dependency to control NPCs")
end

local G, field = Mod.Game, Mod.Field
local pause, release = S.pause, S.releaseActor
local maps, player = {}, {}
local I = {player = player}

-- Wait on a spawned actor without acquiring or deleting its lease.
-- Start a route separately when the player and NPC must walk together.
function I.waitForWalk(actor, timeout)
    local remaining = timeout or 240
    assert(math.type(remaining) == "integer" and remaining > 0, "expected positive walk timeout")
    while true do
        local info, why = actor:Inspect()
        if not info then return false, why or "absent" end
        if info.state ~= "playing" then
            if info.state == "done" then return true, nil, info end
            return false, info.state or "idle", info
        end
        if remaining == 0 then
            actor:Pause()
            return false, "timeout", info
        end
        pause("walking " .. (info.id or "NPC"))
        remaining = remaining - 1
    end
end

function I.walk(actor, steps, timeout)
    local ok, why = actor:Play(actors().Move.sequence(steps))
    if not ok then return false, why end
    return I.waitForWalk(actor, timeout)
end

function player:hasItem(id) return (G.GetInventory():Count(id) or 0) > 0 end
function player:handOverItem(id) return G.GetInventory():Remove(id) end
function player:receiveItem(id, title, caption, jingle)
    if not G.GetInventory():Add(id) then return false end
    if title then D.reward(id, title, caption, jingle) end
    return true
end
function player:receivePokedex(national, title, caption, jingle)
    if not G.GivePokedex() or (national and G.NationalDexSet() ~= 0) then return false end
    if title then D.reward("pokedex", title, caption, jingle) end
    return true
end
function player:heal()
    while not G.HealParty() do pause("heal") end
end

local function acquire(npc)
    local scene = S.running()
    if G.Zone() ~= npc.zone then return nil, "unavailable" end
    while true do
        local a, why = actors().control("quest:" .. npc.zone .. ":" .. npc.id, npc.id)
        if a then scene.actor = a return a end
        if why ~= "busy" then return nil, why == "stale" and "absent" or why end
        pause("NPC " .. npc.id)
    end
end

function player:position()
    local pos = G.GetPlayer().position
    if pos then return pos end
    return nil, "unavailable"
end

local function destination(x, z, from)
    if type(x) == "table" then
        local p, why = x:position()
        if not p then return nil, why end
        -- Stop on the near side of the final leg (Z first, then X).
        if from.x ~= p.x then return p.x + (from.x < p.x and -1 or 1), p.z end
        return p.x, p.z + (from.z < p.z and -1 or 1)
    end
    assert(math.type(x) == "integer" and math.type(z) == "integer"
        and x >= 0 and x <= 32767 and z >= 0 and z <= 32767, "invalid tile")
    return x, z
end

local function travel(self, x, z, spin)
    local pos, why = self:position()
    if not pos then return false, why end
    x, z = destination(x, z, pos)
    if not x then return false, z end
    local stalled = 0
    while pos.x ~= x or pos.z ~= z do
        local dir = pos.z ~= z and (pos.z > z and 0 or 1) or (pos.x > x and 2 or 3)
        pause("walk to " .. x .. "," .. z, dir, false, spin)
        local last = pos
        pos, why = self:position()
        if not pos then return false, why end
        stalled = pos.x == last.x and pos.z == last.z and stalled + 1 or 0
        if stalled >= 90 then S.hold() return false, "blocked" end
    end
    S.hold()
    while not field.playerIdle() do pause("finish step", nil, false, spin) end
    return true
end

function player:walkTo(x, z) return travel(self, x, z, false) end
function player:spinTo(x, z) return travel(self, x, z, true) end

-- Refs outlive every visited map. Share methods to keep long sessions under
-- the Lua memory cap. The sandbox has no setmetatable.
local NPC, Map = {}, {}
local function bind(ref, methods)
    for name, method in pairs(methods) do ref[name] = method end
    return ref
end
function NPC:visibleWhen(predicate) self.visible = predicate end
function NPC:onTalk(callback, when)
    self.talk, self.when = callback, when
    local source = maps[self.zone].trackSource
    if source then self.source = source() end
end
function NPC:sightDistance(range, dir)
    if G.Zone() ~= self.zone or not G.FieldReady() then return nil, "unavailable" end
    return field.sight(self.id, range, dir)
end
function NPC:say(text) D.say(text) end
function NPC:position()
    if G.Zone() ~= self.zone or not G.FieldReady() then return nil, "unavailable" end
    return field.position(self.id)
end
function NPC:face(dir)
    local a, why = acquire(self)
    if not a then return false, why end
    local ok, err = a:Face(dir)
    release()
    return ok, err
end
function NPC:approachPlayer(range, dir)
    local a, err = acquire(self)
    if not a then return false, err end
    local ok, why = a:ApproachPlayer(range, dir)
    release()
    return ok, why
end
function NPC:walkTo(x, z)
    local a, err = acquire(self)
    if not a then return false, err end
    local pos, why = a:Inspect()
    if not pos then release() return false, why end
    x, z = destination(x, z, pos)
    if not x then release() return false, z end
    local steps, M = {}, actors().Move
    if z ~= pos.z then steps[1] = (z < pos.z and M.up or M.down)(math.abs(z - pos.z)) end
    if x ~= pos.x then steps[#steps+1] = (x < pos.x and M.left or M.right)(math.abs(x - pos.x)) end
    local ok = true
    if #steps > 0 then
        ok, err = a:Play(M.sequence(steps))
        if ok then
            repeat
                pause("NPC walk " .. self.id)
                pos, err = a:Inspect()
            until not pos or pos.state ~= "playing"
            ok = pos ~= nil and pos.state ~= "blocked" and pos.x == x and pos.z == z
            if not ok then err = err or "blocked" end
        end
    end
    release()
    return ok, err
end
function NPC:battle(trainer, name, class, music, rivals)
    assert(G.Zone() == self.zone, "unavailable")
    return combat.trainer(trainer, name, class, music, rivals)
end
function Map:npc(id)
    assert(math.type(id) == "integer" and id >= 0 and id <= 65535, "invalid NPC")
    self.actors[id] = self.actors[id] or bind({zone = self.zone, id = id}, NPC)
    return self.actors[id]
end
function Map:onEnter(fn)
    table.insert(self.entries, fn)
    if self.trackHandler then self.trackHandler("enter", #self.entries) end
end
function Map:onIdle(fn)
    self.idle = self.idle or {}
    table.insert(self.idle, fn)
    if self.trackHandler then self.trackHandler("idle", #self.idle) end
end
function Map:onStep(fn)
    table.insert(self.steps, fn)
    if self.trackHandler then self.trackHandler("step", #self.steps) end
end
function Map:onInteract(x, z, callback, when)
    assert(math.type(x) == "integer" and x >= 0 and x <= 32767, "invalid x")
    assert(math.type(z) == "integer" and z >= 0 and z <= 32767, "invalid z")
    assert(type(callback) == "function" and (when == nil or type(when) == "function"),
           "expected interaction callback and optional guard")
    self.tiles = self.tiles or {}
    local key = x * 32768 + z
    assert(not self.tiles[key], "duplicate tile interaction")
    self.tiles[key] = {callback = callback, when = when, source=self.trackSource and self.trackSource()}
end

function I.map(zone)
    assert(math.type(zone) == "integer" and zone >= 0 and zone < 65535, "invalid map")
    if maps[zone] then return maps[zone] end
    local map = bind({zone = zone, actors = {}, entries = {}, steps = {}}, Map)
    if S.inspector then S.inspector.register(zone, map) end
    maps[zone] = map
    return map
end

local function target(e)
    local map = maps[e.zone]
    return map and map.actors[e.object_id]
end
function S.hidden(e)
    local npc = target(e)
    return npc and npc.visible and not npc.visible() or false
end
-- An actor of the next zone is only shown. The tile it stands on answers.
local SPAWNED, STEP = 0x8000, {[0] = {0, -1}, {0, 1}, {-1, 0}, {1, 0}}
local function neighbor(e)
    if not e.object_id or e.object_id < SPAWNED or target(e) then return e end
    local pos, step = G.GetPlayer().position, STEP[G.GetPlayerFacing()]
    return pos and step and {zone = e.zone, x = pos.x + step[1], z = pos.z + step[2]} or e
end
function S.interact(e)
    e = neighbor(e)
    if e.object_id == nil then
        local map = maps[e.zone]
        if not map or not map.tiles or e.x < 0 or e.z < 0 then return false end
        local tile = map.tiles[e.x * 32768 + e.z]
        if not tile then return false end
        if S.active() then return true end
        local enabled = not tile.when or tile.when(e)
        if S.inspector then S.inspector.event("tile", e.x .. "," .. e.z, enabled and "accepted" or "guard", tile.source) end
        if not enabled then return false end
        return S.run("tile:" .. e.zone .. ":" .. e.x .. ":" .. e.z, function() tile.callback(e) end, tile.source)
    end
    local npc = target(e)
    if not npc or not npc.talk then return false end
    if S.active() then return true end
    local enabled = not npc.when or npc.when()
    if S.inspector then S.inspector.event("talk", tostring(e.object_id), enabled and "accepted" or "guard", npc.source) end
    if not enabled then return false end
    return S.run("talk:" .. e.zone .. ":" .. e.object_id, npc.talk, npc.source)
end

-- The low-level step search also runs while standing still or turning.
-- Track cells during scenes too, so releasing input cannot replay a step.
local lastX, lastZ
Mod.On("player.step", function(e)
    if S.blocked() or e.zone ~= S.entered then return end
    local moved = lastX and (e.x ~= lastX or e.z ~= lastZ)
    lastX, lastZ = e.x, e.z
    local map = maps[e.zone]
    if moved and not S.active() and map then
        if S.inspector then S.inspector.event("step", e.x .. "," .. e.z) end
        for _, fn in ipairs(map.steps) do fn(e) end
    end
end)

function S.enter(zone, prev, reason)
    lastX, lastZ = nil, nil
    local map = maps[zone]
    if map then
        for _, fn in ipairs(map.entries) do fn(prev, reason) end
    end
end

function S.idle(zone)
    -- Restored records and live edits can bypass native creation.
    local map = maps[zone]
    if map then
        if map.idle then
            for _, fn in ipairs(map.idle) do
                if S.active() then break end
                fn()
            end
        end
        for id, npc in pairs(map.actors) do
            if npc.visible and not npc.visible() and field.position(id) then actors().DespawnNPC(id) end
        end
    end
end

return I --[[@as ScenarioInteractions]]

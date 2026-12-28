-- Compatibility facade and declarative quest registry. The optional
-- scene, dialogue and interaction modules also work without this file.
local vendored = ... == "scenario_kit.quest"
local S = vendored and require("scenario_kit.scene") or require("mods.scenario-kit.scene")
---@cast S ScenarioScheduler
local D = vendored and require("scenario_kit.dialogue") or require("mods.scenario-kit.dialogue")
local I = vendored and require("scenario_kit.interactions") or require("mods.scenario-kit.interactions")
local combat = vendored and require("scenario_kit.combat") or require("mods.scenario-kit.combat")
local persistence = vendored and require("scenario_kit.persistence") or require("mods.scenario-kit.persistence")
local Q = {run=S.run, active=S.active, exploring=function() return S.exploring end, cancel=S.cancel, onReady=S.onReady,
    wildBattle=combat.wildBattle, attachBattle=combat.attachBattle}
for key, fn in pairs(D) do Q[key] = fn end
for key, fn in pairs(I) do Q[key] = fn end
local G, bag, player = Mod.Game, Mod.Game.GetInventory(), I.player
local stateFields = persistence(Q, S)

-- Definitions are immutable after registration. Save only lifecycle flags
-- and event counters. Inventory objectives are evaluated against the bag.
local ordered, quests, fields = {}, {}, {}
local built = false
local function get(id)
    assert(quests[id], "unknown quest " .. tostring(id))
    return quests[id]
end
local function phase(d)
    if d.read then return d.read() end
    return Q.data[d.id]
end
-- Registry order encodes quest phases without serializing save data.
function S.reportQuest()
    if built and Q.data then
        local active, flags = nil, {}
        for i, d in ipairs(ordered) do
            local state = phase(d)
            if not active and state == "ACTIVE" then active = d.id end
            if i <= 128 then flags[i] = state == "ACTIVE" and "1" or state == "REWARDED" and "2" or "0" end
        end
        return active, table.concat(flags)
    end
end
local function setPhase(d, value, result)
    if d.write then d.write(value, result) else Q.data[d.id] = value end
end
local references = {}
function Q.completed(id)
    if built then get(id) else references[id] = true end
    return function() return phase(get(id)) == "REWARDED" end
end
function Q.notCompleted(id)
    local done = Q.completed(id)
    return function() return not done() end
end
local function key(d, o) return d.id .. "." .. o.id end
local function count(d, o)
    if o.kind == "deliverItem" or o.kind == "obtainItem" then
        return bag:Count(o.item) or 0
    end
    local value = Q.data[key(d, o)]
    if o.kind == "catchSpecies" then
        local _, total = (value or ""):gsub(",", "")
        return total
    end
    return value or 0
end
function Q.status(id)
    local d = get(id)
    local current = phase(d)
    if current == "REWARDED" then return current end
    if current == "ACTIVE" then
        for _, o in ipairs(d.objectives) do
            if count(d, o) < (o.count or 1) then return "ACTIVE" end
        end
        return "COMPLETED"
    end
    for _, dep in ipairs(d.requires or {}) do
        if phase(get(dep)) ~= "REWARDED" then return "LOCKED" end
    end
    return "AVAILABLE"
end

-- Journal snapshots never expose mutable definitions, actors or callbacks.
function Q.journal(id)
    local entries = {}
    for _, d in ipairs(id and {get(id)} or ordered) do
        local status = Q.status(d.id)
        if status ~= "LOCKED" then
            local t, npc, r = d.start, d.turnIn, d.reward
            local entry = {
                id = d.id, title = d.title, description = d.description,
                status = status, objectives = {}, startZone = t.zone or t.npc.zone,
                startNpc = t.npc and t.npc.id, turnInZone = npc and npc.zone,
                turnInNpc = npc and npc.id, reward = r and {
                    kind = r.kind, title = r.title, item = r.item, count = r.count or 1,
                    national = r.national,
                },
            }
            for _, o in ipairs(d.objectives) do
                local total = o.count or 1
                local progress = 0
                if status == "REWARDED" then progress = total
                elseif status ~= "AVAILABLE" then progress = math.min(total, count(d, o)) end
                table.insert(entry.objectives, {
                    id = o.id, kind = o.kind, text = o.text, current = progress, total = total,
                    zone = o.zone or (o.npc and o.npc.zone), npc = o.npc and o.npc.id,
                    item = o.item, species = o.species, trainer = o.trainer, badge = o.badge,
                })
            end
            table.insert(entries, entry)
        end
    end
    return entries
end

local kinds = {talkTo="npc", visitMap="zone", obtainItem="item", deliverItem="item",
    defeatTrainer="trainer", battleTrainer="trainer", catchPokemon="species",
    catchSpecies=true, obtainBadge="badge", scene=true, chooseStarter=true}
local function identifier(id)
    assert(type(id) == "string" and id:match("^[%w_-]+$"), "invalid quest or objective id")
end
local function positive(n) return math.type(n) == "integer" and n > 0 end
local function actor(npc)
    assert(npc and Q.map(npc.zone):npc(npc.id) == npc, "invalid quest NPC")
end
function Q.define(d)
    assert(not built, "quest registry closed")
    identifier(d.id)
    assert(d.id ~= "_questLoaded", "reserved quest id")
    assert(not quests[d.id], "duplicate quest " .. d.id)
    if d.remindWhen then assert(type(d.remindWhen) == "function", "invalid reminder") end
    assert(type(d.title) == "string" and #d.title > 0 and #d.objectives > 0, d.id)
    assert((d.read == nil) == (d.write == nil), "provide both phase adapters")
    local t, r = d.start, d.reward
    assert(not (t.npc and (t.zone or t.step or t.from)) and not (t.from and t.step), "ambiguous trigger")
    if t.npc then actor(t.npc) else Q.map(t.zone) end
    if t.from then Q.map(t.from) end
    if d.turnIn then actor(d.turnIn) end
    if r then
        assert(d.turnIn and (r.kind == "pokedex" or
            (r.kind == "item" and positive(r.item) and positive(r.count or 1))), "invalid reward")
    end
    if t.give then assert(positive(t.give.item), "invalid start item") end
    if d.missing then
        local o = d.objectives[1]
        assert(t.give and #d.objectives == 1 and o.kind == "deliverItem"
            and o.item == t.give.item and (o.count or 1) == 1, "invalid item recovery")
    end
    if not d.read then fields[d.id] = "string" end
    local ids = {}
    local delivery = false
    for _, o in ipairs(d.objectives) do
        identifier(o.id)
        local k = key(d, o)
        assert(not ids[k] and type(o.text) == "string" and positive(o.count or 1), k)
        ids[k] = true
        local target = assert(kinds[o.kind], "unknown objective " .. tostring(o.kind))
        if target == "npc" then actor(o.npc)
        elseif target == "zone" then Q.map(o.zone)
        elseif target == "badge" then assert(math.type(o.badge) == "integer" and o.badge >= 0 and o.badge <= 7, k)
        elseif target ~= true then assert(positive(o[target]), k) end
        if o.kind == "deliverItem" then
            assert(d.turnIn and not delivery, "one delivery per turn-in")
            delivery = true
        elseif o.kind == "scene" or o.kind == "chooseStarter" then
            assert(t.scene and #d.objectives == 1 and not d.turnIn and not o.count, k)
        elseif o.kind ~= "obtainItem" then
            fields[k] = o.kind == "catchSpecies" and "string" or "number"
        end
    end
    quests[d.id], ordered[#ordered+1] = d, d
end

local function lines(dialogue)
    for _, text in ipairs(dialogue or {}) do Q.say(text) end
end
local function show(r)
    if r and r.title then Q.reward(r.item or "pokedex", r.title, r.caption, r.jingle) end
end
local function finish(d)
    if d.missing and Q.status(d.id) == "ACTIVE" then
        local item = d.start.give.item
        if not player:hasItem(item) and not player:receiveItem(item) then return lines(d.missing) end
    end
    if Q.status(d.id) ~= "COMPLETED" then return end
    if d.beforeTurnIn then d.beforeTurnIn() end
    lines(d.complete)
    if Q.status(d.id) ~= "COMPLETED" then return end
    local r = d.reward
    -- No yields between inventory checks, grant, consumption and commit.
    if r then
        if r.kind == "pokedex" then
            if not player:receivePokedex(r.national) then return lines(d.failure) end
        elseif not bag:Add(r.item, r.count or 1) then return lines(d.failure) end
    end
    for _, o in ipairs(d.objectives) do
        if o.kind == "deliverItem" and not bag:Remove(o.item, o.count or 1) then
            if r and r.kind == "item" then assert(bag:Remove(r.item, r.count or 1)) end
            return lines(d.failure)
        end
    end
    setPhase(d, "REWARDED")
    if d.onGranted then d.onGranted() end
    lines(d.granted)
    show(r)
    lines(d.after)
end
local function start(d)
    local t = d.start
    local result
    if t.scene then
        result = t.scene()
        if result == false then return end
    end
    local give = t.give
    if give and not player:hasItem(give.item) and not player:receiveItem(give.item) then
        return lines(t.full)
    end
    -- Explicit zero records an absent badge at activation. Missing data
    -- (including older saves) does not prove a new acquisition.
    for _, o in ipairs(d.objectives) do
        if o.kind == "obtainBadge" and G.BadgeHas(o.badge) == 0 then
            Q.data[key(d, o)] = 0
        end
    end
    local kind = d.objectives[1].kind
    setPhase(d, (kind == "scene" or kind == "chooseStarter") and "REWARDED" or "ACTIVE", result)
    lines(t.dialogue)
    show(give)
    lines(t.after)
    if t.onStarted then t.onStarted() end
end
local function record(d, o, species)
    local k, total = key(d, o), o.count or 1
    if count(d, o) >= total then return end
    if o.kind == "catchSpecies" then
        local seen = Q.data[k] or ""
        if ("," .. seen):find("," .. species .. ",", 1, true) then return end
        Q.data[k] = seen .. species .. ","
    else Q.data[k] = count(d, o) + 1 end
end
local function advance(match, species)
    for _, d in ipairs(ordered) do
        if phase(d) == "ACTIVE" then
            for _, o in ipairs(d.objectives) do
                if match(o) then record(d, o, species) end
            end
            if not d.turnIn and Q.status(d.id) == "COMPLETED" then setPhase(d, "REWARDED") end
        end
    end
end
local function interaction(npc, candidates)
    local fallback
    for _, d in ipairs(candidates) do
        local status = Q.status(d.id)
        if d.turnIn == npc and (status == "COMPLETED" or (status == "ACTIVE" and d.missing)) then
            return function() finish(d) end
        end
        if status == "AVAILABLE" and d.start.npc == npc then
            fallback = fallback or function() start(d) end
        elseif status == "ACTIVE" then
            for _, o in ipairs(d.objectives) do
                if o.kind == "talkTo" and o.npc == npc and count(d,o) < (o.count or 1) then
                    return function()
                        lines(o.dialogue)
                        advance(function(obj) return obj == o end)
                    end
                end
            end
        end
        if d.turnIn == npc and status ~= "REWARDED" and d.incomplete
            and (status ~= "LOCKED" or (d.remindWhen and d.remindWhen())) then
            fallback = fallback or function() lines(d.incomplete) end
        end
    end
    return fallback
end

-- Only public, detached data crosses into another mod. Rendering is optional.
local entries
if Mod.Publish then
    entries = vendored and require("scenario_kit.entries") or require("mods.scenario-kit.entries")
end
local function publish()
    if S.active() or S.blocked() then return end
    Mod.Publish("quests", entries.encode(Q.journal()))
end

function Q.register(withSpeaker)
    assert(not built, "quest registry closed")
    local visiting, done, npcs = {}, {}, {}
    local function visit(d)
        if done[d] then return end
        assert(not visiting[d], "cyclic quest dependency " .. d.id)
        visiting[d] = true
        for _, id in ipairs(d.requires or {}) do visit(get(id)) end
        done[d] = true
    end
    for _, d in ipairs(ordered) do visit(d) end
    for id in pairs(references) do get(id) end
    built = true
    if entries and Mod.Publish then Mod.On("menu.open", publish) end
    if not Q.data then Q.state{fields = fields} end
    local declared = stateFields()
    for k, kind in pairs(fields) do
        assert(declared[k] == kind, "missing quest save field " .. k .. " (" .. kind .. ")")
    end
    local autoItems, visits, badges = {}, {}, {}
    -- Preserve declaration order and turn-in priority within each NPC.
    local function index(npc, d)
        if not npc then return end
        local list = npcs[npc] or {}
        if list[#list] ~= d then list[#list+1] = d end
        npcs[npc] = list
    end
    for _, d in ipairs(ordered) do
        local t = d.start
        index(d.turnIn, d)
        for _, o in ipairs(d.objectives) do
            if o.kind == "talkTo" then index(o.npc, d) end
            if o.kind == "visitMap" then visits[o.zone] = true end
            if o.kind == "obtainBadge" then badges[o] = d end
            if o.kind == "obtainItem" and not d.turnIn then autoItems[d] = true end
        end
        local function trigger()
            if Q.status(d.id) == "AVAILABLE" then
                Q.run(d.id, function() start(d) end)
            end
        end
        if t.npc then index(t.npc, d)
        elseif t.step then
            Q.map(t.zone):onStep(function(e) if t.step(e) then trigger() end end)
        else
            Q.map(t.zone):onEnter(function(prev)
                if not t.from or prev == t.from then trigger() end
            end)
        end
    end
    for npc, candidates in pairs(npcs) do
        local old, guard, selected = npc.talk, npc.when, nil
        npc:onTalk(function()
            assert(selected, "missing quest interaction")
            -- Existing talk bindings already handle their own facing.
            if withSpeaker and selected ~= old then return withSpeaker(npc, selected) end
            return selected()
        end, function()
            selected = interaction(npc, candidates)
            if not selected and old and (not guard or guard()) then selected = old end
            return selected ~= nil
        end)
    end
    Mod.On("catch.result", function(e)
        if e.caught == 1 then
            advance(function(o) return o.kind == "catchSpecies" or
                (o.kind == "catchPokemon" and o.species == e.species) end, e.species)
        end
    end)
    Mod.On("badge.get", function(e)
        advance(function(o) return o.kind == "obtainBadge" and o.badge == e.badge end)
    end)
    Mod.On("battle.end", function(e)
        advance(function(o)
            return (o.kind == "battleTrainer" or (o.kind == "defeatTrainer" and e.outcome == G.OUTCOME_WIN))
                and o.trainer == e.trainer_id[1]
        end)
    end)
    for zone in pairs(visits) do
        Q.map(zone):onEnter(function()
            advance(function(o) return o.kind == "visitMap" and o.zone == zone end)
        end)
    end
    -- item.add is a preflight event. Only the live inventory confirms a grant.
    if next(autoItems) or next(badges) then
        S.poll = function()
            -- The dispatcher skips a busy mod during its own BadgeSet.
            for o, d in pairs(badges) do
                if Q.data[key(d, o)] == 0 and phase(d) == "ACTIVE" and G.BadgeHas(o.badge) == 1 then
                    record(d, o)
                    if not d.turnIn and Q.status(d.id) == "COMPLETED" then setPhase(d, "REWARDED") end
                end
            end
            for d in pairs(autoItems) do
                if phase(d) == "ACTIVE" and Q.status(d.id) == "COMPLETED" then
                    setPhase(d, "REWARDED")
                end
            end
        end
    end
end

return Q --[[@as ScenarioQuest]]

-- QJ1 is a public menu snapshot, separate from the Q1 save format.
-- Length-prefixed strings preserve UTF-8, NUL and punctuation. Optional
-- numeric targets use -1 for absence because NPC and badge zero are valid.
local entries = {}
local quest = "<s4s4s4s4I2i4i4i4BI4"
local objective = "<s4s4s4i8i8i4i4i8i8i8i4"
local reward = "<s4s4i8i8B"
local statuses = {AVAILABLE=true, ACTIVE=true, COMPLETED=true, REWARDED=true}

function entries.encode(list)
    if #list == 0 then return "" end
    local chunks = {"QJ1"}
    for _, e in ipairs(list) do
        local r = e.reward
        local flags = (e.description and 1 or 0) | (r and 2 or 0)
        chunks[#chunks+1] = string.pack(quest, e.id, e.title, e.status, e.description or "",
            e.startZone, e.startNpc or -1, e.turnInZone or -1, e.turnInNpc or -1, flags, #e.objectives)
        for _, o in ipairs(e.objectives) do
            chunks[#chunks+1] = string.pack(objective, o.id, o.kind, o.text, o.current, o.total,
                o.zone or -1, o.npc or -1, o.item or -1, o.species or -1, o.trainer or -1, o.badge or -1)
        end
        if r then
            local options = (r.title and 1 or 0) | (r.national == nil and 0 or r.national and 2 or 4)
            chunks[#chunks+1] = string.pack(reward, r.kind, r.title or "", r.item or -1, r.count, options)
        end
    end
    return table.concat(chunks)
end

local function optional(value)
    if value ~= -1 then return value end
end

local function read(bytes)
    local list, pos = {}, 4
    while pos <= #bytes do
        local e = {objectives={}}
        local flags, count
        e.id, e.title, e.status, e.description, e.startZone, e.startNpc, e.turnInZone,
            e.turnInNpc, flags, count, pos = string.unpack(quest, bytes, pos)
        assert(statuses[e.status] and flags <= 3 and count > 0)
        if flags & 1 == 0 then e.description = nil end
        e.startNpc, e.turnInZone, e.turnInNpc = optional(e.startNpc), optional(e.turnInZone), optional(e.turnInNpc)
        for i = 1, count do
            local o = {}
            o.id, o.kind, o.text, o.current, o.total, o.zone, o.npc, o.item, o.species,
                o.trainer, o.badge, pos = string.unpack(objective, bytes, pos)
            o.zone, o.npc, o.item = optional(o.zone), optional(o.npc), optional(o.item)
            o.species, o.trainer, o.badge = optional(o.species), optional(o.trainer), optional(o.badge)
            e.objectives[i] = o
        end
        if flags & 2 ~= 0 then
            local r = {}
            local options
            r.kind, r.title, r.item, r.count, options, pos = string.unpack(reward, bytes, pos)
            r.item = optional(r.item)
            assert(options < 6 and r.count > 0 and
                (r.kind == "pokedex" or (r.kind == "item" and r.item)) and
                (not r.item or (r.item > 0 and r.item <= 65535)))
            if options & 1 == 0 then r.title = nil end
            if options & 6 ~= 0 then r.national = options & 2 ~= 0 end
            e.reward = r
        end
        list[#list+1] = e
    end
    return list
end

function entries.decode(bytes)
    if type(bytes) ~= "string" or bytes:sub(1, 3) ~= "QJ1" then return {} end
    -- A malformed publication must not disable the consumer's menu handler.
    -- The Lua sandbox provides coroutine.resume but no pcall.
    local ok, list = coroutine.resume(coroutine.create(read), bytes)
    return ok and list or {}
end

return entries --[[@as ScenarioEntries]]

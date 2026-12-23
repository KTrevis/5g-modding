-- Each campaign loads a separate registry. Conditions read live data and
-- must be side-effect free, including when a debugger requests every gate.
local kit, ordered, byId, sources = {}, {}, {}, {}

local function identifier(id)
    assert(type(id) == "string" and id:match("^[%w_.-]+$"), "invalid progression ID")
    return id
end

-- Never drop a prerequisite after a missing array element.
local function length(list)
    local n = #list
    assert(n > 0, "empty progression list")
    for i in pairs(list) do
        assert(math.type(i) == "integer" and i >= 1 and i <= n, "invalid progression list")
    end
    for i = 1, n do assert(list[i] ~= nil, "sparse progression list") end
    return n
end

function kit.flag(state, key, label, expected)
    if expected == nil then expected = true end
    assert(type(expected) == "boolean", "expected a boolean flag")
    return {label=label, test=function() return (not not state[key]) == expected end}
end

function kit.value(state, key, expected, label)
    return {label=label, test=function() return state[key] == expected end}
end

function kit.badge(index, label)
    assert(math.type(index) == "integer" and index >= 0 and index < 8, "invalid badge index")
    return {label=label, test=function() return Mod.Game.BadgeHas(index) == 1 end}
end

function kit.badges(names, count)
    local checks = {}
    count = count or #names
    assert(math.type(count) == "integer" and count >= 1 and count <= 8, "invalid badge count")
    for i = 1, count do
        checks[i] = kit.badge(i - 1, assert(names[i], "missing badge name") .. " Badge")
    end
    return checks
end

function kit.define(id, conditions)
    assert(not byId[identifier(id)], "duplicate progression ID " .. id)
    local checks = {}
    for i = 1, length(conditions) do
        local condition = conditions[i]
        assert(type(condition.label) == "string" and condition.label ~= "" and
            type(condition.test) == "function", "invalid condition in " .. id)
        checks[i] = {label=condition.label, test=condition.test}
    end
    if Mod and Mod.SourceLocation then sources[id] = Mod.SourceLocation(1) end
    ordered[#ordered+1], byId[id] = id, checks
    return function()
        for i, condition in ipairs(checks) do
            if not condition.test() then return false, i end
        end
        return true
    end
end

function kit.inspect()
    local snapshot = {}
    for i, id in ipairs(ordered) do
        local row = {id=id, source=sources[id], ready=true, conditions={}}
        for j, check in ipairs(byId[id]) do
            local met = not not check.test()
            row.conditions[j] = {label=check.label, met=met}
            if not met then row.ready = false end
        end
        snapshot[i] = row
    end
    return snapshot
end

-- Preserve the numeric save representation. The ordered IDs are a schema:
-- changing their order requires a save migration in the importing campaign.
function kit.sequence(state, key, stages)
    local index, last = {}, length(stages)
    for i, id in ipairs(stages) do
        assert(not index[identifier(id)], "duplicate stage " .. id)
        index[id] = i
    end
    local function number(id) return assert(index[id], "unknown stage " .. tostring(id)) end
    local sequence = {}
    function sequence.reset() state[key] = 0 end
    function sequence.idle() return state[key] == 0 end
    function sequence.start() state[key] = 1 end
    function sequence.at(id) return state[key] == number(id) end
    function sequence.advance(id)
        local current = number(id)
        if state[key] ~= current or current == last then return false end
        state[key] = current + 1
        return true
    end
    return sequence
end

return kit --[[@as ProgressionKit]]

-- A binding owns no save data. A campaign supplies its own scene and map
-- hooks and the live table used by each switch.
local kit = {}

local function tile(value)
    assert(math.type(value) == "integer" and value >= 0 and value <= 32767, "invalid puzzle tile")
    return value
end

-- Keys may represent separate tracks, such as the two halves of a bridge.
-- Keep solved groups on exit and discard progress only for unfinished groups.
function kit.group(state, keys, goal)
    assert(#keys > 0 and goal ~= nil, "expected puzzle keys and a goal")
    local group = {}
    function group.solved()
        for _, key in ipairs(keys) do
            if state[key] ~= goal then return false end
        end
        return true
    end
    function group.resetIncomplete()
        if group.solved() then return end
        for _, key in ipairs(keys) do state[key] = nil end
    end
    return group
end

function kit.bind(field, onEnter)
    local puzzle = {}
    function puzzle.area(area, action)
        local x, z = tile(area.x), tile(area.z)
        local width, height = area.width or 1, area.height or 1
        local right, bottom = tile(x + width - 1), tile(z + height - 1)
        assert(width > 0 and height > 0 and type(area.name) == "string", "invalid puzzle area")
        local map = field.map(area.zone)
        if map.trackArea then map.trackArea(area) end
        map:onStep(function(e)
            if e.x < x or e.x > right or e.z < z or e.z > bottom then return end
            local enabled = not field.active() and (not area.when or area.when(e))
            if map.trackEvent then map.trackEvent("area", area.name, enabled and "accepted" or "guard") end
            if not enabled then return end
            field.run(area.name, function() action(e) end)
        end)
    end

    function puzzle.teleporter(area, dest, before)
        -- Only teleporters need World Kit. Other puzzles work independently.
        local travel = require("mods.world-kit.world").warp(dest)
        puzzle.area(area, function(e)
            if before and before(e) == false then return end
            travel()
        end)
    end

    -- The player, object and destination must line up. Let the caller
    -- supply the movement instruction and commit progress only on success.
    function puzzle.push(actor, spec)
        local dx, dz = spec.dx, spec.dz
        assert(math.type(dx) == "integer" and math.type(dz) == "integer"
            and math.abs(dx) + math.abs(dz) == 1, "expected a cardinal push")
        local x, z = tile(spec.x), tile(spec.z)
        local p = field.player:position()
        if not p or p.x ~= x - 2*dx or p.z ~= z - 2*dz then
            return false, "side"
        end
        local source = actor:Inspect()
        if not source or source.x ~= x-dx or source.z ~= z-dz then return false, "stale" end
        if spec.allow and not spec.allow() then return false, "denied" end
        local ok, why, info = field.walk(actor, spec.steps, spec.timeout)
        if not ok then return false, why end
        if not info or info.x ~= x or info.z ~= z then return false, "blocked" end
        if spec.remove and not actor:Despawn() then return false, "present" end
        return true
    end

    -- The collision mask and prompt always consult the same predicate.
    -- The map rebuilds closed props on entry, including after loading a save.
    function puzzle.gate(zone, x, z, closed, move, inspect)
        local gate = {x=tile(x), z=tile(z), closed=closed, move=move}
        function gate.block() return Mod.Game.SetTileBlocked(x, z, closed()) end
        local function restore()
            if not gate.block() then return false end
            if move and not closed() then move(0, 1) end
        end
        local map = field.map(zone)
        if onEnter then onEnter(zone, restore) else map:onEnter(restore) end
        if inspect then map:onInteract(x, z, inspect, closed) end
        return gate
    end

    -- Switches can operate opposite-facing doors on multiple floors.
    -- Only animate the active floor. Other floors read the state on entry.
    function puzzle.switch(state, key)
        local groups, switch = {}, {}
        function switch.add(zone, x, z, openOn, move, inspect)
            assert(type(openOn) == "boolean", "expected switch polarity")
            local gate = puzzle.gate(zone, x, z, function()
                return (state[key] == true) ~= openOn
            end, move, inspect)
            groups[zone] = groups[zone] or {}
            table.insert(groups[zone], gate)
            return gate
        end
        function switch.nearest(zone, x, z)
            local nearest, best = nil, math.huge
            for _, gate in ipairs(groups[zone] or {}) do
                local distance = (gate.x-x)^2 + (gate.z-z)^2
                if distance < best then nearest, best = gate, distance end
            end
            return nearest
        end
        function switch.toggle(zone)
            local doors = assert(groups[zone], "no gates on this map")
            state[key] = not state[key]
            return doors
        end
        return switch
    end
    return puzzle
end

function kit.slide(doors, frames, animate)
    local done = animate(frames, function(_, from, to)
        for _, gate in ipairs(doors) do
            if gate.move then
                if gate.closed() then gate.move(1-from, 1-to)
                else gate.move(from, to) end
            end
        end
    end)
    local applied = true
    for _, gate in ipairs(doors) do
        if not gate.block() then applied = false end
    end
    return done and applied
end

return kit --[[@as PuzzleKit]]

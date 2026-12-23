-- Campaigns own coordinates, access conditions and save keys. Register
-- nothing until the caller explicitly binds a connection, group or door.
local world = {}

local function integer(n, low, high, label)
    assert(math.type(n) == "integer" and n >= low and n <= high, "invalid " .. label)
    return n
end

local function zone(id) return integer(id, 0, 65534, "map") end
local function tile(n) return integer(n, 0, 32767, "tile") end
local function facing(dir) return integer(dir, 0, 3, "facing") end

-- Apply in order. A refused write stops the pass. Callers can reapply
-- the same barrier on the next field update, including completed tiles.
function world.block(x, z, closed, retry)
    local apply = Mod.Game.SetTileBlocked
    if retry then return retry(apply, tile(x), tile(z), closed) end
    return apply(tile(x), tile(z), closed)
end

function world.barrier(tiles, closed)
    local cells = {}
    for i, cell in ipairs(tiles) do cells[i] = {tile(cell[1]), tile(cell[2])} end
    return function()
        local blocked = closed()
        for _, cell in ipairs(cells) do
            if not Mod.Game.SetTileBlocked(cell[1], cell[2], blocked) then return false end
        end
        return true
    end
end

function world.line(x, z, length, vertical, closed)
    local cells = {}
    for i=0,integer(length,1,32768,"length")-1 do
        cells[i+1] = {x + (vertical and 0 or i), z + (vertical and i or 0)}
    end
    return world.barrier(cells, closed)
end

-- Acceptance schedules the native transition. It can cancel the current
-- scene, so commit the caller's receipt synchronously before yielding.
function world.warp(dest)
    local map, x, z = zone(dest.zone), tile(dest.x), tile(dest.z)
    local dir = facing(dest.dir == nil and 1 or dest.dir)
    local y = dest.y
    if y ~= nil then integer(y, -32768, 32767, "height") end
    local retry, accepted = dest.retry, dest.accepted
    return function(heading)
        local warp = Mod.Game.Warp
        local direction = heading == nil and dir or facing(heading)
        local ok, reason
        if retry then ok, reason = retry(warp, map, x, z, direction, y)
        else ok, reason = warp(map, x, z, direction, y) end
        if ok and accepted then accepted() end
        return ok, reason
    end
end

-- Resume a scene after a native connection only from the intended map.
function world.connection(field, from, to, arrive)
    zone(from)
    field.map(zone(to)):onEnter(function(previous)
        if previous == from then return arrive(previous) end
    end)
end

-- Persistent progress may be stale after a reload. Clear it on every
-- route event outside this group, including an unknown previous map.
function world.group(zones, outside)
    local members = {}
    assert(#zones > 0, "empty map group")
    for _, id in ipairs(zones) do
        assert(not members[zone(id)], "duplicate map in group")
        members[id] = true
    end
    local function contains(id) return members[id] == true end
    if outside then
        Mod.On("route.change", function(event)
            if not contains(event.zone) then outside(event) end
        end)
    end
    return contains
end

-- A one-way passage across a blocked tile keeps the player's facing.
-- The first return value means the interaction was handled, even if the
-- native task refused to start. The opposite side keeps its own prompt.
function world.passage(gate, dx, dz, before)
    integer(dx, -1, 1, "x direction")
    integer(dz, -1, 1, "z direction")
    assert(math.abs(dx) + math.abs(dz) == 1, "expected a cardinal direction")
    local x, z = tile(gate.x), tile(gate.z)
    local cross = world.warp {zone=gate.zone, x=x-dx, z=z-dz}
    return function(position)
        if not position or (position.x-x)*dx + (position.z-z)*dz ~= 1 then return false end
        if before then before() end
        return true, cross(position.dir)
    end
end

-- A multi-tile opening shares one persistent lock. Reacquire actors on
-- every use, because their handles cannot survive a map reload.
function world.door(spec, place, find)
    local key, state = spec.key, spec.state
    assert(type(key) == "string" and key ~= "" and type(state) == "table", "missing door state")
    local width = integer(spec.width or 1, 1, 16, "door width")
    local map, x, z = zone(spec.zone), tile(spec.x), tile(spec.z)
    local dir = facing(spec.dir or 1)
    local dx, dz = spec.vertical and 0 or 1, spec.vertical and 1 or 0
    tile(x + (width-1)*dx)
    tile(z + (width-1)*dz)
    local function id(i) return (spec.id or key) .. "-" .. i end
    local function closed() return not state[key] end
    local function unlock()
        if not closed() or not spec.allow() then return end
        state[key] = true
        for i = 1, width do
            local actor = find(id(i))
            if actor then actor:Despawn() end
        end
        if spec.opened then spec.opened() end
    end
    for i = 1, width do
        place {zone=map, id=id(i), x=x+(i-1)*dx, z=z+(i-1)*dz,
            sprite=spec.sprite, dir=dir, when=closed, talk=unlock}
    end
end

return world --[[@as WorldKit]]

-- One actor pool per consumer. Native tokens are scoped to that mod.
local game, Patrol = Mod.Game, {}

local function integer(n, min, max, label)
    if math.type(n) ~= "integer" or n < min or n > max then
        error("invalid " .. label .. " (expected integer " .. min .. ".." .. max .. ")", 3)
    end
    return n
end

local function step(dir)
    return function(count)
        return {dir = dir, count = integer(count, 1, 65535, "step count")}
    end
end
Patrol.Move = {up = step(0), down = step(1), left = step(2), right = step(3), wait = step(4)}

function Patrol.Move.sequence(steps) return {mode = "sequence", actions = steps} end

function Patrol.Move.run(dir, tiles)
    return {dir = integer(dir, 0, 3, "direction"), count = integer(tiles, 1, 65535, "tiles"), run = true}
end

local function validSprite(sprite)
    return sprite > 0 and (sprite < 162 or (sprite > 177 and sprite < 0xdf)
            or (sprite >= 0x1000 and sprite < 0x1236)
            or (sprite >= 0x2000 and sprite < 0x200a)
            or (sprite >= 0x3000 and sprite <= 0x3eff))
end

local function validate(spec)
    local zone = integer(spec.zone, 0, 65535, "zone")
    local sprite = integer(spec.sprite, 1, 65535, "sprite")
    if not validSprite(sprite) then
        error("unknown or zone-dependent NPC sprite", 2)
    end
    local x0 = integer(spec.x, 0, 32767, "x")
    local z0 = integer(spec.z, 0, 32767, "z")
    return zone, sprite, x0, z0
end

local dx, dz = {0, 0, -1, 1, 0}, {-1, 1, 0, 0, 0}
local function compile(plan, x0, z0)
    local x, z, route = 0, 0, {}
    -- Plain step lists retain the original closed-loop behavior.
    if type(plan) ~= "table" then error("expected route steps", 2) end
    local loop = plan.mode == nil or plan.mode == "loop"
    if not loop and plan.mode ~= "sequence" then error("invalid route mode", 2) end
    local steps = plan.mode == nil and plan or plan.actions
    if type(steps) ~= "table" or #steps == 0 then error("expected a nonempty route", 2) end
    for i = 1, #steps do
        local action = steps[i]
        if type(action) ~= "table" then error("invalid step " .. i, 2) end
        local d = integer(action.dir, 0, 4, "direction")
        local n = integer(action.count, 1, 65535, "step count")
        x, z = x + dx[d+1] * n, z + dz[d+1] * n
        if x0 then
            integer(x0 + x, 0, 32767, "route x")
            integer(z0 + z, 0, 32767, "route z")
            route[i] = {dir = d, count = n, run = action.run == true}
        end
    end
    if loop and (x ~= 0 or z ~= 0) then
        error(("Loop ends at offset (%d, %d). Return to the start or use Move.sequence."):format(x, z), 3)
    end
    if not x0 then return end
    return {steps = route, loop = loop, at = 1, done = 0}
end

function Patrol.Move.loop(steps)
    local plan = {mode = "loop", actions = steps}
    -- Check closure at load time, before a live actor supplies the origin.
    compile(plan)
    return plan
end

local SPAWN, NATIVE, NEXT, READ, STEP = "spawn", "native", "next", "read", "step"
local FACE, TELEPORT, STOP, DESPAWN = "face", "teleport", "stop", "despawn"
local GUEST, STAYS, ROAMS = "guest", 0x20000, 0x40000
local DESPAWN_NATIVE, OPEN_DOOR, LEASE_SIGHT, ALERT = "despawnNative", "openDoor", "sight", "alert"
local OK, STALE, MOVING = 0, 3, 5
local reasons = {"blocked", "busy", "stale", "full", "moving"}
local actors = {}
local watched, watchlist = {}, {}

local function request(a, op, dir, run, x, z)
    if actors[a.id] ~= a then return "stale" end
    local status, _, _, facing, gx, gy, gz = game.Actor(op, a.token, dir, run and 1 or 0, x, z)
    if status == STALE or op == STOP or (op == DESPAWN and status == OK) then actors[a.id] = nil end
    if status == OK or status == MOVING then
        a.x, a.y, a.z, a.dir = gx, gy, gz, facing
        if a.nextZone and game.Zone() == a.nextZone then
            a.zone, a.nextZone = a.nextZone, nil
        end
    end
    return reasons[status]
end

local function start(a, route, options)
    local policy = route.loop and "wait" or "stop"
    if options ~= nil then
        assert(type(options) == "table", "expected route options")
        if options.onBlocked ~= nil then policy = options.onBlocked end
        assert(policy == "wait" or policy == "stop", "expected onBlocked = 'wait' or 'stop'")
    end
    route.onBlocked = policy
    a.route, a.paused, a.result = route, false, nil
    return true
end

-- Reuse the game's terrain, height and intervening actor checks.
local function sight(op, key, range, dir)
    local status, distance = game.Actor(op, key, integer(range, 1, 255, "sight range"),
        dir == nil and 4 or integer(dir, 0, 3, "direction"))
    if status == OK then return distance end
    if status == 1 then return nil, "unseen" end
    return nil, status == STALE and "absent" or "unavailable"
end

local function hold(frames)
    for _ = 1, frames do
        game.HoldDirections()
        coroutine.yield()
    end
end

local function attach(id, op, key, dir, x, z, nextZone, flags)
    assert(type(id) == "string" and #id > 0 and #id <= 64, "expected NPC id (1..64 bytes)")
    if Patrol.GetNPC(id) then return nil, "duplicate" end
    local status, token, object, facing, gx, gy, gz = game.Actor(op, key, dir, (nextZone and nextZone + 1 or 0) + (flags or 0), x, z)
    if status ~= OK then return nil, reasons[status] end
    local a = {id=id, token=token, object=object, x=gx, y=gy, z=gz, dir=facing,
               kind=op == "decoration" and "decoration" or op == SPAWN and "avatar" or "native", zone=game.Zone(), sprite=key, nextZone=nextZone}
    actors[id] = a
    local ref = {}
    a.ref = ref
    function ref:IsValid()
        return request(a, READ) ~= "stale"
    end
    function ref:Inspect()
        local err = request(a, READ)
        if err and err ~= "moving" then return nil, err end
        local r = a.route
        return {id=id, kind=a.kind, object=object, zone=a.zone, x=a.x, y=a.y, z=a.z, dir=a.dir,
                state=a.paused and "paused" or (r and "playing" or a.result or "idle"),
                step=r and r.at, completed=r and r.done, moving=err == "moving"}
    end
    function ref:Play(plan, options)
        local err = request(a, READ)
        if err then return false, err end
        return start(a, compile(plan, a.x, a.z), options)
    end
    function ref:Run(direction, tiles)
        return self:Play(Patrol.Move.sequence({Patrol.Move.run(direction, tiles)}))
    end
    -- Show the native trainer exclamation without starting a pursuit.
    function ref:Alert()
        local err = request(a, READ)
        if err then return false, err end
        err = request(a, ALERT, a.dir, false, a.x, a.z)
        return not err or err == "moving", err
    end
    -- Visual offsets in 1/256 tiles for non-solid scenery.
    function ref:Pose(direction, dx, dy, dz, animate)
        if actors[id] ~= a then return false, "stale" end
        local status = game.PoseDecoration(token, direction, dx, dy, dz, animate)
        return status == OK, reasons[status]
    end
    function ref:Face(direction)
        local err = request(a, FACE, integer(direction, 0, 3, "direction"))
        return not err, err
    end
    function ref:SightDistance(range, direction)
        if actors[id] ~= a or a.route then return nil, "unavailable" end
        return sight(LEASE_SIGHT, a.token, range, direction)
    end
    -- EVENT_TRAINER_EYE: mark, delay, walk to the near tile, face each other.
    -- Poll each ACMD separately so a new obstacle cannot be walked through.
    function ref:ApproachPlayer(range, direction)
        local distance, why = self:SightDistance(range, direction)
        if not distance then return false, why end
        local dir = direction or a.dir
        if not self:Face(dir) then return false, "busy" end
        local function command(op, x, z)
            local err = request(a, op, dir, false, x, z)
            for _ = 1, 240 do
                if err ~= "moving" then break end
                hold(1)
                err = request(a, READ)
            end
            return not err and a.x == x and a.z == z, err
        end
        local ok, err = command(ALERT, a.x, a.z)
        if not ok then return false, err end
        hold(30)
        for remaining = distance, 2, -1 do
            if self:SightDistance(range, dir) ~= remaining then return false, "blocked" end
            ok, err = command(STEP, a.x + dx[dir+1], a.z + dz[dir+1])
            if not ok then return false, err end
        end
        hold(8)
        for _ = 1, 24 do
            if self:SightDistance(1, dir) ~= 1 then return false, "blocked" end
            if game.GetPlayerFacing() == (dir ~ 1) then
                game.HoldDirections()
                return true
            end
            game.HoldDirections(dir ~ 1)
            coroutine.yield()
        end
        game.HoldDirections()
        return false, "busy"
    end
    function ref:OpenDoor()
        local err = request(a, OPEN_DOOR)
        return not err, err
    end
    function ref:ExitDoor()
        local err = request(a, OPEN_DOOR, 0, true)
        return not err, err
    end
    function ref:Teleport(tx, tz)
        local err = request(a, TELEPORT, a.dir, false, integer(tx, 0, 32767, "x"), integer(tz, 0, 32767, "z"))
        if not err then a.route, a.paused, a.result = nil, false, nil end
        return not err, err
    end
    local function pause(value)
        if not ref:IsValid() then return false, "stale" end
        if not a.route then return false, "idle" end
        a.paused = value
        return true
    end
    function ref:Pause() return pause(true) end
    function ref:Resume() return pause(false) end
    function ref:Stop()
        local err = request(a, STOP)
        if not err then a.stopped = true end
        return not err, err
    end
    function ref:Despawn()
        local err = request(a, DESPAWN)
        return not err, err
    end
    function ref:On(event, callback)
        assert(event == "movement.done" or event == "sequence.done", "unknown NPC event")
        assert(type(callback) == "function", "expected callback")
        a[event] = callback
    end
    function ref:Snapshot()
        local err = request(a, READ)
        if err then return nil, err end
        if a.kind ~= "avatar" then return nil, "native" end
        return string.pack("<c4I2I2I2I2B", "NPC1", a.zone, a.sprite, a.x, a.z, a.dir) .. id
    end
    return ref
end

function Patrol.SpawnNPC(spec)
    local zone, sprite, x, z = validate(spec)
    if zone ~= game.Zone() then return nil, "zone" end
    if spec.decoration and not game.PoseDecoration then return nil, "unavailable" end
    if spec.nextZone ~= nil then integer(spec.nextZone, 0, 65535, "nextZone") end
    return attach(spec.id, spec.decoration and "decoration" or SPAWN, sprite, integer(spec.dir or 1, 0, 3, "direction"), x, z, spec.nextZone,
        watched[spec] and STAYS + (spec.behavior and spec.behavior ~= "still" and ROAMS or 0))
end

-- Show a placed NPC from the zones next to the player's, and keep it in view
-- after its zone is left. The engine checks that both are on one map.
function Patrol.Watch(spec)
    -- SpawnNPC reports an invalid entry when its zone opens.
    -- Wildlife scripts move their decorations themselves.
    if watched[spec] or spec.decoration or math.type(spec.sprite) ~= "integer" or not validSprite(spec.sprite)
        or math.type(spec.x) ~= "integer" or math.type(spec.z) ~= "integer" then return end
    watched[spec] = true
    watchlist[#watchlist+1] = spec
end

local GUEST_TICKS, GUEST_X, GUEST_Z, LEAVES = 8, 34, 24, 0x10000
local shown = {}
local guestTicks = 0
local function showGuests()
    guestTicks = guestTicks - 1
    if guestTicks > 0 or #watchlist == 0 then return end
    guestTicks = GUEST_TICKS
    local player, zone = game.GetPlayer().position, game.Zone()
    if not player then return end
    for _, spec in ipairs(watchlist) do
        if spec.zone ~= zone and math.abs(spec.x - player.x) <= GUEST_X
            and math.abs(spec.z - player.z) <= GUEST_Z then
            local here = not spec.when or spec.when()
            if here or shown[spec] then
                game.Actor(GUEST, spec.sprite, spec.dir or 1, spec.zone + (here and 0 or LEAVES), spec.x, spec.z)
            end
            shown[spec] = here or nil
        end
    end
end

function Patrol.RestoreNPC(bytes)
    if type(bytes) ~= "string" or #bytes < 14 or #bytes > 77 or bytes:sub(1,4) ~= "NPC1" then
        return nil, "invalid"
    end
    local zone, sprite, x, z, dir = string.unpack("<I2I2I2I2B", bytes, 5)
    if not validSprite(sprite) or x > 32767 or z > 32767 or dir > 3 then return nil, "invalid" end
    return Patrol.SpawnNPC({zone=zone, sprite=sprite, x=x, z=z, dir=dir, id=bytes:sub(14)})
end

function Patrol.ControlNPC(id, object)
    return attach(id, NATIVE, integer(object, 0, 32767, "object"))
end

function Patrol.DespawnNPC(object)
    local status = game.Actor(DESPAWN_NATIVE, integer(object, 0, 32767, "object"))
    return status == OK, reasons[status]
end

function Patrol.GetNPC(id)
    local a = actors[id]
    if a and a.ref:IsValid() then return a.ref end
end

function Patrol.ListNPCs()
    local list, cursor = {}, 0
    for _, a in pairs(actors) do
        if a.kind == "avatar" then list[#list+1] = a.ref:Inspect() end
    end
    while true do
        local status, nextIndex, object, dir, x, y, z = game.Actor(NEXT, cursor)
        if status ~= OK then break end
        cursor = nextIndex
        local row = {kind="native", object=object, dir=dir, x=x, y=y, z=z, zone=game.Zone()}
        for _, a in pairs(actors) do
            if a.kind == "native" and a.object == object then row = a.ref:Inspect() or row end
        end
        list[#list+1] = row
    end
    return list
end

local RETRY_TICKS = 15

local function advance(a)
    local err = request(a, READ)
    local r = a.route
    if err or not r or a.paused then return end
    if r.retry then
        r.retry = r.retry - 1
        if r.retry > 0 then return end
        r.retry = nil
    end
    local step = r.steps[r.at]
    if r.pending then
        r.pending = false
        r.done = r.done + 1
    end
    if r.done < step.count then
        if step.dir == 4 then
            r.done = r.done + 1
            if r.done < step.count then return end
        else
            local d = step.dir
            err = request(a, STEP, d, step.run, a.x + dx[d+1], a.z + dz[d+1])
            if err == "moving" then r.pending = true; return end
            if err ~= "blocked" then return end
            if r.onBlocked == "wait" then
                r.retry = RETRY_TICKS
                return
            end
        end
    end
    -- Commit before notifying. A callback can replace the route or stop its actor.
    local at, result = r.at, err or "done"
    local finished = err or (at == #r.steps and not r.loop)
    if finished then a.route, a.result = nil, result
    else r.at, r.done = at % #r.steps + 1, 0 end
    local movement, sequence = a["movement.done"], a["sequence.done"]
    if movement then movement(a.ref, result, at) end
    if finished and sequence then sequence(a.ref, result, at) end
end

function Patrol.control(name, id) return attach(name, "scene", id) end

Mod.Field.OnActorUpdate(function()
    local batch = {}
    for _, a in pairs(actors) do batch[#batch+1] = a end
    table.sort(batch, function(a,b) return a.token < b.token end)
    for _, a in ipairs(batch) do advance(a) end
    showGuests()
end)

return Patrol --[[@as Actors]]

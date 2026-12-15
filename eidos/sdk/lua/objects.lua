-- Embedded at build time. Only this library receives setmetatable.
local game, sdk, proxy = ...
for k, v in pairs(game) do sdk[k] = v end

local function index(n)
    assert(math.type(n) == "integer" and n >= 1, "expected a one-based index")
    return n - 1
end

local function readonly(_, key)
    error("read-only property: " .. tostring(key), 2)
end

local fields = {}
for name, id in pairs(sdk) do
    local suffix = name:match("^MON_FIELD_(.+)")
    if suffix then
        local key = suffix:lower():gsub("_(%l)", string.upper)
        fields[key] = id
    end
end

local function pokemon(ref, get, set)
    if not ref then return nil end
    local methods = {}
    function methods:IsValid() return get(ref, sdk.MON_FIELD_PERSONALITY) ~= nil end
    function methods:Release() return sdk.MonRelease(ref) == 0 end
    function methods:TakeItem() return sdk.MonTakeItem(ref) == 0 end
    function methods:Recalculate() return sdk.MonRecalc(ref) == 0 end
    function methods:ToBox(box) return sdk.MonToBox(ref, box and index(box)) == 0 end
    function methods:Withdraw() return sdk.MonWithdraw(ref) == 0 end
    return proxy({}, {
        __index = function(_, k)
            if fields[k] then return get(ref, fields[k]) end
            return methods[k]
        end,
        __newindex = function(_, k, value)
            if not fields[k] or set(ref, fields[k], value) ~= 0 then
                error("invalid Pokemon write or stale reference: " .. tostring(k), 2)
            end
        end,
    })
end

function game.GetPartyMember(slot)
    return pokemon(sdk.PartyRef(index(slot)), sdk.PartyGet, sdk.PartySet)
end

function game.GetParty()
    local party = {}
    for i = 1, sdk.PartyCount() do party[i] = game.GetPartyMember(i) end
    return party
end

function game.GetBoxMember(box, slot)
    return pokemon(sdk.BoxRef(index(box), index(slot)), sdk.BoxGet, sdk.BoxSet)
end

function game.GetBox(box)
    if index(box) >= sdk.BoxCount() then return nil end
    local slots = {}
    for i = 1, 30 do slots[i] = game.GetBoxMember(box, i) end
    return slots
end

function game.GetBattler(side, slot)
    assert(side == "player" or side == "opponent", "invalid battle side")
    return pokemon(sdk.BattleRef(side == "player" and 0 or 1, index(slot)), sdk.BattleGet, sdk.BattleSet)
end

function game.GetPlayer()
    return proxy({}, {
        __index = function(_, k)
            if k == "name" then return sdk.PlayerName() end
            if k == "money" then return sdk.Money() end
            if k == "zone" then return sdk.Zone() end
            if k == "badges" then return sdk.BadgeCount() end
            if k == "position" then
                local x, y, z = sdk.PlayerPos()
                if x then return {x = x, y = y, z = z} end
            end
        end,
        __newindex = function(_, k, value)
            if k ~= "money" then readonly(nil, k) end
            assert(sdk.MoneySet(value) == 0, "cannot change player money")
        end,
    })
end

local bag = {}
function bag:Count(id)
    local n = sdk.ItemCount(id)
    if n and n >= 0 then return n end
    return nil
end
function bag:Add(id, count) return sdk.ItemAdd(id, count or 1) == 0 end
function game.GetInventory() return bag end

local function record(id, get, keys)
    if id == 0 or get(id, 0) == nil then return nil end
    return proxy({}, {
        __index = function(_, k)
            if k == "id" then return id end
            if keys[k] then
                local v = get(id, keys[k])
                if k == "priority" and v and v >= 0x80000000 then return v - 0x100000000 end
                return v
            end
        end,
        __newindex = readonly,
    })
end

local species = {
    hp = 0, atk = 1, def = 2, speed = 3, spatk = 4, spdef = 5, type1 = 6, type2 = 7,
    catchRate = 8, baseExp = 9, genderRatio = 20, growth = 23, eggGroup1 = 24, eggGroup2 = 25,
    ability1 = 26, ability2 = 27, hiddenAbility = 28, height = 37, weight = 38,
}
local moves = {type = 0, category = 2, power = 3, accuracy = 4, pp = 5, priority = 6}
function game.GetSpecies(id) return record(id, sdk.SpeciesValue, species) end
function game.GetMove(id) return record(id, sdk.MoveValue, moves) end
function game.GetItem(id) return record(id, sdk.ItemValue, {pocket = 5}) end
function game.ShowMessage(text) return sdk.Message(text) == 0 end
function game.Ask(text, tag) return sdk.ConfirmAsk(text, tag) end

-- Compile the route once. Only the live frame callback touches the game.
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
game.Move = {up = step(0), down = step(1), left = step(2), right = step(3), wait = step(4)}

function game.Move.loop(steps) return {mode = "loop", actions = steps} end
function game.Move.sequence(steps) return {mode = "sequence", actions = steps} end

local defined = false
function game.Patrol(spec)
    assert(not defined, "one patrol per mod")
    local zone = integer(spec.zone, 0, 65535, "zone")
    local sprite = integer(spec.sprite, 1, 65535, "sprite")
    if not (sprite < 162 or (sprite > 177 and sprite < 0xdf)
            or (sprite >= 0x1000 and sprite < 0x1236)
            or (sprite >= 0x2000 and sprite < 0x200a)) then
        error("unknown or zone-dependent patrol sprite", 2)
    end
    local x0 = integer(spec.x, 0, 32767, "x")
    local z0 = integer(spec.z, 0, 32767, "z")
    local dx, dz = {0, 0, -1, 1, 0}, {-1, 1, 0, 0, 0}
    local x, z, route = x0, z0, {}
    -- Plain step lists retain the original closed-loop behavior.
    local plan = spec.steps
    if type(plan) ~= "table" then error("expected patrol steps", 2) end
    local loop = plan.mode == nil or plan.mode == "loop"
    if not loop and plan.mode ~= "sequence" then error("invalid route mode", 2) end
    local steps = plan.mode == nil and plan or plan.actions
    if type(steps) ~= "table" or #steps == 0 then error("expected a nonempty route", 2) end
    for i = 1, #steps do
        local action = steps[i]
        if type(action) ~= "table" then error("invalid step " .. i, 2) end
        local d = integer(action.dir, 0, 4, "direction")
        local n = integer(action.count, 1, 65535, "step count")
        x = integer(x + dx[d+1] * n, 0, 32767, "route x")
        z = integer(z + dz[d+1] * n, 0, 32767, "route z")
        route[i] = {dir = d, count = n}
    end
    if loop and (x ~= x0 or z ~= z0) then
        error(("Loop ends at (%d, %d). Return to (%d, %d) or use Move.sequence."):format(x, z, x0, z0), 2)
    end
    defined = true
    x, z = x0, z0
    local at, remaining, delay, facing, active = 1, 0, 0, 1, false
    return function()
        if sdk.Zone() ~= zone then
            if active then sdk.PatrolStop(); active = false end
            return
        end
        local status = sdk.Patrol(sprite, facing, x0, z0, x, z)
        if not status then return end
        active = true
        if status == 1 then
            x, z, at, remaining, delay = x0, z0, 1, 0, 0
        end
        if delay > 0 then delay = delay - 1; return end
        local action = route[at]
        if not action then return end -- Hold the last tile until the actor respawns.
        if action.dir == 4 then
            delay = action.count - 1
        else
            facing = action.dir
            x, z = x + dx[facing+1], z + dz[facing+1]
            if remaining == 0 then remaining = action.count end
            remaining = remaining - 1
            delay = 15 -- one tile at the native avatar walking speed
        end
        if remaining == 0 then
            at = at + 1
            if loop and at > #route then at = 1 end
        end
    end
end
return game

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

local field = {startSafari = sdk.WildBattle, safari = sdk.Safari, safariFishing = sdk.SafariFishing,
    selectParty = sdk.SelectParty,
    catalog = sdk.Catalog, tutorial = sdk.Tutorial, ghost = sdk.Ghost, dexPage = sdk.DexPage}
game.SelectParty, game.Catalog, game.Tutorial, game.Ghost, game.DexPage = nil, nil, nil, nil, nil
game.ItemName, game.ItemLabel = sdk.ItemLabel, nil
local fields = {}
for name, id in pairs(sdk) do
    local suffix = name:match("^MON_FIELD_(.+)")
    if suffix then
        local key = suffix:lower():gsub("_(%l)", string.upper)
        fields[key] = id
    end
end

-- Names use a single game unit per character. Never truncate an input or
-- pass the game's control codes through the native string setters.
local function nameUnits(name, limit)
    if type(name) ~= "string" or #name > limit * 3 or not utf8.len(name) then return nil end
    local units = {}
    for _, code in utf8.codes(name) do
        if code < 32 or (code >= 127 and code < 160) or code >= 0xf000 or #units == limit then return nil end
        units[#units+1] = code
    end
    if #units > 0 then return units end
end

local function decodeName(units)
    if units then return utf8.char(table.unpack(units)) end
    return nil
end

local function pokemon(ref, get, set)
    if not ref then return nil end
    local methods = {}
    function methods:IsValid() return get(ref, sdk.MON_FIELD_PERSONALITY) ~= nil end
    function methods:Name()
        return decodeName(sdk.MonName(ref))
    end
    function methods:Rename(text)
        local units = nameUnits(text, 10)
        return units ~= nil and sdk.MonRename(ref, units) == 1
    end
    function methods:Trade(offer)
        local trainer = nameUnits(offer.trainer, 7)
        local nickname = nameUnits(offer.nickname, 10)
        if not trainer or (offer.nickname ~= nil and not nickname) then return false end
        if sdk.MonTrade(ref, offer.wanted, offer.species, offer.trainerId,
                        trainer, nickname, offer.female) ~= 1 then return false end
        if field.waitTrade then field.waitTrade() end
        return true
    end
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

function tp(zone)
    assert(math.type(zone) == "integer" and zone >= 0 and zone < 65535, "tp: expected a zone ID (0..65534)")
    local result = sdk.Teleport(zone)
    assert(result ~= -1, "tp: unknown or unsupported zone " .. zone)
    assert(result == 1, "tp: wait until the field is ready")
    return true
end

function game.StartGameClear() return sdk.GameClear() == 1 end
game.PixelScreen = sdk.PixelScreen
game.FieldOverlay, game.PlayCry = sdk.FieldOverlay, sdk.PlayCry
function game.PlaySound(seq) return sdk.PlaySound(seq) == 1 end
function game.FieldMusic() return sdk.FieldMusic() end
function game.MusicBusy()
    local busy = sdk.MusicBusy()
    if busy ~= nil then return busy == 1 end
    return nil
end
function game.ChangeMusic(seq, fadeOut, fadeIn)
    return sdk.ChangeMusic(seq, fadeOut or 6, fadeIn or 6) == 1
end

function game.FieldReady() return sdk.FieldReady() == 1 end
function game.SetWaterCurrent(x, z, width, height, dir)
    return sdk.SetWaterCurrent(x, z, width, height, dir)
end
function game.SetCaveDarkness(enabled) return sdk.SetCaveDarkness(enabled) end
-- Publish a complete snapshot so loading another save also removes locked regions.
local catalog, byZone, badgeFields, regionData = {}, {}, {}, nil
function game.SetRegions(regions, data)
    -- Read the existing engine banks before reordering or removing regions.
    -- The caller may have already edited the original list in place.
    if regionData then game.SyncRegionBadges(regionData) end
    local nextFields, nextCatalog = {}, {}
    assert(#regions > 0 and #regions <= sdk.REGION_MAX, "invalid region count")
    local native
    local format = "<c24c24I2I2c" .. (8*sdk.REGION_TOWNS) .. "I2I2c" .. (2*sdk.REGION_ZONES) .. "I2"
    local records, keys, zones, dex, owners, banks = {}, {}, {}, {}, {}, {}
    for _, region in ipairs(regions) do
        local key, label = region.id, region.name
        assert(key:match("^[a-z0-9_-]+$") and #key < 24 and not keys[key], "invalid region ID")
        assert(#label > 0 and #label < 24 and not label:find("%z"), "invalid region label")
        keys[key] = true
        if region.native then
            assert(region.native == true and not native, "only one cartridge region is supported")
            native = key
        end
        local towns = region.towns or {}
        assert(#towns <= sdk.REGION_TOWNS, "too many destinations")
        local rows, bits = {}, 0
        local entry = {index=#records, bits={}}
        nextCatalog[key] = entry
        for j, town in ipairs(towns) do
            assert(not zones[town.zone], "duplicate landing zone")
            zones[town.zone] = true
            local bit = town.bit or (1 << (j-1))
            assert(bit > 0 and bit <= 0x80000000 and bit & (bit-1) == 0 and bits & bit == 0, "invalid visit bit")
            bits = bits | bit
            entry.bits[j] = bit
            if not region.native then assert(town.x and town.z, "missing landing cell") end
            local mask = region.visits and (data[region.visits] or region.initialVisits) or region.visited
            local visited = (mask or 0) & bit ~= 0
            rows[j] = string.pack("<I2I2I2I2", town.zone, town.x or 0, town.z or 0, visited and 1 or 0)
        end
        local ids, packed = {}, {}
        for _, zone in ipairs(region.zones or {}) do
            assert(zone >= 0 and zone < 65535 and not owners[zone], "invalid or overlapping region zone")
            owners[zone] = key
            ids[#ids+1] = zone
        end
        assert(#ids <= sdk.REGION_ZONES, "too many zones")
        table.sort(ids)
        for i, zone in ipairs(ids) do packed[i] = string.pack("<I2", zone) end
        for _, town in ipairs(towns) do assert(owners[town.zone] == key, "landing outside region") end
        if region.badges then
            assert(not banks[region.badges], "duplicate badge bank")
            banks[region.badges] = true
            nextFields[#records+1] = region.badges
        end
        local badges = region.badges and (data[region.badges] or 0) or 65535
        assert(not region.badges or (#ids > 0 and badges >= 0 and badges < (1 << sdk.REGION_BADGES)), "invalid regional badges")
        if region.dex then
            assert(region.dex:match("^[a-z0-9_-]+$") and #region.dex < 24, "invalid catalog ID")
            dex[#dex+1] = region.dex .. "\0"
        end
        records[#records+1] = string.pack(format, key, label,
            region.travel == true and 1 or 0, #towns, table.concat(rows), #ids, badges, table.concat(packed), region.native and 1 or 0)
    end
    -- Validate and commit maps and catalogs in a single engine call.
    local catalogs = table.concat(dex)
    assert(sdk.SetMapRegions(table.concat(records) .. catalogs, #catalogs) == 1, "regional data rejected")
    catalog, byZone, badgeFields, regionData = nextCatalog, owners, nextFields, data
    return true
end
function game.GetRegionForZone(zone) return byZone[zone] end
function game.GetRegion() return byZone[game.Zone()] end
function game.SetRegionVisits(key, mask)
    local entry = catalog[key]
    if not entry then return false end
    local flags = 0
    for j, bit in ipairs(entry.bits) do
        if mask & bit ~= 0 then flags = flags | (1 << (j-1)) end
    end
    return sdk.RegionState(entry.index, flags) ~= nil
end
function game.SyncRegionBadges(data)
    for i, key in pairs(badgeFields) do
        data[key] = assert(sdk.RegionState(i-1))
    end
end
function game.SetCustomFly(enabled)
    return sdk.CustomFly(enabled) == 1
end
function game.TakeFlyRequest()
    local slot = sdk.TakeFly()
    if slot and slot > 0 then return slot end
end
function game.StartFieldMoveCutIn(slot) return sdk.StartFieldMoveCutIn(slot) end
function game.OpenShop(mode)
    assert(mode == nil or mode == "buy" or mode == "sell", "expected buy or sell")
    return sdk.OpenShop(mode == "sell" and 1 or 0) == 1
end

function game.OpenPC() return sdk.OpenPC() == 1 end
function game.OpenStarterCase() return sdk.StarterOpen() == 1 end
function game.TakeStarterChoice()
    local choice = sdk.StarterResult()
    if choice and choice > 0 then return choice end
end
function game.StartWildBattle(species, level, music)
    assert(math.type(species) == "integer" and species >= 1, "expected a positive species ID")
    assert(math.type(level) == "integer" and level >= 1 and level <= 100, "expected level 1..100")
    return sdk.WildBattle(species, level, nil, music) == 1
end
function game.DefineTrainer(name, class, party, defeat, ai, rate)
    local row = sdk.DefineTrainer(name, class, party, defeat, ai, rate)
    if row and row > 0 then return row end
    return nil, "unavailable"
end
function game.StartTrainerDuel(id, name, class) return sdk.TrainerDuel(id, name, class) == 1 end
function game.SetPokedexRegions(regions) return sdk.SetPokedexRegions(regions) == 1 end
function game.GivePokedex() return sdk.GivePokedex() == 1 end
function game.HealParty() return sdk.HealParty() == 1 end

function game.AddPartyMember(species, level)
    return sdk.PartyAdd(species, level) == 1
end

function game.GivePokemon(species, level)
    local result = sdk.Gift(species, level)
    if result == 1 then return "party" end
    if result == 2 then return "box" end
    return nil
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
            if k == "name" then return decodeName(sdk.PlayerName()) end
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
function bag:Remove(id, count) return sdk.ItemRemove(id, count or 1) == 1 end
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
function game.HoldDirections(direction) sdk.HoldDpad(direction) end
function game.ShowMessage(text) return sdk.Message(text) == 0 end
function game.Ask(text, tag) return sdk.ConfirmAsk(text, tag) end
function game.TextInput(title, limit, kind)
    return sdk.TextInput(title, limit or 10, kind or 0)
end
function game.Choose(prompt, options, cursor)
    return sdk.Choose(prompt, options, cursor or 1)
end
function game.TakeChoice(ticket) return sdk.TakeChoice(ticket) end

local function integer(n, min, max, label)
    if math.type(n) ~= "integer" or n < min or n > max then
        error("invalid " .. label .. " (expected integer " .. min .. ".." .. max .. ")", 3)
    end
    return n
end

local daycareErrors = {"empty", "occupied", "stale", "last", "egg", "full", "funds"}
local function daycareReason(code)
    return daycareErrors[-(code or 0)] or "unavailable"
end
function game.GetDaycare()
    local code, species, level, gained, price, pid = sdk.DaycareInfo()
    if code ~= 1 then return nil, daycareReason(code) end
    return {species=species, level=level, gained=gained, price=price, personality=pid}
end
function game.DepositDaycare(slot, personality)
    local code = sdk.DaycareDeposit(integer(slot, 1, 6, "slot") - 1,
                                    integer(personality, 0, 0xffffffff, "personality"))
    if code == 1 then return true end
    return false, daycareReason(code)
end
function game.WithdrawDaycare(personality, price)
    local code = sdk.DaycareWithdraw(integer(personality, 0, 0xffffffff, "personality"),
                                     integer(price, 0, 0xffffffff, "price"))
    if code and code > 0 then return code end
    return nil, daycareReason(code)
end

-- A warp rebuilds the native object table even within the same zone.
-- Rebind zone-local actors after that transition, never on a refused warp.
local reenter
function game.Warp(zone, x, z, dir, y)
    integer(zone, 0, 65534, "zone")
    integer(x, 0, 32767, "x")
    integer(z, 0, 32767, "z")
    integer(dir, 0, 3, "direction")
    if y ~= nil then integer(y, -32768, 32767, "height") end
    local result = sdk.Warp(zone, x, z, dir, y)
    if result == 1 then
        reenter = zone == sdk.Zone() and zone or nil
        return true
    end
    return false, result == -1 and "destination" or "unavailable"
end

local function step(dir)
    return function(count)
        return {dir = dir, count = integer(count, 1, 65535, "step count")}
    end
end
game.Move = {up = step(0), down = step(1), left = step(2), right = step(3), wait = step(4)}

function game.Move.sequence(steps) return {mode = "sequence", actions = steps} end

function game.Move.run(dir, tiles)
    return {dir = integer(dir, 0, 3, "direction"), count = integer(tiles, 1, 65535, "tiles"), run = true}
end

local function validSprite(sprite)
    return sprite > 0 and (sprite < 162 or (sprite > 177 and sprite < 0xdf)
            or (sprite >= 0x1000 and sprite < 0x1236)
            or (sprite >= 0x2000 and sprite < 0x200a))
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

function game.Move.loop(steps)
    local plan = {mode = "loop", actions = steps}
    -- Check closure at load time, before a live actor supplies the origin.
    compile(plan)
    return plan
end

local SPAWN, NATIVE, NEXT, READ, STEP, FACE, TELEPORT, STOP, DESPAWN = 0,1,2,3,4,5,6,7,8
local DESPAWN_NATIVE, OPEN_DOOR, LEASE_SIGHT, ALERT = 9, 17, 18, 19
local OK, STALE, MOVING = 0, 3, 5
local reasons = {"blocked", "busy", "stale", "full", "moving"}
local actors = {}

local function request(a, op, dir, run, x, z)
    if actors[a.id] ~= a then return "stale" end
    local status, _, _, facing, gx, gy, gz = sdk.Actor(op, a.token, dir, run and 1 or 0, x, z)
    if status == STALE or op == STOP or (op == DESPAWN and status == OK) then actors[a.id] = nil end
    if status == OK or status == MOVING then
        a.x, a.y, a.z, a.dir = gx, gy, gz, facing
        if a.nextZone and sdk.Zone() == a.nextZone then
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
    local status, distance = sdk.Actor(op, key, integer(range, 1, 255, "sight range"),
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

local function attach(id, op, key, dir, x, z, nextZone)
    assert(type(id) == "string" and #id > 0 and #id <= 64, "expected NPC id (1..64 bytes)")
    if game.GetNPC(id) then return nil, "duplicate" end
    local status, token, object, facing, gx, gy, gz = sdk.Actor(op, key, dir, nextZone and nextZone + 1 or 0, x, z)
    if status ~= OK then return nil, reasons[status] end
    local a = {id=id, token=token, object=object, x=gx, y=gy, z=gz, dir=facing,
               kind=op == SPAWN and "avatar" or "native", zone=sdk.Zone(), sprite=key, nextZone=nextZone}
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
        return self:Play(game.Move.sequence({game.Move.run(direction, tiles)}))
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

function game.SpawnNPC(spec)
    local zone, sprite, x, z = validate(spec)
    if zone ~= sdk.Zone() then return nil, "zone" end
    if spec.nextZone ~= nil then integer(spec.nextZone, 0, 65535, "nextZone") end
    return attach(spec.id, SPAWN, sprite, integer(spec.dir or 1, 0, 3, "direction"), x, z, spec.nextZone)
end

function game.RestoreNPC(bytes)
    if type(bytes) ~= "string" or #bytes < 14 or #bytes > 77 or bytes:sub(1,4) ~= "NPC1" then
        return nil, "invalid"
    end
    local zone, sprite, x, z, dir = string.unpack("<I2I2I2I2B", bytes, 5)
    if not validSprite(sprite) or x > 32767 or z > 32767 or dir > 3 then return nil, "invalid" end
    return game.SpawnNPC({zone=zone, sprite=sprite, x=x, z=z, dir=dir, id=bytes:sub(14)})
end

function game.ControlNPC(id, object)
    return attach(id, NATIVE, integer(object, 0, 32767, "object"))
end

function game.DespawnNPC(object)
    local status = sdk.Actor(DESPAWN_NATIVE, integer(object, 0, 32767, "object"))
    return status == OK, reasons[status]
end

function game.GetNPC(id)
    local a = actors[id]
    if a and a.ref:IsValid() then return a.ref end
end

function game.ListNPCs()
    local list, cursor = {}, 0
    for _, a in pairs(actors) do
        if a.kind == "avatar" then list[#list+1] = a.ref:Inspect() end
    end
    while true do
        local status, nextIndex, object, dir, x, y, z = sdk.Actor(NEXT, cursor)
        if status ~= OK then break end
        cursor = nextIndex
        local row = {kind="native", object=object, dir=dir, x=x, y=y, z=z, zone=sdk.Zone()}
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

local entries, entered = {}, nil

function game.OnZoneEnter(zone, callback)
    integer(zone, 0, 65535, "zone")
    assert(type(callback) == "function", "expected zone callback")
    assert(not entries[zone], "zone callback already registered")
    sdk.WatchZones()
    entries[zone] = callback
end

local function update(reset)
    if reset then entered, reenter = nil, nil end
    local batch = {}
    for _, a in pairs(actors) do batch[#batch+1] = a end
    table.sort(batch, function(a,b) return a.token < b.token end)
    for _, a in ipairs(batch) do advance(a) end

    if not next(entries) then return end
    local zone = sdk.Zone()
    if reenter then
        if zone == reenter and not game.FieldReady() then return end
        entered, reenter = nil, nil
    end
    if zone == entered then return end
    entered = nil
    local callback = entries[zone]
    if not callback then return end
    -- NEXT distinguishes a busy field from a ready field with no native actors.
    local status = sdk.Actor(NEXT, 0)
    if status ~= OK and status ~= STALE then return end
    entered = zone
    if callback(zone) == false then entered = nil end
end

local PLAYER_IDLE, LOOKUP, SCENE = 10, 11, 12
local SIGHT, BARRIER, FACING = 13, 14, 15
local CAMERA, MOVE_PROP = 16, 20
local function propCoord(v)
    assert(type(v) == "number" and v >= 0 and v <= 32767, "expected a map coordinate")
    return math.floor(v * 256 + 0.5)
end
function game.MoveProp(x, z, toX, toZ)
    local tx, tz = propCoord(toX), propCoord(toZ)
    return sdk.Actor(MOVE_PROP, propCoord(x), propCoord(z), tx % 256 + (tz % 256) * 256,
                     tx // 256, tz // 256) == OK
end
function game.GetCameraTarget()
    local status, owned, remaining, _, x, _, z = sdk.Actor(CAMERA, 0)
    if status == OK then return {x=x, z=z, owned=owned == 1, remaining=remaining} end
    return nil
end
function game.FocusCamera(x, z, frames)
    integer(x, 0, 32767, "x")
    integer(z, 0, 32767, "z")
    local status = sdk.Actor(CAMERA, 1, integer(frames or 0, 0, 65535, "frames"), 0, x, z)
    return status == OK
end
function game.FollowPlayer()
    return sdk.Actor(CAMERA, 2) == OK
end

function game.GetPlayerFacing()
    local status, facing = sdk.Actor(FACING)
    if status == OK then return facing end
    return nil
end

function game.SetTileCollision(x, z, mode)
    integer(x, 0, 32767, "x")
    integer(z, 0, 32767, "z")
    local policy = ({default=0, solid=1, open=2})[mode]
    assert(policy, "expected default, solid or open")
    local status = sdk.Actor(BARRIER, policy, 0, 0, x, z)
    return status == OK, reasons[status]
end

function game.SetTileBlocked(x, z, blocked)
    assert(type(blocked) == "boolean", "expected blocked boolean")
    return game.SetTileCollision(x, z, blocked and "solid" or "default")
end

function field.resetRegions()
    if next(catalog) then assert(sdk.SetMapRegions("", 0) == 1, "failed to clear regions") end
    catalog, byZone, badgeFields, regionData = {}, {}, {}, nil
end
function field.sight(id, range, dir) return sight(SIGHT, id, range, dir) end
function field.spin(dir) sdk.HoldDpad(dir, true) end
function field.playerIdle() return sdk.Actor(PLAYER_IDLE) == OK end
function field.position(id)
    local status, _, _, dir, x, y, z = sdk.Actor(LOOKUP, id)
    if status == OK then return {x=x, y=y, z=z, dir=dir} end
    return nil, status == STALE and "absent" or "unavailable"
end
function field.control(name, id) return attach(name, SCENE, id) end
return game, update, field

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

local field = {startBattle = sdk.WildBattle, attachBattle = sdk.AttachBattle, battleTurn = sdk.BattleTurn,
    selectParty = sdk.SelectParty, catalog = sdk.Catalog, dexPage = sdk.DexPage}
game.WildBattle, game.AttachBattle, game.BattleTurn = nil, nil, nil
game.SelectParty, game.Catalog, game.DexPage = nil, nil, nil
game.ItemName, game.ItemLabel = sdk.ItemLabel, nil
game.MoveName = sdk.MoveName
game.SeenSpeciesName = sdk.SeenSpeciesName
game.PlayerSex = nil
function game.DexSighting(species)
    return sdk.DexSighting(species) == 1
end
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
game.FieldTimer, game.RecordBoard = sdk.FieldTimer, sdk.RecordBoard
game.FieldOverlay, game.PlayCry = sdk.FieldOverlay, sdk.PlayCry
game.PlaceName = sdk.PlaceName

-- Pack one frame of a mod's window. Each call appends an element and the
-- engine draws them in order with the game's font, icons and theme.
local PANEL = "<BBi2i2i2i2I4I4I2xs1"
local KEYS = {A=0, B=1, Select=2, Start=3, Right=4, Left=5, Up=6, Down=7, R=8, L=9, X=10, Y=11, LR=12}
local ALIGN = {left=0, center=1, right=2}
local panel = {}
panel.__index = panel
local function put(self, op, flags, x, y, w, h, color, color2, id, text)
    self[#self+1] = PANEL:pack(op, flags, x//1, y//1, w//1, h//1, color, color2, id, text or "")
end
function panel:fill(x, y, w, h, color, alpha) put(self, 0, alpha or 255, x, y, w, h, color, 0, 0) end
function panel:box(x, y, w, h, color, edge, corner, alpha)
    put(self, 1, alpha or 255, x, y, w, h, color, edge, corner or 5)
end
function panel:text(x, y, text, color, spec)
    spec = spec or {}
    assert(#text < 256, "panel text exceeds 255 bytes")
    put(self, 2, assert(ALIGN[spec.align or "left"], "invalid alignment"), x, y, spec.width or 0, 0,
        color, spec.shadow or 0x424242, 0, text)
end
function panel:pokemon(x, y, species, form, silhouette)
    put(self, 3, (form or 0) & 63 | (silhouette and 128 or 0), x, y, 0, 0, silhouette or 0, 0, species)
end
function panel:types(x, y, species, form) put(self, 4, (form or 0) & 63, x, y, 0, 0, 0, 0, species) end
function panel:key(x, y, key, label, spec)
    spec = spec or {}
    put(self, 5, 0, x, y, spec.width or 0, spec.height or 0, spec.color or 0x181818, spec.edge or 0x525252,
        assert(KEYS[key], "unknown key"), label)
end
function panel:hit(id, x, y, w, h)
    assert(id >= 1 and id <= 65535, "expected a region ID 1..65535")
    put(self, 6, 0, x, y, w, h, 0, 0, id)
end
function panel:ball(x, y) put(self, 7, 0, x, y, 0, 0, 0, 0, 0) end
function panel:line(x, y, x2, y2, color, alpha) put(self, 8, alpha or 255, x, y, x2, y2, color, 0, 0) end
function panel:shade(x, y, w, h, top, bottom, light) put(self, 9, light or 0, x, y, w, h, top, bottom, 0) end
local function icon(self, op, x, y, id, silhouette)
    put(self, op, silhouette and 128 or 0, x, y, 0, 0, silhouette or 0, 0, id)
end
function panel:item(x, y, item, silhouette) icon(self, 10, x, y, item, silhouette) end
function panel:badge(x, y, slot, silhouette) icon(self, 11, x, y, slot, silhouette) end
function panel:picture(x, y, spec)
    assert(#spec.archive == 7, "expected a numbered archive")
    put(self, 12, (spec.scale or 1) & 7 | (spec.silhouette and 128 or 0), x, y, spec.columns or 0, spec.rows or 0,
        spec.palette or 0, spec.silhouette or 0, spec.member, spec.archive)
end
function panel:blur() put(self, 13, 0, 0, 0, 0, 0, 0, 0, 0) end
function panel:show(take)
    -- The keys kept from the game: all of them, none, or the ones named.
    local mask = take == true and 0 or 0xfff
    if type(take) == "table" then
        mask = 0
        for _, key in ipairs(take) do mask = mask | 1 << assert(KEYS[key], "unknown key") end
    end
    local buttons, hit, width, height, top, wheel = sdk.FieldPanel(table.concat(self), mask)
    if not buttons then return nil end
    return {buttons=buttons, hit=hit > 0 and hit or nil, width=width, height=height, top=top, wheel=wheel}
end
function game.FieldPanel() return proxy({}, panel) end

-- The live table, already changed by seasons and mods. The order of the
-- kinds and the shares of each slot are the game's own.
local GROUND = {20, 20, 10, 10, 10, 10, 5, 5, 4, 4, 1, 1}
local WATER, FISHING = {60, 30, 5, 4, 1}, {40, 40, 15, 4, 1}
local KINDS = {{"grass", GROUND}, {"darkGrass", GROUND}, {"shakingGrass", GROUND},
    {"surf", WATER}, {"ripple", WATER}, {"fishing", FISHING}, {"fishingRipple", FISHING}}
function game.WildEncounters(rod)
    local data, weights = sdk.WildTable(rod)
    if not data then return nil end
    local result, pos, casts = {}, 9, FISHING
    if weights > 0 then
        -- Four seven-bit shares, the last slot takes the rest.
        casts = {}
        for i = 1, 4 do casts[i] = weights >> 7*(i-1) & 127 end
        casts[5] = math.max(0, 100 - casts[1] - casts[2] - casts[3] - casts[4])
    end
    for i, kind in ipairs(KINDS) do
        local slots, rate = {}, data:byte(i)
        for j, share in ipairs(kind[2] == FISHING and casts or kind[2]) do
            local mon, low, high
            mon, low, high, pos = ("<I2BB"):unpack(data, pos)
            slots[j] = {species=mon & 2047, form=mon >> 11, minLevel=low, maxLevel=high, share=share}
        end
        if rate > 0 then result[kind[1]] = {rate=rate, slots=slots} end
    end
    return result
end
local METHODS = {grass=0, darkGrass=1, surf=2, fishing=3, floor=4}
function game.StartWildSpot(method, nearest, farthest, roll)
    local started, x, z, sound = sdk.WildSpot(assert(METHODS[method], "unknown encounter method"),
        nearest or 3, farthest or 8, roll or math.random(0, 0x7ffffffe))
    if started then return x, z, sound end
    return nil
end
function game.WildSpotActive()
    local active, x, y = sdk.WildSpot(-1)
    if active and x ~= -1 then return true, x/1000, y/1000 end
    return active == true
end
function game.StopWildSpot() sdk.WildSpot(-2) end
function game.WildGround()
    local _, ground = sdk.WildSpot(-3)
    return ({"grass", "floor"})[ground]
end
function game.SpeciesAbility(species, form, slot) return sdk.AbilityLabel(species, form, slot) end
function game.ClockHour() return sdk.ClockHour() end
-- Local Gregorian day number (1 = January 1, 1 CE).
function game.ClockDay() return sdk.ClockDay() end
function game.ClockWeekday() return sdk.ClockWeekday() end
game.SetLook = sdk.SetLook
game.LookShown = sdk.LookShown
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
local sheetSize = {[8]=0, [16]=1, [32]=2, [64]=3}
function game.SetWaterCurrent(x, z, width, height, dir, period, sheetWidth, sheetHeight)
    assert(period and period ~= 0, "expected current period 1..255")
    return sdk.SetWaterCurrent(x, z, width, height, dir, period,
        assert(sheetSize[sheetWidth], "invalid sheet width"),
        (assert(sheetSize[sheetHeight], "invalid sheet height")))
end
game.SetRadialLight = sdk.SetRadialLight
-- Marshal a resolved map snapshot. Keep the native struct layout private.
function field.setMapRegions(regions)
    assert(#regions <= sdk.REGION_MAX, "too many regions")
    local format = "<c24c24I2I2c" .. (8*sdk.REGION_TOWNS) .. "I2I2c" .. (2*sdk.REGION_ZONES) .. "I2I2c" .. (10*sdk.REGION_MARKERS)
    local records, dex = {}, {}
    for i, region in ipairs(regions) do
        local key, label = region.id, region.name
        assert(key:match("^[a-z0-9_-]+$") and #key < 24, "invalid region ID")
        assert(#label > 0 and #label < 24 and not label:find("%z"), "invalid region label")
        local rows, packed = {}, {}
        local towns, zones = region.towns or {}, region.zones or {}
        assert(#towns <= sdk.REGION_TOWNS and #zones <= sdk.REGION_ZONES, "map capacity exceeded")
        for j, town in ipairs(towns) do
            rows[j] = string.pack("<I2I2I2I2", town.zone, town.x or 0, town.z or 0, town.visited and 1 or 0)
        end
        for j, zone in ipairs(zones) do packed[j] = string.pack("<I2", zone) end
        if region.dex then
            assert(region.dex:match("^[a-z0-9_-]+$") and #region.dex < 24, "invalid catalog ID")
            dex[#dex+1] = region.dex .. "\0"
        end
        local points = {}
        assert(not region.points or #region.points <= sdk.REGION_MARKERS, "too many map points")
        for j, p in ipairs(region.points or {}) do
            points[j] = string.pack("<I2I2I2BBBB", p.zone, p.rank, p.focusedRank, p.destination or 0,
                p.style, p.size, p.radius)
        end
        local badges = region.badges
        assert(not badges or (badges >= 0 and badges < (1 << sdk.REGION_BADGES)), "invalid regional badges")
        records[i] = string.pack(format, key, label, region.flyMask or 0, #towns,
            table.concat(rows), #zones, badges or 65535, table.concat(packed), region.native and 1 or 0,
            #points, table.concat(points))
    end
    local catalogs = table.concat(dex)
    return sdk.SetMapRegions(table.concat(records) .. catalogs, #catalogs) == 1
end
field.regionState = sdk.RegionState
field.mapMarkers = sdk.MapMarkers
field.setMapRoamers = sdk.SetMapRoamers
function game.DisableSeasons(zones)
    for i = 1, #zones, 64 do -- a region can hold more zones than one request
        if sdk.DisableSeasons({table.unpack(zones, i, math.min(i+63, #zones))}) ~= 1 then return false end
    end
    return true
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

function game.RepelSteps() return sdk.Repel() end
function game.UseRepel(item)
    assert(math.type(item) == "integer" and item > 0, "expected a Repel item")
    return sdk.Repel(item) == 1
end
function game.SetMoveReminder(enabled) return sdk.MoveReminder(enabled) == 1 end

function game.OpenPC() return sdk.OpenPC() == 1 end
function game.OpenStarterCase() return sdk.StarterOpen() == 1 end
function game.TakeStarterChoice()
    local choice = sdk.StarterResult()
    if choice and choice > 0 then return choice end
end
function game.StartWildBattle(species, level, music, traits)
    assert(math.type(species) == "integer" and species >= 1, "expected a positive species ID")
    assert(math.type(level) == "integer" and level >= 1 and level <= 100, "expected level 1..100")
    return sdk.WildBattle(species, level, nil, music, traits) == 1
end
function game.DefineTrainer(name, class, party, defeat, ai, rate, double)
    local row = sdk.DefineTrainer(name, class, party, defeat, ai, rate, double)
    if row and row > 0 then return row end
    return nil, "unavailable"
end
function game.CopyTrainer(name, source, slots, lines, class, seed)
    local row = sdk.CopyTrainer(name, source, slots, lines, class, seed)
    if row and row > 0 then return row end
    return nil, "unavailable"
end
function game.StartTrainerDuel(id, name, class, music, rivals) return sdk.TrainerDuel(id, name, class, music, rivals) == 1 end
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
            if k == "sex" then return sdk.PlayerSex() end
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
function bag:IsHeld(id)
    local held = sdk.ItemHeld(id)
    if held ~= nil then return held == 1 end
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
function game.GiveEgg(species)
    return sdk.GiftEgg(species) == 1
end
function game.DaycareEggReady()
    return sdk.DaycareEgg(0) == 1
end
function game.ReceiveDaycareEgg()
    return sdk.DaycareEgg(1) == 1
end
function game.DeclineDaycareEgg()
    return sdk.DaycareEgg(2) == 1
end
function game.GetDaycare(pair, boarder)
    local code, species, level, gained, price, pid, compatibility, name =
        sdk.DaycareInfo(pair == true, integer(boarder or 1, 1, 2, "boarder") - 1)
    if code ~= 1 then return nil, daycareReason(code) end
    return {species=species, level=level, gained=gained, price=price, personality=pid,
            compatibility=compatibility, name=decodeName(name)}
end
function game.DepositDaycare(slot, personality, pair)
    local code = sdk.DaycareDeposit(integer(slot, 1, 6, "slot") - 1,
                                    integer(personality, 0, 0xffffffff, "personality"), pair == true)
    if code == 1 then return true end
    return false, daycareReason(code)
end
function game.WithdrawDaycare(personality, price, pair, boarder)
    local code = sdk.DaycareWithdraw(integer(personality, 0, 0xffffffff, "personality"),
                                     integer(price, 0, 0xffffffff, "price"), pair == true,
                                     integer(boarder or 1, 1, 2, "boarder") - 1)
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

-- Expose only actor operations. Other services sharing the native dispatch
-- (camera, terrain, player) have their own bounds and dedicated accessors.
local actorOps = {spawn=0, native=1, next=2, read=3, step=4, face=5, teleport=6,
    stop=7, despawn=8, despawnNative=9, scene=12, openDoor=17, sight=18, alert=19, decoration=22, guest=24}
function game.Actor(operation, key, direction, flags, x, z)
    local op = assert(actorOps[operation], "unknown actor operation")
    if op == 22 then
        integer(key, 1, 65535, "sprite")
        integer(direction, 0, 3, "direction")
        integer(x, 0, 32767, "x")
        integer(z, 0, 32767, "z")
    elseif op == 0 then
        integer(key, 1, 65535, "sprite")
        -- The next zone plus one, then 0x20000 (stays in view) and 0x40000 (roams).
        integer(flags or 0, 0, 0x7ffff, "spawn flags")
    elseif op == 24 then
        integer(key, 1, 65535, "sprite")
        -- The zone, then 0x10000 once its condition no longer holds.
        integer(flags, 0, 0x1ffff, "zone")
    elseif op == 1 or op == 9 or op == 12 then
        integer(key, 0, 32767, "object")
    elseif op == 2 then
        integer(key, 0, 65535, "actor cursor")
    elseif op == 18 then
        integer(direction, 1, 255, "sight range")
        integer(flags, 0, 4, "direction")
    end
    if op == 0 or op == 4 or op == 6 or op == 24 then
        integer(x, 0, 32767, "x")
        integer(z, 0, 32767, "z")
    end
    if op == 0 or op == 4 or op == 5 or op == 6 or op == 24 then
        integer(direction, 0, 3, "direction")
    end
    return sdk.Actor(op, key, direction, flags, x, z)
end
function game.PoseDecoration(token, direction, x, height, z, animate)
    integer(direction, 0, 3, "direction")
    integer(x, -32768, 32767, "x offset")
    integer(z, -32768, 32767, "z offset")
    return sdk.Actor(23, token, direction + (animate and 4 or 0), integer(height, -32768, 32767, "height") + 32768, x, z)
end
local NEXT, OK, STALE = 2, 0, 3
local reasons = {"blocked", "busy", "stale", "full", "moving"}
local actorUpdate
function field.OnActorUpdate(callback)
    assert(type(callback) == "function" and not actorUpdate, "expected one actor update callback")
    actorUpdate = callback
end

-- Reuse the game's terrain, height and intervening actor checks.
local function sight(op, key, range, dir)
    local status, distance = sdk.Actor(op, key, integer(range, 1, 255, "sight range"),
        dir == nil and 4 or integer(dir, 0, 3, "direction"))
    if status == OK then return distance end
    if status == 1 then return nil, "unseen" end
    return nil, status == STALE and "absent" or "unavailable"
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
    if actorUpdate then actorUpdate() end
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

local PLAYER_IDLE, LOOKUP = 10, 11
local SIGHT, BARRIER, FACING = 13, 14, 15
local CAMERA, MOVE_PROP = 16, 20
local function propCoord(v)
    assert(type(v) == "number" and v >= 0 and v <= 32767, "expected a map coordinate")
    return math.floor(v * 256 + 0.5)
end
function game.MoveProp(x, z, toX, toZ, elevation)
    local tx, tz = propCoord(toX), propCoord(toZ)
    -- Low bytes hold the fractional destination. A zero high word keeps
    -- the original unfiltered lookup for existing mods.
    local packed = tx % 256 + (tz % 256) * 256
    if elevation ~= nil then
        local y = math.floor(elevation * 256 + 0.5)
        assert(y > -32768 and y < 32768, "prop elevation out of range")
        packed = packed | ((y + 32768) << 16)
    end
    return sdk.Actor(MOVE_PROP, propCoord(x), propCoord(z), packed, tx // 256, tz // 256) == OK
end
function game.GetCameraTarget()
    local status, owned, remaining, _, x, part, z = sdk.Actor(CAMERA, 0)
    if status == OK then
        return {x=x, z=z, fineX=x + (part >> 8 & 255)/256, fineZ=z + (part & 255)/256,
            owned=owned == 1, remaining=remaining}
    end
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

function game.TileCollision(x, z, dir)
    local status, mask = sdk.Actor(21, integer(dir, 0, 3, "direction"), 0, 0,
        integer(x, 0, 32767, "x"), integer(z, 0, 32767, "z"))
    if status == OK then return mask end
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

function field.sight(id, range, dir) return sight(SIGHT, id, range, dir) end
function field.spin(dir) sdk.HoldDpad(dir, true) end
function field.playerIdle() return sdk.Actor(PLAYER_IDLE) == OK end
function field.position(id)
    local status, _, _, dir, x, y, z = sdk.Actor(LOOKUP, id)
    if status == OK then return {x=x, y=y, z=z, dir=dir} end
    return nil, status == STALE and "absent" or "unavailable"
end
return game, update, field

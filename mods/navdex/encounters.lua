-- What lives in the current zone. The game's loaded table comes first, so
-- every region and every table changed by a mod works without a list here.
-- A campaign that rolls its own encounters publishes them (README.md).
local G = Mod.Game
local SUPER_ROD = 447
local encounters = {}

local METHODS = {
    {id="grass", label="Grass"}, {id="floor", label="Walking"}, {id="darkGrass", label="Dark grass"},
    {id="shakingGrass", label="Rustling", terrain="grass"},
    {id="surf", label="Surf"}, {id="ripple", label="Ripples", terrain="surf"},
    {id="fishing", label="Fishing"}, {id="fishingRipple", label="Fish ripples", terrain="fishing"},
}

local function add(list, index, slot, share)
    if slot.species == 0 or share <= 0 then return end
    local form = slot.form or 0
    local key = slot.species << 8 | form
    local entry = index[key]
    if not entry then
        entry = {species=slot.species, form=form, share=0, minLevel=100, maxLevel=1, slots={}}
        index[key], list[#list+1] = entry, entry
    end
    entry.share = entry.share + share
    entry.minLevel = math.min(entry.minLevel, slot.minLevel)
    entry.maxLevel = math.max(entry.maxLevel, slot.maxLevel)
    entry.slots[#entry.slots+1] = {share=share, minLevel=slot.minLevel, maxLevel=slot.maxLevel}
end

local function sorted(list)
    table.sort(list, function(a, b)
        if a.share ~= b.share then return a.share > b.share end
        if a.species ~= b.species then return a.species < b.species end
        return a.form < b.form
    end)
    return list
end

local function collect(slots)
    local list, index = {}, {}
    for _, slot in ipairs(slots) do add(list, index, slot, slot.share) end
    return sorted(list)
end

-- Rods other than the Super Rod announce themselves (mods/adventure/rods.lua).
local function ownedRods()
    local rods = {}
    if (G.ItemCount(SUPER_ROD) or 0) > 0 then rods[1] = SUPER_ROD end
    for _, packet in ipairs(Mod.Published("rods")) do
        for id in packet.data:gmatch("%d+") do
            local item = math.tointeger(id)
            if item and item > 0 and item <= 65535 and (G.ItemCount(item) or 0) > 0 then
                rods[#rods+1] = item
            end
        end
    end
    return rods
end

-- Each rod has its own table. A species keeps its best share among them.
local function fishing(live, kind)
    local rods, best, order = ownedRods(), {}, {}
    for _, rod in ipairs(rods) do
        local wild = rod == SUPER_ROD and live or G.WildEncounters(rod)
        for _, entry in ipairs(wild and wild[kind] and collect(wild[kind].slots) or {}) do
            local key = entry.species << 8 | entry.form
            if not best[key] then order[#order+1] = key end
            if not best[key] or entry.share > best[key].share then best[key] = entry end
        end
    end
    local list = {}
    for i, key in ipairs(order) do list[i] = best[key] end
    if #rods == 0 and live and live[kind] then list = collect(live[kind].slots) end
    return sorted(list), #rods > 0
end

-- "zone method species form minLevel maxLevel share", one line per slot. The
-- publisher owns every battle of that zone; only its rods stay live.
local function published(zone)
    local kinds, owner = {}, nil
    for _, packet in ipairs(Mod.Published("wild")) do
        for line in packet.data:gmatch("[^\n]+") do
            local id, method, species, form, low, high, share =
                line:match("^(%d+) (%a+) (%d+) (%d+) (%d+) (%d+) (%d+)$")
            if tonumber(id) == zone then
                kinds[method] = kinds[method] or {}
                table.insert(kinds[method], {species=tonumber(species), form=tonumber(form),
                    minLevel=tonumber(low), maxLevel=tonumber(high), share=tonumber(share)})
                owner = packet.source
            end
        end
    end
    return kinds, owner
end

-- { {id, label, entries, rod}, ... }, only the ways this zone really has.
function encounters.read()
    local zone = G.Zone()
    if not zone then return {name="", tabs={}} end
    local live = G.WildEncounters()
    local special, owner = published(zone)
    -- Caves keep their walking encounters in the grass table.
    local ground = G.WildGround()
    local tabs = {}
    for _, method in ipairs(METHODS) do
        local entries, rod
        if special[method.id] then
            entries = collect(special[method.id])
        elseif method.id == "fishing" or method.terrain == "fishing" then
            entries, rod = fishing(live, method.id)
        elseif not owner and live and live[method.id == "floor" and "grass" or method.id] and
            (method.id ~= "grass" or ground ~= "floor") and (method.id ~= "floor" or ground == "floor") then
            entries = collect(live[method.id == "floor" and "grass" or method.id].slots)
        end
        if entries and #entries > 0 then
            local terrain = method.terrain or method.id
            if method.id == "shakingGrass" and ground == "floor" then terrain = "floor" end
            tabs[#tabs+1] = {id=method.id, label=method.label, entries=entries, owner=owner,
                terrain=terrain, rod=terrain ~= "fishing" or special[method.id] ~= nil or rod}
        end
    end
    return {zone=zone, name=G.PlaceName(zone) or "", tabs=tabs}
end

function encounters.level(entry)
    local total = 0
    for _, slot in ipairs(entry.slots) do total = total + slot.share end
    local roll = math.random(total)
    for _, slot in ipairs(entry.slots) do
        roll = roll - slot.share
        if roll <= 0 then return math.random(slot.minLevel, slot.maxLevel) end
    end
    return entry.minLevel
end

return encounters

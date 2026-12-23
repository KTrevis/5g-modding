-- Each campaign owns a registry in its own VM. Native bank indices follow the
-- last successful publication, even if the caller edits the list in place.
local Q = require("mods.scenario-kit.quest")
local markers = require("mods.regions.markers")
local G, field = Mod.Game, Mod.Field
local registry = {}
local catalog, byZone, badgeFields, regionData = {}, {}, {}, nil

function registry.SyncRegionBadges(data)
    for i, key in pairs(badgeFields) do
        data[key] = assert(field.regionState(i-1))
    end
end

function registry.SetRegions(regions, data, canTravel)
    assert(#regions > 0, "empty registry")
    if regionData then registry.SyncRegionBadges(regionData) end
    local nextFields, nextCatalog, owners, banks, records = {}, {}, {}, {}, {}
    local native
    local styles = Mod.ReadTable("map_markers") or {}
    for i, region in ipairs(regions) do
        local key = region.id
        assert(not nextCatalog[key], "duplicate region ID")
        if region.native then
            assert(region.native == true and not native, "only one cartridge region is supported")
            native = key
        end
        local ids = {}
        for j, zone in ipairs(region.zones or {}) do
            assert(zone >= 0 and zone < 65535 and not owners[zone], "invalid or overlapping region zone")
            owners[zone], ids[j] = key, zone
        end
        table.sort(ids)
        local entry = {index=i-1, bits={}}
        nextCatalog[key] = entry
        local towns, landings, bits = {}, {}, 0
        local visited = region.visits and (data[region.visits] or region.initialVisits) or region.visited
        for j, town in ipairs(region.towns or {}) do
            assert(owners[town.zone] == key, "landing outside region")
            assert(not landings[town.zone], "duplicate landing zone")
            landings[town.zone] = true
            local bit = town.bit or (1 << (j-1))
            assert(bit > 0 and bit <= 0x80000000 and bit & (bit-1) == 0 and bits & bit == 0, "invalid visit bit")
            bits = bits | bit
            entry.bits[j] = bit
            if not region.native then assert(town.x and town.z, "missing landing cell") end
            towns[j] = {zone=town.zone, x=town.x, z=town.z, visited=(visited or 0) & bit ~= 0}
        end
        local badges
        if region.badges then
            assert(#ids > 0 and not banks[region.badges], "invalid or duplicate badge bank")
            banks[region.badges], nextFields[i] = true, region.badges
            badges = data[region.badges] or 0
        end
        local mask = 0
        for index, target in ipairs(regions) do
            local allowed
            if canTravel then allowed = canTravel(region, target)
            else allowed = region.travel == true and target.travel == true end
            if allowed then mask = mask | (1 << (index-1)) end
        end
        local points
        if not region.native then points = markers(region, towns, field.mapMarkers(key), styles) end
        records[i] = {points=points, id=key, name=region.name, native=region.native, dex=region.dex,
            zones=ids, towns=towns, badges=badges, flyMask=mask}
    end
    assert(field.setMapRegions(records), "regional data rejected")
    catalog, byZone, badgeFields, regionData = nextCatalog, owners, nextFields, data
    return true
end

function registry.GetRegionForZone(zone) return byZone[zone] end
function registry.GetRegion() return byZone[G.Zone()] end
function registry.SetRegionVisits(key, mask)
    local entry = catalog[key]
    if not entry then return false end
    local flags = 0
    for j, bit in ipairs(entry.bits) do
        if mask & bit ~= 0 then flags = flags | (1 << (j-1)) end
    end
    return field.regionState(entry.index, flags) ~= nil
end

-- Keep victory and its dialogue in the scene. The native badge bit decides
-- whether to grant it, skip presentation or ask the player to retry.
function registry.receiveBadge(region, slot)
    local name = assert(region.badgeNames[slot+1], "unknown badge")
    if registry.GetRegion() ~= region.id then return false, false end
    if G.BadgeHas(slot) == 1 then return true, false end
    G.BadgeSet(slot)
    if G.BadgeHas(slot) ~= 1 then return false, false end
    if Q.data then registry.SyncRegionBadges(Q.data) end
    Q.reward({badge=slot}, name .. " Badge", region.name, 1302)
    return true, true
end

Q.onReset(function()
    if next(catalog) then assert(field.setMapRegions({}), "failed to clear regions") end
    catalog, byZone, badgeFields, regionData = {}, {}, {}, nil
end)
Q.onBeforeSave(registry.SyncRegionBadges)

return registry --[[@as RegionRegistry]]

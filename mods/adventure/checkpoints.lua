-- Build the complete recovery snapshot at load time. Keep tagged u16 IDs
-- stable across releases, even when a campaign moves a counter.
local function checkpoints(sites, fallback)
    local ids, locations, tiles, modes = {}, {}, {}, {}
    local function bounded(n, minimum)
        assert(math.type(n) == "integer" and n >= minimum and n <= 32767, "invalid checkpoint coordinate or zone")
        return n
    end
    for id, site in pairs(sites) do
        assert(math.type(id) == "integer" and id >= 0x8000 and id <= 0xffff, "invalid checkpoint ID")
        local zone, town = bounded(site.zone, 1), bounded(site.town, 1)
        if site.onVisit then
            assert(not ids[zone], "duplicate checkpoint interior")
            ids[zone] = id
        end
        locations[id] = (zone << 16) | town
        tiles[id] = (bounded(site.x, 0) << 16) | bounded(site.z, 0)
        modes[id] = site.nurse and 1 or 2
    end
    if fallback then
        assert(sites[fallback], "unknown checkpoint fallback")
        ids[0] = fallback
    end
    Mod.ExportTable("checkpoint_ids", ids)
    Mod.ExportTable("checkpoint_site", locations)
    Mod.ExportTable("checkpoint_tile", tiles)
    Mod.ExportTable("checkpoint_mode", modes)
end

return checkpoints --[[@as RegisterCheckpoints]]

-- Prepare one region in the caller's Lua state. No global or shared save.
local function prepareRegion(region)
    -- Kenon can reassign a freed visit bit. The starting town keeps its zone ID.
    for _, town in ipairs(region.towns) do
        if town.zone == region.startZone then region.initialVisits = town.bit end
    end
    assert(region.initialVisits, "Starting zone must be a Fly destination")
    local members = {}
    for _, id in ipairs(region.zones) do members[id] = true end
    function region.contains(zone) return members[zone] == true end
    -- Registered as the mod loads: Continue reads it before any map is published.
    -- Mod is absent from the offline tests.
    if region.seasons == false and Mod and Mod.Game.DisableSeasons then
        assert(Mod.Game.DisableSeasons(region.zones), "seasonless zones rejected")
    end
    return region
end

return prepareRegion --[[@as PrepareRegion]]

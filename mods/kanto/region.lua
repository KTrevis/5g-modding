local geo = require("geography")
local region = {
    id = "kanto", name = "Kanto", dex = "kanto",
    zones = geo.zones, outdoor = geo.outdoor, towns = geo.towns,
    visits = "flyTowns", startZone = assert(geo.startZone, "Missing starting zone"), badges = "kantoBadges",
    badgeNames = {"Boulder", "Cascade", "Thunder", "Rainbow", "Soul", "Marsh", "Volcano", "Earth"},
}
-- Kenon can reassign a freed visit bit. The starting town keeps its zone ID.
for _, town in ipairs(region.towns) do
    if town.zone == region.startZone then region.initialVisits = town.bit end
end
assert(region.initialVisits, "Starting zone must be a Fly destination")
region.permits = {
    [15] = {badge=1}, [19] = {badge=2},
    [57] = {badge=4}, [70] = {badge=3},
    [148] = {badge=0},
}
local members = {}
for _, id in ipairs(region.zones) do members[id] = true end
function region.contains(zone) return members[zone] == true end
return region

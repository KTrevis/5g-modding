local prepare = require("mods.regions.region")
local geo = require("geography")
local region = {
    id = "kanto", name = "Kanto", dex = "kanto",
    seasons = false,
    zones = geo.zones, outdoor = geo.outdoor, towns = geo.towns,
    visits = "flyTowns", startZone = assert(geo.startZone, "Missing starting zone"), badges = "kantoBadges",
    badgeNames = {"Boulder", "Cascade", "Thunder", "Rainbow", "Soul", "Marsh", "Volcano", "Earth"},
}
region.permits = {
    [15] = {badge=1}, [19] = {badge=2},
    [57] = {badge=4}, [70] = {badge=3},
    [148] = {badge=0}, [249] = {badge=5},
}
return prepare(region)

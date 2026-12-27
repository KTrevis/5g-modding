local prepare = require("mods.regions.region")
local geo = require("geography")
local items = require("items")
local region = {
    id = "kanto", name = "Kanto", dex = "kanto",
    seasons = false,
    zones = geo.zones, outdoor = geo.outdoor, towns = geo.towns,
    visits = "flyTowns", startZone = assert(geo.startZone, "Missing starting zone"), badges = "kantoBadges",
    badgeNames = {"Boulder", "Cascade", "Thunder", "Rainbow", "Soul", "Marsh", "Volcano", "Earth"},
}
-- badge: zero-based index, omitted when the move needs none.
-- item: machine that lets a compatible Pokémon use the move without learning it.
region.permits = {
    [15] = {badge=1, item=items.hm01}, [19] = {badge=2, item=items.hm02},
    [57] = {badge=4, item=items.hm03}, [70] = {badge=3, item=items.hm04},
    [148] = {badge=0, item=397}, [249] = {badge=5, item=619},
    [127] = {item=424},
}
return prepare(region)

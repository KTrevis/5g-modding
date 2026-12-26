# Regions

Declare `regions` as a dependency. For the registry and Fly, also declare `scenario-kit`. The modules run inside the importing mod and use its quest manager and save fields.

- `local registry = require("mods.regions.registry")` gives the campaign its own region registry. Publish with `registry.SetRegions(regions, Q.data)` on save load. Use `registry.GetRegion()` or `registry.GetRegionForZone(zone)` to look up an ID. Call `registry.receiveBadge(region, slot)` in a scene to grant a zero-based badge once. The registry synchronizes the previous banks before reordering regions and before saving. See the [API example](../../eidos/docs/lua-quests.md).
- `require("mods.regions.region")(definition)` adds a zone lookup and the starting town’s visit bit to a region. Supply unique zone IDs and a stable power-of-two bit for every destination. Preserve assigned bits across map updates.
- `require("mods.regions.fly")(regions, moves, allow)` publishes the full regional catalog on each save load, records town visits and handles Fly requests from outdoor maps. Call it once during setup. The optional `allow(origin, destination, data)` selects interregional routes on save load. Both the native map and the fallback picker use the same result. By default both regions must enable `travel`. Local travel remains enabled. Supply `moves.user(move, slot)` and `moves.fly(mon, slot, townName)` for the campaign’s rules and prompts.
- `require("mods.regions.progress")` exposes `hasBadges(count)` for the first badges in the current region and `caught(first, last)` for an inclusive species ID range. The counter uses permanent Pokédex bits and returns nil when unavailable.

[Kanto](../kanto/region.lua) supplies the map data, badge names, permission rules, and save field names. [Adventure](../adventure/README.md) registers the campaign’s recovery destinations. The engine renders the map, Pokédex and Trainer Card. It also owns native Fly transitions and badge banks. Loading this library alone does not add a region.

## Seasons

Set `seasons = false` in a region definition to turn the season cycle off in its zones, as [Kanto](../kanto/region.lua) does. They always play the spring season (maps, light, music, weather and encounters), and no season card appears on Continue or on a map change. Leave the field out to follow the clock. On the way back to a seasonal region, the game shows its usual season change. The zones are registered as the mod loads (`Mod.Game.DisableSeasons`), so call `prepareRegion` during setup.

## Campaign files

- Supply a [catalog](../kanto/kanto.dex) for each custom Pokédex. Its first two lines give the label and title. Subsequent lines list species IDs in display order. The `unova` key retains cartridge numbering.
- Register a [marker table](../kanto/map_markers.txt) as `map_markers` in the campaign that publishes the registry. A value of 1 marks a route. Other places use landmark icons. Fly destinations always use town icons. Names can change without altering marker types. [The marker builder](markers.lua) gives priority to Fly destinations in town order, then the current zone, then landmarks in file order. A cave floor can replace another floor at the same position. Set `hoverRadius` in the region definition to choose the tracker’s capture radius in pixels (0 disables capture, default 8, maximum 255). The closest point strictly inside the radius wins. Ties follow file order.
- Register [return destinations](../kanto/centers.txt) with `mods.adventure.checkpoints`. Campaigns choose their own fallback before the first visit.

Use the catalog owner's `strings.txt` or `strings.<language>.txt` to customize `dex.entry`, `dex.search`, `dex.results`, `dex.counts` and `dex.searchCounts`. The counters use `{1}` for seen, `{2}` for caught and `{3}` for the list size. The native page inherits `dex.unova.name` and `dex.unova.title` from the first custom catalog. See [Kanto’s strings](../kanto/strings.txt).

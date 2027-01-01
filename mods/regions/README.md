# Regions

Declare `regions` as a dependency. For the registry and Fly, also declare `scenario-kit`. The modules run inside the importing mod and use its quest manager and save fields.

- `local registry = require("mods.regions.registry")` gives the campaign its own region registry. Publish with `registry.SetRegions(regions, Q.data)` on save load. Use `registry.GetRegion()` or `registry.GetRegionForZone(zone)` to look up an ID. Call `registry.receiveBadge(region, slot)` in a scene to grant a zero-based badge once. The registry synchronizes the previous banks before reordering regions and before saving. See the [API example](../../eidos/docs/lua-quests.md).
- `require("mods.regions.region")(definition)` adds a zone lookup and the starting town’s visit bit to a region. Supply unique zone IDs and a stable power-of-two bit for every destination. Preserve assigned bits across map updates.
- `require("mods.regions.fly")(regions, moves, allow)` publishes the full regional catalog on each save load, records town visits and handles Fly requests from outdoor maps. Call it once during setup. The optional `allow(origin, destination, data)` selects interregional routes on save load. Both the native map and the fallback picker use the same result. By default both regions must enable `travel`. Local travel remains enabled. Supply `moves.user(move, slot)` and `moves.fly(mon, slot, townName)` for the campaign’s rules and prompts.
- `require("mods.regions.progress")` exposes `hasBadges(count)` for the first badges in the current region and `caught(first, last)` for an inclusive species ID range. The counter uses permanent Pokédex bits and returns nil when unavailable.

[Kanto](../kanto/campaign/region.lua) supplies the map data, badge names, permission rules, and save field names. [Adventure](../adventure/README.md) registers the campaign’s recovery destinations. The engine renders the map, Pokédex and Trainer Card. It also owns native Fly transitions and badge banks. Loading this library alone does not add a region.

## Seasons

Set `seasons = false` in a region definition to turn the season cycle off in its zones, as [Kanto](../kanto/campaign/region.lua) does. They always play the spring season (maps, light, music, weather and encounters), and no season card appears on Continue or on a map change. Leave the field out to follow the clock. On the way back to a seasonal region, the game shows its usual season change. The zones are registered as the mod loads (`Mod.Game.DisableSeasons`), so call `prepareRegion` during setup.

## Campaign files

- Supply a [catalog](../kanto/kanto.dex) for each custom Pokédex. Its first two lines give the label and title. Subsequent lines list species IDs in display order. The `unova` key retains cartridge numbering.
- Register a [marker table](../kanto/map_markers.txt) as `map_markers` in the campaign that publishes the registry. A value of 1 marks a route. Other places use landmark icons. Fly destinations always use town icons. Names can change without altering marker types. [The marker builder](markers.lua) gives priority to Fly destinations in town order, then the current zone, then landmarks in file order. A cave floor can replace another floor at the same position. Set `hoverRadius` in the region definition to choose the tracker’s capture radius in pixels (0 disables capture, default 8, maximum 255). The closest point strictly inside the radius wins. Ties follow file order.
- The Pokédex AREA page draws the map of the region whose ID matches the active catalog, or the player’s region if none does. It marks where a species lives from the zones’ encounter tables and the campaign’s rod tables. Add `<region>_wild.txt` for the rest, one line per zone: the zone, the zone of its marker, then any species rolled by a script. See [Kanto’s](../kanto/kanto_wild.txt). `<region>_area.txt` gives the shapes that light up, as in Black: a zone alone is a town, a zone with `x y` points is a route along its road, and any other marker gets a small disc. A species with no place shows the game’s “area unknown” text. The `unova` catalog and the two-screen layout keep the cartridge page.
- Register [return destinations](../kanto/centers.txt) with `mods.adventure.checkpoints`. Campaigns choose their own fallback before the first visit.

Use the catalog owner's `strings.txt` or `strings.<language>.txt` to customize `dex.entry`, `dex.search`, `dex.results`, `dex.counts` and `dex.searchCounts`. The counters use `{1}` for seen, `{2}` for caught and `{3}` for the list size. The native page inherits `dex.unova.name` and `dex.unova.title` from the first custom catalog. See [Kanto’s strings](../kanto/strings.txt).

## Regional PCs and Pokémon Centers

Use one [campaign region list](../kanto/campaign/regions.lua) for Fly, PCs and Centers.
For a new region such as Johto, add its prepared definition to that list.
The following services are optional.

- For the PC, add `johto = johto` to the campaign's [profile list](../kanto/pc_profiles.txt).
  The left side is the region ID. The right side names its Pokédex without the
  `.dex` extension. Supply the [localized messages](../kanto/LOCALIZATION.md#regional-pcs).
  The shared [generator](tools/regional_pc.py) accepts the campaign directory,
  merged strings, profile mapping and message header. Regenerate all languages
  together because adding a region can move other profiles in bank 314.
  Install `require("mods.regions.pc")(profiles, regions)` once. Native regions
  and regions without a profile keep Black's report.
- For Centers using Black's template, set `centers = "johto_centers"` on the
  prepared region and register that table in the campaign manifest. Use the
  `_centers` suffix for the dialogue audit. Map interior zones to town zones.
  The campaign owns the home fallback. [centers.collect](centers.lua) combines
  positive keys for checkpoints and rejects duplicate or misplaced interiors.
  Call `centers.bind(towns, actors, L)` once with the combined table, the actor
  API and the campaign translator. Supply `region.johto`,
  `center_visitors.regional_healing` and `center_visitors.free_healing`.

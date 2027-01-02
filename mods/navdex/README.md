# NavDex

In Kanto, Oak's aide gives you the NavDex as you leave the lab after receiving
the Pokédex. On older saves and in other campaigns, the NavDex appears
automatically once you have the Pokédex. Use it from the Bag or register it to Y.
The local launcher includes it automatically. To test it with Kanto alone, run
`./scripts/game/play-test --mods "$PWD/mods/kanto;$PWD/mods/navdex" --window --layout one`.

- L and R change the encounter method. The arrows select a Pokémon.
- Unseen species are hidden. Seeing a Pokémon in a trainer battle or in the
  wild reveals its silhouette. Only species registered as caught in the Pokédex
  can be searched. A trade or a capture in another area counts.
- X opens Level rewards. B goes back.
- A starts a search. Walk to the marked tile. For fishing, approach the
  water's edge with a rod in the Bag. For Surf, start on the water.
- A search halves the chance of random encounters while walking.
  A random battle ends the search without raising the search level.
- Running, cycling or going too far scares the Pokémon away. Y retries.

The search level belongs to the species and persists across areas and forms.
It increases once when the targeted battle starts, even if you flee.
Random encounters do not count. Search levels never require a chain. The optional [Shiny Chain](../shiny-chain/README.md) mod tracks a separate streak.
During a search its counter and odds replace the bottom line of the banner.
Searching for another species previews its own odds at x0. The current chain
survives until the encounter is resolved.

| Level | Reward for subsequent searches |
| --- | --- |
| 10 | See the ability before battle. |
| 20 | See IV quality as stars. Two stars start at a total of 90, three at 120. |
| 30 | At least one IV is 31. |
| 40 | A 20% chance of the hidden ability if available. |
| 50 | An extra shiny roll at 1 in 8192. |

## Encounter sources

The device reads the current zone's loaded table. Each method lists species
and forms separately. Identical slots contribute their combined share.
The level is drawn from those slots in proportion to their shares.
Fishing shows the best rate among owned rods for each Pokémon.
The base fishing table is visible without a rod, but a search requires one.

Campaigns using [Adventure](../adventure/README.md) publish alternate rods
through `rods` and scripted encounters through `searches`. Register each
zone with `searches.list(zone, method, slots, limits, known)`. Call
`searches.publish()` on entry. The optional predicate controls visibility.
Use `searches.rollStep(rate, scale, e)` with the step event for walking encounters. When idle, pass the
species, level and traits from `searches.take(zone)` to the campaign's
battle handler. See Kanto's [Safari](../kanto/zones/fuchsia/safari.lua) and
[Tower](../kanto/zones/lavender/tower_scope.lua). Native zones need no registration.

Item 676 and shortcut 200 are persistent identifiers.
Run `python3 mods/navdex/tools/item.py` to rebuild the item and its icon.
Run `lua mods/navdex/tests/search.lua` from the repository root to test the mod.

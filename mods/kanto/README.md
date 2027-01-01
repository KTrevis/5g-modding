# Kanto campaign

[main.lua](main.lua) loads the campaign in registration order. Use dotted
module names relative to this directory, such as `require("zones.pallet.intro")`.
Use `mods.<library>.<module>` for shared libraries.

| Directory | Contents |
| --- | --- |
| [campaign](campaign/) | Campaign setup, region, text lookup, migrations and save schema |
| [zones](zones/) | Local scenes, residents, gyms and encounters, grouped by location |
| [quests](quests/) | Stories and challenges that span locations |
| [characters](characters/) | Actor placement and recurring characters |
| [systems](systems/) | Field actions, trainers, travel, wildlife, services and casino |
| [data](data/) | Item, class, sprite and trainer definitions |

Keep the save keys in [campaign/save.lua](campaign/save.lua) stable when moving a
scene. That module resolves each key to a schema in [campaign/fields](campaign/fields/).
The location of a scene does not determine its save key.

Kenon and the resource generators write `geography.lua`, `kenon_npcs.lua`,
`safari_grass.lua` and `diploma_art.lua` at fixed paths. Keep these files at
the root. Keep generated slot graphics in their existing locations.

## Shiny Charm

Show the game designer in Celadon City a Pokédex with 150 Kanto species
caught. The designer gives the Shiny Charm with the diploma, including on
repeat visits from older saves. Keep it in the Bag for two extra shiny rolls
per eligible wild Pokémon or Day Care Egg. It stacks with NavDex and Masuda.
Shiny locks still apply.

The campaign registers its passive Key Item in [shiny_charm.txt](shiny_charm.txt)
at key 0. Run `python3 mods/kanto/tools/shiny_charm.py` to rebuild its original
icon and item record without game assets.

## Verification

Run the [Lua tests](../README.md#run-and-test) from the repository root.
[tests/campaign.lua](tests/campaign.lua) checks the full registration without
starting a scene. Run `python3 mods/kanto/tools/localize.py` to validate text
keys and `python3 -m unittest maps.tests.test_integrity` to check the map export.

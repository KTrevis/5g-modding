# Mods

The [Eidos Lua extension](../eidos/engine/lua_ui/README.md) provides the runtime,
NPCs, game services and console. The desktop launcher builds it with the game.
The following directories are selected independently at launch.

| Directory | Role |
| --- | --- |
| [actors](actors/patrol.lua) | NPC creation, movement, escorts and patrols. |
| [battle-kit](battle-kit/battle.lua) | Battle profiles and commands. |
| [visual-effects](visual-effects/README.md) | Field overlays, particles, lighting, sliding doors and currents. |
| [scenario-kit](../eidos/docs/lua-quests.md) | Shared scenes, dialogue, save codec and quest registry. |
| [regions](regions/README.md) | Region definitions, visits, Fly, badges and Pokédex progress. |
| [adventure](adventure/README.md) | Field moves, encounters, fishing, checkpoints, Safari and gifts. |
| [trainer-kit](trainer-kit/README.md) | Trainer placement, sight, duels, rematches and rewards. |
| [casino-kit](casino-kit/README.md) | Slot machines, payouts, tokens and rendering. |
| [gym-kit](gym-kit/README.md) | Gym victories, badges and outstanding prizes. |
| [shop-kit](shop-kit/README.md) | Stores, wallets, currencies and item exchanges. |
| [puzzle-kit](puzzle-kit/README.md) | Doors, switches, teleporters and pushable objects. |
| [cutscene-kit](cutscene-kit/README.md) | Timed animation, camera control and cleanup. |
| [progression-kit](progression-kit/README.md) | Inspectable prerequisites and ordered progression. |
| [world-kit](world-kit/README.md) | Warps, exits, connections and persistent doors. |
| [kanto](kanto/README.md) | Campaign, maps, regional assets and progression. Requires the fourteen libraries above. |
| [campaign-debugger](campaign-debugger/README.md) | Optional developer diagnostics, event breakpoints and JSON field map. |
| [cinematics](cinematics/README.md) | Optional opening track, orbit release and roof camera settings. |
| [ui-kit](../eidos/docs/lua-pause.md) | Pause pages, lists, detail styles and icon palettes. |
| [shiny-chain](shiny-chain/README.md) | Consecutive wild encounters with the same species improve shiny odds. |
| [navdex](navdex/README.md) | Key Item for searching local wild Pokémon and tracking species rewards. |
| [report-privacy](report-privacy/README.md) | Privacy settings for automatic error reports in Kanto clients. |
| [quality-of-life](quality-of-life/README.md) | Individual switches for Masuda Ditto, Infinite Rare Candy, menu speed and running. Defaults to Plasma and skips battle map preparation. |

Each library uses `"library": "lua"` and loads before its consumers. It runs
inside the importing mod. Kanto keeps its own `kanto-lab` save namespace.

The [desktop resolver](../eidos/tools/resolve_mods.py) follows mandatory
dependencies recursively and adds installed Lua libraries. Pass an explicit
path to use a local copy. Optional imports and gameplay mods must be selected
separately. For example, run a disposable copy of Kanto with quality-of-life settings.

```sh
./scripts/game/play-test --mods "$PWD/mods/kanto;$PWD/mods/quality-of-life" --frames 1000
```

See [Field Academy](../eidos/tests/fixtures/academy/README.md) for a standalone campaign using the fifteen gameplay and UI libraries.

See [campaign checks](../eidos/docs/campaign-validation.md) for validation,
restart tests and performance measurements.

## Typed Lua imports

Use literal module names for completion and signature help. The workspace and
the isolated LuaLS checker both read [generated types](../eidos/sdk/lua/types/imports.lua).

```lua
local progress = require("mods.regions.progress")
local caught = progress.caught(1, 151)
```

Declare the dependency in the consumer's manifest. In Eidos, `require("local.module")`
loads a local file and `require("mods.regions.progress")` loads a module from
the declared `regions` dependency. The longest declared ID wins for dotted IDs.
For standalone Lua tests, run from the repository root and keep library paths
aligned with their IDs. LuaLS follows the literal path to the source file.

To expose a typed module, declare its class or function alias in the library's
[api.luals](regions/api.luals). End the module with a named return and its
LuaLS type, for example `return progress --[[@as RegionProgress]]`. Use a
unique type name across libraries. The generator validates export types and collects declarations without running Lua. Keep the signatures in sync with
the implementation. The generator does not infer them from function bodies.

Run from the repository root and include the generated file with the change.

```sh
python3 eidos/tools/apigen.py
python3 eidos/tools/apigen.py --check
python3 eidos/tests/test_lua_import_types.py
```

## Kanto

| Mod | Entry point | What to check |
| --- | --- | --- |
| Kanto | [main.lua](kanto/main.lua) · [New game](kanto/new-game.txt) | With Cinematics, new games fly over Pallet Town and start in the player's bedroom. See the [map project](../maps/README.md). |
| Kanto · Lab | [starter.lua](kanto/zones/pallet/starter.lua) · [blue.lua](kanto/zones/pallet/blue.lua) | Choose a starter at the lab (433) and battle Blue on the way out. Oak walks over to heal the team and returns to his desk before Blue leaves. Blue uses [trainer class 117](kanto/data/classes.lua) and [HeartGold field sprite 169](../assets/heartgold/sprites.tsv). |
| Kanto · Intro | [intro.lua](kanto/zones/pallet/intro.lua) | Mom is optional. Before the first visit to the grass on Route 1 (429), only Blue is waiting in the lab. Oak stops the player at the grass and leads them through Pallet Town (428) to the lab. |
| Kanto · Parcel | [parcel.lua](kanto/quests/parcel.lua) | After either duel outcome, Blue leaves the lab permanently. At the Viridian City Pokémon Center (439), the seller introduces the parcel at the shop counter (x=9, z=16 or 17). Face Oak at the lab (433) and press A for directions or to trade the parcel for the Kanto Pokédex. Unova stays locked until a future quest. Key item 627 (Oak's Parcel) copies item 459 and its icon. Oak takes one on delivery. |

Kanto registers four opening quests in order. The player meets Oak, chooses a starter, battles the rival and delivers Oak's parcel. [main.lua](kanto/main.lua) restores progress and registers the quests. The [Lua quest SDK](../eidos/docs/lua-quests.md) handles scenes, interruptions and rewards.

Keep the JSON manifest alongside the map compiler’s generated text manifest. Eidos reads JSON first.

## Run and test

Run `./scripts/game/play` from the repository root on macOS. The launcher loads every
directory in `mods/`. Keep test data outside this directory. See the
[launcher options](../README.md#run-locally) for profiles and saves.

During play, Eidos checks `mods/` every 30 frames for Lua mods and source
libraries. It pauses these checks while settings are open. Adding a mod or
editing `eidos_mod.json` or `eidos_mod.txt` loads the new version once the
manifest, entry file and required dependencies are available. Removing a
directory or its manifest for two consecutive checks stops the mod. Required
dependents stop with it and return when their dependencies are available.
Unrelated Lua sessions keep running. Use a hidden staging directory and rename
it when copying several files. Explicit selections with `./scripts/game/play-test --mods`
do not watch the repository by default. Run `python3 eidos/tests/lua_discovery.py`
to test this behavior with an isolated directory.

Run the Lua tests from the repository root with Lua 5.4 or newer.

```sh
for test in mods/kanto/tests/*.lua; do lua "$test" || break; done
python3 -m unittest discover -s maps
```

## Better Shinies

[Better Shinies](better-shinies/README.md) customizes 350 shiny palettes across Kanto, Johto and Hoenn.
The [offline editor](better-shinies/README.md#complete-offline-comparison) can preview additional species. The included WebAssembly
module loads with Quality of Life. Toggle Better Shinies under QoL and restart to apply.

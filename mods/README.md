# Kanto

| Mod | Entry point | What to check |
| --- | --- | --- |
| Kanto | [main.lua](kanto/main.lua) · [New game](kanto/new-game.txt) | New games fly over Pallet Town and start in the player's bedroom. See the [map project](../maps/README.md). |
| Kanto · Lab | [starter.lua](kanto/starter.lua) · [blue.lua](kanto/blue.lua) | Choose a starter at the lab (433) and battle Blue on the way out. Oak walks over to heal the team and returns to his desk before Blue leaves. Blue uses trainer class 103 and the [sprite sheet](../maps/plans/rival-blue.png) ripped by ChrisX698. |
| Kanto · Intro | [intro.lua](kanto/intro.lua) | Mom is optional. Before the first visit to the grass on Route 1 (429), only Blue is waiting in the lab. Oak stops the player at the grass and leads them through Pallet Town (428) to the lab. |
| Kanto · Parcel | [parcel.lua](kanto/parcel.lua) | After either duel outcome, Blue leaves the lab permanently. At the Viridian City Pokémon Center (439), the seller introduces the parcel at the shop counter (x=9, z=16 or 17). Face Oak at the lab (433) and press A for directions or to trade the parcel for the Kanto Pokédex. Unova stays locked until a future quest. Key item 627 (Oak's Parcel) copies item 459 and its icon. Oak takes one on delivery. |

Kanto declares each quest in a separate module. [main.lua](kanto/main.lua) restores the saved progress, loads the modules and registers the quests. The [Lua quest SDK](../eidos/docs/lua-quests.md) runs scenes, handles interruptions and supplies the journal. Open Journal in the field menu or press Y there. Use Left and Right to switch between current and finished quests.

Keep the JSON manifest alongside the map compiler’s generated text manifest. Eidos reads JSON first.

## Run and test

Run `./play` from the repository root on macOS. The launcher loads every
directory in `mods/`. Keep test data outside this directory. See the
[launcher options](../README.md#run-locally) for profiles and saves.

Run the Lua tests from the repository root with Lua 5.4 or newer.

```sh
for test in mods/kanto/tests/*.lua; do lua "$test" || break; done
python3 -m unittest discover -s maps
```

## Better Shinies

[Better Shinies](better-shinies/README.md) customizes 233 shiny palettes across Kanto and Johto.
The [offline editor](better-shinies/README.md#complete-offline-comparison) can preview additional species. The included WebAssembly
module loads automatically with `./play`.

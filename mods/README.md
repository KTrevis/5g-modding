# Mods

Each directory is a complete mod. For Lua mods, edit the entry point directly in this
checkout. Eidos reloads the file when you save it.

| Mod | Entry point | What to check |
| --- | --- | --- |
| Kanto | [main.lua](kanto/main.lua) · [New game](kanto/new-game.txt) | New games fly over Bourg Palette and start in the player's bedroom. See the [map project](../maps/README.md). |
| Kanto · Lab | [starter.lua](kanto/starter.lua) · [blue.lua](kanto/blue.lua) | Choose a starter at the lab (433) and battle Blue on the way out. Chen walks over to heal the team and returns to his desk before Blue leaves. Blue uses trainer class 103 and the [sprite sheet](../maps/plans/rival-blue.png) ripped by ChrisX698. |
| Kanto · Intro | [intro.lua](kanto/intro.lua) | First descent from the bedroom (431) to the house (430). Mom walks to the player, gives directions on No, then returns to the table. |
| Kanto · Parcel | [parcel.lua](kanto/parcel.lua) | Chen asks for the parcel after the starter choice. After either duel outcome, Blue leaves the lab permanently. At the Jadielle Pokémon Center (439), the player walks to the counter at (9, 16) before the seller hands over the parcel. Face Chen at the lab (433) and press A for directions or to trade the parcel for the Kanto Pokédex. Unova stays locked until a future quest. Key item 627 (Colis de Chen) copies item 459 and its icon. Chen takes one on delivery. |
| NPC V2 | [npc-v2/main.lua](npc-v2/main.lua) | Two avatars, a blocked run, pause and resume, and a native guide |
| Patrol | [patrol/main.lua](patrol/main.lua) | A looping guard who waits for blocked tiles to clear in zone 391 |
| Session Clock | [session-clock/main.lua](session-clock/main.lua) | Session state and a UI overlay |

Kanto declares each quest in a separate module. [main.lua](kanto/main.lua) restores the saved progress, loads the modules and registers the quests. The [Lua quest SDK](../eidos/docs/lua-quests.md) runs scenes, handles interruptions and supplies the journal. Open Journal in the field menu or press Y there. Use Left and Right to switch between current and finished quests.

Keep the JSON manifest alongside the map compiler’s generated text manifest. Eidos reads JSON first.

## Run the mods on macOS

From the repository root, run `./play`.
The launcher loads every mod directory under this checkout's `mods/`.
It keeps a profile in `profiles/play`. Set `SAVE` to play a disposable copy of
a save instead. To run NPC V2 alone with the zone 391 demo, use `./mods/npc-v2/play.command`.

The launcher builds `eidos/build-play/run/host/eidos` in this checkout when needed.
Set `GAME` to skip compilation and use a specific executable. Set `DATA` to
override the local Eidos data directory.

```sh
GAME=/path/to/eidos SAVE=/path/to/pokeblack.sav DATA=/path/to/extract/data \
    ./play
```

Open F1, select NPC V2 and enter `Mod.Game.GetNPC("iris"):Inspect()` to see Iris's tile,
direction and route progress. See the [Lua SDK guide](../eidos/engine/lua_ui/README.md#field-actors)
for the commands and the automated field test.

## Validate the demos

After [building the SDK preview](../eidos/engine/lua_ui/README.md), run

```sh
uv run --script eidos/tools/check_lua_mod.py mods/npc-v2 mods/patrol mods/session-clock
```

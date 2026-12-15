# Lua demo mods

Each directory is a complete mod. Edit its Lua entry point directly in this
checkout. Eidos reloads the file when you save it.

| Mod | Entry point | What to check |
| --- | --- | --- |
| NPC V2 | [npc-v2/main.lua](npc-v2/main.lua) | Two avatars, a blocked run, pause and resume, and a native guide |
| Patrol | [patrol/main.lua](patrol/main.lua) | A looping route using the original API |
| Session Clock | [session-clock/main.lua](session-clock/main.lua) | Session state and a UI overlay |

## Run NPC V2 on macOS

From the repository root, run `./examples/lua/npc-v2/play.command`.
The launcher loads this checkout's mod alone because Patrol uses the same
starting tile. It copies the zone 391 demo save to a temporary profile
and removes the copy on exit.

The launcher defaults to `build-npc/host/eidos` in this checkout, the save
in `build-play/profile/saves/pokeblack.sav` in the main checkout, and the
local Eidos data directory. Override these paths if needed.

```sh
GAME=/path/to/eidos SAVE=/path/to/pokeblack.sav DATA=/path/to/extract/data \
    ./examples/lua/npc-v2/play.command
```

Open F1 and enter `Mod.Game.GetNPC("iris"):Inspect()` to see Iris's tile,
direction and route progress. See the [Lua SDK guide](../../engine/lua_ui/README.md#field-actors)
for the commands and the automated field test.

## Validate the demos

After [building the SDK preview](../../engine/lua_ui/README.md), run

```sh
uv run --script tools/check_lua_mod.py examples/lua/npc-v2 examples/lua/patrol examples/lua/session-clock
```

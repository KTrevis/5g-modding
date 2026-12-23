# Lua API cover for Kanto

**Audit Perimeter.** Extension results refer to engine revision `100310677`. Fusion of documentation alone does not activate them. Links to local code show the branch consulted. To find the tested versions, use the [audit references](#engine-revision).

| Area | API added or corrected | Verification of the desktop game in zone 391 |
| --- | --- | --- |
| Menus and keyboards | `Q.choose`, `Q.textInput`, `Mod.Game.Choose`, `TakeChoice`, `TextInput` | Second line selected, cancel by B, enter A |
| Team and PC | `Mod.Game.GivePokemon`, `Q.choosePokemon` | Six donations in the team then one at the PC, reading the box and Pokédex, selection in the team |
| Shop | `Q.shop` | Purchase of a batch of two items, check bag and balance |
| Battle | `Mod.Game.StartWildBattle`, `Q.wildBattle` | Imposed encounter, victory and return to the field |
| Overworld | `map:onInteract`, `npc:sightDistance`, `Mod.Game.SetTileBlocked` | Interaction on the target tile, view with two tiles, obstacle that blocks sight and movement, withdrawal |
| Progress | `obtainBadge` | Quest completed after the badge was awarded by the same mod |

**Second pass.** Field tests (`lua_warp.py`) cover transitions and collisions. Service tests (`lua_extensions.py`) also cover renaming, local exchange, PC storage, purchase and sale at the native rate, Pension, camera, music and entry to Hall of Fame with backup. The [CLI tests](../../eidos/tests/dev_cli.py) restore two separate progressions.

**Limitations.** The collision does not alter the decor. Local exchange does not animate the transaction and does not trigger any evolution. Pension accepts a boarder. The native shop uses its standard catalog. Safari's combat rules and casino mini-games remain specific to the scenario. End-of-party testing stops after the save.

Audit of 20 December 2026 on `aed4e24b8`. See [route](../walkthrough.md), [shared interactions](../shared-interactions.md) and [backup tests of the first audit](eidos.md).

## Verified Perimeter

- [Index of 223 maps](maps.md). Each source card has a line and a link to its card. The three analyses are required on 223 maps for the field, 145 for fighting and Pokémon, 221 for services. The categories overlap.
- [Inventory v7](api-v7.md). The 49 state entries and 83 public services are classified individually. Of the 83 services, 10 have a direct call, 7 have an adaptation, 11 have a neighbouring function and 55 no identified link. Several relate to the network or other non-scenario uses.
- [Control of SDK](verify.py). The charger displays 93 functions in `Mod.Game` and accepts the 83 event names. A valid subscription does not guarantee the issue on an imported card or the possibility of causing the action.
- [Loading and recovery tests](runtime.md). The synthetic measurements isolate the SDK boundaries. The extensions were tested with a new desktop compilation on copies of the demo backup. No complete parts were executed.

## Initial decisions by priority

This grid and the three thematic reports describe the status before extension. The table at the top of the page shows the changes verified since.

| Priority and need | Layer to be treated | Test that slices |
| --- | --- | --- |
| P0 · [Progression and badges](runtime.md) | Mod and test tools. Version the initial selection and independent events. Restore the save and storage of the mod together. Read the badge after attribution. | Attribute once, restart and check the step and reward. The calling mod missed its own event in the two mods trial. |
| P0 · [Panels, tiles and coach views](overworld.md) | Kenon compiler first. Inform events, identifiers and range. If Gen V does not transmit the target to Lua, expose the target tile and the result of the interaction. | On an imported card, distinguish two adjacent signs, block the view behind an obstacle and neutralize the challenge after victory. |
| P0 · [Choice and seizure](services.md) | Check native scripts. Otherwise, display menus and engine input with asynchronous result, cancellation and release of controls. | Choose from three options, cancel, reopen, enter a name and find it after resumption. |
| P0 · [Trainer fights](battles.md) | Mod and data. The six team sizes have Gen V candidates. Test these lines before creating a composition API. | Compare teams of 1, 2 and 6 members, statistics and wins. Control win, defeat, revenge and return to the field. |
| P0 · [Fixed meetings and donations](battles.md) | Identify an exploitable script or expose launch with species, level, result and destination. | Distinguish capture, escape and defeat. Check full team, full box, Pokedex and no duplicate after recovery. |
| P1 · [Obstacles, collisions and transitions](overworld.md) | Maps and Engine. Check Gen V mechanisms, then expose the terrain changes and imposed transitions that remain inaccessible. | Change an obstacle, cross, exit and return. Check the collision and duration of the effect. Test an interrupted transition. |
| P1 · [Shops, PCs, exchanges and staging](services.md) | Reuse validated native services. Add targeted calls when launch or result is missing. | Check for payment, refusal, cancellation, return of controls and replay of music. |
| P1 · [Safari, Pension and End of League](battles.md) | Evaluate specific rules separately. Provide a mod logic or new engine behavior if Gen V does not provide any equivalent. | Test the expiration, recovery of a Pokémon and backup after the end on a disposable profile. |

P0 refers to the tests to be performed before generalizing scripts. P1 refers to the trials to be completed before the areas concerned. For each trial via `RunScript`, identify the ID, context, ticket, end of script and business result. An accepted order can end without the expected effect.

## Loading modules

The [charger](runtime.md) now accepts 512 files per mod and subfolders. Trials at 512 and 513 files check the limit. The test also loads 223 maps and 918 NPC references in the same mod.

The load passes with 512 synthetic quests. The log of 322 entries is 99,511 bytes out of 262,144 available. The size depends on the text and the number of objectives.

## Engine revision

[LuaLS types](../../eidos/sdk/lua/types) and [Guide to the quests](../../eidos/docs/lua-quests.md) describe the open branch. To view the sources of the revision audited in the local repository, use these commands as read-only.

```sh
git show 100310677:eidos/docs/lua-quests.md
git show 100310677:eidos/docs/dev-cli.md
git show 100310677:eidos/tests/lua_extensions.py
git show 100310677:eidos/tests/lua_warp.py
git show 100310677:eidos/sdk/lua/test_wild.c
```

## Replaying the tests

The tests below and the measurements of `verify.py` assume that the engine and the tests of `100310677` are present.

From the root, use a demo backup in zone 391 with empty team and first box, without first badge. The test copies the save in a separate temporary profile for each scenario. The keys are programmed for the English keyboard and the initial position of this demo.

```sh
GAME="$(python3 eidos/tools/play_build.py)"
python3 eidos/tests/lua_extensions.py --game "$GAME" --save "$SAVE" --data "$DATA"
python3 eidos/tests/lua_warp.py --game "$GAME" --save "$SAVE" --data "$DATA"
GAME="$GAME" python3 eidos/tests/dev_cli.py
```

The first test checks thirteen isolated scenarios. The second controls the grid, collision, zone change and transition to field 473. The third checks the commands and checkpoints on a copy of the local demo. Full storage is simulated in the donation service test (`test_wild.c`). The [Registry tests](../../mods/scenario-kit/tests/quest_registry.lua) also covers the refund, an outdated reference and the save of the initial status of the badge.

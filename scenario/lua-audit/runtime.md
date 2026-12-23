# Loading, quests and saves

The original measurements used [engine overhaul `100310677`](README.md#engine-revision). The subscription counts and journal sizes below were measured again with the current Kanto scripts and English journal.

[Executive summary](README.md) · [Inventory v7](api-v7.md) · [Executable measures](verify.py)

## Map guides do not require a separate Lua file for each map

The [loader](../../eidos/sdk/lua/runtime.c) keeps the paths, fingerprints and Lua references in an array that grows on demand. The ceiling increases from 32 to 512 files, including input. The cache reuses an already loaded module. Every 12 ticks, the charger rereads up to 32 files in rotation. A full turn takes up to 192 ticks at full capacity without reloading.

| Measurement in the SDK loader | Last successful test | First refusal tested |
| --- | --- | --- |
| Separate Lua files, including entry | 512 | 513 error `too many Lua modules` |
| File size in bytes | 65 536 | 65 537 |
| Simple subscriptions of an empty mod | 128 | 129 |
| Additional subscriptions after loading the current Lua from Kanto in the test mod | 97 | 98 |

`require("maps.route")` loads `maps/route.lua` during initialization. The full name accepts up to 120 ASCII characters. Each segment contains letters, numbers, dashes or underscores. Empty segments, raw paths and symbolic links are refused. [validator](../../eidos/tools/check_lua_mod.py) retains the tree. [loader test](../../eidos/sdk/lua/test_runtime.c) checks growth during an interlocked call, caches and reloads after a cyclical dependence.

The [subscription table](../../eidos/sdk/lua/bindings.h) is common to `Mod.On`, `Mod.OnScript` and internal subscriptions. Kanto and the quest manager use 31 in this configuration, one for text entry. A reference created by `Q.map` uses a Lua table, without booking a native card subscription. The memory limit remains at 4 Mio per Lua state.

## Load measurement

The [test](verify.py) provides 223 map references with a step handler each and distributes 918 NPC references with an empty dialog. It adds synthetic definitions with a goal of victory per quest. These references do not create any 3D model. The test does not load the dialogues of the campaign.

| Synthetic quests | Loading |
| ---: | --- |
| 0, 100, 223 | Accepted |
| 322, 512 | Accepted |

The [budget](../../eidos/sdk/lua/runtime.c) increases to 1,000,000 instructions for initialization and new game, load, save start and menu opening events. Ordinary handlers keep 200,000 instructions. An infinite loop at loading remains interrupted.

**Consequence.** An ordinary trainer does not need a journal quest. Prefer an indexed win state per encounter. Avoid a global subscription per NPC. Also measure `advance` and `interaction` of [quest.lua](../../mods/scenario-kit/quest.lua), which go through the definitions. For automatic inventory objectives, the manager questions the Bag on the available field. If the measures justify it, index the active objectives by event and by actor.

## Journal and interface

The [current status](../../mods/scenario-kit/entries.lua) includes archived entries, their descriptions, objectives and rewards. The [publication bridge](../../eidos/sdk/lua/bindings.c) refuses any snapshots greater than 262 144 bytes. The budget is separate from the save. The embedded library supplies the journal headings and status labels in English. A mod's string catalog does not override them.

The test calls the actual journal renderer with completed entries, a 25 character ASCII title, a 120 description, a 50 goal and a 20 reward. It measures the result before publication.

| Entries | Size in bytes | Compatible with ceiling |
| ---: | ---: | --- |
| 100 | 30 909 | Yes |
| 223 | 68 178 | Yes |
| 322 | 98 175 | Yes |

These sizes describe an artificial load. Measure the actual log with all archives. If the archives become too large, transmit a page of titles and then the selected detail. Provide an opening test after overtaking. An error in a subscription removes this manager from the list of active callbacks.

## Reentry and badges

**Result at stake.** A mod that grants a badge does not have to rely on its own `badge.get` subscription to validate the progression. Two temporary mods each incremented their meter in `Mod.On("badge.get",...)`. In field 391, the first called `BadgeSet(0)` since `Q.onReady`. The second observed only. A second assignment was sent by the LTC in the context of the first mod.

| Action | Badge present after the action | Calling mod counter | Observer counter |
| --- | --- | ---: | ---: |
| `BadgeSet(0)` on the first land ready | Yes, back 0 | 0 | 1 |
| `BadgeSet(1)` by evaluation CLI | Yes, back 0 | 0 | 2 |

The [runtime](../../eidos/sdk/lua/runtime.c) marks active callbacks with `busy`. The [distribution of events](../../eidos/sdk/lua/bindings.c) skips a busy instance. The [Manager](../../mods/scenario-kit/quest.lua) advances `obtainBadge` on receipt of the event. The latter therefore does not constitute a reliable confirmation for synchronous assignments of the same mod.

**Manager correction.** For `obtainBadge`, the manager memorizes an absence observed on activation and checks the badge on the field. Backups without this information retain event behaviour. The test in game `lua_extensions.py` checks the assignment by the mod itself.

**Action for other scripts.** Read `BadgeHas` after the mutation and loading, then validate the step once. Keep the distinction between "possession already" and "receiving during the quest." Test a native script distribution, a Lua distribution and a second interaction. Extend this control to other synchronous scripts before concluding that they present the same problem.

## Life cycle and native scripts

- `Q.run` refuses a second simultaneous scene. A zone transition cancels the scene. The scripts already made remain acquired. Save a pick-up point before handing over to the engine. Test two triggers on the same tile and the finish directly on a trigger tile.
- `Q.map(zone):onEnter` accumulates functions. `Mod.Game.OnZoneEnter` limits the mod to one function per zone. `npc:onTalk` replaces the previous handler. `Mod.OnFrame` replaces the frame callback. See [objects.lua](../../eidos/sdk/lua/objects.lua), [quest.lua](../../mods/scenario-kit/quest.lua) and [runtime.c](../../eidos/sdk/lua/runtime.c).
- `Mod.Game.RunScript(id)` requires a field script already present. The [native file](../../eidos/sdk/mod_v6.c) contains 32 waiting places. The launch requires ten consecutive frames of available terrain. The request memorizes the script, ticket and namespace, without zone ID. Follow `script.done` by ticket and test the change of card before execution. The end of the task does not prove the business effect.
- `Mod.OnScript` intercepts a known field or combat opcode. The mod can modify the operands or replace the command. Check the context before intercepting and the effects on the other maps. This intercept does not create a new map script. See [SDK guide](../../eidos/engine/lua_ui/README.md).
- The engine pushes back automatic reloading during a scene. Manual reloading remains possible. `Mod.Session` only copy scalar with text keys. The references of actors and cooutines do not go through this change.

## Persistence and recovery

The following corrections complete [first audit](eidos.md).

1. If the play fails, [Q.state](../../mods/scenario-kit/quest.lua) disables writing until the next game load or start.
2. `Mod.Storage.InStep()` indicates the consistency of the current mod. The [checkpoints](../../eidos/tools/eidosctl) group the save and its mod files. Foreign files remain in place.
3. [Kanto](../../mods/kanto/main.lua) separately records the initial choice, the duel and the parcel in Q1. The [12 combinations](../../mods/kanto/tests/parcel.lua) pass. Migration cannot recover a choice already erased.

The [Native layer](../../eidos/sdk/mod_savedata.c) prepares the data for `save.begin` and then decides to write to `save.done`. Keep the 64 Kio mod for persistent states, without duplicating static texts or teams.

## Reproducing measures

From the root, on the audited version with the available desktop SDK and Lua UI support, execute the following commands.

```sh
cmake -S eidos -B eidos/build-sdk -DEIDOS_BOOT=OFF -DEIDOS_LUA_UI=ON
cmake --build eidos/build-sdk --target lua_ui_preview
python3 scenario/lua-audit/verifier.py
```

The control only creates temporary mods. It checks the observed limits and reports any change of contract, including a voluntary increase in limits. It does not launch the game. The badge test was conducted separately on a copy of the demo backup with the same desktop executable as the first audit. It requires two mods loaded in the same session.

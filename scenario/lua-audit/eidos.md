# Audit of Eidos for Kanto's quests

The measures after extension concern [engine overhaul `100310677`](README.md#engine-revision). The documentation can be consulted independently of the deployment of these extensions.

**Update.** The [Progress tests](../../mods/kanto/tests/parcel.lua) and [catering services](../../eidos/tests/dev_cli.py) cover corrections to the first two risks. See [Current balance sheet](README.md). The findings below describe the audited revision.

Supplement of 20 December — [Lua coverage by map and function](README.md). The [Test badges](runtime.md) shows that the calling mod may miss its own event.

Audit of 20 December 2026 on revision `15d715ae2`. The scope covers [route](../walkthrough.md), [223 maps](../maps/README.md), mod Kanto, SDK Lua, native services used and testing tools.

**Recommended decision — keep the current quest manager.** First fix the Kanto backup and test restoration. The SDK already supports short scenes. Before extending the content to all areas, validate the dialog cutting, the teams of several members and the control of obstacles.

## 1. Repeated risks

### The starter choice disappears when reloading

The [Kanto format](../../mods/kanto/main.lua) stores only one field for the initial selection, the first duel and the parcel. The [calculation of the opposing team](../../mods/kanto/starter.lua) uses this choice. The first duel works because the choice is still in memory. The [next meetings](../rival.md) need this information after restarting.

I loaded the two actual functions of the mod and applied `decode(encode(state))` to each of the three choices, for four steps. The nine losses relate to the choice of the starter. The progression of the duel and the parcel remains legible.

| Step | Registered value | Choices retained |
| --- | --- | --- |
| Before the duel | `1:1`, `1:2` or `1:3` | 3 in 3 |
| Duel completed | `1:done` | 0 out of 3 |
| Packages in pocket | `1:carrying` | 0 out of 3 |
| Package delivered | `1:delivered` | 0 out of 3 |

**To do in mod.** Keep space `kanto-lab`. Introduce a version that stores separately the choice, phases and independent events. Read again the old formats, including `waiting`. An old backup that no longer contains the choice does not allow to deduce it with certainty. Provide an unknown value and an explicit recovery procedure. Do not deduce the choice of the first member of the team.

**Output criterion.** The twelve cases retain the three informations. After a complete restart, check also the old saves, a starter deposited to the PC, a new game and two separate profiles.

### Restoration of checkpoints

[customer eidosctl](../../eidos/tools/eidosctl) only copied the game backup during the first audit. [storage of mod](../../eidos/docs/mod-state.md) uses a separate file. [CLI documentation](../../eidos/docs/dev-cli.md) describes the new format. The following experiment used a disposable profile in zone 391.

| Operation | Money | Choice in mod | Duel completed |
| --- | ---: | --- | --- |
| Create A | 3 000 | 3 | No |
| Validate duel in test state and create B | 255 | 3 in memory, missing from recorded format | Yes |
| Restore A and then reread the state | 3 000 | Absent | Yes |

The return of the money to 3,000 confirms the native restoration. The duel still finished proves that the backwards did not restore the condition of the mod. This test defect is independent of the choice lost by the Kanto format.

**Fixed.** The client captures the save and SDK storage files of all the extensions of the disposable profile after writing. It also removes a file missing from the control point but appeared since. The [Test in play](../../eidos/tests/dev_cli.py) checks two progressions and the return to the first. The temporary variables of the mod and its private files remain outside the control point.

### Long dialogues can be truncated

The [Lua Bridge](../../eidos/sdk/lua/game.h) accepts a 513 bytes stamp, including a terminator. The [Message file](../../eidos/sdk/mod_message.c) stops at [128 units](../../eidos/sdk/mod_message.h). The [Lua service](../../eidos/sdk/lua/access.h) can report a successful submission even if the end of the text is missing. The debugging log displays the text before the cut.

I counted the characters of the 2,441 non-empty blocks of the catalogue, excluding supplementary menus, after replacing the space suites and returns to the line with a space. **108 exceeded 128 characters**, 76 of which were without variable between chevrons. The maximum is 378. These numbers measure the sources before substitution, not the messages already displayed by the mod.

**To be done in mod.** Solve names and values before measuring text. Separate long exchanges into multiple messages at sentence limits. Keep the question and its choices together. Let the engine handle lines. Test 127, 128 and 129 characters, accents and long names. Check the end displayed on the screen.

## 2. Capacity and limitations by area

"Available" means an API identified in the sources. "In play" means an action observed on the test copy. A function missing from the public Lua interface may exist in a native script.

| Need | Checked capacity | Remains to be addressed |
| --- | --- | --- |
| Quests and dependencies | [Q.define and Q.register](../../mods/scenario-kit/quest.lua) Check IDs, cycles and targets. NPC departure, field entry or not. Journal available. | The reporting prerequisites are cumulative. Provide a Lua condition for alternatives. Keep simple conversations out of the newspaper. |
| Backup | [Q.state](../../eidos/docs/lua-quests.md) accepts a scalar field scheme or a custom format. One state per mod, 64 Kio. | New automatic meters must be declared if Kanto keeps his schema explicit. The coder must also write them. Test reading errors and migrations. |
| NPC and scenes | [Actors](../../eidos/engine/lua_ui/README.md) native or temporary, visibility, interaction, orientation, walking, running and waiting. Return to the laboratory observed in play. | Reapply visibility at each visit. A removed actor can be recreated. Shared limits of 32 controls, including 16 avatars. Check for reappearance in the same area. |
| Travel | [walkTo](../../mods/scenario-kit/types/quest.lua) Follow Z and X. Actor sequences indicate a blockage. | No path calculation in this shortcut. Control the feedback, collisions and two approaches to a scene. A zone change cancels the scene. |
| Hidden signs and objects | [npc.talk](../../eidos/sdk/mod_event_field.c) depends on a native target. The steps and positions are legible. | Test an A interaction against an empty tile. Choose between native event, invisible interactive object and targeted extension. A simple step does not replace the A press. |
| Text and choice | `Q.say`, `Q.ask`, choice of starter and [chain catalogue](../../eidos/docs/mod-strings.md). | Keep the player's texts in English. The current mod still contains French. Check for name entry, multiple selections and variable substitution. No generic menu with multiple answers in Q. |
| Objects and rewards | Bag, withdrawal, money, care and accessible Pokédex. Withdrawal and delivery of the parcel observed in the game. | A declarative delivery and reward by quest, object or Pokédex. Schedule multiple donations separately. Test the Bag full and covers. Preserve existing objects and use a new ID for any adaptation. |
| Pokémon and PC | [Team and boxes](../../eidos/sdk/lua/types/objects.lua), addition, deposit and withdrawal. Transfers may be deferred. | `AddPartyMember` do not update the Pokédex. Check the donation when the team is full, storage, recording of the species and absence of duplicates. |
| Traineres and rivals | [Native fuel](../../eidos/sdk/mod_state.c) on a valid single combat line of 1 to 6 members. [battle.train_my](../../eidos/sdk/lua/types/game.lua) changes each existing member. Defeats then returns to the observed field. | A refusal may [downsizing](battles.md) Under conditions. The hook does not allow any additions. Select a line compatible with each size or add an API if necessary. Of 356 documented teams, 293 have several members. Test winnings, revenge and ordinary defeat. The staged duel avoids automatic return to the Center. |
| Badges | [BadgeSet](../../eidos/sdk/mod_v6.c), BadgeHas, BadgeCount and event badge.get. At stake, indices 0 and 7 gave two badges. Index 8 was rejected. | The bits belong to the Gen V game. Check the regional order, display, onboard effects, duplicates and delayed distribution of the CT. |
| Meetings | [encounter.wild and encounter.static](../../eidos/sdk/lua/types/game.lua) allow to modify an already triggered encounter. | No direct StartTrainerDuel equivalent to start at will a fixed wild encounter identified in the Lua SDK. Test a native script then persistence after capture, escape, K.O. and defeat. |
| Field capacity | [move.known](../../eidos/docs/mod-events.md) Now covers the bank, scripts and commands learned from the team menu. | The [controls](../field-moves.md) In play, check Cut and Strength in front of the obstacle, Flash at the entrance of the Rock Tunnel, Surfing in front of shore and Fly from the team. |
| Doors and puzzles | `map.warp` allows you to change a destination. [tp](../../eidos/sdk/lua/types/objects.lua) joins the zone departure. Native scripts can be called by ID. | Lua types do not declare any generic functions to modify a collision or tile. Test closed door, opening, return and loading. For rocks, distinguish room reset from sustainable progression. |
| Trade and services | Bag, money and shop.buy event. [Services to be covered](../shared-interactions.md) Documented. | Check inventory by seller, the seller's quest pass → The Safari also requires a step counter, a stock of Balls, a combat mode and a controlled exit. |
| End sound and sequences | ShowReward accepts a jingle from 1300 to 1330 or silence. game.cleared reports the start of the native ending. | Check separately zone music, camera, melt and launch Hall of Fame. A notification event does not establish that Lua can launch the sequence. |

## 3. Loading capacity and card coverage

The [Lua charger](../../eidos/sdk/lua/runtime.c) accepted 32 files loaded per mod during this audit. [new ceiling](runtime.md) is 512 files, including input, of 65 536 bytes each at the maximum. It limits the Lua state to 4 Mio and installs a control to 200,000 instructions. Modules load locally during initialization. Kanto currently loads seven files totalling 13,149 bytes.

- **Recommended organization.** Keep Markdown maps by card. Group Lua logic by region or function and load lines by key with `Mod.GetString`. One module per card would exceed the limit of 32. Measure memory and loading time on a representative lot before increasing limits.
- **Journal.** The [newspaper](../../eidos/docs/lua-quests.md) has its own ceiling of 64 Kio per mod and per instant. Check the size with the finished quests visible. The limit is independent of the save.
- **Maps.** The [Gen V register](../../maps/zones.json) contains 201 distinct zones. The 223 Gen I maps and these areas do not correspond one to one. The S.S. Anne, for example, is spread over several cabins. No percentage of completeness is deduced from these two numbers.
- **Missing access.** Routes 19-23, the Seafoam Islands, Cinnabar Island, Victory Road, the League and the Cerulean Cave do not appear under these names in the register. [map guide](../../maps/README.md) confirms that the western exit of Viridian City stops at the edge and that the Silph magnetic card doors remain open. Treat these gaps in map plans and events.

## 4. Verifications and limitations

| Check | Result |
| --- | --- |
| SDK compiled in this worktree | 9 CTest tests `^lua_` Of 9 successful, including the registry and Kanto. Both direct Lua tests pass as well. |
| Validation of interfaces | `python3 tools/apigen.py --check` and `uv run --script tools/check_lua_mod.py ../mods/kanto` successful since Eidos after construction of the preview of the SDK. |
| Complete construction | `python3 eidos/tools/play_build.py` fails in [aletheiagen.py](../../eidos/tools/aletheiagen.py) with `no region named 'twl'`. The first local executable tested did not provide Mod.Quest. The following tests used an executability already compiled in the revision worktree `adf6c7d3b`. Its source tree Eidos is identical to the audited revision. The binary has not been rebuilt here. |
| [CLI test](../../eidos/tests/dev_cli.py) | The script prepares three mods and waits for two. After correcting the number alone, the wait for patrol-1 expires because the first active mod is Kanto. With three expected mods and explicit selection of patrol, the complete test passes, including hot loading and moving around 473 and 455. |
| [Test of quest in play](../../eidos/tests/lua_quest.py) | The script initializes momIntroCompleted instead of metChen. The teacher is absent. By initializing putChen and keeping the only team member, the duel passes. The test then awaits the parcel at the finish point (7, 18), outside the tiles (9, 16) and (9, 17). After a walk up to 8, 16) then a step to the right off stage, the three markers duel, withdrawal and delivery are obtained. |
| Scope of the tests | The test adaptations remained in memory. The test profiles and mods were disposable copies. A defeat was observed in the game. The victory, 223 maps and late branches were not the subject of a complete course in play. |

## 5. Proposed order of work

1. **Reliance on the tests.** Correct the two integration scenarios, validate the start from a new worktree and isolate the profiles. Require that the restoration A → B → Simultaneously returns the mod, badges, money and bag.
2. **Version progress.** Cover the 12 backup cases and old values. Add a single gift and an independent coach, then check their condition after exit and restart.
3. **Validate a representative area.** Test on maps already present a decor interaction, a long conversation, a duel to several members, a defeat, a badge and a deferred reward. Measure Lua budgets and newspaper.
4. **Decide native extensions after targeted testing.** Priority to obstacles and field capabilities, then to fixed encounters and specific services. First check existing native scripts. Plan missing areas in parallel.

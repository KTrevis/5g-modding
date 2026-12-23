# Land, interactions and movement

**The coverage is partial.** Lua knows how to direct actors and intercept several events already produced by Gen V. The priorities are to make decor interactions and trainers configurable on imported maps, then to guarantee the collision changes and the required transitions. Part of the work is done by the map compiler.

## Perimeter and counting

Static control of 223 [forms](../maps/README.md) and 223 homonymous files from `data/maps/objects` in pokered revision `1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7`. The categories overlap. They list source data, including unused passages and variants.

| Need | Maps | Index used for the index |
| --- | ---: | --- |
| Passage, connection | 212, 36 | 805 guidelines `warp_event` including dynamic returns. A directive `connection` in the headers indicates an edge connection. |
| Actors and objects | 208 | 918 `object_event`, of which 820 are fixed and 98 are mobile. The 106 pick-ups on 45 maps are part of the objects. "Fixed actor" excludes these pick-ups. |
| Panel, hidden tile | 70, 81 | 201 `bg_event` the decor. [shared interactions](../shared-interactions.md) Also distinguish between hidden tiles and common tile behaviors. |
| Trainer view | 61 | 295 positive statements in the forms. The 27 missing statements are excluded from this indicator. |
| Visibility, position | 73, 39 | `TOGGLE_` in the map tables. Reading of `wXCoord`, `wYCoord` or call for `ArePlayerCoordsInArray` in scripts. A reading can be used to choose a route. |
| Impaired walk, NPC route, variable decor | 24, 15, 23 | Player's indications of walking in the maps, moving NPC or `MoveSprite`, direct calls to `ReplaceTileBlock`. |
| Cut tree, water | 16, 32 | Presence of candidate tile in source blocks. Accessibility and need for Surfing remain to be checked. |
| Strong, current, arrows, elevator | 9, 2, 3, 3 | Respectfully `BoulderText`, `BIT_FORCED_WARP`, `ArrowTile` and `DisplayElevatorFloorMenu`. |

Research in `scripts/<map>.asm` exclude comments and include `CeruleanCity_2.asm`. They do not carry out all the shared calls. For trees, water and holes, read each block of `maps/*.blk` in `gfx/blocksets/*.bst` to offsets 4, 6, 12, 14. Hold the trees OVERWORLD 0x3D and GYM 0x50, water 0x14 of the games OVERWORDD, CAVERN, FOREST and PLATEAU, holes CAVERN 0x22. `engine/overworld/cut.asm`, `data/tilesets/cut_tree_blocks.asm` and `data/tilesets/warp_pad_hole_tile_ids.asm`. Thematic labels such as Surfing, badges, doors or bicycles indicate the scenes identified in the common maps and rules, including `data/maps/force_bike_surf.asm`They do not prove the mandatory nature of an action or its availability in Gen V.

## What a map produces

[Kenon compiler](../../kenon/core/src/bin/kenon-map/events.rs) distinguishes passages, ladders, stairs and slabs in `Kind`. `validate` checks the passage pairs according to their type. The coordinates of the mod must take into account the origins of [areas](../../maps/zones.json).

- `Npc` describes the position, sprite, graphic sheet and altitude. `encode` writes the accounts `[0, npcs, warps, 0]`. It creates actors oriented to the south, without scenario script, visibility indicator or configurable coaching range. Keep a stable correspondence between the exported order and the local identifiers used by Lua.
- `redirect_center` keeps native events. The operation of a re-used Centre does not therefore validate a new card. Also check the [limits of existing maps](../../maps/README.md), including the Silph open doors.
- **P0.** First test the export of interactive decor, triggers and native trainers. If these events can launch identifiable scripts, part of the coverage can go through the map data. Otherwise, expose the intercept points below.

## Family coverage

| Family | Available in Lua | Limit and decision test |
| --- | --- | --- |
| Enter and not | [quest.lua](../../mods/scenario-kit/quest.lua) provides `Q.onReady`, `map:onEnter`, `map:onStep`. The first sample initializes the position. Rotation alone does not count as a step. | During a scene, the position remains followed and the steps callbacks are suspended. `Q.run` is active. Check arrival directly on the tile, turn back and back up on [Route 23](../maps/Route23.md). Test separately the four zones of Safari and the [exit imposed](../maps/SafariZoneGate.md). |
| Talking, reading, searching | `npc:onTalk` and `npc.talk` target a model found before the player. | **P0.** In [FIELD_EVENT_CHECK_CheckGridEvents](../../aletheia/src/game/ov021/field_event_check.c), the game then looks for the decor with `EVENTDATA_SYSTEM_SearchBgEventScriptIdTalk`, then the tile message. Refusing the NPC lets these searches continue. No generic Lua event identified for A in front of an empty tile. Test NPC, adjacent panel and hidden object, from each orientation and with a counter. Require a single response per support. |
| Trainers | [trainer.spotted](../../eidos/docs/mod-events.md) allows to refuse a native detection. | **P0.** `EVENT_TRAINER_EYE_FindTrainer` must already have found the trainer. Identity, distance and partner are read alone. [Route 3](../maps/Route3.md) the range limit, an obstacle, two simultaneous looks and the return after victory. [Launch of the duel](battles.md) separately. |
| Travel | `player:walkTo` and `npc:walkTo` follow Z and then X. The player uses `HoldDirections` and abandon in case of prolonged blockage. [objects.lua](../../eidos/sdk/lua/objects.lua) manages sequences, breaks, orientations, local teleports and motion ends. | No general route calculation in these helpers. [Actors.inc](../../eidos/sdk/lua/actors.inc) check a move via `ov010_FLDMMDL_MOVE_HitCheckMoveCurrent` and book destinations. Test a blocked journey in the [laboratory](../maps/OaksLab.md), the cancellation of the scene and the return of orders. |
| Presence of NPCs | `visibleWhen`, `ControlNPC`, `DespawnNPC`, `SpawnNPC`, `RestoreNPC`. The [limits](../../eidos/engine/lua_ui/README.md) are 32 simultaneously controlled actors, including 16 avatars, shared between mods. | `Snapshot` preserves zone, sprite, position, direction and avatar ID. Reconstitute the journey separately. [avatars](../../eidos/sdk/mod_avatar.c) use IDs from 0x8000, out of range of `map:npc`. Test A and collision after creation and restoration. [native](../../aletheia/src/game/ov021/scrcmd_fldmmdl.c) owns `SCRCMD_FLDMMDL_AddMmdl`. No equivalent recreation of a native actor by his ID found in the typed SDK. |
| Crossings and transport | [map.warp](../../eidos/sdk/mod_event_field.c) authorizes the modification of `dest_zone`, X and Z of an existing transition. `route.change` Report a change. [tp(zone)](../../eidos/sdk/mod_state.c) requests the default out-of-action finish point, without rails. | **P0.** No generic refusal or choice of direction by `map.warp`. A quest scene is cancelled at the change of zone. Save the stage before the start. Test [elevator](../maps/SilphCoElevator.md), [wharf](../maps/VermilionDock.md), teleporters and return via the other door. If no advance passage is suitable, provide a transition to zone, tile and orientation with result. |
| Obstacles and puzzles | A fixed collision may come from the map. A blocking actor may be suitable for a busy passage on [Route 12](../maps/Route12.md). | **P1.** No Lua General command found to read and modify the collision and decor of a tile. [EVENTDATA_SYSTEM_DisableConnect](../../aletheia/src/game/ov010/eventdata_system.c) This operation does not manage the walls. [locks](../maps/VermilionGym.md), [Quiz](../maps/CinnabarGym.md), [coupled doors](../maps/PokemonMansionB1F.md), [magnetic card](../maps/SilphCo7F.md) and [fixed invisible walls](../maps/FuchsiaGym.md). Check image, crossover and return after loading. |

## Special capacities and movements

- **P1.** [field.move](../../eidos/docs/mod-events.md) may prohibit one of the ten `FIELD_SKILL_CHECK_CallHandler` locations. Zero is the bicycle. The user field is zero. The team menu follows another path.
- [move.known](../../eidos/sdk/mod_event_v6.c) can change the response to some capacity searches. Check the sites actually connected for [Surfing in front of the water](../../eidos/stubs/ov/patch_ov021_field_event_check.c) and [Cut or Strength per script](../../eidos/stubs/ov/patch_ov010_scrcmd_proc.c). `BW_MOVE_SITE_PARTY_MENU` remains reserved. This answer is not enough to authorize and then execute an action with the right team member.
- The [MOVE_POKEMON_CheckCut, Fly, Surf, Strength, Flash, Dig and Teleport](../../aletheia/src/game/ov010/move_pokemon.c) controls and event creation exist in C. Test each entry by menu and by field if applicable, with and without valid badge, capacity and target. Include the two floors of [Rock Tunnel](../maps/RockTunnel1F.md), Fly destinations, cave exit, return to the last center and fashion changes on [cycle path](../maps/Route16Gate1F.md). Show the common control and result if the rules differ.
- **P2.** The [rotation and sliding tasks](../../aletheia/src/game/ov021/field_tile_move.c) depend on tile attributes. Compare trajectories and stops to [Spot](../maps/RocketHideoutB2F.md) and [Viridian City](../maps/ViridianGym.md). Check if native modes can be encoded on these maps before requesting a Lua command.
- **P2.** [FIELD_PLAYER_GRID_EVENT_BoulderDropEvent](../../aletheia/src/game/ov021/field_player_grid_event.c), `FIELD_GIMMICK_D06_CheckPushStone` and `FIELD_GIMMICK_PLATE_DOORS_StartDoorEvent` are specialized native mechanisms. Test push impossible, fall on the lower floor, current interrupted at [Seafoam Islands](../maps/SeafoamIslandsB3F.md), switch and reset on [Victory Road](../maps/VictoryRoad3F.md). Check which positions must survive the change of floor and which must be reset at the exit.

## Verification and limitations

- The [test lua_npc.py](../../eidos/tests/lua_npc.py) passed on a Gen V host already compiled, with temporary profile in zone 391. Markers obtained `npc-field-ok`, `npc-zone-ok`, `npc-restore-ok` and `npc-retry-ok`. The test covers inter alia blocking, native control, deletion, zone change, avatar restoration and new attempt. The Eidos directory had no Git difference between the reference revision of this host (`adf6c7d3b`) and that of the audit. No local recompilation.
- [RunScript](../../eidos/sdk/mod_v6.c) passes through `SCRIPT_SYS_CallScriptEvent` and a ticket `script.done`. You need a script available in the context and check its effect. This command does not deduce that each C routine is callable from Lua.
- The tests on imported maps proposed here remain to be carried out. Priorities indicate the order of the technical tests. P2 mechanisms remain necessary for the maps concerned.

# Hall of Fame

Six golden lanterns border the road to the machine. The turquoise medallion remains centered on column 7. [FireRed](../build-atlas/ligue/hall-of-fame/map.png) · [Compiled plan](../build-atlas/ligue/hall-of-fame/kenon.png) · [Eidos view](../build-atlas/ligue/hall-of-fame/eidos.png)

[Filmed trail](../build-atlas/ligue/blue/blue.mp4) on a copy of the demonstration backup. The catch starts at stage 6 after the duel, in front of the south entrance of zone 760. It shows the escort, door and arrival at the Hall of Fame. The catches of wave 11 below precede this change of scenery.

## References and adaptation

- [League](league.md) and [Reference text](maps/HallOfFame.md). Local revisions in accordance with [growth](walkthrough.md).
- Red/Blue, `scripts/HallOfFame.asm` → `HallOfFameDefaultScript`, `HallOfFameOakCongratulationsScript`, `HallOfFameResetEventsAndSaveScript`. Oak's march and dialogue precede the presentation, zero distribution of the League and return to Pallet Town. See also `data/maps/objects/HallOfFame.asm`, `text/HallOfFame.asm` → `_HallOfFameOakText` and `engine/movie/credits.asm` → `HallOfFamePC`.
- FireRed, `data/maps/PokemonLeague_HallOfFame/map.json`, for the role of the south gate and the position of the professor near the central axis.
- [Original plan](../maps/plans/hall-of-fame.json), zone 761, block 1565. South gate 0 in (7.13) around 760 gate 1. Turquoise Alley, six lanterns and recording machine. Oak takes over sprite 203 from the laboratory. The player keeps his Gen V animations. No object of the modified bag.

## End transaction

- [Scene](../mods/kanto/hall_of_fame.lua). Only stage 6 allows the ceremony. Otherwise, back to hall 755. The exit is blocked and the player joins Oak in (7.8). The original English dialogue changes during a revenge.
- `StartGameClear()` requests the native event in mode 1. `game.cleared` confirms its start with a team and prepares the marker Q1 `leagueReturn`. The engine presents the team, backup then plays the generic. See `eidos/sdk/mod_state.c`, `eidos/sdk/mod_event_session.c` and `aletheia/src/game/ov010/event_gameclear.c`.
- The Q1 backup takes its snapshot at `save.begin`. The recorded marker allows to confirm the victory at the reloading. In memory, `save.done.ok == 1` confirms the writing. A zero can still indicate an ongoing writing. Only the confirmation sets `leagueChampion = true` and `leagueStage = 0`. The future Cerulean Cave will be able to read this permanent boolean. No change of the cave.
- If the launch fails or the field returns without confirmation, the player can speak again to Oak. The previous title remains acquired. A retake before the ceremony in stage 6 replays the entry. A end backup reloads zone 761 or 391 depending on the course. The take-back leads the player in front of his home in (44,261), zone 428, then consumes the marker. The next ordinary backup retains the title and current position.

## Verification

- If the return to Pallet Town remains unavailable for 60 attempts, the game makes the orders and keeps the marker back. An invalid destination immediately stops attempts. Talking back to Oak in the room or taking a step in the native room allows to resume. The [Lua test](../mods/kanto/tests/hall_of_fame.lua) covers both places.
- [Recovery from Oak](../build-atlas/vague-dette/scenes/retry.mp4) on a single screen at real speed, without sound. The demo copy starts the scene with the title and marker prepared. The test rejects the first 60 requests for return and then lets pass the next one. The ceremony, the credits and the record writing are not replayed in this shot.

- `lua mods/kanto/tests/hall_of_fame.lua` simulates refusal, impossible delayed creation, incomplete writing, new essay, resumption and revenge. `lua mods/kanto/tests/parcel.lua` controls existing scenes.
- Kenon, control, synchronization and compilation of all plans. Controled top views and camera. Eidos, real passage from 760 to 761 after preparation of step 6, walk, dialogue, team of three, successful native backup, generic then restart the process on the same copy. Position 428 (44,261), title acquired, step 0 and three members after disc playback.
- Separate test on a temporary copy with two successive admissions in step 6 and two disk reloads. The fights are out of this test. Write errors have been simulated in Lua. The test does not read the internal history of the recorded teams.
- Captures under `build-atlas/vague11/pantheon/`. The silent videos use the rhythm of the game. The extract cuts the middle of the generic and the final expectation. The integral preserves the generic. The recovery comes from a second launch of Eidos.

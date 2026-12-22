# Indigo Plateau and Hall of Fame

## League attempt

In the mod, the [hall of the Indigo Plateau](indigo-plateau.md) offers the care and the shop. After a defeat, the player finds his team neat and retains his badges and his eventual title. A new inscription resumes in the first fight.

The [Council Chambers](elite-four.md)s use steps 1 to 4. The recovery ahead of Agatha in step 3 was checked in Eidos on a profile copy.

The [Master's room](champion.md) used stage 5 for the fight and stage 6 for the escort to the Hall of Fame. A defeat brought back to the hall without withdrawing an already acquired title.

In case of engine refusal, [the scene](../mods/kanto/scene_retry.lua) tries action up to 16 times. On Route 23 and at the window, the pass is validated after opening. At the Elite Four, the victory remains if the door resists. The player can try again in front of the door or by speaking to the trainer. After a defeat, a step resumes the return to the hall. At the Master, a step allows to resume a interrupted scene without replaying a won duel.

After [Victory Road](victory-road.md), the lobby offers care and shopping. On loading, `scripts/IndigoPlateauLobby.asm` tests and then erases `BIT_STARTED_ELITE_4`. An attempt started results in the reset of Council events. Keep badges and access to the tray independently of this series.

The teams are listed in `data/trainers/parties.asm`. Each room has a script and an English file of the same name under `text/`.

| Order | Script | Team and levels | First English text of the fight |
| --- | --- | --- | --- |
| 1 | `scripts/LoreleisRoom.asm` | `LoreleiData` 53–56 | [`_LoreleisRoomLoreleiBeforeBattleText`](maps/LoreleisRoom.md#loreleisroomloreleibeforebattletext) |
| 2 | `scripts/BrunosRoom.asm` | `BrunoData` 53–58 | [`_BrunoBeforeBattleText`](maps/BrunosRoom.md#brunobeforebattletext) |
| 3 | `scripts/AgathasRoom.asm` | `AgathaData` 55–60 | [`_AgathaBeforeBattleText`](maps/AgathasRoom.md#agathabeforebattletext) |
| 4 | `scripts/LancesRoom.asm` | `LanceData` 56–62 | [`_LancesRoomLanceBeforeBattleText`](maps/LancesRoom.md#lancesroomlancebeforebattletext) |
| 5 | `scripts/ChampionsRoom.asm` | `Rival3Data` 59–65 | [`_ChampionsRoomRivalIntroText`](maps/ChampionsRoom.md#championsroomrivalintrotext) |

- In the first three rooms, distinguish the entrance step, the refusal to turn back, the combat interaction and the opening after victory. Check the two tiles width of the entrance.
- The fourth room locks access behind the player via `EVENT_LANCES_ROOM_LOCK_DOOR`. Follow `WalkToLance` then `LancesRoomLanceEndBattleScript`. Victory poses `EVENT_BEAT_LANCE`. The challenge continues.
- In the last room, the player advances automatically. `ChampionsRoomRivalReadyToBattleScript` selects [the variant of the rival](rival.md). Upon defeat, `ChampionsRoomRivalDefeatedScript` returns to `ResetRivalScript`. Upon victory, the game sets `EVENT_BEAT_CHAMPION_RIVAL`.
- The teacher enters, congratulates the player, addresses the rival and leads the player to the Hall of Fame. `text/ChampionsRoom.asm` → [`_ChampionsRoomOakCongratulatesPlayerText`](maps/ChampionsRoom.md#championsroomoakcongratulatesplayertext), [`_ChampionsRoomOakDisappointedWithRivalText`](maps/ChampionsRoom.md#championsroomoakdisappointedwithrivaltext) and [`_ChampionsRoomOakComeWithMeText`](maps/ChampionsRoom.md#championsroomoakcomewithmetext).

## End and recovery

In the mod, the [Hall of Fame](hall-of-fame.md) distinguishes the current attempt (`leagueStage`) from the permanent title (`leagueChampion`). On reloading, marker `leagueReturn` confirms the end backup and triggers the return to Pallet Town.

In `scripts/HallOfFame.asm`, the player advances by five tiles and turns to the teacher. `HallOfFameOakCongratulationsScript` and `text/HallOfFame.asm` → [`_HallOfFameOakText`](maps/HallOfFame.md#halloffameoaktext).

1. The game masks the guard of the [Cerulean Cave](postgame.md) via `TOGGLE_CERULEAN_CAVE_GUY`.
2. `HallOfFameResetEventsAndSaveScript` calls `HallOfFamePC` in `engine/movie/credits.asm` to present the team and then the credits.
3. The game resets room scripts and League events, defines Pallet Town as a point of return, backup and then returns to initialization. A temporary victory indicator in the room is not enough to represent permanent access to the cavern.

**Proposed Gen V Controls** — lose in each room and start again from the lobby. Save between two fights and then reload. Check the return of the controls, the composition of the team recorded, access to the cave and a second victory. For placement, compare the Gen III rooms from `data/maps/PokemonLeague_LoreleisRoom/map.json` to `data/maps/PokemonLeague_HallOfFame/map.json` to the future Gen V zones.

## Gen I reference sheets

[AgathasRoom](maps/AgathasRoom.md) · [BrunosRoom](maps/BrunosRoom.md) · [ChampionsRoom](maps/ChampionsRoom.md) · [HallOfFame](maps/HallOfFame.md) · [IndigoPlateau](maps/IndigoPlateau.md) · [IndigoPlateauLobby](maps/IndigoPlateauLobby.md) · [LancesRoom](maps/LancesRoom.md) · [LoreleisRoom](maps/LoreleisRoom.md)

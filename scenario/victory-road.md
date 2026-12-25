# Back to Viridian City and Victory Road

## Eighth badge

1. In `scripts/ViridianCity.asm`, `ViridianCityCheckGymOpenScript` compares the mask of the badges to that of the first seven. Once `EVENT_VIRIDIAN_GYM_OPEN` is placed, the control no longer closes the door. Check the forced exit tile on the [Gen V plane](../maps/plans/viridian.json).
2. In [Gym](../maps/plans/viridian-gym.json), arrows impose movements. See `scripts/ViridianGym.asm` → `ViridianGymArrowTilePlayerMovement`. The last group of `GiovanniData` in `data/trainers/parties.asm` corresponds to the fight of the Gym.
3. A defeat leaves `ViridianGymGiovanniPostBattle` without reward. After victory, `ViridianGymReceiveTM27` validates the Earth Badge, disables the eight trainers and prepares the rival on Route 22, even if the Bag is full.
4. If `EVENT_GOT_TM27` is missing, talk back to the champion revives the gift. Once the TM is obtained, the next interview triggers his departure. The donation routine also reactivates the rival. Test a late withdrawal from the TM after the duel to spot an involuntary repetition.

English in `text/ViridianGym.asm` — [`_ViridianGymGiovanniPreBattleText`](maps/ViridianGym.md#viridiangymgiovanniprebattletext), [`_ViridianGymGiovanniTM27NoRoomText`](maps/ViridianGym.md#viridiangymgiovannitm27noroomtext), [`_ViridianGymGiovanniPostBattleAdviceText`](maps/ViridianGym.md#viridiangymgiovannipostbattleadvicetext).

## Route 22 and checks

The forms of [Route 22 and the post](route-22.md) and [Route 23](route-23.md) detail the mod-specific coordinates and the checks involved.

- `scripts/Route22.asm` → `Route22DefaultScript`. The two tiles (29, 4) and (29, 5) are common to [First duel](route-22-early.md) The second scene depends on `EVENT_ROUTE22_RIVAL_WANTS_BATTLE` and `EVENT_2ND_ROUTE22_RIVAL_BATTLE`, regardless of optional victory.
- `Route22Rival2AfterBattleScript` Back to waiting after a defeat. A victory poses `EVENT_BEAT_ROUTE22_RIVAL_2ND_BATTLE`. After the exit, the rival disappears and the two trigger conditions are erased. [Alternatives](rival.md) and `text/Route22.asm` → [`_Route22RivalBeforeBattleText2`](maps/Route22.md#route22rivalbeforebattletext2), [`_Route22RivalAfterBattleText2`](maps/Route22.md#route22rivalafterbattletext2).
- `scripts/Route22Gate.asm` → `Route22GateGuardText` Control the Boulder Badge. `scripts/Route23.asm` Then check Cascade, Lightning, Prisme, Soul, Marais, Volcan and Earth. The successful controls have their own indicators. The journey includes a crossing with Surf.
- English — `text/Route22Gate.asm` → [`_Route22GateGuardNoBoulderbadgeText`](maps/Route22Gate.md#route22gateguardnoboulderbadgetext). In `text/Route23.asm`, [`_Route23YouDontHaveTheBadgeYetText`](maps/Route23.md#route23youdonthavethebadgeyettext) and [`_Route23OhThatIsTheBadgeText`](maps/Route23.md#route23ohthatisthebadgetext) use the name of the current badge.

## Victory Road

The [three-storey record](victory-road-floors.md) describes the four slabs, the rock fall, the returns and the tests in Eidos.

| Floor | Reading Gen I | Observing State |
| --- | --- | --- |
| 1F | `scripts/VictoryRoad1F.asm` | Strength allows to push the rock on the slab. The passage changes according to `EVENT_VICTORY_ROAD_1_BOULDER_ON_SWITCH`. |
| 1st | `scripts/VictoryRoad2F.asm` | Two switches control the obstacles. `VictoryRoad2FResetBoulderEventScript` resets the one on the 1F. |
| 2nd | `scripts/VictoryRoad3F.asm` | The fallen rock disappears at the top and appears below. Check the two floors before reset the room. |

The four Castelia floor switches use the Black texture `km230_014`. Once a boulder lands on a switch, the camera shows its steel shutter sliding into the wall. The far side still allows a return trip.

`Route23SetVictoryRoadBoulders` resets the switches on returning to Route 23. Check the exit, re-entry and return from [Indigo Plateau](league.md).

**Optional deviation** — Moltres is on the 1st floor in Gen I. See `data/maps/objects/VictoryRoad2F.asm` (level 50), `EVENT_BEAT_MOLTRES` and `text/VictoryRoad2F.asm` → [`_VictoryRoad2FMoltresBattleText`](maps/VictoryRoad2F.md#victoryroad2fmoltresbattletext). The mod follows [FireRed](sevii.md) and places Moltres on the summit of Mt. Ember.

**Controls Gen V** — test the rival's two lines, the refusal of each guard, the return to a validated control and a backup after the rock falls. The records of each zone indicate the coordinates specific to the mod.

## Gen I reference sheets

[Route22](maps/Route22.md) · [Route22Gate](maps/Route22Gate.md) · [Route23](maps/Route23.md) · [VictoryRoad1F](maps/VictoryRoad1F.md) · [VictoryRoad2F](maps/VictoryRoad2F.md) · [VictoryRoad3F](maps/VictoryRoad3F.md) · [ViridianGym](maps/ViridianGym.md)

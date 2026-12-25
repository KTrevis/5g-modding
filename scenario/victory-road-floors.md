# Victory Road · the three floors

[Regional route](victory-road.md) · [Route 23](route-23.md) · [Logic](../mods/kanto/victory.lua) · [State](../mods/kanto/victory_fields.lua)

## Tracks and connections

The original planes use the floors, walls, edges, rocks and ladders of the Black catalogue. The coordinates are local, with the origin (0.0) for the three zones. The passages are counted from zero.

| Map | Arrivals and exits | Enigma |
| --- | --- | --- |
| [751 · 1F](../maps/plans/victory-road-1f.json) | 0 (8,27) ↔ 750/1, 1 (24,6) ↔ 752/1 | Since (8.18), push towards (8.20) to open (14.14). |
| [752 · First](../maps/plans/victory-road-2f.json) | 0 (25,27) ↔ 750/2, 1 (6,25) ↔ 751/1, 2 (15,6) ↔ 753/0, 3 (26,11) ↔ 753/1 | West, from (8.19) towards (8.21) to open (8.14). East, from (22.14) to (22.16) to open (24.20). |
| [753 · second](../maps/plans/victory-road-3f.json) | 0 (6,10) ↔ 752/2, 1 (26,11) ↔ 752/3 | From 10.8 to 10.10 to open (15.10). Since (22.12), push the rock into the well (22.14). |

- The two galleries of 752 communicate by 753. To the east, the player can follow the rock in the well or take the ladder. The fallen rock appears in (22.15) on 752. The player lands just north.
- The return passages allow to cross a barrier from its downstream by speaking to it. They do not validate any slab. The return to Route 23 ends in (16.23) to the south and (10.9) to the north.
- Strength requires the Rainbow Badge and a non-egg member with capacity 70. Each groove imposes a thrust towards the south. The final position of the actor is checked before validating the thrust.
- The four victoryPlate1 fields to victoryPlace4 and victoryDrop remain during the visit, including reloading. Any output from group 751–753 erases them. Unlike VictoryRoad2FResetBoulderEventScript, the first climb also retains the 1F slab.
- In this campaign, [Moltres](../build-atlas/refonte/light-fire/fire.mp4) waits at (15, 11) on Mt. Ember in zone 874. The camera centers on the native sprite. Amber light brightens at the cry and clears before combat. Catching the level 50 bird sets `beatMoltres`. A knockout sets `moltresDefeated`. The test recording uses a level 100 Zekrom, the MAX setting and no audio.

## Traineres and objects

The eleven trainers are triggered by eyes or dialogue. A defeat allows a new attempt. Victories and the eight rallies are permanent. A refusal of the Bag leaves the capsule on site. Groups and levels come from Red/Blue. The names, English dialogues, combat capabilities and positions are adapted. Native codes 30/31, 46 and 73 use portraits 50/49, 51 and 52. The sprite 4243 of Moltres comes from the loaded game.

| Floor | Trainers | Capsules |
| --- | --- | --- |
| 1F | Lina, Roy | (5,6) Sky Attack, (25,17) Super Bonbon |
| First | Bo, Pip, Len, Hugo, Dex | (12,24) Sacrifice, (5,6) Total Care, (20,10) Ultimawashi, (27,24) Defence Spec. |
| Second | Max, Ivy, Dean, Faye | (5,23) Reminder Max, (25,24) Explosion |

New objects 662, 663 and 664 duplicate native objects 367, 358 and 354, respectively. TMs display numbers 43, 17 and 05. TM120–122 internal lines teach capacities 143, 66 and 25. Compatibilitys of Kanto species occupy bits 125 to 127. Explosion uses native TM64 (391). No original object changes.

## References and controls

- Local revisions conforming to [the increase](walkthrough.md). See in pokered the script/VictoryRoad{1,2,3} F.asm files, including VictoryRoad1FDefaultScript, VictoryRoad2FCheckBoulderEventScript and VictoryRoad3FDefaultscript, as well as scripts/Route23.asm, Route23SetVictory RoadBoulders.
- See data/maps/objects/VictoryRoad{1,2,3} F.asm, data/trainers/parties.asm and data/pokemon/base_stats. Reference text is in text/VictoryRoad2F.asm, _Victoryroad2FMoltresBattleText. Dialogue index [1F](maps/VictoryRoad1F.md), [First](maps/VictoryRoad2F.md), [second](maps/VictoryRoad3F.md). Pokefirered VictoryRoad maps are not used as a route.
- [Simulation Lua](../mods/kanto/tests/victory.lua) with the SDK of quest, backup and rereading Q1 after the fall, refusal of Strength, refusal of bag, defeat, recovery, escape, capture and reset. The reloading of a native backup on disk has not been filmed.
- [Controls of plans](../maps/tests/test_victory.py) for the reciprocal passages, the detours and the necessity of the four slabs. Kenon validates the published plans. Eidos confirms the two external connections in both directions and the three pairs of ladders in the direction of the route.
- In Eidos, control of the rotation of Lina, direction 3 then 1 then 3. Mew accepts the three TMs added and Magikarp refuses them. The level 50 meeting was won. The capture test is simulated.
- The catches use temporary copies of the profile and mod, departures near triggers, the upstream slabs already activated according to the scene, Mewtwo level 100 with Strength, Surf and Tonnerre, the HM04 and Rainbow Badge. The refusal take omits these preparations. The scenes are separated, without continuous crossing of the entire cave.
- In build-atlas/vague10/victory, Victoire.mp4 lasts 163.9 s. Victoire-integral.mp4 takes 1 040.53 s and keeps duels and takeovers. Videos are muted, at normal speed, with 10 source images per second or 6 for direct duels. The associated text files indicate the cuts.

# Gym from Celadon City

The [Celadon City route](celadon.md) separates the gym from the casino and the den. The [gym script](../mods/kanto/garden.lua) does not request the Silph Scope or the Elevator Key.

## Access

- On [Celadon City map](../maps/plans/celadon.json), the gate of the Gym is in (17, 50). The shrub placed right in front, in (17, 51), corresponds to (81, 211) on matrix 281 of zone 575. Black sprite 108 is common to Routes 2 and 9 and Vermilion.
- Use Cut with the HM01, the Cascade Badge and an off-the-shelf partner knowing the ability. Refusal leaves the passage closed. Only the disappearance of the valid shrub `cutCeladonGym`.
- In [Gym](../maps/plans/celadon-gym.json), zone 576, climb column 8 from the threshold. The west and east aisles are optional. The flower mass in front of the champion is practical.

## Meetings

An entry into the line of sight or direct interaction initiates the fight. Each victory validates a field from `beatGarden1` to `beatGarden7`. The teams and their levels are indicated in [Fighting fact sheet](maps/CeladonGym.md#teams). The mod attributes abilities and talents, names and English dialogues. The detection positions and distances take into account the hedges of this room.

| Dresser | Box | Direction and scope | Sprite and Black Class |
| --- | --- | --- | --- |
| Fern | (6, 17) | East, 2 | 15 / 3 |
| Viola | (10, 14) | West, 2 | 17 / 42 |
| Dawn | (12, 8) | South, 4 | 37 / 25 |
| Rose | (4, 8) | South, 4 | 17 / 42 |
| Daisy | (10, 7) | South, 2 | 15 / 3 |
| Hazel | (6, 7) | South, 2 | 17 / 42 |
| Laurel | (9, 7) | South, 2 | 31 / 49 |
| Erika | (8, 7) | Interaction | 142 / 21 |

Erika uses the HGSS banner provided on line 23. The [plate provided](../maps/plans/erika.png) appears on the field. The standing portrait comes from [HGSS batch](sprites/hgss/battle/kanto/erika-1.png). Class 21 displays the title of champion. The sprite of the player remains that of Black.

## Badge and CT

[reference sequence](maps/CeladonGym.md#celadongymerikaprebattletext) combines `CeladonGymErikaPostBattleScript` and `CeladonGymReceiveTM21` in combat. The reference text is in `text/CeladonGym.asm`, in particular `_CeladonGymErikaReceivedRainbowBadgeText` and `_TM21ExplanationText`.

1. Beat Erika valid `beatErika`. The other trainers move on to their final dialogue. A defeat or equality leaves the fight available.
2. Receive the Rainbow Badge, Index 3, which allows Strength out of combat once the ability is learned. If the attribution fails, talk to Erika again.
3. Receive the TM21 Mega-Sangsue, object 640. A full bag preserves the badge and leaves `gotTM21` inactive. Talk to Erika again to resume distribution, without any new duel.

## Checks

- From the root, launch `lua mods/kanto/tests/garden.lua` and `lua mods/kanto/tests/parcel.lua`. Simulated tests cover the conditions of passage, the seven lines of sight, teams, defeats, tie, badge, bag full and reloading.
- The Eidos `build-atlas/vague5/arene/Arene-Celadopole.mp4` video assembles separate shots on temporary copies of the profile. Charmander knows Cut. Dracaufeu, level 70, uses Lance-Flammes. The shots in the Gym prepare the wins necessary for the movements. Dialogues go up to 45 game images per second and fights to 250. The scenarios of failure and recovery after backup are controlled by the Lua tests.

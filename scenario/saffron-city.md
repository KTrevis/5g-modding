# Saffron City · City, dojo and houses

The [city module](../mods/kanto/saffron.lua) uses the plans of Saffron City and the [backup fields](../mods/kanto/saffron_fields.lua). The dialogues are English adaptations. The coordinates are local to each plan.

## Occupation

- [control of road crossings](passages.md) and [Displacement of the Silph Guard](lavender.md#sixth-wave-in-eidos) remain independent of the victory over Giovanni.
- In [city](../maps/plans/saffron.json), seven grunts used the two HGSS uniforms. They blocked the Copier's house (23, 16), the Gym (45, 24) and the house of the Pidgey (18, 39). A collision on each door completes the guard in front of it.
- After `beatSilphBoss`, the return to the city removes the seven grunts and collisions. Six inhabitants appear, including a gentleman and his Roucarnage. On the circular boulevard, the camera rotates. Moving up the screen allows to enter each of the three buildings.
- The texts of [club](../maps/plans/saffron-club.json) and [Northeast house](../maps/plans/saffron-house-north-east.json) give indications. The family reacts to the release.

## Optional Dojo

[dojo](../maps/plans/saffron-dojo.json), zone 476, remains open during the occupation. The five karatekas are placed by Lua. They use sprite 46 and Black's class 51. The plan no longer retains its five class children. Students observe the carpet. They can also be challenged directly.

| Name | Position and scope | Team |
| --- | --- | --- |
| Hitoshi | (9, 12), west, 3 | Machoc, Farosinge, Colossinge, niv. 31 |
| Mike | (3, 11), east, 4 | Machoc, Machopeur, niv. 32 |
| Hideki | (9, 9), west, 3 | Colossinge, n. 36 |
| Aaron | (3, 8), east, 4 | Two Farosinge, Colossinge, niv. 31 |
| Koichi | (6, 5), face and sides | Kicklee, Tygnon, n. 37 |

- The win against Koichi is valid for `beatKarateMaster` and the four students' indicators.
- The player chooses Kicklee (5, 4) or Tygnon (7, 4), level 30. If the team is complete, the Pokémon joins the PC. Only a successful transfer records `dojoGift` (106 or 107) and removes the chosen Ball. The refusal and saturated storage preserve both choices.

## Houses and gifts

- [Mr. Psy](../maps/plans/saffron-psychic.json) gives the TM29 Psychic (356). Its sprite is the Black Medium 183.
- An additional seller (77) in (5, 15) at [Centre](../maps/plans/saffron-center.json) offers a Poké Doupe (63) at 1,000. Both native shops remain available. This point of sale is suitable for adaptation.
- At [Copier](../maps/plans/saffron-copycat.json), parents indicate where to find the doll. In [his room](../maps/plans/saffron-copycat-upper-floor.json), the Copier (14) exchanges a doll for the TM31 Copy (648). Refusal or lack of space keeps the doll in mind. Both donations use `gotTM29` and `gotTM31` to avoid duplicates.
- The [Pidgey passenger](../maps/plans/saffron-house-east.json), its owner, the recipient and the letter on the table recall the condition of the eight badges.

## References and controls

- The [Reference revisions](walkthrough.md) are those of the local clones. Placement compared to the `data/maps/SaffronCity*/map.json` files of pokefirered. Street NPCs remain fixed on Gen V Boulevard.
- In pokered, see [SaffronCity](maps/SaffronCity.md), `data/maps/objects/SaffronCity.asm`, `SaffronCityRocket1Text`, `SaffronCityRocket3Text` and `SaffronCityRocket4Text`. The teams come from `data/trainers/parties.asm`, `BlackbeltData` 1-5. See [FightingDojo](maps/FightingDojo.md), `FightingDojoDefaultScript`, `FightingDojoKarateMasterPostBattleScript` and the two texts of the Poké Balls.
- See [MrPsychicsHouse](maps/MrPsychicsHouse.md), `MrPsychicsHouseMrPsychicText`, [CopycatsHouse1F](maps/CopycatsHouse1F.md), [CopycatsHouse2F](maps/CopycatsHouse2F.md), `CopycatsHouse2FCopycatText`, and [SaffronPidgeyHouse](maps/SaffronPidgeyHouse.md), `SaffronPidgeyHousePaperText`.
- The [Lua tests](../mods/kanto/tests/saffron.lua) cover backup variants, defeats, saturated storage and return of object or money. These cases are not filmed. Eidos `build-atlas/vague7/ville/Safrania.mp4` captures use temporary copies, separate departures and Mewtwo level 75. The duels are accelerated to 250 game images per second. The two gifts of the dojo are filmed on separate test states.

### Eidos reward presentation

The dojo shows the selected fighter at level 30 and plays the partner fanfare once.

[Hitmonlee](../build-atlas/kanto-rewards/dojo/dojo.mp4) (temporary save, scene prerequisites set, normal speed)

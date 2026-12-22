# Saffron City · Sabrina Gym

- The [Plan 477](../maps/plans/saffron-gym.json) contains nine rooms. The [gym script](../mods/kanto/sabrina.lua) manages eight opponents and the guide. Access since [Saffron City](saffron.md) depends on the release of the Silph. The dojo remains optional.
- The guide, at (16, 25), explains how to return by a slab. Both statues, in (13, 24) and (17, 24), mention victory after the duel. The interaction resumes the role of `GymStatues` on both Gen V sets.
- The [HeartGold room](models/hgss/README.md#saffron-gym) uses the fifteen reciprocal green pairs from the Kanto scenario. The red pad at (12, 17) returns to the entrance at (18, 22). One approaches a left slab by walking to the left, a right slab by walking towards the right. No finish tile is occupied by a NPC.
- From the entrance, bypass the statues and take the slab in (18, 22). Continue right on the finish line in each room. This route crosses the southeast, northeast, northwest, southwest, west, north and east before reaching the center. It allows Sabrina to reach without facing his students.

## Trainers and saves

| Room | Character | Position | Team |
| --- | --- | --- | --- |
| North | Amanda | 15, 5 | Gastly and Spectrum 34 |
| North-east | Johan | 25, 5 | Kadabra, Ramoloss, Mime and Kadabra 31 |
| West | Stacy | 5, 14 | Spectrum 38 |
| East | Tyron | 25, 14 | Mr. Mime and Kadabra 34 |
| South-west | Tasha | 5, 23 | Two Gastly and Spectrum 33 |
| South-east | Cameron | 25, 23 | Two Ramoloss and Flagadoss 33 |
| North-West | Preston | 5, 5 | Flagadoss 38 |
| Centre | Sabrina | 15, 14 | Kadabra 38, M. Mime 37, Aeromite 38 and Alakazam 43 |

- Approaching a student from the south to three tiles or less, or talking to him. Direct dialogues go through `actors.onTalk`. The NPC turns to the player and resumes its orientation. The mediums use the sprites of Black 183 and 184 and classes 35 and 36.
- The [fields](../mods/kanto/sabrina_fields.lua) `beatSaffronTrainer1` to `beatSaffronTrainer7` follow the order of the table. A victory against Sabrina poses `beatSabrina` and disables the seven remaining duels. A defeat leaves the duel available.
- The distribution of the Marais Badge checks the bit 5 before and after the allocation. The TM46 Psy Wave uses the new object 647, machine 109, capacity 149. `gotTM46` actually passes only after the addition to the Bag. If the badge is refused or the Bag full, speak to Sabrina again the distribution without further fighting.
- Sabrina's duel uses the 4-seater 25 line, class 23, the 10 band message and members 11 and 33 of `a/1/8/0`. Its [HCSS field sprite](../maps/plans/sabrina.png) comes from [plate 44](sprites/hgss/overworld/sprites/44-sabrina.png), with code 107 reserved in the mod. The [portrait](sprites/hgss/battle/kanto/sabrina-1.png) uses members 184, 185 and 191 of `a/0/7/2`. The bandeau comes from the Sabrina cell of the HGSS 27185 board provided by the user. Dragoon extracted the field sprites and MufasaKong portraits. The credit is optional according to [Package leaflets](sprites/hgss/README.md). Other redistribution conditions are not specified.

## Sources and verifications

- [Reference form](maps/SaffronGym.md) and [revisions](walkthrough.md). In pokered, consult `scripts/SaffronGym.asm`, `SaffronGymTrainerHeader0` to `SaffronGymTrainerHeader6`, `SaffronGymSabrinaPostBattle` and `SaffronGymSabrinaReceiveTM46Script`. The teams follow `data/trainers/parties.asm`. English dialogues are suitable for mod. See `text/SaffronGym.asm`, `_SaffronGymSabrinaReceivedMarshBadgeText`, `_SaffronGymSabrinaReceivedTM46Text` and `_TM46ExplanationText`. The trainers keep their original rooms with coordinates adjusted for HeartGold land 314.
- [Lua tests](../mods/kanto/tests/sabrina.lua) for the seven teams, the range, the rotations, the defeat, the draw, the dialogues after victory, the save, the refusal of the badge and the Bag full.
- Before the HeartGold conversion, the Eidos film `build-atlas/vague7/arene/Arene-Safrania.mp4` uses a temporary copy of the save with the released Silph, separate departures, a level 87 Dracaufeu or a level 1 Magikarp for defeat. The course of eight slabs is continuous. The fights are accelerated. The return after defeat passes through Black's house and then the Saffron City Center on this profile. The other seven pairs of slabs are controlled in the plan. The refusal of the badge, the Bag full, the draw and the reloads are verified in Lua only.

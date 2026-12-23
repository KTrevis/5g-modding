# Viridian City · Gym

## Sources and decisions

- Red/Blue, revision `1982c0c`. In `scripts/ViridianGym.asm`, see `ViridianGymArrowTilePlayerMovement`, `ViridianGymTrainerHeaders`, `ViridianGymGiovanniPostBattle`, `ViridianGymReceiveTM27` and `ViridianGymGiovanniText`.
- In `text/ViridianGym.asm`, see families `_ViridianGymGiovanni*`, `_ViridianGymGuide*`, `_ViridianGymCooltrainerM*`, `_ViridianGymHiker*` and `_ViridianGymRocker*`. The dialogues of the mod are original, in English.
- Teams and levels of `data/trainers/parties.asm` and `data/maps/objects/ViridianGym.asm`. Ability, talent and classes adapted to Black. Red/Blue's Optional Reminder is not on the plan provided and remains out of stock.
- FireRed, revision `ce6406d`, `data/maps/ViridianCity_Gym/map.json` for indicative positions. The [existing plan](../maps/plans/viridian-gym.json) remains intact. The script masks the five extras in zone 438 and places the guide, the eight trainers and the champion. The detection distances take into account the partitions. Samuel moves in (13.6%) to let the player pass in (13.7).
- Giovanni takes over the 185 sprite and the 22nd class of the Silph. The duel uses the five-seat line 575 with the portrait provided and an introduction of ordinary coach. The player retains his Gen V graphics.

## Procedure

- [Viridian City](viridian.md), zone 434. If any badge from 0 to 6 is missing, the door (56,168) stays locked. Walk freely across (56,169) or face north and press A to read the warning. Gate 3 leads to gate 0 of the gym. Entrance observed in (17,22), exit on three tiles towards (56,169).
- The twelve arrows lead in a straight line to the golden square, with a rotation of the sprite every 16 frames. The sprite resumes the direction of the path at the stop. From the entrance, take the left arrow on row 22, then the top arrow on (2,20). Continue towards (5,10) to reach the inner corridors.
- Traineres engage in visual or dialogue. Each win memorizes `viridianTrainer1` to `viridianTrainer8` according to the trainer. Duels remain optional.
- Giovanni waits in (4.4). Rhinocorne 45, Triopikeur 42, Nidoqueen 44, Nidoking 45 and Rhinoferos 50. A defeat retains the duels already won and leaves the champion available.
- The victory immediately wrote `beatGiovanniGym`, deactivates the eight challenges and opens the late duel of [Route 22](victory-road.md). The Earth Badge distribution checks the bit 7 before and after writing. If it fails, talk to the champion again.
- The TM27 Fissure uses the free object 658 duplicated since 353, the internal machine TM119 and capacity 90. The 30 compatible species follow Red/Blue's data. Black's 354 object and capacity remain intact. The badge remains acquired if the Bag refuses the CT. The following dialogue resumes the gift without fight. One copy is sufficient. After `gotTM27`, a last conversation leaves Giovanni and memorises `giovanniLeft`.

## Checks

- Lua tests in `mods/kanto/tests/` with `viridian.lua`, `viridian_gym.lua`, `actors.lua`, `parcel.lua`, `hideout.lua`, `silph_office.lua` and `blaine.lua`. Each missing badge, twelve journeys, teams, badge failure, defeat, reloading, full bag, existing copy, permanent departure and absence of duplicate.
- Control of the plan by path of the graph in `build-atlas/vague10/arene/grid.py`. The 269 free tiles out of arrows are accessible and allow to return to the entrance. No forced journey crosses a wall or NPC.
- Eidos on copies of profile and mod. The scenes start by teleportation near the trigger. Six or seven badges prepared, Mewtwo level 100 with Surf for the wins, Chenipan level 2 for the defeat. The isolated arrows tests and the course use the eight trainers already defeated. The full bag test prepares the victory and the badge, then simulates a single refusal of receiptItem. The defeat refers to the point of resumption of the test profile (zone 390).
- Muded captures from the top screen, one image on two frames for the arrows and one on eight elsewhere, encoded at 30 frames/s. No accelerated passage. Some dialogues are slowed down. The integral gathers the separate sockets. The extract retains a challenge in sight and the entire duel of the champion. Reloaded saves, the refusal of the badge and the learning of the TM are not filmed.
- [Comprehensive](../build-atlas/vague10/arene/Arene-integrale.mp4) of 14 min 33 s and [extract](../build-atlas/vague10/arene/Arene-extrait.mp4) of 4 min 42 s. Both files pass the full decoding with FFmpeg. The twelve destinations observed in Eidos are consistent with the plan.

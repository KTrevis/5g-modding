# Diversion by Routes 11 and 2

This adaptation of the [Rock Tunnel file](rock-tunnel.md) uses the maps and native objects already available. The names and dialogues of the ten trainers are specific to the mod. The teams and detection distances follow [Route 11 form](maps/Route11.md). The sightlines are horizontal on the paths of the Gen V plan.

## Walkthrough

- From Vermilion, take Route 11 east. Each win validates a single match. A defeat leaves the trainer available.
- At the station, approach the staircase from the left. Upstairs, the left binoculars show Snorlax on Route 12. Anglers replace it when `clearedRoute12Snorlax` is true. The right pair overlooks Diglett's Cave. Press A or B, or click, to close the view.
- On this floor, exchange Nidorino for TERRY, a Nidorina. With 30 species obtained, ask the assistant for the Search'Objet. A Corde Exit is hidden west of the post in (226, 271).
- Back to the Diglett's Cave. Take the ladders from the left and follow the gallery to the northwest. No staged duel will be triggered.
- On the first trip from Viridian to Pewter, cross Viridian Forest. Cut opens the two southern passages at (48, 149) and (48, 141) and the northern passage beside the cave at (46, 94).
- From the cave, bypass the house by the east. Use Cut on the shrub in the fence south of the house (53, 106). It uses Black native sprite 108, as on Route 9. This map does not have a separate post for Route 2. The house therefore welcomes the assistant and the boy who exchanges Abra for MARCEL, a Mr. Mime.
- After 10 species obtained, ask Flash. To reach the south, cross the fence in (53, 106). Recover the PV Plus and the Moon Stone along the road to the east.

## Backup and verification

The assistants read the permanent indicators of capture of species 1 to 151. They accept the species out of the team. Refusal, an illegible Pokedex and a failure to add to the Bag allow to try again. A copy already present validates the reward without creating duplicate.

| Threshold | Native object | Identifier | Field |
| --- | --- | --- | --- |
| 10 | TM70 Flash | 397 | `gotFlash` |
| 30 | Search for Object | 471 | `gotItemfinder` |

Launch `lua mods/kanto/tests/detour.lua` from the root. The test uses the quest SDK and simulates the game to check thresholds, refusal, bag full, exchanges, Cut, binoculars, objects, fighting and persistence after reloading.

The Eidos video is recorded in `build-atlas/vague4/detour/Detour.mp4`. It assembles separate tests on temporary copies of the profile and mod. The tests prepare the number of species, the exchange partners, the Cut prerequisites and the condition of the road passage 12. The fighting uses a Mewtwo level 65 with Psychic. The video shows the upper screen without sound. The fighting is accelerated about 4.2 times and the gallery 2.9 times. The dialogues are slowed. Negative tests of bag full, defeat, reloading and exchange refused remain in the automated tests.

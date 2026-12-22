# Crossing the Rock Tunnel

[wave course 4](rock-tunnel.md) uses the existing plans of [ground floor](../maps/plans/rock-tunnel.json) and [subsoil](../maps/plans/rock-tunnel-b1f.json). The coordinates below are local to the plans, in order `x, z`.

## Lighting

- Entering from Route 10 with the Pewter City badge and a Pokémon who knows Flash. The native TM70 allows you to learn the ability 148. An egg does not count.
- Accept the proposal to illuminate the two floors. After a refusal, speak to the guide in [27, 16] or read the sign in [22, 45] to choose again.
- Crossing in the dark remains possible. Lighting accompanies the player during the floor changes and after a backup in the Rock Tunnel. A exit by Route 10 or a defeat with a return to the Centre ends the visit.

## Path to Lavender Town

Enter through the north gate in [17, 28] on Route 10. The positions in the table indicate the tiles where to place themselves before moving forward in the indicated direction. To return, use the same passages in reverse order, from the finish tiles.

| Floor | Start | Directorate | Destination | Sector Traineres |
| --- | --- | --- | --- | --- |
| 1F | 52, 14 | Right | SS1 in 47, 40 | Eli and Flint |
| B1F | 40, 15 | Right | 1F in 13, 14 | Reed, Cliff, Ivo, Jules and Wade |
| 1F | 27, 25 | Right | SS1 in 34, 24 | Cairn and Alden |
| B1F | 11, 15 | Left | 1F in 52, 33 | Bert, Ada and Rory |
| 1F | 26, 49 | Low | Route 10, south gate in 6, 79 | Pia, Jill and Bea |

The fifteen trainers accept a challenge to contact or pass through their field of vision. A victory unlocks the end line. The defeats allow the duel to be held back. The winnings are those of the native fight.

## Verification

From the root of the repository, launch `lua mods/kanto/tests/tunnel.lua`. The test uses the quest SDK with simulated terrain. It checks the Flash conditions, the persistence between the floors, the two recall interactions, the victories and the recovery after a defeat. In Eidos, check the transitions of the table in both directions and the output without Flash.

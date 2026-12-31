# Celadon City

- [city](../plans/celadon.json) occupies area 575 and blocks 968 to 971. Departure is in [54, 33). See the current departure in [zones.json](../zones.json).
- The plan follows the local atlas FireRed and LeafGreen, region `gen3-kanto`. A tile measures 16 pixels. The corner [0, 0] corresponds to [2848, 1664]. The comparison frame ranges from [2848, 1920] to [3872, 2624], i.e. lines 16 to 59 included.
- To the west, tiles [0, 42] to [0, 44] open on Route 16. The starting pixels are [2848, 2336] to [2848 , 2368].
- To the east, the road turns north and joins Route 7 at lines 16 to 18.

| City access [X, Z] | Destination | Areas |
| --- | --- | --- |
| [17, 50] | Gym | 576 |
| [17, 34] and [21, 34] | Grand store, from 1F to the roof | 582-577 |
| From the 1F and the four floors | Elevator from the department store | 583 |
| [40, 41] | Casino | 584 |
| [45, 40] | Counting lots | 585 |
| North-east escalator of casino | SS1 Rocket shed at SS4 | 586-589 |
| Since SS1, SS2 and SS4 | Rocket elevator | 590 |
| [36, 31] and [36, 25] | Residence, from the 1F to the roof and to the bedroom | 595-591 |
| [54, 31] | Pokémon Center with shop, shared block 489 | 596 |
| [43, 49], [47, 49] and [55, 49] | Restaurant, house and hotel | 597-599 |

- The two entrances of the residence remain separate. From the north, descend to the rear door. Go up through the west wing to reach the roof chamber.
- Speak to the [lift attendant](../../mods/kanto/systems/field/elevators.lua) for 1F through 5F at the store. In the hideout, choose B1F, B2F or B4F on entry. Walk south through the central doorway.
- The SS2 serves both parts of the SS1. The SS3 stairway leads to the west wing of the SS4. The elevator provides access to the east wing.
- The gym's dirt aisles and the grand store bearings use `room.floor_regions`. The engine repeats the pattern on each tile without altering the collisions.
- The coordinates of `room.shrubs` place a tile-blocking bush in the mesh of the room. The Gym and SS4 use this list to limit the objects that the game must load.
- The atlas does not provide the interiors of the Centre and the three south doors. Their plans take the models of Viridian City, Saffron City, Cervean City and Lavender Town. The assignment of the three south gates is a hypothesis.
- Buildings and furniture use Gen V models. The [Game Corner](../plans/celadon-casino.json) uses custom cabinets and a felt table. The den arrows remain decorative. Cut passages and script doors are open. The slot machines use the Coin Case. Exchange winnings next door.
- The north bank of the pond remains isolated without surfing. The casino has two continuous aisles and a passage behind the counter.

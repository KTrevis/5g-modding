# Route 23

[League route](victory-road.md) · [Plan](../maps/plans/route-23.json) · [Checks](../mods/kanto/route23.lua) · [Dialogue reference](maps/Route23.md)

## Map and connections

Zone 750 occupies blocks 1480–1484 in matrix 577. Add 32 to local Z for gameplay coordinates. The north end connects to Indigo Plateau on foot at X = 20. The preview starts outside the upper cave exit.

| Warp | Local tile | Destination | Return tile |
| --- | --- | --- | --- |
| 0 | (12,155) | Route 22 Gate 749, warp 1 | (12,154) |
| 1 | (9,30) | Victory Road 1F 751, warp 0 | (9,31) |
| 2 | (22,30) | Victory Road 2F 752, warp 0 | (22,31) |

The two cave mouths face south. The mountain separates the approach from the exit. The sign at (7,33) reminds the player to bring Strength. The [cave](../mods/kanto/victory.lua) resets its puzzles on exit.

## Badge checks

The officer in zone 749 checks the Boulder Badge. Each remaining officer stands two tiles west of the center of the inspection line. Each trigger spans three columns. The scripted barrier occupies the same columns one row north.

| Badge | Slot | Local center (X,Z) | Travel |
| --- | --- | --- | --- |
| Cascade | 1 | (18,151) | Walk |
| Thunder | 2 | (11,142) | Walk |
| Rainbow | 3 | (17,125) | Walk |
| Soul | 4 | (18,114) | Surf |
| Marsh | 5 | (12,96) | Surf |
| Volcano | 6 | (17,63) | Walk |
| Earth | 7 | (9,37) | Walk |

Surf requires the Soul Badge and a Pokémon with Surf. The player boards north of the Rainbow arch, passes the Soul guard, goes around the island and passes the Marsh guard. The northern landing leads through the rocks to the Volcano arch.

The guards use Black sprite 72. Talking directly to a guard also starts the check. A refusal on approach moves the player south one tile. Entry restores the barriers from the native badges and the existing flags `route23Pass1` through `route23Pass7`. Save outside Route 23 before upgrading from the three-block map. Old positions may now fall inside a wall or on water.

## Reference and tests

Use `./pokemaps-cli screenshot gen3-kanto --bounds 64,800,448,3040` for the FireRed and LeafGreen reference. The base plan comes from revision `f2bca705c6`. The northern approach retains the current Indigo Plateau connection. HeartGold Cerulean paving (`hg_pave`) also covers the wall caps. The remaining League materials come from Black. The UV limits for blocks 1480–1484 cover the cliff and shoreline atlas strips and a sand corner. The arch faces use planar mapping.

- `lua mods/kanto/tests/route23.lua` checks each lane, refusals, retries, save restoration and the Surf permit.
- `python3 -m unittest maps.tests.test_route23 maps.tests.test_victory` checks gate coverage, the mandatory crossing, the cave connections and the northern route.

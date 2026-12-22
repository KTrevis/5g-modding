# Route 23

[Ligue course](victory-road.md) · [Original plan](../maps/plans/route-23.json) · [Checks](../mods/kanto/route23.lua) · [English reference](maps/Route23.md)

## Plan and connections

Zone 750 uses blocks 1480 to 1482 with an origin in (0.32) in matrix 577. The coordinates below are local. The scripts add 32 to Z for guards and interactions. The trail follows a parade at two levels of cliffs. Seven fences cross the parade. Two rocky islets frame the crossing. A ridge separates the two accesses to the cave. The only passages between the two sectors pass through the Victory Road.

| Index | Box | Destination | Return to Field 750 |
| --- | --- | --- | --- |
| 0 | (16,91) | Item 749, passage 1 | (16,90) |
| 1 | (16,22) | 1F 751, exit 0 | (16,23) |
| 2 | (10,8) | First floor 752, exit 0 | (10,9) |
| On foot | (20,0) | [Indigo Plateau](indigo-plateau.md) 754, south edge (20.31) | (20,0) |

The panel in (14.24) recalls Strength. The passage in (20.3) leads to the plateau. The fence in (21.3) indicates the direction of the League. The pre-view start Kenon is in (10.9) to validate the isolated game. From Viridian City, the player arrives by post.

## Controls and backup

Station 749 controls Roche. Black's native guards (Sprite 72, already used at Saffron City stations) alternate between columns 15 and 17. The scripts use original English dialogues.

| Badge | Native index | Z of the guard and trigger in X = 16 |
| --- | --- | --- |
| Cascade | 1 | 85 |
| Lightning | 2 | 77 |
| Prism | 3 | 69 |
| Soul | 4 | 61 |
| Marais | 5 | 44 |
| Volcano | 6 | 36 |
| Earth | 7 | 28 |

- The tile (16,Z−1) remains blocked as long as the guard does not validate the badge. Automatic refusal brings the player back in (16,Z+1). Talking directly to the guard also allows to present the badge.
- The seven Q1 `route23Pass1` to `route23Pass7` Booleans are missing from the old saves. A success activates them separately. Each entry reapplies collisions by also checking native badges. The return does not restart any validated controls.
- The two close water checks are carried out on land. Soul control precedes the bank because Surf requires this badge. The engine manages boarding, travel and disembarkation between lines 57 and 47. The [capacity](../mods/kanto/field_moves.lua) filter covers areas 428 to 765 and also requires a Pokémon who knows Surf.
- [Victory Road](../mods/kanto/victory.lua) resets its puzzles when the cave exits. No object in the game changes.

## Sources and verifications

Local revisions conforming to [growth](walkthrough.md). In pokered, see `scripts/Route23.asm` (Route23DefaultScript, Route23GuardsYCoords, Route23SetVictoryRoadBoulders), `data/maps/objects/Route23.asm` and `text/Route23.asm` (_Route23YouDontHaveTheBadgeYetText, _Route23OhThatIsTheBadgesText, _Rute23GoRightAheadText, _Ruute23VictoryRoadGateSignText). Pokefirered's `data/maps/Route23/map.json` file is used to record accesses.

- `lua mods/kanto/tests/route23.lua` simulates refusals, validation, backup, reloading, return and conditions of Surf. The 40 Lua scripts pass, including parl.
- `python3 -m unittest maps/tests/test_route23.py` verifies the separation of the sectors, the seven closures and the mandatory passage on the water. Kenon validated, compiled and synchronized the plans.
- Eidos showed the seven refusals, the side dialogue with the back to the pose, the path from the post to the 1F, Surf in both directions, the return to the post, the two doors of the cave in both directions and, in wave 11, the north crossing in both directions. The disk backup remains unverified in Eidos.
- [Comprehensive](../build-atlas/vague10/route23/Route-23-integrale.mp4) of 153.1 s and [extract](../build-atlas/vague10/route23/Route-23.mp4) of 67.4 s. Mutilated captures at 10 images/s, without acceleration, decoded by FFmpeg. The scenes use a backup copy with completed introduction, HM03 and a test Pokémon knowing Surf. Refusals use incomplete badges. The entire journey starts north of the post with the eight badges. South return uses the seven pre-activated validations. The variants and both sides of the cave start at prepared positions. The interior crossing falls under the Victory Road lot.

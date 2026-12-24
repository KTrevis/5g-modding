# Cerulean Cave

[After the League](postgame.md) · [Hall of Fame](hall-of-fame.md) · [Basement meeting](mewtwo.md)

## Entry and recovery

In Red and Blue, `scripts/CeruleanCity.asm` calls `CeruleanCitySuperNerd3Text`. The English text is in `text/CeruleanCity.asm` under `_CeruleanCitySuperNerd3Text`. The Hall of Fame masks the character with `TOGGLE_CERULEAN_CAVE_GUY` in `scripts/HallOfFame.asm`.

In Gen V, [the guard](../mods/kanto/cerulean_cave.lua) takes over the sprite 72 of the agent of Cerulean City. He blocks the only tile in front of door 11, in (17.12), on the plane, that is (145.76) in matrix 281. His English dialogue is original. The guard leaves when the player is Champion and [Celio links Kanto to Hoenn](sevii.md). Eight badges alone are not enough. A new attempt at the League does not restore the guard.

- From the west bank of Route 24, enter the water at (162.41). Take the bridge south and follow the elbow to the west. Land just east of the entrance to Cerulean City (145.75).
- [Surfing](../mods/kanto/field_moves.lua) requires the Soul Badge and a Pokémon who knows the ability. The plans of Route 24, of Cerulean City, of the 1F and of the basement allow navigation.
- The `main` (db959dea1) plans retain their tiles and decorations. The local compiler uses `surfable` for `surfable_water`. The tops and raised ladders share a height of 16 units. The three matrices start in (0.0).

## Walkthrough

| Map | Area and matrix | Blocks | Access |
| --- | --- | --- | --- |
| [1F](../maps/plans/cerulean-cave.json) | 763 · 590 | 1580 and 1581 | Exit (45,26) to Cerulean City |
| [Floor](../maps/plans/cerulean-cave-upper-floor.json) | 764 · 591 | 1582 and 1583 | Six ladders towards 1F |
| [Basement](../maps/plans/cerulean-cave-b1f.json) | 765 · 592 | 1584 and 1585 | (17.10) towards 1F (13.11) |

At 1F, reach the northeast bank from the entrance, cross the basin west and descend southwest. Land in (23.20). Mount the steps in (17.22) and follow the west edge until (13.11). Detour through the upper floor is optional.

The 1F ↔ storey pairs are (22.5) ↔ (25.8), (46.5) ↔ (45.8), (14.7) ↔ (17.10), (17.18) ↔ (19.18), (36.14) ↔ (35.14) and (42.13) ↔ (38.13).

In the basement, follow the steps (25.8), bypass the hall north and east, climb by (41.23) and descend by (30.15). Follow the gallery towards (32.23), then (29.23). Use Surf from (29.24) to the west. Land in (19.20) and climb to the island. The encounter in (19.17) belongs to [Lot Mewtwo](mewtwo.md).

## Objects

The eight visible objects follow `data/maps/objects/CeruleanCave{1F,2F,B1F}.asm` of pokered. The two hidden objects come from `data/events/hidden_events.asm`. The plans provided follow a different geography from Gen I. The positions were adapted to the galleries and rocks, after comparison with `data/maps/CeruleanCave_{1F,2F,B1F}/map.json` of pokefirered.

| Level | Visible objects | Rocks to be examined |
| --- | --- | --- |
| 1F | Full Restore (18.25), Max Elixir (50.6), Nugget (24.5) | Rare Candy (32,17) |
| Floor | PP Up (45,16), Ultra Ball (21,22), Full Restore (30,9) | None |
| Basement | Ultra Ball (37,16), Max Revive (44,6) | Ultra Ball (48.9) |

The [ten fields Q1](../mods/kanto/cerulean_cave_fields.lua)s are independent. Pickup validates the field only after adding to the Bag. The player can try again if the Bag is full. No items in the catalog have changed.

## Wave 12 verification

- [Simulation Lua](../mods/kanto/tests/cerulean_cave.lua) of the side guard, of the restoration of its pose, of the save, of the conditions of Surf and of the ten rallies with failure and then resumed. The 47 Lua scripts pass.
- Kenon has checked, compiled and published the plans. The 237 previous entries of the index are identical. The Rust tests cover heights, returns and connectedness. 106 tests pass and 3 are ignored. The 9 Python tests pass.
- Eidos showed the side refusal, the save at the Hall of Fame and the record recovery at Pallet Town. After a test trip to Cerulean City, the passage is free. Another take follows the river from Route 24 to 1F. The two inner routes reach the basement and then the island with the direction of the player driven by script. The seven scales work in both directions. The ten winning messages and the return to Ceruleans City are visible.
- [Extract of 76 s](../build-atlas/vague12/caverne/Caverne-extrait.mp4) and [5 min 30 s integral](../build-atlas/vague12/caverne/Caverne-integrale.mp4). The two silent MP4s are decoded in full by FFmpeg. Screen over 12 captures/s, export at 30 images/s, without acceleration.
- Catch limits: profile copies, Hall of Fame prepared in stage 6, other shots with badges, HM03, Surf and pre-activated title except for the guard. Route 24 coach already beaten. Departures prepared by section, ladder and object. The journey from Pallet Town, the Bag full and the recovery of each object on disk are not filmed. The fight is in the Mewtwo lot.

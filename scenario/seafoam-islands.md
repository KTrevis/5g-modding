# Seafoam Islands · Roads 19 and 20

## Reference Gen I · Crossing from Fuchsia City

- Since [Fuchsia City](fuchsia.md), use Surf south on Route 19, then west on Route 20. Swim fighting is `scripts/Route19.asm` and `scripts/Route20.asm`. [Route 21](cinnabar-island.md) offers another access to Cinnabar Island.
- With Strength, bring down the two rocks from the ground floor through the successive holes. The scripts `scripts/SeafoamIslands1F.asm`, `scripts/SeafoamIslandsB1F.asm` and `scripts/SeafoamIslandsB2F.asm` memorize each fall. At B3F, `scripts/SeafoamIslandsB3F.asm` test together `EVENT_SEAFOAM3_BOULDER1_DOWN_HOLE` and `EVENT_SEAFOAM3_BOULDER2_DOWN_HOLE`. Only one fall does not neutralize the current.
- A second pair of B3F rocks controls the lower level current. In `scripts/SeafoamIslandsB4F.asm`, follow `SeafoamIslandsB4FDefaultScript` and the two states `EVENT_SEAFOAM4_BOULDER1_DOWN_HOLE` and `EVENT_SEAFOAM4_BOULDER2_DOWN_HOLE`. This puzzle allows to approach Articuno.
- On return to Route 20, `Route20BoulderScript` treats pairs separately. Each incomplete pair returns to its starting positions. Keep the pairs complete.

## Optional meeting

The placement of `data/maps/objects/SeafoamIslandsB4F.asm` fixed Articuno at level 50. `ArticunoTrainerHeader` uses `EVENT_BEAT_ARTICUNO`. The meeting does not give any badge and does not condition the gym of Cinnabar Island.

English text in `text/SeafoamIslandsB4F.asm` → [`_SeafoamIslandsB4FBouldersSignText`](maps/SeafoamIslandsB4F.md#seafoamislandsb4fboulderssigntext), [`_SeafoamIslandsB4FDangerSignText`](maps/SeafoamIslandsB4F.md#seafoamislandsb4fdangersigntext) and [`_SeafoamIslandsB4FArticunoBattleText`](maps/SeafoamIslandsB4F.md#seafoamislandsb4farticunobattletext).

## Gen V adaptation

The [scenes](../mods/kanto/seafoam.lua) and [backup fields](../mods/kanto/seafoam_fields.lua) use the original plans below. The English dialogues are unpublished. Both matrices retain their origins. The coordinates of the table are local to the plans.

| Map | Area | Passage |
| --- | --- | --- |
| [Route 19](../maps/plans/route-19.json) | 740 | South exit from Fuchsia City, beach and then surf west at lines 43 to 50. |
| [Route 20 east](../maps/plans/route-20-east.json) | 741 | Door (10,14) side Fuchsia City. |
| [1F](../maps/plans/seafoam-islands.json) | 742 | East (23.27) and West (8.27). Well (20.11) and (26.11). |
| [B1F](../maps/plans/seafoam-islands-b1f.json) | 743 | Well at line 12. |
| [B2F](../maps/plans/seafoam-islands-b2f.json) | 744 | Well at line 13. |
| [SS3](../maps/plans/seafoam-islands-b3f.json) | 745 | Running south at columns 15 and 16, lines 4 to 27. Second pair of wells at line 16. Scale (23.23) towards SS4. |
| [SS4](../maps/plans/seafoam-islands-b4f.json) | 746 | Running west at line 16, columns 3 to 28. Articuno (16.9) on the north shore. |
| [Route 20 West](../maps/plans/route-20-west.json) | 747 | Gate (52,14) side Cinnabar Island. Surfing west at lines 13 to 16. |

- The 20 teams follow the species and levels of `data/trainers/parties.asm` and the indices of `data/maps/objects/Route19.asm` and `Route20.asm`. Each win has its indicator `foamTrainer1` to `foamTrainer20`. Swimming men use native codes 40 and 41 and classes 84 and 85. The birdwatcher stands on the western island. Names, attacks, angles of sight and detection distances are adapted to these roads.
- Surfing uses the native land of plans `surfable`, the Badge Soul and a team that knows Surf. For Strength, place to the north of the rock, look south and confirm. You need the Badge Prism and a Pokémon out of Egg that knows Strength. The thrusts are guided towards the nearby well.
- The drop levels `foamWest` and `foamEast` range from 0 to 3. Indicators `foamDeepWest` and `foamDeepEast` memorize the second pair of rocks. A fall of the player leaves it on the starting bank, away from the next rock. Both exits of the cave keep the finished pairs and reset each incomplete pair.
- The five planes use `ice_cave`. The blue crystals are fixed and the grey rocks can be pushed with Strength. The ice is decorative and does not drag the player.
- The two rocks of the 1F must reach the SS3 to open the west passage. The second pair, pushed from SS3 to SS4, frees the crossing to Articuno. Only one rock is not enough. Upon entering each floor, the game rereads the save states and animates the active tiles with a pattern of zigzag waves. The drift is triggered on these same tiles, without dialogue. The movement of the waves stops once the passage is clear and Surf retains its usual animation.
- The drop positions are specific to these galleries. The coordinates of `data/maps/SeafoamIslands_B4F/map.json` are not transposed. The four wells series correspond to `Seafoam1HolesCoords` up to `Seafoam4HolesCoords` in the Gen I scripts. The two SS4 signs indicate the crossing to the north shore and indicate the bird's presence.
- Articuno uses native sprite 4241 and species 144 at level 50. The map shares graphics bank 130 with B3F. Bank 138 rendered this sprite as black stripes. Accepting the prompt centers the camera on the bird. The native field light narrows around its sprite and brightens with its cry. The camera and lighting return to normal before the battle starts. Only capture sets `beatArticuno`. The encounter remains optional and repeatable until then.

## Gen V checks

- From the root, launch `lua mods/kanto/tests/seafoam.lua` and `lua mods/kanto/tests/parcel.lua`. The first simulation Strength, falls, drift and crossing after the two thrusts, the two exits, the save, the twenty fights and the exits of the encounter.
- In Eidos, the development captures use backup copies with CS, badges and Pokémon test. Checks carried out on both coasts, four descents per ladder, eight thrusts, drift and crossing after blocking the rapids and the Articuno K.O.. The [current encounter](../build-atlas/refonte/light-ice/ice.mp4) starts west of Articuno with the rapids stopped and a level 100 Zekrom on a test profile. The recording uses the MAX setting and preserves the game frame sequence without audio. Articuno stayed on the island and accepted a second challenge in a separate test. The capture and defeat remain simulated.
- The Kenon warnings of zones 740, 741 and 747 concern decorating water beyond the reefs. Playable passages remain connected. The rocks cover only the contour of the reefs to limit the size of blocks in memory.

## Gen I reference sheets

[Route19](maps/Route19.md) · [Route20](maps/Route20.md) · [SeafoamIslands1F](maps/SeafoamIslands1F.md) · [SeafoamIslandsB1F](maps/SeafoamIslandsB1F.md) · [SeafoamIslandsB2F](maps/SeafoamIslandsB2F.md) · [SeafoamIslandsB3F](maps/SeafoamIslandsB3F.md) · [SeafoamIslandsB4F](maps/SeafoamIslandsB4F.md)

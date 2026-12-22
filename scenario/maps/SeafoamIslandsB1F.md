# SeafoamIslandsB1F

[Seafoam Islands](../seafoam-islands.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_BoulderText`](text_1.md#bouldertext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 17, 6 | `SEAFOAMISLANDSB1F_BOULDER1` · initially hidden (`TOGGLE_SEAFOAM_ISLANDS_B1F_BOULDER_1`) | Fixed, moving rock | `TEXT_SEAFOAMISLANDSB1F_BOULDER1` | `BoulderText` |
| 22, 6 | `SEAFOAMISLANDSB1F_BOULDER2` · initially hidden (`TOGGLE_SEAFOAM_ISLANDS_B1F_BOULDER_2`) | Fixed, moving rock | `TEXT_SEAFOAMISLANDSB1F_BOULDER2` | `BoulderText` |

## Conditions and sequence

### `scripts/SeafoamIslandsB1F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `SeafoamIslandsB1F_Script` | 2–19 | Check `BIT_PUSHED_BOULDER` · Clear `BIT_PUSHED_BOULDER` · See `Seafoam2HolesCoords` · Test the rock · Compare `wCoordIndex` to `$1` → different: `.boulder2FellDownHole` · Set `EVENT_SEAFOAM2_BOULDER1_DOWN_HOLE` |
| `SeafoamIslandsB1F_Script` | 2–19 | Presence of `TOGGLE_SEAFOAM_ISLANDS_B1F_BOULDER_1` · Presence of `TOGGLE_SEAFOAM_ISLANDS_B2F_BOULDER_1` · To `.hideAndShowBoulderObjects` |
| `SeafoamIslandsB1F_Script.boulder2FellDownHole` | 21–25 | Set `EVENT_SEAFOAM2_BOULDER2_DOWN_HOLE` · Presence of `TOGGLE_SEAFOAM_ISLANDS_B1F_BOULDER_2` · Presence of `TOGGLE_SEAFOAM_ISLANDS_B2F_BOULDER_2` |
| `SeafoamIslandsB1F_Script.noBoulderWasPushed` | 34–37 | See `Seafoam2HolesCoords` · Test the passage |
| `Seafoam2HolesCoords` | 40–42 | Boxes (18, 6), (23, 6) |

## English dialogue

No text block specific to this map. See shared interactions and possible cross-references.

## Exits and connections

Sources · `data/maps/objects/SeafoamIslandsB1F.asm` and `data/maps/headers/SeafoamIslandsB1F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 4, 2 | [SeafoamIslandsB2F](SeafoamIslandsB2F.md) | 1 |
| 2 | 7, 5 | [SeafoamIslands1F](SeafoamIslands1F.md) | 5 |
| 3 | 13, 7 | [SeafoamIslandsB2F](SeafoamIslandsB2F.md) | 3 |
| 4 | 19, 15 | [SeafoamIslandsB2F](SeafoamIslandsB2F.md) | 4 |
| 5 | 23, 15 | [SeafoamIslands1F](SeafoamIslands1F.md) | 7 |
| 6 | 25, 11 | [SeafoamIslandsB2F](SeafoamIslandsB2F.md) | 6 |
| 7 | 25, 3 | [SeafoamIslands1F](SeafoamIslands1F.md) | 6 |

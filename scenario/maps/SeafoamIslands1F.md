# SeafoamIslands1F

[Seafoam Islands](../seafoam-islands.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_BoulderText`](text_1.md#bouldertext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 18, 10 | `SEAFOAMISLANDS1F_BOULDER1` · initially visible (`TOGGLE_SEAFOAM_ISLANDS_1F_BOULDER_1`) | Fixed, moving rock | `TEXT_SEAFOAMISLANDS1F_BOULDER1` | `BoulderText` |
| 26, 7 | `SEAFOAMISLANDS1F_BOULDER2` · initially visible (`TOGGLE_SEAFOAM_ISLANDS_1F_BOULDER_2`) | Fixed, moving rock | `TEXT_SEAFOAMISLANDS1F_BOULDER2` | `BoulderText` |

## Conditions and sequence

### `scripts/SeafoamIslands1F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `SeafoamIslands1F_Script` | 2–20 | Set `EVENT_IN_SEAFOAM_ISLANDS` · Check `BIT_PUSHED_BOULDER` · Clear `BIT_PUSHED_BOULDER` · See `Seafoam1HolesCoords` · Test the rock · Compare `wCoordIndex` to `$1` → different: `.boulder2FellDownHole` |
| `SeafoamIslands1F_Script` | 2–20 | Set `EVENT_SEAFOAM1_BOULDER1_DOWN_HOLE` · Presence of `TOGGLE_SEAFOAM_ISLANDS_1F_BOULDER_1` · Presence of `TOGGLE_SEAFOAM_ISLANDS_B1F_BOULDER_1` · To `.hideAndShowBoulderObjects` |
| `SeafoamIslands1F_Script.boulder2FellDownHole` | 22–26 | Set `EVENT_SEAFOAM1_BOULDER2_DOWN_HOLE` · Presence of `TOGGLE_SEAFOAM_ISLANDS_1F_BOULDER_2` · Presence of `TOGGLE_SEAFOAM_ISLANDS_B1F_BOULDER_2` |
| `SeafoamIslands1F_Script.noBoulderWasPushed` | 35–38 | See `Seafoam1HolesCoords` · Test the passage |
| `Seafoam1HolesCoords` | 41–43 | Boxes (17, 6), (24, 6) |

## English dialogue

No text block specific to this map. See shared interactions and possible cross-references.

## Exits and connections

Sources · `data/maps/objects/SeafoamIslands1F.asm` and `data/maps/headers/SeafoamIslands1F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 4, 17 | Dynamic return (`LAST_MAP`) | 1 |
| 2 | 5, 17 | Dynamic return (`LAST_MAP`) | 1 |
| 3 | 26, 17 | Dynamic return (`LAST_MAP`) | 2 |
| 4 | 27, 17 | Dynamic return (`LAST_MAP`) | 2 |
| 5 | 7, 5 | [SeafoamIslandsB1F](SeafoamIslandsB1F.md) | 2 |
| 6 | 25, 3 | [SeafoamIslandsB1F](SeafoamIslandsB1F.md) | 7 |
| 7 | 23, 15 | [SeafoamIslandsB1F](SeafoamIslandsB1F.md) | 5 |

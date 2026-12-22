# SeafoamIslandsB2F

[Seafoam Islands](../seafoam-islands.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_BoulderText`](text_1.md#bouldertext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 18, 6 | `SEAFOAMISLANDSB2F_BOULDER1` · initially hidden (`TOGGLE_SEAFOAM_ISLANDS_B2F_BOULDER_1`) | Fixed, moving rock | `TEXT_SEAFOAMISLANDSB2F_BOULDER1` | `BoulderText` |
| 23, 6 | `SEAFOAMISLANDSB2F_BOULDER2` · initially hidden (`TOGGLE_SEAFOAM_ISLANDS_B2F_BOULDER_2`) | Fixed, moving rock | `TEXT_SEAFOAMISLANDSB2F_BOULDER2` | `BoulderText` |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 15, 15 | `HiddenItems` | `NUGGET` |

## Conditions and sequence

### `scripts/SeafoamIslandsB2F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `SeafoamIslandsB2F_Script` | 2–19 | Check `BIT_PUSHED_BOULDER` · Clear `BIT_PUSHED_BOULDER` · See `Seafoam3HolesCoords` · Test the rock · Compare `wCoordIndex` to `$1` → different: `.boulder2FellDownHole` · Set `EVENT_SEAFOAM3_BOULDER1_DOWN_HOLE` |
| `SeafoamIslandsB2F_Script` | 2–19 | Presence of `TOGGLE_SEAFOAM_ISLANDS_B2F_BOULDER_1` · Presence of `TOGGLE_SEAFOAM_ISLANDS_B3F_BOULDER_3` · To `.hideAndShowBoulderObjects` |
| `SeafoamIslandsB2F_Script.boulder2FellDownHole` | 21–25 | Set `EVENT_SEAFOAM3_BOULDER2_DOWN_HOLE` · Presence of `TOGGLE_SEAFOAM_ISLANDS_B2F_BOULDER_2` · Presence of `TOGGLE_SEAFOAM_ISLANDS_B3F_BOULDER_4` |
| `SeafoamIslandsB2F_Script.noBoulderWasPushed` | 34–37 | See `Seafoam3HolesCoords` · Test the passage |
| `Seafoam3HolesCoords` | 40–42 | Cases (19, 6), (22, 6) |

## English dialogue

No text block specific to this map. See shared interactions and possible cross-references.

## Exits and connections

Sources · `data/maps/objects/SeafoamIslandsB2F.asm` and `data/maps/headers/SeafoamIslandsB2F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 5, 3 | [SeafoamIslandsB1F](SeafoamIslandsB1F.md) | 1 |
| 2 | 5, 13 | [SeafoamIslandsB3F](SeafoamIslandsB3F.md) | 1 |
| 3 | 13, 7 | [SeafoamIslandsB1F](SeafoamIslandsB1F.md) | 3 |
| 4 | 19, 15 | [SeafoamIslandsB1F](SeafoamIslandsB1F.md) | 4 |
| 5 | 25, 3 | [SeafoamIslandsB3F](SeafoamIslandsB3F.md) | 4 |
| 6 | 25, 11 | [SeafoamIslandsB1F](SeafoamIslandsB1F.md) | 6 |
| 7 | 25, 14 | [SeafoamIslandsB3F](SeafoamIslandsB3F.md) | 5 |

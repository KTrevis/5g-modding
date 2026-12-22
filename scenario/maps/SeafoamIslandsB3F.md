# SeafoamIslandsB3F

[Seafoam Islands](../seafoam-islands.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_BoulderText`](text_1.md#bouldertext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 5, 14 | `SEAFOAMISLANDSB3F_BOULDER1` | Fixed, moving rock | `TEXT_SEAFOAMISLANDSB3F_BOULDER1` | `BoulderText` |
| 3, 15 | `SEAFOAMISLANDSB3F_BOULDER2` · initially visible (`TOGGLE_SEAFOAM_ISLANDS_B3F_BOULDER_1`) | Fixed, moving rock | `TEXT_SEAFOAMISLANDSB3F_BOULDER2` | `BoulderText` |
| 8, 14 | `SEAFOAMISLANDSB3F_BOULDER3` · initially visible (`TOGGLE_SEAFOAM_ISLANDS_B3F_BOULDER_2`) | Fixed, moving rock | `TEXT_SEAFOAMISLANDSB3F_BOULDER3` | `BoulderText` |
| 9, 14 | `SEAFOAMISLANDSB3F_BOULDER4` | Fixed, moving rock | `TEXT_SEAFOAMISLANDSB3F_BOULDER4` | `BoulderText` |
| 18, 6 | `SEAFOAMISLANDSB3F_BOULDER5` · initially hidden (`TOGGLE_SEAFOAM_ISLANDS_B3F_BOULDER_3`) | Stationary, any direction | `TEXT_SEAFOAMISLANDSB3F_BOULDER5` | `BoulderText` |
| 19, 6 | `SEAFOAMISLANDSB3F_BOULDER6` · initially hidden (`TOGGLE_SEAFOAM_ISLANDS_B3F_BOULDER_4`) | Stationary, any direction | `TEXT_SEAFOAMISLANDSB3F_BOULDER6` | `BoulderText` |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 9, 16 | `HiddenItems` | `MAX_ELIXER` |

## Conditions and sequence

### `scripts/SeafoamIslandsB3F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `SeafoamIslandsB3F_Script` | 2–19 | Check `BIT_PUSHED_BOULDER` · Clear `BIT_PUSHED_BOULDER` · See `Seafoam4HolesCoords` · Test the rock · Compare `wCoordIndex` to `$1` → different: `.boulder2FellDownHole` · Set `EVENT_SEAFOAM4_BOULDER1_DOWN_HOLE` |
| `SeafoamIslandsB3F_Script` | 2–19 | Presence of `TOGGLE_SEAFOAM_ISLANDS_B3F_BOULDER_1` · Presence of `TOGGLE_SEAFOAM_ISLANDS_B4F_BOULDER_1` · To `.hideAndShowBoulderObjects` |
| `SeafoamIslandsB3F_Script.boulder2FellDownHole` | 21–25 | Set `EVENT_SEAFOAM4_BOULDER2_DOWN_HOLE` · Presence of `TOGGLE_SEAFOAM_ISLANDS_B3F_BOULDER_2` · Presence of `TOGGLE_SEAFOAM_ISLANDS_B4F_BOULDER_2` |
| `SeafoamIslandsB3F_Script.hideAndShowBoulderObjects` | 27–33 | To `.runCurrentMapScript` |
| `SeafoamIslandsB3F_Script.noBoulderWasPushed` | 35–41 | See `Seafoam4HolesCoords` · Test the passage · Check `BIT_DUNGEON_WARP` → active: return |
| `Seafoam4HolesCoords` | 48–50 | Boxes (3, 16), (6, 16) |
| `SeafoamIslandsB3FDefaultScript` | 61–79 | Check `EVENT_SEAFOAM3_BOULDER1_DOWN_HOLE` and `EVENT_SEAFOAM3_BOULDER2_DOWN_HOLE` → both: back · Compare `wYCoord` to `8` → different: back · Compare `wXCoord` to `15` → different: back · Impaired procedure · Set `BIT_FORCED_WARP` · Next → `SeafoamIslandsB3FObjectMoving1Script` |
| `RLEList_ForcedSurfingStrongCurrentNearSteps` | 82–85 | Player ▼×3 →×5 ▼×6 |
| `SeafoamIslandsB3FObjectMoving1Script` | 88–93 | Next → `SeafoamIslandsB3FDefaultScript` |
| `SeafoamIslandsB3FMoveObjectScript` | 96–105 | Check `EVENT_SEAFOAM3_BOULDER1_DOWN_HOLE` and `EVENT_SEAFOAM3_BOULDER2_DOWN_HOLE` → both: back · Compare `wXCoord` to `18` → equal: `.playerFellThroughHoleLeft` · Next → `SeafoamIslandsB3FDefaultScript` · To `.forceSurfMovement` |
| `SeafoamIslandsB3FMoveObjectScript.forceSurfMovement` | 109–119 | Set `BIT_SCRIPTED_MOVEMENT_STATE` · Set `BIT_FORCED_WARP` · Next → `SeafoamIslandsB3FObjectMoving2Script` |
| `SeafoamIslandsB3FMoveObjectScript.RLEList_StrongCurrentNearRightBoulder` | 125–129 | Player ← ▼×4 →×2 ▼×6 |
| `SeafoamIslandsB3FMoveObjectScript.RLEList_StrongCurrentNearLeftBoulder` | 132–135 | Player ▼×4 →×2 ▼×6 |
| `SeafoamIslandsB3FObjectMoving2Script` | 138–143 | Next → `SeafoamIslandsB3FDefaultScript` |

## English dialogue

No text block specific to this map. See shared interactions and possible cross-references.

## Exits and connections

Sources · `data/maps/objects/SeafoamIslandsB3F.asm` and `data/maps/headers/SeafoamIslandsB3F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 5, 12 | [SeafoamIslandsB2F](SeafoamIslandsB2F.md) | 2 |
| 2 | 8, 6 | [SeafoamIslandsB4F](SeafoamIslandsB4F.md) | 3 |
| 3 | 25, 4 | [SeafoamIslandsB4F](SeafoamIslandsB4F.md) | 4 |
| 4 | 25, 3 | [SeafoamIslandsB2F](SeafoamIslandsB2F.md) | 5 |
| 5 | 25, 14 | [SeafoamIslandsB2F](SeafoamIslandsB2F.md) | 7 |
| 6 | 20, 17 | [SeafoamIslandsB4F](SeafoamIslandsB4F.md) | 1 |
| 7 | 21, 17 | [SeafoamIslandsB4F](SeafoamIslandsB4F.md) | 2 |

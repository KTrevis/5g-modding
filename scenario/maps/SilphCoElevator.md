# SilphCoElevator

[Saffron City](../saffron.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 3, 0 | Scenery | — | `TEXT_SILPHCOELEVATOR_ELEVATOR` | `SilphCoElevatorElevatorText` |

## Conditions and sequence

### `scripts/SilphCoElevator.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `SilphCoElevator_Script` | 2–15 | Check `BIT_CUR_MAP_USED_ELEVATOR` · Clear `BIT_CUR_MAP_USED_ELEVATOR` |
| `SilphCoElevatorElevatorText` | 84–88 | To `SilphCoElevatorCopyWarpMapsScript` · Choose the floor |

## English dialogue

No text block specific to this map. See shared interactions and possible cross-references.

## Exits and connections

Sources · `data/maps/objects/SilphCoElevator.asm` and `data/maps/headers/SilphCoElevator.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 1, 3 | `UNUSED_MAP_ED` | 1 |
| 2 | 2, 3 | `UNUSED_MAP_ED` | 1 |

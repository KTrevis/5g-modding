# CeladonMartElevator

[Celadon City](../celadon.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 3, 0 | Scenery | — | `TEXT_CELADONMARTELEVATOR` | `CeladonMartElevatorText` |

## Conditions and sequence

### `scripts/CeladonMartElevator.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `CeladonMartElevator_Script` | 2–15 | Check `BIT_CUR_MAP_USED_ELEVATOR` · Clear `BIT_CUR_MAP_USED_ELEVATOR` |
| `CeladonMartElevatorText` | 69–73 | To `CeladonMartElevatorCopyWarpMapsScript` · Choose the floor |

## English dialogue

No text block specific to this map. See shared interactions and possible cross-references.

## Exits and connections

Sources · `data/maps/objects/CeladonMartElevator.asm` and `data/maps/headers/CeladonMartElevator.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 1, 3 | [CeladonMart1F](CeladonMart1F.md) | 6 |
| 2 | 2, 3 | [CeladonMart1F](CeladonMart1F.md) | 6 |

# CeruleanCave1F

[After the League and optional goals](../postgame.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 7, 13 | `CERULEANCAVE1F_FULL_RESTORE` · initially visible (`TOGGLE_CERULEAN_CAVE_1F_ITEM_1`) · item `FULL_RESTORE` | Stationary, any direction | `TEXT_CERULEANCAVE1F_FULL_RESTORE` | `PickUpItemText` |
| 19, 3 | `CERULEANCAVE1F_MAX_ELIXER` · initially visible (`TOGGLE_CERULEAN_CAVE_1F_ITEM_2`) · item `MAX_ELIXER` | Stationary, any direction | `TEXT_CERULEANCAVE1F_MAX_ELIXER` | `PickUpItemText` |
| 5, 0 | `CERULEANCAVE1F_NUGGET` · initially visible (`TOGGLE_CERULEAN_CAVE_1F_ITEM_3`) · item `NUGGET` | Stationary, any direction | `TEXT_CERULEANCAVE1F_NUGGET` | `PickUpItemText` |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 14, 11 | `HiddenItems` | `RARE_CANDY` |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

No text block specific to this map. See shared interactions and possible cross-references.

## Exits and connections

Sources · `data/maps/objects/CeruleanCave1F.asm` and `data/maps/headers/CeruleanCave1F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 24, 17 | Dynamic return (`LAST_MAP`) | 7 |
| 2 | 25, 17 | Dynamic return (`LAST_MAP`) | 7 |
| 3 | 27, 1 | [CeruleanCave2F](CeruleanCave2F.md) | 1 |
| 4 | 23, 7 | [CeruleanCave2F](CeruleanCave2F.md) | 2 |
| 5 | 18, 9 | [CeruleanCave2F](CeruleanCave2F.md) | 3 |
| 6 | 7, 1 | [CeruleanCave2F](CeruleanCave2F.md) | 4 |
| 7 | 1, 3 | [CeruleanCave2F](CeruleanCave2F.md) | 5 |
| 8 | 3, 11 | [CeruleanCave2F](CeruleanCave2F.md) | 6 |
| 9 | 0, 6 | [CeruleanCaveB1F](CeruleanCaveB1F.md) | 1 |

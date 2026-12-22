# CeruleanCave2F

[After the League and optional goals](../postgame.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 29, 9 | `CERULEANCAVE2F_PP_UP` · initially visible (`TOGGLE_CERULEAN_CAVE_2F_ITEM_1`) · item `PP_UP` | Stationary, any direction | `TEXT_CERULEANCAVE2F_PP_UP` | `PickUpItemText` |
| 4, 15 | `CERULEANCAVE2F_ULTRA_BALL` · initially visible (`TOGGLE_CERULEAN_CAVE_2F_ITEM_2`) · item `ULTRA_BALL` | Stationary, any direction | `TEXT_CERULEANCAVE2F_ULTRA_BALL` | `PickUpItemText` |
| 13, 6 | `CERULEANCAVE2F_FULL_RESTORE` · initially visible (`TOGGLE_CERULEAN_CAVE_2F_ITEM_3`) · item `FULL_RESTORE` | Stationary, any direction | `TEXT_CERULEANCAVE2F_FULL_RESTORE` | `PickUpItemText` |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

No text block specific to this map. See shared interactions and possible cross-references.

## Exits and connections

Sources · `data/maps/objects/CeruleanCave2F.asm` and `data/maps/headers/CeruleanCave2F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 29, 1 | [CeruleanCave1F](CeruleanCave1F.md) | 3 |
| 2 | 22, 6 | [CeruleanCave1F](CeruleanCave1F.md) | 4 |
| 3 | 19, 7 | [CeruleanCave1F](CeruleanCave1F.md) | 5 |
| 4 | 9, 1 | [CeruleanCave1F](CeruleanCave1F.md) | 6 |
| 5 | 1, 3 | [CeruleanCave1F](CeruleanCave1F.md) | 7 |
| 6 | 3, 11 | [CeruleanCave1F](CeruleanCave1F.md) | 8 |

# UndergroundPathRoute5

[Routes 5 to 8](../passages.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_WannaTrade1Text`](text_7.md#wannatrade1text)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 2, 3 | `UNDERGROUNDPATHROUTE5_LITTLE_GIRL` | Stationary, any direction | `TEXT_UNDERGROUNDPATHROUTE5_LITTLE_GIRL` | `UndergroundPathRoute5LittleGirlText` |

## Conditions and sequence

### `scripts/UndergroundPathRoute5.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `UndergroundPathRoute5LittleGirlText` | 14–19 | Trade `TRADE_FOR_SPOT` · Propose an exchange |

## English dialogue

No text block specific to this map. See shared interactions and possible cross-references.

## Exits and connections

Sources · `data/maps/objects/UndergroundPathRoute5.asm` and `data/maps/headers/UndergroundPathRoute5.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 3, 7 | Dynamic return (`LAST_MAP`) | 4 |
| 2 | 4, 7 | Dynamic return (`LAST_MAP`) | 4 |
| 3 | 4, 4 | [UndergroundPathNorthSouth](UndergroundPathNorthSouth.md) | 1 |

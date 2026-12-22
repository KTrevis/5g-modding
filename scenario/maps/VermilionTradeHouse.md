# VermilionTradeHouse

[Vermilion City](../vermilion.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_WannaTrade1Text`](text_7.md#wannatrade1text)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 3, 5 | `VERMILIONTRADEHOUSE_LITTLE_GIRL` | Stationary, facing north | `TEXT_VERMILIONTRADEHOUSE_LITTLE_GIRL` | `VermilionTradeHouseLittleGirlText` |

## Conditions and sequence

### `scripts/VermilionTradeHouse.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `VermilionTradeHouseLittleGirlText` | 9–13 | Trade `TRADE_FOR_DUX` · Propose an exchange |

## English dialogue

No text block specific to this map. See shared interactions and possible cross-references.

## Exits and connections

Sources · `data/maps/objects/VermilionTradeHouse.asm` and `data/maps/headers/VermilionTradeHouse.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 7 | Dynamic return (`LAST_MAP`) | 8 |
| 2 | 3, 7 | Dynamic return (`LAST_MAP`) | 8 |

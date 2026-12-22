# CeruleanTradeHouse

[Cerulean City](../cerulean.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_WannaTrade1Text`](text_7.md#wannatrade1text)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 5, 4 | `CERULEANTRADEHOUSE_GRANNY` | Stationary, facing west | `TEXT_CERULEANTRADEHOUSE_GRANNY` | [`CeruleanTradeHouseGrannyText`](CeruleanTradeHouse.md#ceruleantradehousegrannytext) |
| 1, 2 | `CERULEANTRADEHOUSE_GAMBLER` | Stationary, any direction | `TEXT_CERULEANTRADEHOUSE_GAMBLER` | `CeruleanTradeHouseGamblerText` |

## Conditions and sequence

### `scripts/CeruleanTradeHouse.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `CeruleanTradeHouseGamblerText` | 14–18 | Trade `TRADE_FOR_LOLA` · Propose an exchange |

## English dialogue

### CeruleanTradeHouseGrannyText

`_CeruleanTradeHouseGrannyText` · [text/CeruleanTradeHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanTradeHouse.asm#L1) · `CeruleanTradeHouseGrannyText`

~~~text
My husband likes
trading POKéMON.

If you are a
collector, would
you please trade
with him?
~~~

## Exits and connections

Sources · `data/maps/objects/CeruleanTradeHouse.asm` and `data/maps/headers/CeruleanTradeHouse.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 7 | Dynamic return (`LAST_MAP`) | 2 |
| 2 | 3, 7 | Dynamic return (`LAST_MAP`) | 2 |

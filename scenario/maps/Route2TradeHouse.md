# Route2TradeHouse

[Route 2, Viridian Forest and Pewter City](../pewter.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_WannaTrade1Text`](text_7.md#wannatrade1text)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 2, 4 | `ROUTE2TRADEHOUSE_SCIENTIST` | Stationary, facing east | `TEXT_ROUTE2TRADEHOUSE_SCIENTIST` | [`Route2TradeHouseScientistText`](Route2TradeHouse.md#route2tradehousescientisttext) |
| 4, 1 | `ROUTE2TRADEHOUSE_GAMEBOY_KID` | Stationary, facing south | `TEXT_ROUTE2TRADEHOUSE_GAMEBOY_KID` | `Route2TradeHouseGameboyKidText` |

## Conditions and sequence

### `scripts/Route2TradeHouse.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `Route2TradeHouseGameboyKidText` | 14–18 | Trade `TRADE_FOR_MARCEL` · Propose an exchange |

## English dialogue

### Route2TradeHouseScientistText

`_Route2TradeHouseScientistText` · [text/Route2TradeHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route2TradeHouse.asm#L1) · `Route2TradeHouseScientistText`

~~~text
A fainted POKéMON
can't fight. But,
it can still use
moves like CUT!
~~~

## Exits and connections

Sources · `data/maps/objects/Route2TradeHouse.asm` and `data/maps/headers/Route2TradeHouse.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 7 | Dynamic return (`LAST_MAP`) | 3 |
| 2 | 3, 7 | Dynamic return (`LAST_MAP`) | 3 |

# Route2

[Route 2, Viridian Forest and Pewter City](../pewter.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 5, 65 | Scenery | — | `TEXT_ROUTE2_SIGN` | [`Route2SignText`](Route2.md#route2signtext) |
| 11, 11 | Scenery | — | `TEXT_ROUTE2_DIGLETTS_CAVE_SIGN` | [`Route2DiglettsCaveSignText`](Route2.md#route2diglettscavesigntext) |
| 13, 54 | `ROUTE2_MOON_STONE` · initially visible (`TOGGLE_ROUTE_2_ITEM_1`) · item `MOON_STONE` | Stationary, any direction | `TEXT_ROUTE2_MOON_STONE` | `PickUpItemText` |
| 13, 45 | `ROUTE2_HP_UP` · initially visible (`TOGGLE_ROUTE_2_ITEM_2`) · item `HP_UP` | Stationary, any direction | `TEXT_ROUTE2_HP_UP` | `PickUpItemText` |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### Route2SignText

`_Route2SignText` · [text/Route2.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route2.asm#L1) · `Route2SignText`

~~~text
ROUTE 2
VIRIDIAN CITY -
PEWTER CITY
~~~

### Route2DiglettsCaveSignText

`_Route2DiglettsCaveSignText` · [text/Route2.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route2.asm#L7) · `Route2DiglettsCaveSignText`

~~~text
DIGLETT's CAVE
~~~

## Exits and connections

Sources · `data/maps/objects/Route2.asm` and `data/maps/headers/Route2.asm`

North → [PewterCity](PewterCity.md) · South → [ViridianCity](ViridianCity.md)

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 12, 9 | [DiglettsCaveRoute2](DiglettsCaveRoute2.md) | 1 |
| 2 | 3, 11 | [ViridianForestNorthGate](ViridianForestNorthGate.md) | 2 |
| 3 | 15, 19 | [Route2TradeHouse](Route2TradeHouse.md) | 1 |
| 4 | 16, 35 | [Route2Gate](Route2Gate.md) | 2 |
| 5 | 15, 39 | [Route2Gate](Route2Gate.md) | 3 |
| 6 | 3, 43 | [ViridianForestSouthGate](ViridianForestSouthGate.md) | 3 |

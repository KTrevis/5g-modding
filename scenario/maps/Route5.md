# Route5

[Routes 5 to 8](../passages.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 17, 29 | Scenery | — | `TEXT_ROUTE5_UNDERGROUND_PATH_SIGN` | [`Route5UndergroundPathSignText`](Route5.md#route5undergroundpathsigntext) |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### Route5UndergroundPathSignText

`_Route5UndergroundPathSignText` · [text/Route5.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route5.asm#L1) · `Route5UndergroundPathSignText`

~~~text
UNDERGROUND PATH
CERULEAN CITY -
VERMILION CITY
~~~

## Exits and connections

Sources · `data/maps/objects/Route5.asm` and `data/maps/headers/Route5.asm`

North → [CeruleanCity](CeruleanCity.md) · South → [SaffronCity](SaffronCity.md)

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 10, 29 | [Route5Gate](Route5Gate.md) | 4 |
| 2 | 9, 29 | [Route5Gate](Route5Gate.md) | 3 |
| 3 | 10, 33 | [Route5Gate](Route5Gate.md) | 1 |
| 4 | 17, 27 | [UndergroundPathRoute5](UndergroundPathRoute5.md) | 1 |
| 5 | 10, 21 | [Daycare](Daycare.md) | 1 |

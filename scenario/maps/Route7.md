# Route7

[Routes 5 to 8](../passages.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 3, 13 | Scenery | — | `TEXT_ROUTE7_UNDERGROUND_PATH_SIGN` | [`Route7UndergroundPathSignText`](Route7.md#route7undergroundpathsigntext) |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### Route7UndergroundPathSignText

`_Route7UndergroundPathSignText` · [text/Route7.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route7.asm#L1) · `Route7UndergroundPathSignText`

~~~text
UNDERGROUND PATH
CELADON CITY -
LAVENDER TOWN
~~~

## Exits and connections

Sources · `data/maps/objects/Route7.asm` and `data/maps/headers/Route7.asm`

West → [CeladonCity](CeladonCity.md) · East → [SaffronCity](SaffronCity.md)

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 18, 9 | [Route7Gate](Route7Gate.md) | 3 |
| 2 | 18, 10 | [Route7Gate](Route7Gate.md) | 4 |
| 3 | 11, 9 | [Route7Gate](Route7Gate.md) | 1 |
| 4 | 11, 10 | [Route7Gate](Route7Gate.md) | 2 |
| 5 | 5, 13 | [UndergroundPathRoute7](UndergroundPathRoute7.md) | 1 |

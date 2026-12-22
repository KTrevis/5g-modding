# UndergroundPathRoute7

[Routes 5 to 8](../passages.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 2, 4 | `UNDERGROUNDPATHROUTE7_MIDDLE_AGED_MAN` | Stationary, any direction | `TEXT_UNDERGROUNDPATHROUTE7_MIDDLE_AGED_MAN` | [`UndergroundPathRoute7MiddleAgedManText`](UndergroundPathRoute7.md#undergroundpathroute7middleagedmantext) |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### UndergroundPathRoute7MiddleAgedManText

`_UndergroundPathRoute7MiddleAgedManText` · [text/UndergroundPathRoute7.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/UndergroundPathRoute7.asm#L1) · `UndergroundPathRoute7MiddleAgedManText`

~~~text
I heard a sleepy
POKéMON appeared
near CELADON CITY.
~~~

## Exits and connections

Sources · `data/maps/objects/UndergroundPathRoute7.asm` and `data/maps/headers/UndergroundPathRoute7.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 3, 7 | Dynamic return (`LAST_MAP`) | 5 |
| 2 | 4, 7 | Dynamic return (`LAST_MAP`) | 5 |
| 3 | 4, 4 | [UndergroundPathWestEast](UndergroundPathWeastEast.md) | 1 |

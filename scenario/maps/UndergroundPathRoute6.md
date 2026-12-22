# UndergroundPathRoute6

[Routes 5 to 8](../passages.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 2, 3 | `UNDERGROUNDPATHROUTE6_GIRL` | Stationary, any direction | `TEXT_UNDERGROUNDPATHROUTE6_GIRL` | [`UndergroundPathRoute6GirlText`](UndergroundPathRoute6.md#undergroundpathroute6girltext) |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### UndergroundPathRoute6GirlText

`_UndergroundPathRoute6GirlText` · [text/UndergroundPathRoute6.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/UndergroundPathRoute6.asm#L1) · `UndergroundPathRoute6GirlText`

~~~text
People often lose
things in that
UNDERGROUND PATH.
~~~

## Exits and connections

Sources · `data/maps/objects/UndergroundPathRoute6.asm` and `data/maps/headers/UndergroundPathRoute6.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 3, 7 | Dynamic return (`LAST_MAP`) | 4 |
| 2 | 4, 7 | Dynamic return (`LAST_MAP`) | 4 |
| 3 | 4, 4 | [UndergroundPathNorthSouth](UndergroundPathNorthSouth.md) | 2 |

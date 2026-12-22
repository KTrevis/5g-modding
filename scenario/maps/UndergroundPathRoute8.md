# UndergroundPathRoute8

[Routes 5 to 8](../passages.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 3, 4 | `UNDERGROUNDPATHROUTE8_GIRL` | Stationary, any direction | `TEXT_UNDERGROUNDPATHROUTE8_GIRL` | [`UndergroundPathRoute8GirlText`](UndergroundPathRoute8.md#undergroundpathroute8girltext) |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### UndergroundPathRoute8GirlText

`_UndergroundPathRoute8GirlText` · [text/UndergroundPathRoute8.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/UndergroundPathRoute8.asm#L1) · `UndergroundPathRoute8GirlText`

~~~text
The dept. store
in CELADON has a
great selection!
~~~

## Exits and connections

Sources · `data/maps/objects/UndergroundPathRoute8.asm` and `data/maps/headers/UndergroundPathRoute8.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 3, 7 | Dynamic return (`LAST_MAP`) | 5 |
| 2 | 4, 7 | Dynamic return (`LAST_MAP`) | 5 |
| 3 | 4, 4 | [UndergroundPathWestEast](UndergroundPathWeastEast.md) | 2 |

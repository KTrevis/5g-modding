# VermilionPidgeyHouse

[Vermilion City](../vermilion.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 5, 3 | `VERMILIONPIDGEYHOUSE_YOUNGSTER` | Stationary, facing west | `TEXT_VERMILIONPIDGEYHOUSE_YOUNGSTER` | [`VermilionPidgeyHouseYoungsterText`](VermilionPidgeyHouse.md#vermilionpidgeyhouseyoungstertext) |
| 3, 5 | `VERMILIONPIDGEYHOUSE_PIDGEY` | Walks east–west | `TEXT_VERMILIONPIDGEYHOUSE_PIDGEY` | [`VermilionPidgeyHousePidgeyText`](VermilionPidgeyHouse.md#vermilionpidgeyhousepidgeytext) |
| 4, 3 | `VERMILIONPIDGEYHOUSE_LETTER` | Stationary, any direction | `TEXT_VERMILIONPIDGEYHOUSE_LETTER` | [`VermilionPidgeyHouseLetterText`](VermilionPidgeyHouse.md#vermilionpidgeyhouselettertext) |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### VermilionPidgeyHouseYoungsterText

`_VermilionPidgeyHouseYoungsterText` · [text/VermilionPidgeyHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionPidgeyHouse.asm#L1) · `VermilionPidgeyHouseYoungsterText`

~~~text
I'm getting my
PIDGEY to fly a
letter to SAFFRON
in the north!
~~~

### VermilionPidgeyHousePidgeyText

`_VermilionPidgeyHousePidgeyText` · [text/VermilionPidgeyHouse.asm:8](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionPidgeyHouse.asm#L8) · `VermilionPidgeyHousePidgeyText`

~~~text
PIDGEY: Kurukkoo!
~~~

### VermilionPidgeyHouseLetterText

`_VermilionPidgeyHouseLetterText` · [text/VermilionPidgeyHouse.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionPidgeyHouse.asm#L12) · `VermilionPidgeyHouseLetterText`

~~~text
Dear PIPPI, I hope
to see you soon.

I heard SAFFRON
has problems with
TEAM ROCKET.

VERMILION appears
to be safe.
~~~

## Exits and connections

Sources · `data/maps/objects/VermilionPidgeyHouse.asm` and `data/maps/headers/VermilionPidgeyHouse.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 7 | Dynamic return (`LAST_MAP`) | 5 |
| 2 | 3, 7 | Dynamic return (`LAST_MAP`) | 5 |

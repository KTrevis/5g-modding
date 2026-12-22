# SaffronPidgeyHouse

[Saffron City](../saffron.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 2, 3 | `SAFFRONPIDGEYHOUSE_BRUNETTE_GIRL` | Stationary, facing east | `TEXT_SAFFRONPIDGEYHOUSE_BRUNETTE_GIRL` | [`SaffronPidgeyHouseBrunetteGirlText`](SaffronPidgeyHouse.md#saffronpidgeyhousebrunettegirltext) |
| 0, 4 | `SAFFRONPIDGEYHOUSE_PIDGEY` | Walks north–south | `TEXT_SAFFRONPIDGEYHOUSE_PIDGEY` | [`SaffronPidgeyHousePidgeyText`](SaffronPidgeyHouse.md#saffronpidgeyhousepidgeytext) |
| 4, 1 | `SAFFRONPIDGEYHOUSE_YOUNGSTER` | Stationary, facing south | `TEXT_SAFFRONPIDGEYHOUSE_YOUNGSTER` | [`SaffronPidgeyHouseYoungsterText`](SaffronPidgeyHouse.md#saffronpidgeyhouseyoungstertext) |
| 3, 3 | `SAFFRONPIDGEYHOUSE_PAPER` | Stationary, any direction | `TEXT_SAFFRONPIDGEYHOUSE_PAPER` | [`SaffronPidgeyHousePaperText`](SaffronPidgeyHouse.md#saffronpidgeyhousepapertext) |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### SaffronPidgeyHouseBrunetteGirlText

`_SaffronPidgeyHouseBrunetteGirlText` · [text/SaffronPidgeyHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronPidgeyHouse.asm#L1) · `SaffronPidgeyHouseBrunetteGirlText`

~~~text
Thank you for
writing. I hope
to see you soon!

Hey! Don't look
at my letter!
~~~

### SaffronPidgeyHousePidgeyText

`_SaffronPidgeyHousePidgeyText` · [text/SaffronPidgeyHouse.asm:10](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronPidgeyHouse.asm#L10) · `SaffronPidgeyHousePidgeyText`

~~~text
PIDGEY: Kurukkoo!
~~~

### SaffronPidgeyHouseYoungsterText

`_SaffronPidgeyHouseYoungsterText` · [text/SaffronPidgeyHouse.asm:14](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronPidgeyHouse.asm#L14) · `SaffronPidgeyHouseYoungsterText`

~~~text
The COPYCAT is
cute! I'm getting
her a POKé DOLL!
~~~

### SaffronPidgeyHousePaperText

`_SaffronPidgeyHousePaperText` · [text/SaffronPidgeyHouse.asm:20](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronPidgeyHouse.asm#L20) · `SaffronPidgeyHousePaperText`

~~~text
I was given a PP
UP as a gift.

It's used for
increasing the PP
of techniques!
~~~

## Exits and connections

Sources · `data/maps/objects/SaffronPidgeyHouse.asm` and `data/maps/headers/SaffronPidgeyHouse.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 7 | Dynamic return (`LAST_MAP`) | 4 |
| 2 | 3, 7 | Dynamic return (`LAST_MAP`) | 4 |

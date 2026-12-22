# PewterSpeechHouse

[Route 2, Viridian Forest and Pewter City](../pewter.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 2, 3 | `PEWTERSPEECHHOUSE_GAMBLER` | Stationary, facing east | `TEXT_PEWTERSPEECHHOUSE_GAMBLER` | [`PewterSpeechHouseGamblerText`](PewterSpeechHouse.md#pewterspeechhousegamblertext) |
| 4, 5 | `PEWTERSPEECHHOUSE_YOUNGSTER` | Stationary, any direction | `TEXT_PEWTERSPEECHHOUSE_YOUNGSTER` | [`PewterSpeechHouseYoungsterText`](PewterSpeechHouse.md#pewterspeechhouseyoungstertext) |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### PewterSpeechHouseGamblerText

`_PewterSpeechHouseGamblerText` · [text/PewterSpeechHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterSpeechHouse.asm#L1) · `PewterSpeechHouseGamblerText`

~~~text
POKéMON learn new
techniques as
they grow!

But, some moves
must be taught by
the trainer!
~~~

### PewterSpeechHouseYoungsterText

`_PewterSpeechHouseYoungsterText` · [text/PewterSpeechHouse.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterSpeechHouse.asm#L11) · `PewterSpeechHouseYoungsterText`

~~~text
POKéMON become
easier to catch
when they are
hurt or asleep!

But, it's not a
sure thing!
~~~

## Exits and connections

Sources · `data/maps/objects/PewterSpeechHouse.asm` and `data/maps/headers/PewterSpeechHouse.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 7 | Dynamic return (`LAST_MAP`) | 6 |
| 2 | 3, 7 | Dynamic return (`LAST_MAP`) | 6 |

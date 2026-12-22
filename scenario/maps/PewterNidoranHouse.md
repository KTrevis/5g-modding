# PewterNidoranHouse

[Route 2, Viridian Forest and Pewter City](../pewter.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 4, 5 | `PEWTERNIDORANHOUSE_NIDORAN` | Stationary, facing west | `TEXT_PEWTERNIDORANHOUSE_NIDORAN` | [`PewterNidoranHouseNidoranText`](PewterNidoranHouse.md#pewternidoranhousenidorantext) |
| 3, 5 | `PEWTERNIDORANHOUSE_LITTLE_BOY` | Stationary, facing east | `TEXT_PEWTERNIDORANHOUSE_LITTLE_BOY` | [`PewterNidoranHouseLittleBoyText`](PewterNidoranHouse.md#pewternidoranhouselittleboytext) |
| 1, 2 | `PEWTERNIDORANHOUSE_MIDDLE_AGED_MAN` | Stationary, any direction | `TEXT_PEWTERNIDORANHOUSE_MIDDLE_AGED_MAN` | [`PewterNidoranHouseMiddleAgedManText`](PewterNidoranHouse.md#pewternidoranhousemiddleagedmantext) |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### PewterNidoranHouseNidoranText

`_PewterNidoranHouseNidoranText` · [text/PewterNidoranHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterNidoranHouse.asm#L1) · `PewterNidoranHouseNidoranText`

~~~text
NIDORAN: Bowbow!
~~~

### PewterNidoranHouseLittleBoyText

`_PewterNidoranHouseLittleBoyText` · [text/PewterNidoranHouse.asm:5](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterNidoranHouse.asm#L5) · `PewterNidoranHouseLittleBoyText`

~~~text
NIDORAN sit!
~~~

### PewterNidoranHouseMiddleAgedManText

`_PewterNidoranHouseMiddleAgedManText` · [text/PewterNidoranHouse.asm:9](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterNidoranHouse.asm#L9) · `PewterNidoranHouseMiddleAgedManText`

~~~text
Our POKéMON's an
outsider, so it's
hard to handle.

An outsider is a
POKéMON that you
get in a trade.

It grows fast, but
it may ignore an
unskilled trainer
in battle!

If only we had
some BADGEs...
~~~

## Exits and connections

Sources · `data/maps/objects/PewterNidoranHouse.asm` and `data/maps/headers/PewterNidoranHouse.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 7 | Dynamic return (`LAST_MAP`) | 4 |
| 2 | 3, 7 | Dynamic return (`LAST_MAP`) | 4 |

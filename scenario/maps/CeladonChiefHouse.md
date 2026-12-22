# CeladonChiefHouse

[Celadon City](../celadon.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 4, 2 | `CELADONCHIEFHOUSE_CHIEF` | Stationary, facing south | `TEXT_CELADONCHIEFHOUSE_CHIEF` | [`CeladonChiefHouseChiefText`](CeladonChiefHouse.md#celadonchiefhousechieftext) |
| 1, 4 | `CELADONCHIEFHOUSE_ROCKET` | Walk, all directions | `TEXT_CELADONCHIEFHOUSE_ROCKET` | [`CeladonChiefHouseRocketText`](CeladonChiefHouse.md#celadonchiefhouserockettext) |
| 5, 6 | `CELADONCHIEFHOUSE_SAILOR` | Stationary, facing west | `TEXT_CELADONCHIEFHOUSE_SAILOR` | [`CeladonChiefHouseSailorText`](CeladonChiefHouse.md#celadonchiefhousesailortext) |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### CeladonChiefHouseChiefText

`_CeladonChiefHouseChiefText` · [text/CeladonChiefHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonChiefHouse.asm#L1) · `CeladonChiefHouseChiefText`

~~~text
Hehehe! The slots
just reel in the
dough, big time!
~~~

### CeladonChiefHouseRocketText

`_CeladonChiefHouseRocketText` · [text/CeladonChiefHouse.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonChiefHouse.asm#L7) · `CeladonChiefHouseRocketText`

~~~text
CHIEF!

We just shipped
2000 POKéMON as
slot prizes!
~~~

### CeladonChiefHouseSailorText

`_CeladonChiefHouseSailorText` · [text/CeladonChiefHouse.asm:15](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonChiefHouse.asm#L15) · `CeladonChiefHouseSailorText`

~~~text
Don't touch the
poster at the
GAME CORNER!

There's no secret
switch behind it!
~~~

## Exits and connections

Sources · `data/maps/objects/CeladonChiefHouse.asm` and `data/maps/headers/CeladonChiefHouse.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 7 | Dynamic return (`LAST_MAP`) | 12 |
| 2 | 3, 7 | Dynamic return (`LAST_MAP`) | 12 |

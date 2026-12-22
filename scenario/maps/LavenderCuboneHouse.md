# LavenderCuboneHouse

[Lavender Town](../lavender.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 3, 5 | `LAVENDERCUBONEHOUSE_CUBONE` | Stationary, facing north | `TEXT_LAVENDERCUBONEHOUSE_CUBONE` | [`LavenderCuboneHouseCuboneText`](LavenderCuboneHouse.md#lavendercubonehousecubonetext) |
| 2, 4 | `LAVENDERCUBONEHOUSE_BRUNETTE_GIRL` | Stationary, facing east | `TEXT_LAVENDERCUBONEHOUSE_BRUNETTE_GIRL` | [`LavenderCuboneHouseBrunetteGirlText`](LavenderCuboneHouse.md#lavendercubonehousebrunettegirlpoorcubonesmothertext) |

## Conditions and sequence

### `scripts/LavenderCuboneHouse.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| [`LavenderCuboneHouseBrunetteGirlText`](LavenderCuboneHouse.md#lavendercubonehousebrunettegirlpoorcubonesmothertext) | 18–23 | Check `EVENT_RESCUED_MR_FUJI` → initially set: `.rescued_mr_fuji` · Text [`_LavenderCuboneHouseBrunetteGirlPoorCubonesMotherText`](LavenderCuboneHouse.md#lavendercubonehousebrunettegirlpoorcubonesmothertext) |
| `LavenderCuboneHouseBrunetteGirlText.rescued_mr_fuji` | 25–26 | Text [`_LavenderCuboneHouseBrunetteGirlGhostIsGoneText`](LavenderCuboneHouse.md#lavendercubonehousebrunettegirlghostisgonetext) |

## English dialogue

### LavenderCuboneHouseCuboneText

`_LavenderCuboneHouseCuboneText` · [text/LavenderCuboneHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LavenderCuboneHouse.asm#L1) · `LavenderCuboneHouseCuboneText`

~~~text
CUBONE: Kyarugoo!
~~~

### LavenderCuboneHouseBrunetteGirlPoorCubonesMotherText

`_LavenderCuboneHouseBrunetteGirlPoorCubonesMotherText` · [text/LavenderCuboneHouse.asm:5](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LavenderCuboneHouse.asm#L5) · `LavenderCuboneHouseBrunetteGirlText.PoorCubonesMotherText`

~~~text
I hate those
horrible ROCKETs!

That poor CUBONE's
mother...

It was killed
trying to escape
from TEAM ROCKET!
~~~

### LavenderCuboneHouseBrunetteGirlGhostIsGoneText

`_LavenderCuboneHouseBrunetteGirlGhostIsGoneText` · [text/LavenderCuboneHouse.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LavenderCuboneHouse.asm#L17) · `LavenderCuboneHouseBrunetteGirlText.TheGhostIsGoneText`

~~~text
The GHOST of
POKéMON TOWER is
gone!

Someone must have
soothed its
restless soul!
~~~

## Exits and connections

Sources · `data/maps/objects/LavenderCuboneHouse.asm` and `data/maps/headers/LavenderCuboneHouse.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 7 | Dynamic return (`LAST_MAP`) | 5 |
| 2 | 3, 7 | Dynamic return (`LAST_MAP`) | 5 |

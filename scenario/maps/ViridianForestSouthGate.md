# ViridianForestSouthGate

[Route 2, Viridian Forest and Pewter City](../pewter.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 8, 4 | `VIRIDIANFORESTSOUTHGATE_GIRL` | Stationary, facing west | `TEXT_VIRIDIANFORESTSOUTHGATE_GIRL` | [`ViridianForestSouthGateGirlText`](ViridianForestSouthGate.md#viridianforestsouthgategirltext) |
| 2, 4 | `VIRIDIANFORESTSOUTHGATE_LITTLE_GIRL` | Walks north–south | `TEXT_VIRIDIANFORESTSOUTHGATE_LITTLE_GIRL` | [`ViridianForestSouthGateLittleGirlText`](ViridianForestSouthGate.md#viridianforestsouthgatelittlegirltext) |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### ViridianForestSouthGateGirlText

`_ViridianForestSouthGateGirlText` · [text/ViridianForestSouthGate.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianForestSouthGate.asm#L1) · `ViridianForestSouthGateGirlText`

~~~text
Are you going to
VIRIDIAN FOREST?
Be careful, it's
a natural maze!
~~~

### ViridianForestSouthGateLittleGirlText

`_ViridianForestSouthGateLittleGirlText` · [text/ViridianForestSouthGate.asm:8](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianForestSouthGate.asm#L8) · `ViridianForestSouthGateLittleGirlText`

~~~text
RATTATA may be
small, but its
bite is wicked!
Did you get one?
~~~

## Exits and connections

Sources · `data/maps/objects/ViridianForestSouthGate.asm` and `data/maps/headers/ViridianForestSouthGate.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 4, 0 | [ViridianForest](ViridianForest.md) | 4 |
| 2 | 5, 0 | [ViridianForest](ViridianForest.md) | 5 |
| 3 | 4, 7 | Dynamic return (`LAST_MAP`) | 6 |
| 4 | 5, 7 | Dynamic return (`LAST_MAP`) | 6 |

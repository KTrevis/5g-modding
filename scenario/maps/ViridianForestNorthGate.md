# ViridianForestNorthGate

[Route 2, Viridian Forest and Pewter City](../pewter.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 3, 2 | `VIRIDIANFORESTNORTHGATE_SUPER_NERD` | Stationary, any direction | `TEXT_VIRIDIANFORESTNORTHGATE_SUPER_NERD` | [`ViridianForestNorthGateSuperNerdText`](ViridianForestNorthGate.md#viridianforestnorthgatesupernerdtext) |
| 2, 5 | `VIRIDIANFORESTNORTHGATE_GRAMPS` | Stationary, any direction | `TEXT_VIRIDIANFORESTNORTHGATE_GRAMPS` | [`ViridianForestNorthGateGrampsText`](ViridianForestNorthGate.md#viridianforestnorthgategrampstext) |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### ViridianForestNorthGateSuperNerdText

`_ViridianForestNorthGateSuperNerdText` · [text/ViridianForestNorthGate.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianForestNorthGate.asm#L1) · `ViridianForestNorthGateSuperNerdText`

~~~text
Many POKéMON live
only in forests
and caves.

You need to look
everywhere to get
different kinds!
~~~

### ViridianForestNorthGateGrampsText

`_ViridianForestNorthGateGrampsText` · [text/ViridianForestNorthGate.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianForestNorthGate.asm#L11) · `ViridianForestNorthGateGrampsText`

~~~text
Have you noticed
the bushes on the
roadside?

They can be cut
down by a special
POKéMON move.
~~~

## Exits and connections

Sources · `data/maps/objects/ViridianForestNorthGate.asm` and `data/maps/headers/ViridianForestNorthGate.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 4, 0 | Dynamic return (`LAST_MAP`) | 2 |
| 2 | 5, 0 | Dynamic return (`LAST_MAP`) | 2 |
| 3 | 4, 7 | [ViridianForest](ViridianForest.md) | 1 |
| 4 | 5, 7 | [ViridianForest](ViridianForest.md) | 1 |

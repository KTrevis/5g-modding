# SSAnne3F

[Vermilion City](../vermilion.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 9, 3 | `SSANNE3F_SAILOR` | Walks east–west | `TEXT_SSANNE3F_SAILOR` | [`SSAnne3FSailorText`](SSAnne3F.md#ssanne3fsailortext) |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### SSAnne3FSailorText

`_SSAnne3FSailorText` · [text/SSAnne3F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne3F.asm#L1) · `SSAnne3FSailorText`

~~~text
Our CAPTAIN is a
sword master!

He even teaches
CUT to POKéMON!
~~~

## Exits and connections

Sources · `data/maps/objects/SSAnne3F.asm` and `data/maps/headers/SSAnne3F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 0, 3 | [SSAnneBow](SSAnneBow.md) | 1 |
| 2 | 19, 3 | [SSAnne2F](SSAnne2F.md) | 8 |

# CeladonMansionRoof

[Celadon City](../celadon.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 3, 7 | Scenery | — | `TEXT_CELADONMANSIONROOF_HOUSE_SIGN` | [`CeladonMansionRoofHouseSignText`](CeladonMansionRoof.md#celadonmansionroofhousesigntext) |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### CeladonMansionRoofHouseSignText

`_CeladonMansionRoofHouseSignText` · [text/CeladonMansionRoof.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMansionRoof.asm#L1) · `CeladonMansionRoofHouseSignText`

~~~text
I KNOW EVERYTHING!
~~~

## Exits and connections

Sources · `data/maps/objects/CeladonMansionRoof.asm` and `data/maps/headers/CeladonMansionRoof.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 6, 1 | [CeladonMansion3F](CeladonMansion3F.md) | 2 |
| 2 | 2, 1 | [CeladonMansion3F](CeladonMansion3F.md) | 3 |
| 3 | 2, 7 | [CeladonMansionRoofHouse](CeladonMansionRoofHouse.md) | 1 |

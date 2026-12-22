# CeladonMart1F

[Celadon City](../celadon.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 11, 4 | Scenery | — | `TEXT_CELADONMART1F_DIRECTORY_SIGN` | [`CeladonMart1FDirectorySignText`](CeladonMart1F.md#celadonmart1fdirectorysigntext) |
| 14, 1 | Scenery | — | `TEXT_CELADONMART1F_CURRENT_FLOOR_SIGN` | [`CeladonMart1FCurrentFloorSignText`](CeladonMart1F.md#celadonmart1fcurrentfloorsigntext) |
| 8, 3 | `CELADONMART1F_RECEPTIONIST` | Stationary, facing south | `TEXT_CELADONMART1F_RECEPTIONIST` | [`CeladonMart1FReceptionistText`](CeladonMart1F.md#celadonmart1freceptionisttext) |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### CeladonMart1FReceptionistText

`_CeladonMart1FReceptionistText` · [text/CeladonMart1F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMart1F.asm#L1) · `CeladonMart1FReceptionistText`

~~~text
Hello! Welcome to
CELADON DEPT.
STORE.

The board on the
right describes
the store layout.
~~~

### CeladonMart1FDirectorySignText

`_CeladonMart1FDirectorySignText` · [text/CeladonMart1F.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMart1F.asm#L11) · `CeladonMart1FDirectorySignText`

~~~text
1F: SERVICE
    COUNTER

2F: TRAINER'S
    MARKET

3F: TV GAME SHOP

4F: WISEMAN GIFTS

5F: DRUG STORE

ROOFTOP SQUARE:
VENDING MACHINES
~~~

### CeladonMart1FCurrentFloorSignText

`_CeladonMart1FCurrentFloorSignText` · [text/CeladonMart1F.asm:28](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMart1F.asm#L28) · `CeladonMart1FCurrentFloorSignText`

~~~text
1F: SERVICE
    COUNTER
~~~

## Exits and connections

Sources · `data/maps/objects/CeladonMart1F.asm` and `data/maps/headers/CeladonMart1F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 7 | Dynamic return (`LAST_MAP`) | 1 |
| 2 | 3, 7 | Dynamic return (`LAST_MAP`) | 1 |
| 3 | 16, 7 | Dynamic return (`LAST_MAP`) | 2 |
| 4 | 17, 7 | Dynamic return (`LAST_MAP`) | 2 |
| 5 | 12, 1 | [CeladonMart2F](CeladonMart2F.md) | 1 |
| 6 | 1, 1 | [CeladonMartElevator](CeladonMartElevator.md) | 1 |

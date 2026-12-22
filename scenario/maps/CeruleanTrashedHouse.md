# CeruleanTrashedHouse

[Cerulean City](../cerulean.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 3, 0 | Scenery | — | `TEXT_CERULEANTRASHEDHOUSE_WALL_HOLE` | [`CeruleanTrashedHouseWallHoleText`](CeruleanTrashedHouse.md#ceruleantrashedhousewallholetext) |
| 2, 1 | `CERULEANTRASHEDHOUSE_FISHING_GURU` | Stationary, facing south | `TEXT_CERULEANTRASHEDHOUSE_FISHING_GURU` | [`CeruleanTrashedHouseFishingGuruText`](CeruleanTrashedHouse.md#ceruleantrashedhousefishinggurutheystoleatmtext) |
| 5, 6 | `CERULEANTRASHEDHOUSE_GIRL` | Walks east–west | `TEXT_CERULEANTRASHEDHOUSE_GIRL` | [`CeruleanTrashedHouseGirlText`](CeruleanTrashedHouse.md#ceruleantrashedhousegirltext) |

## Conditions and sequence

### `scripts/CeruleanTrashedHouse.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| [`CeruleanTrashedHouseFishingGuruText`](CeruleanTrashedHouse.md#ceruleantrashedhousefishinggurutheystoleatmtext) | 12–19 | Text [`_CeruleanTrashedHouseFishingGuruWhatsLostIsLostText`](CeruleanTrashedHouse.md#ceruleantrashedhousefishingguruwhatslostislosttext) |
| `CeruleanTrashedHouseFishingGuruText.no_dig_tm` | 21–22 | Text [`_CeruleanTrashedHouseFishingGuruTheyStoleATMText`](CeruleanTrashedHouse.md#ceruleantrashedhousefishinggurutheystoleatmtext) |

## English dialogue

### CeruleanTrashedHouseFishingGuruTheyStoleATMText

`_CeruleanTrashedHouseFishingGuruTheyStoleATMText` · [text/CeruleanTrashedHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanTrashedHouse.asm#L1) · `CeruleanTrashedHouseFishingGuruText.TheyStoleATMText`

~~~text
Those miserable
ROCKETs!

Look what they
did here!

They stole a TM
for teaching
POKéMON how to
DIG holes!

That cost me a
bundle, it did!
~~~

### CeruleanTrashedHouseFishingGuruWhatsLostIsLostText

`_CeruleanTrashedHouseFishingGuruWhatsLostIsLostText` · [text/CeruleanTrashedHouse.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanTrashedHouse.asm#L17) · `CeruleanTrashedHouseFishingGuruText.WhatsLostIsLostText`

~~~text
I figure what's
lost is lost!

I decided to teach
DIGLETT how to
DIG without a TM!
~~~

### CeruleanTrashedHouseGirlText

`_CeruleanTrashedHouseGirlText` · [text/CeruleanTrashedHouse.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanTrashedHouse.asm#L26) · `CeruleanTrashedHouseGirlText`

~~~text
TEAM ROCKET must
be trying to DIG
their way into no
good!
~~~

### CeruleanTrashedHouseWallHoleText

`_CeruleanTrashedHouseWallHoleText` · [text/CeruleanTrashedHouse.asm:33](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanTrashedHouse.asm#L33) · `CeruleanTrashedHouseWallHoleText`

~~~text
TEAM ROCKET left
a way out!
~~~

## Exits and connections

Sources · `data/maps/objects/CeruleanTrashedHouse.asm` and `data/maps/headers/CeruleanTrashedHouse.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 7 | Dynamic return (`LAST_MAP`) | 1 |
| 2 | 3, 7 | Dynamic return (`LAST_MAP`) | 1 |
| 3 | 3, 0 | Dynamic return (`LAST_MAP`) | 8 |

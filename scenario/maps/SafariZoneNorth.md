# SafariZoneNorth

[Fuchsia City](../fuchsia.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 36, 4 | Scenery | — | `TEXT_SAFARIZONENORTH_REST_HOUSE_SIGN` | [`SafariZoneNorthRestHouseSignText`](SafariZoneNorth.md#safarizonenorthresthousesigntext) |
| 4, 25 | Scenery | — | `TEXT_SAFARIZONENORTH_TRAINER_TIPS_1` | [`SafariZoneNorthTrainerTips1Text`](SafariZoneNorth.md#safarizonenorthtrainertips1text) |
| 13, 31 | Scenery | — | `TEXT_SAFARIZONENORTH_SIGN` | [`SafariZoneNorthSignText`](SafariZoneNorth.md#safarizonenorthsigntext) |
| 19, 33 | Scenery | — | `TEXT_SAFARIZONENORTH_TRAINER_TIPS_2` | [`SafariZoneNorthTrainerTips2Text`](SafariZoneNorth.md#safarizonenorthtrainertips2text) |
| 26, 28 | Scenery | — | `TEXT_SAFARIZONENORTH_TRAINER_TIPS_3` | [`SafariZoneNorthTrainerTips3Text`](SafariZoneNorth.md#safarizonenorthtrainertips3text) |
| 25, 1 | `SAFARIZONENORTH_PROTEIN` · initially visible (`TOGGLE_SAFARI_ZONE_NORTH_ITEM_1`) · item `PROTEIN` | Stationary, any direction | `TEXT_SAFARIZONENORTH_PROTEIN` | `PickUpItemText` |
| 19, 7 | `SAFARIZONENORTH_TM_SKULL_BASH` · initially visible (`TOGGLE_SAFARI_ZONE_NORTH_ITEM_2`) · item `TM_SKULL_BASH` | Stationary, any direction | `TEXT_SAFARIZONENORTH_TM_SKULL_BASH` | `PickUpItemText` |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### SafariZoneNorthRestHouseSignText

`_SafariZoneNorthRestHouseSignText` · [text/SafariZoneNorth.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneNorth.asm#L1) · `SafariZoneNorthRestHouseSignText`

~~~text
REST HOUSE
~~~

### SafariZoneNorthTrainerTips1Text

`_SafariZoneNorthTrainerTips1Text` · [text/SafariZoneNorth.asm:5](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneNorth.asm#L5) · `SafariZoneNorthTrainerTips1Text`

~~~text
TRAINER TIPS

The SECRET HOUSE
is still ahead!
~~~

### SafariZoneNorthSignText

`_SafariZoneNorthSignText` · [text/SafariZoneNorth.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneNorth.asm#L12) · `SafariZoneNorthSignText`

~~~text
AREA 2
~~~

### SafariZoneNorthTrainerTips2Text

`_SafariZoneNorthTrainerTips2Text` · [text/SafariZoneNorth.asm:16](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneNorth.asm#L16) · `SafariZoneNorthTrainerTips2Text`

~~~text
TRAINER TIPS

POKéMON hide in
tall grass!

Zigzag through
grassy areas to
flush them out.
~~~

### SafariZoneNorthTrainerTips3Text

`_SafariZoneNorthTrainerTips3Text` · [text/SafariZoneNorth.asm:27](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneNorth.asm#L27) · `SafariZoneNorthTrainerTips3Text`

~~~text
TRAINER TIPS

Win a free HM for
finding the
SECRET HOUSE!
~~~

## Exits and connections

Sources · `data/maps/objects/SafariZoneNorth.asm` and `data/maps/headers/SafariZoneNorth.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 35 | [SafariZoneWest](SafariZoneWeast.md) | 1 |
| 2 | 3, 35 | [SafariZoneWest](SafariZoneWeast.md) | 2 |
| 3 | 8, 35 | [SafariZoneWest](SafariZoneWeast.md) | 3 |
| 4 | 9, 35 | [SafariZoneWest](SafariZoneWeast.md) | 4 |
| 5 | 20, 35 | [SafariZoneCenter](SafariZoneCenter.md) | 5 |
| 6 | 21, 35 | [SafariZoneCenter](SafariZoneCenter.md) | 6 |
| 7 | 39, 30 | [SafariZoneEast](SafariZoneEast.md) | 1 |
| 8 | 39, 31 | [SafariZoneEast](SafariZoneEast.md) | 2 |
| 9 | 35, 3 | [SafariZoneNorthRestHouse](SafariZoneNorthReastHouse.md) | 1 |

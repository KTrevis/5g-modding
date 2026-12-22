# SafariZoneCenter

[Fuchsia City](../fuchsia.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 18, 20 | Scenery | — | `TEXT_SAFARIZONECENTER_REST_HOUSE_SIGN` | [`SafariZoneCenterRestHouseSignText`](SafariZoneCenter.md#safarizonecenterresthousesigntext) |
| 14, 22 | Scenery | — | `TEXT_SAFARIZONECENTER_TRAINER_TIPS_SIGN` | [`SafariZoneCenterTrainerTipsSignText`](SafariZoneCenter.md#safarizonecentertrainertipssigntext) |
| 14, 10 | `SAFARIZONECENTER_NUGGET` · initially visible (`TOGGLE_SAFARI_ZONE_CENTER_ITEM`) · item `NUGGET` | Stationary, any direction | `TEXT_SAFARIZONECENTER_NUGGET` | `PickUpItemText` |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### SafariZoneCenterRestHouseSignText

`_SafariZoneCenterRestHouseSignText` · [text/SafariZoneCenter.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneCenter.asm#L1) · `SafariZoneCenterRestHouseSignText`

~~~text
REST HOUSE
~~~

### SafariZoneCenterTrainerTipsSignText

`_SafariZoneCenterTrainerTipsSignText` · [text/SafariZoneCenter.asm:5](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneCenter.asm#L5) · `SafariZoneCenterTrainerTipsSignText`

~~~text
TRAINER TIPS

Press the START
Button to check
remaining time!
~~~

## Exits and connections

Sources · `data/maps/objects/SafariZoneCenter.asm` and `data/maps/headers/SafariZoneCenter.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 14, 25 | [SafariZoneGate](SafariZoneGate.md) | 3 |
| 2 | 15, 25 | [SafariZoneGate](SafariZoneGate.md) | 4 |
| 3 | 0, 10 | [SafariZoneWest](SafariZoneWeast.md) | 5 |
| 4 | 0, 11 | [SafariZoneWest](SafariZoneWeast.md) | 6 |
| 5 | 14, 0 | [SafariZoneNorth](SafariZoneNorth.md) | 5 |
| 6 | 15, 0 | [SafariZoneNorth](SafariZoneNorth.md) | 6 |
| 7 | 29, 10 | [SafariZoneEast](SafariZoneEast.md) | 3 |
| 8 | 29, 11 | [SafariZoneEast](SafariZoneEast.md) | 4 |
| 9 | 17, 19 | [SafariZoneCenterRestHouse](SafariZoneCenterReastHouse.md) | 1 |

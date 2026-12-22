# SafariZoneEast

[Fuchsia City](../fuchsia.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 26, 10 | Scenery | — | `TEXT_SAFARIZONEEAST_REST_HOUSE_SIGN` | [`SafariZoneEastRestHouseSignText`](SafariZoneEast.md#safarizoneeastresthousesigntext) |
| 6, 4 | Scenery | — | `TEXT_SAFARIZONEEAST_TRAINER_TIPS` | [`SafariZoneEastTrainerTipsText`](SafariZoneEast.md#safarizoneeasttrainertipstext) |
| 5, 23 | Scenery | — | `TEXT_SAFARIZONEEAST_SIGN` | [`SafariZoneEastSignText`](SafariZoneEast.md#safarizoneeastsigntext) |
| 21, 10 | `SAFARIZONEEAST_FULL_RESTORE` · initially visible (`TOGGLE_SAFARI_ZONE_EAST_ITEM_1`) · item `FULL_RESTORE` | Stationary, any direction | `TEXT_SAFARIZONEEAST_FULL_RESTORE` | `PickUpItemText` |
| 3, 7 | `SAFARIZONEEAST_MAX_RESTORE` · initially visible (`TOGGLE_SAFARI_ZONE_EAST_ITEM_2`) · item `MAX_POTION` | Stationary, any direction | `TEXT_SAFARIZONEEAST_MAX_RESTORE` | `PickUpItemText` |
| 20, 13 | `SAFARIZONEEAST_CARBOS` · initially visible (`TOGGLE_SAFARI_ZONE_EAST_ITEM_3`) · item `CARBOS` | Stationary, any direction | `TEXT_SAFARIZONEEAST_CARBOS` | `PickUpItemText` |
| 15, 12 | `SAFARIZONEEAST_TM_EGG_BOMB` · initially visible (`TOGGLE_SAFARI_ZONE_EAST_ITEM_4`) · item `TM_EGG_BOMB` | Stationary, any direction | `TEXT_SAFARIZONEEAST_TM_EGG_BOMB` | `PickUpItemText` |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### SafariZoneEastRestHouseSignText

`_SafariZoneEastRestHouseSignText` · [text/SafariZoneEast.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneEast.asm#L1) · `SafariZoneEastRestHouseSignText`

~~~text
REST HOUSE
~~~

### SafariZoneEastTrainerTipsText

`_SafariZoneEastTrainerTipsText` · [text/SafariZoneEast.asm:5](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneEast.asm#L5) · `SafariZoneEastTrainerTipsText`

~~~text
TRAINER TIPS

The remaining time
declines only
while you walk!
~~~

### SafariZoneEastSignText

`_SafariZoneEastSignText` · [text/SafariZoneEast.asm:13](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneEast.asm#L13) · `SafariZoneEastSignText`

~~~text
CENTER AREA
NORTH: AREA 2
~~~

## Exits and connections

Sources · `data/maps/objects/SafariZoneEast.asm` and `data/maps/headers/SafariZoneEast.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 0, 4 | [SafariZoneNorth](SafariZoneNorth.md) | 7 |
| 2 | 0, 5 | [SafariZoneNorth](SafariZoneNorth.md) | 8 |
| 3 | 0, 22 | [SafariZoneCenter](SafariZoneCenter.md) | 7 |
| 4 | 0, 23 | [SafariZoneCenter](SafariZoneCenter.md) | 7 |
| 5 | 25, 9 | [SafariZoneEastRestHouse](SafariZoneEastReastHouse.md) | 1 |

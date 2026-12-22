# SafariZoneWest

[Fuchsia City](../fuchsia.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 12, 12 | Scenery | — | `TEXT_SAFARIZONEWEST_REST_HOUSE_SIGN` | [`SafariZoneWestRestHouseSignText`](SafariZoneWeast.md#safarizonewestresthousesigntext) |
| 17, 3 | Scenery | — | `TEXT_SAFARIZONEWEST_FIND_WARDENS_TEETH_SIGN` | [`SafariZoneWestFindWardensTeethSignText`](SafariZoneWeast.md#safarizonewestfindwardensteethsigntext) |
| 26, 4 | Scenery | — | `TEXT_SAFARIZONEWEST_TRAINER_TIPS` | [`SafariZoneWestTrainerTipsText`](SafariZoneWeast.md#safarizonewesttrainertipstext) |
| 24, 22 | Scenery | — | `TEXT_SAFARIZONEWEST_SIGN` | [`SafariZoneWestSignText`](SafariZoneWeast.md#safarizonewestsigntext) |
| 8, 20 | `SAFARIZONEWEST_MAX_POTION` · initially visible (`TOGGLE_SAFARI_ZONE_WEST_ITEM_1`) · item `MAX_POTION` | Stationary, any direction | `TEXT_SAFARIZONEWEST_MAX_POTION` | `PickUpItemText` |
| 9, 7 | `SAFARIZONEWEST_TM_DOUBLE_TEAM` · initially visible (`TOGGLE_SAFARI_ZONE_WEST_ITEM_2`) · item `TM_DOUBLE_TEAM` | Stationary, any direction | `TEXT_SAFARIZONEWEST_TM_DOUBLE_TEAM` | `PickUpItemText` |
| 18, 18 | `SAFARIZONEWEST_MAX_REVIVE` · initially visible (`TOGGLE_SAFARI_ZONE_WEST_ITEM_3`) · item `MAX_REVIVE` | Stationary, any direction | `TEXT_SAFARIZONEWEST_MAX_REVIVE` | `PickUpItemText` |
| 19, 7 | `SAFARIZONEWEST_GOLD_TEETH` · initially visible (`TOGGLE_SAFARI_ZONE_WEST_ITEM_4`) · item `GOLD_TEETH` | Stationary, any direction | `TEXT_SAFARIZONEWEST_GOLD_TEETH` | `PickUpItemText` |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 6, 5 | `HiddenItems` | `REVIVE` |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### SafariZoneWestRestHouseSignText

`_SafariZoneWestRestHouseSignText` · [text/SafariZoneWest.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneWest.asm#L1) · `SafariZoneWestRestHouseSignText`

~~~text
REST HOUSE
~~~

### SafariZoneWestFindWardensTeethSignText

`_SafariZoneWestFindWardensTeethSignText` · [text/SafariZoneWest.asm:5](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneWest.asm#L5) · `SafariZoneWestFindWardensTeethSignText`

~~~text
REQUEST NOTICE

Please find the
SAFARI WARDEN's
lost GOLD TEETH.
They're around
here somewhere.

Reward offered!
Contact: WARDEN
~~~

### SafariZoneWestTrainerTipsText

`_SafariZoneWestTrainerTipsText` · [text/SafariZoneWest.asm:18](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneWest.asm#L18) · `SafariZoneWestTrainerTipsText`

~~~text
TRAINER TIPS

Zone Exploration
Campaign!

The Search for
the SECRET HOUSE!
~~~

### SafariZoneWestSignText

`_SafariZoneWestSignText` · [text/SafariZoneWest.asm:28](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneWest.asm#L28) · `SafariZoneWestSignText`

~~~text
AREA 3
EAST: CENTER AREA
~~~

## Exits and connections

Sources · `data/maps/objects/SafariZoneWest.asm` and `data/maps/headers/SafariZoneWest.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 20, 0 | [SafariZoneNorth](SafariZoneNorth.md) | 1 |
| 2 | 21, 0 | [SafariZoneNorth](SafariZoneNorth.md) | 2 |
| 3 | 26, 0 | [SafariZoneNorth](SafariZoneNorth.md) | 3 |
| 4 | 27, 0 | [SafariZoneNorth](SafariZoneNorth.md) | 4 |
| 5 | 29, 22 | [SafariZoneCenter](SafariZoneCenter.md) | 3 |
| 6 | 29, 23 | [SafariZoneCenter](SafariZoneCenter.md) | 4 |
| 7 | 3, 3 | [SafariZoneSecretHouse](SafariZoneSecretHouse.md) | 1 |
| 8 | 11, 11 | [SafariZoneWestRestHouse](SafariZoneWeastReastHouse.md) | 1 |

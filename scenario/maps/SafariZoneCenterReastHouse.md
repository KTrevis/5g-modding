# SafariZoneCenterRestHouse

[Fuchsia City](../fuchsia.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 3, 2 | `SAFARIZONECENTERRESTHOUSE_GIRL` | Stationary, facing south | `TEXT_SAFARIZONECENTERRESTHOUSE_GIRL` | [`SafariZoneCenterRestHouseGirlText`](SafariZoneCenterReastHouse.md#safarizonecenterresthousegirltext) |
| 1, 4 | `SAFARIZONECENTERRESTHOUSE_SCIENTIST` | Walks north–south | `TEXT_SAFARIZONECENTERRESTHOUSE_SCIENTIST` | [`SafariZoneCenterRestHouseScientistText`](SafariZoneCenterReastHouse.md#safarizonecenterresthousescientisttext) |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### SafariZoneCenterRestHouseGirlText

`_SafariZoneCenterRestHouseGirlText` · [text/SafariZoneCenterRestHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneCenterRestHouse.asm#L1) · `SafariZoneCenterRestHouseGirlText`

~~~text
SARA: Where did
my boy friend,
ERIK, go?
~~~

### SafariZoneCenterRestHouseScientistText

`_SafariZoneCenterRestHouseScientistText` · [text/SafariZoneCenterRestHouse.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneCenterRestHouse.asm#L7) · `SafariZoneCenterRestHouseScientistText`

~~~text
I'm catching
POKéMON to take
home as gifts!
~~~

## Exits and connections

Sources · `data/maps/objects/SafariZoneCenterRestHouse.asm` and `data/maps/headers/SafariZoneCenterRestHouse.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 7 | [SafariZoneCenter](SafariZoneCenter.md) | 9 |
| 2 | 3, 7 | [SafariZoneCenter](SafariZoneCenter.md) | 9 |

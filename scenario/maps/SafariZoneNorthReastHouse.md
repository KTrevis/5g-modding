# SafariZoneNorthRestHouse

[Fuchsia City](../fuchsia.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 6, 3 | `SAFARIZONENORTHRESTHOUSE_SCIENTIST` | Walks east–west | `TEXT_SAFARIZONENORTHRESTHOUSE_SCIENTIST` | [`SafariZoneNorthRestHouseScientistText`](SafariZoneNorthReastHouse.md#safarizonenorthresthousescientisttext) |
| 3, 4 | `SAFARIZONENORTHRESTHOUSE_SAFARI_ZONE_WORKER` | Stationary, any direction | `TEXT_SAFARIZONENORTHRESTHOUSE_SAFARI_ZONE_WORKER` | [`SafariZoneNorthRestHouseSafariZoneWorkerText`](SafariZoneNorthReastHouse.md#safarizonenorthresthousesafarizoneworkertext) |
| 1, 5 | `SAFARIZONENORTHRESTHOUSE_GENTLEMAN` | Walks north–south | `TEXT_SAFARIZONENORTHRESTHOUSE_GENTLEMAN` | [`SafariZoneNorthRestHouseGentlemanText`](SafariZoneNorthReastHouse.md#safarizonenorthresthousegentlemantext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 0, 4 | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` |
| 13, 3 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### SafariZoneNorthRestHouseScientistText

`_SafariZoneNorthRestHouseScientistText` · [text/SafariZoneNorthRestHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneNorthRestHouse.asm#L1) · `SafariZoneNorthRestHouseScientistText`

~~~text
You can keep any
item you find on
the ground here.

But, you'll run
out of time if
you try for all
of them at once!
~~~

### SafariZoneNorthRestHouseSafariZoneWorkerText

`_SafariZoneNorthRestHouseSafariZoneWorkerText` · [text/SafariZoneNorthRestHouse.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneNorthRestHouse.asm#L12) · `SafariZoneNorthRestHouseSafariZoneWorkerText`

~~~text
Go to the deepest
part of the
SAFARI ZONE. You
will win a prize!
~~~

### SafariZoneNorthRestHouseGentlemanText

`_SafariZoneNorthRestHouseGentlemanText` · [text/SafariZoneNorthRestHouse.asm:19](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneNorthRestHouse.asm#L19) · `SafariZoneNorthRestHouseGentlemanText`

~~~text
My EEVEE evolved
into FLAREON!

But, a friend's
EEVEE turned into
a VAPOREON!
I wonder why?
~~~

## Exits and connections

Sources · `data/maps/objects/SafariZoneNorthRestHouse.asm` and `data/maps/headers/SafariZoneNorthRestHouse.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 7 | [SafariZoneNorth](SafariZoneNorth.md) | 9 |
| 2 | 3, 7 | [SafariZoneNorth](SafariZoneNorth.md) | 9 |

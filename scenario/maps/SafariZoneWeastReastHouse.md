# SafariZoneWestRestHouse

[Fuchsia City](../fuchsia.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 4, 4 | `SAFARIZONEWESTRESTHOUSE_SCIENTIST` | Walk, all directions | `TEXT_SAFARIZONEWESTRESTHOUSE_SCIENTIST` | [`SafariZoneWestRestHouseScientistText`](SafariZoneWeastReastHouse.md#safarizonewestresthousescientisttext) |
| 0, 2 | `SAFARIZONEWESTRESTHOUSE_COOLTRAINER_M` | Stationary, facing east | `TEXT_SAFARIZONEWESTRESTHOUSE_COOLTRAINER_M` | [`SafariZoneWestRestHouseCooltrainerMText`](SafariZoneWeastReastHouse.md#safarizonewestresthousecooltrainermtext) |
| 6, 2 | `SAFARIZONEWESTRESTHOUSE_SILPH_WORKER_F` | Stationary, facing south | `TEXT_SAFARIZONEWESTRESTHOUSE_SILPH_WORKER_F` | [`SafariZoneWestRestHouseSilphWorkerFText`](SafariZoneWeastReastHouse.md#safarizonewestresthousesilphworkerftext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 0, 4 | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` |
| 13, 3 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### SafariZoneWestRestHouseScientistText

`_SafariZoneWestRestHouseScientistText` · [text/SafariZoneWestRestHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneWestRestHouse.asm#L1) · `SafariZoneWestRestHouseScientistText`

~~~text
Tossing ROCKs at
POKéMON might
make them run,
but they'll be
easier to catch.
~~~

### SafariZoneWestRestHouseCooltrainerMText

`_SafariZoneWestRestHouseCooltrainerMText` · [text/SafariZoneWestRestHouse.asm:9](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneWestRestHouse.asm#L9) · `SafariZoneWestRestHouseCooltrainerMText`

~~~text
Using BAIT will
make POKéMON
easier to catch.
~~~

### SafariZoneWestRestHouseSilphWorkerFText

`_SafariZoneWestRestHouseSilphWorkerFText` · [text/SafariZoneWestRestHouse.asm:15](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneWestRestHouse.asm#L15) · `SafariZoneWestRestHouseSilphWorkerFText`

~~~text
I hiked a lot, but
I didn't see any
POKéMON I wanted.
~~~

## Exits and connections

Sources · `data/maps/objects/SafariZoneWestRestHouse.asm` and `data/maps/headers/SafariZoneWestRestHouse.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 7 | [SafariZoneWest](SafariZoneWeast.md) | 8 |
| 2 | 3, 7 | [SafariZoneWest](SafariZoneWeast.md) | 8 |

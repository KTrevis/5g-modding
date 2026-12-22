# SafariZoneEastRestHouse

[Fuchsia City](../fuchsia.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 1, 3 | `SAFARIZONEEASTRESTHOUSE_SCIENTIST` | Walks north–south | `TEXT_SAFARIZONEEASTRESTHOUSE_SCIENTIST` | [`SafariZoneEastRestHouseScientistText`](SafariZoneEastReastHouse.md#safarizoneeastresthousescientisttext) |
| 4, 2 | `SAFARIZONEEASTRESTHOUSE_ROCKER` | Stationary, any direction | `TEXT_SAFARIZONEEASTRESTHOUSE_ROCKER` | [`SafariZoneEastRestHouseRockerText`](SafariZoneEastReastHouse.md#safarizoneeastresthouserockertext) |
| 5, 2 | `SAFARIZONEEASTRESTHOUSE_SILPH_WORKER_M` | Stationary, any direction | `TEXT_SAFARIZONEEASTRESTHOUSE_SILPH_WORKER_M` | [`SafariZoneEastRestHouseSilphWorkerMText`](SafariZoneEastReastHouse.md#safarizoneeastresthousesilphworkermtext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 0, 4 | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` |
| 13, 3 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### SafariZoneEastRestHouseScientistText

`_SafariZoneEastRestHouseScientistText` · [text/SafariZoneEastRestHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneEastRestHouse.asm#L1) · `SafariZoneEastRestHouseScientistText`

~~~text
How many did you
catch? I'm bushed
from the work!
~~~

### SafariZoneEastRestHouseRockerText

`_SafariZoneEastRestHouseRockerText` · [text/SafariZoneEastRestHouse.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneEastRestHouse.asm#L7) · `SafariZoneEastRestHouseRockerText`

~~~text
I caught a
CHANSEY!

That makes this
all worthwhile!
~~~

### SafariZoneEastRestHouseSilphWorkerMText

`_SafariZoneEastRestHouseSilphWorkerMText` · [text/SafariZoneEastRestHouse.asm:15](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneEastRestHouse.asm#L15) · `SafariZoneEastRestHouseSilphWorkerMText`

~~~text
Whew! I'm tired
from all the fun!
~~~

## Exits and connections

Sources · `data/maps/objects/SafariZoneEastRestHouse.asm` and `data/maps/headers/SafariZoneEastRestHouse.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 7 | [SafariZoneEast](SafariZoneEast.md) | 5 |
| 2 | 3, 7 | [SafariZoneEast](SafariZoneEast.md) | 5 |

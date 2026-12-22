# FuchsiaMeetingRoom

[Fuchsia City](../fuchsia.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 4, 1 | `FUCHSIAMEETINGROOM_SAFARI_ZONE_WORKER1` | Stationary, facing south | `TEXT_FUCHSIAMEETINGROOM_SAFARI_ZONE_WORKER1` | [`FuchsiaMeetingRoomSafariZoneWorker1`](FuchsiaMeetingRoom.md#fuchsiameetingroomsafarizoneworker1) |
| 0, 2 | `FUCHSIAMEETINGROOM_SAFARI_ZONE_WORKER2` | Stationary, facing north | `TEXT_FUCHSIAMEETINGROOM_SAFARI_ZONE_WORKER2` | [`FuchsiaMeetingRoomSafariZoneWorker2`](FuchsiaMeetingRoom.md#fuchsiameetingroomsafarizoneworker2) |
| 10, 1 | `FUCHSIAMEETINGROOM_SAFARI_ZONE_WORKER3` | Stationary, facing south | `TEXT_FUCHSIAMEETINGROOM_SAFARI_ZONE_WORKER3` | [`FuchsiaMeetingRoomSafariZoneWorker3`](FuchsiaMeetingRoom.md#fuchsiameetingroomsafarizoneworker3) |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### FuchsiaMeetingRoomSafariZoneWorker1

`_FuchsiaMeetingRoomSafariZoneWorker1` · [text/FuchsiaMeetingRoom.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaMeetingRoom.asm#L1) · `FuchsiaMeetingRoomSafariZoneWorker1`

~~~text
We nicknamed the
WARDEN SLOWPOKE.

He and SLOWPOKE
both look vacant!
~~~

### FuchsiaMeetingRoomSafariZoneWorker2

`_FuchsiaMeetingRoomSafariZoneWorker2` · [text/FuchsiaMeetingRoom.asm:9](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaMeetingRoom.asm#L9) · `FuchsiaMeetingRoomSafariZoneWorker2`

~~~text
SLOWPOKE is very
knowledgeable
about POKéMON!

He even has some
fossils of rare,
extinct POKéMON!
~~~

### FuchsiaMeetingRoomSafariZoneWorker3

`_FuchsiaMeetingRoomSafariZoneWorker3` · [text/FuchsiaMeetingRoom.asm:19](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaMeetingRoom.asm#L19) · `FuchsiaMeetingRoomSafariZoneWorker3`

~~~text
SLOWPOKE came in,
but I couldn't
understand him.

I think he's got
a speech problem!
~~~

## Exits and connections

Sources · `data/maps/objects/FuchsiaMeetingRoom.asm` and `data/maps/headers/FuchsiaMeetingRoom.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 4, 7 | Dynamic return (`LAST_MAP`) | 7 |
| 2 | 5, 7 | Dynamic return (`LAST_MAP`) | 7 |

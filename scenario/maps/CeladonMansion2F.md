# CeladonMansion2F

[Celadon City](../celadon.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 4, 9 | Scenery | — | `TEXT_CELADONMANSION2F_MEETING_ROOM_SIGN` | [`CeladonMansion2FMeetingRoomSignText`](CeladonMansion2F.md#celadonmansion2fmeetingroomsigntext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 0, 5 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### CeladonMansion2FMeetingRoomSignText

`_CeladonMansion2FMeetingRoomSignText` · [text/CeladonMansion2F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMansion2F.asm#L1) · `CeladonMansion2FMeetingRoomSignText`

~~~text
GAME FREAK
Meeting Room
~~~

## Exits and connections

Sources · `data/maps/objects/CeladonMansion2F.asm` and `data/maps/headers/CeladonMansion2F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 6, 1 | [CeladonMansion3F](CeladonMansion3F.md) | 1 |
| 2 | 7, 1 | [CeladonMansion1F](CeladonMansion1F.md) | 4 |
| 3 | 2, 1 | [CeladonMansion1F](CeladonMansion1F.md) | 5 |
| 4 | 4, 1 | [CeladonMansion3F](CeladonMansion3F.md) | 4 |

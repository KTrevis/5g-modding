# SSAnne1F

[Vermilion City](../vermilion.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 12, 6 | `SSANNE1F_WAITER` | Walks east–west | `TEXT_SSANNE1F_WAITER` | [`SSAnne1FWaiterText`](SSAnne1F.md#ssanne1fwaitertext) |
| 27, 5 | `SSANNE1F_SAILOR` | Stationary, any direction | `TEXT_SSANNE1F_SAILOR` | [`SSAnne1FSailorText`](SSAnne1F.md#ssanne1fsailortext) |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### SSAnne1FWaiterText

`_SSAnne1FWaiterText` · [text/SSAnne1F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne1F.asm#L1) · `SSAnne1FWaiterText`

~~~text
Bonjour!
I am le waiter on
this ship!

I will be happy
to serve you any-
thing you please!

Ah! Le strong
silent type!
~~~

### SSAnne1FSailorText

`_SSAnne1FSailorText` · [text/SSAnne1F.asm:14](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne1F.asm#L14) · `SSAnne1FSailorText`

~~~text
The passengers
are restless!

You might be
challenged by the
more bored ones!
~~~

## Exits and connections

Sources · `data/maps/objects/SSAnne1F.asm` and `data/maps/headers/SSAnne1F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 26, 0 | [VermilionDock](VermilionDock.md) | 2 |
| 2 | 27, 0 | [VermilionDock](VermilionDock.md) | 2 |
| 3 | 31, 8 | [SSAnne1FRooms](SSAnne1FRooms.md) | 1 |
| 4 | 23, 8 | [SSAnne1FRooms](SSAnne1FRooms.md) | 2 |
| 5 | 19, 8 | [SSAnne1FRooms](SSAnne1FRooms.md) | 3 |
| 6 | 15, 8 | [SSAnne1FRooms](SSAnne1FRooms.md) | 4 |
| 7 | 11, 8 | [SSAnne1FRooms](SSAnne1FRooms.md) | 5 |
| 8 | 7, 8 | [SSAnne1FRooms](SSAnne1FRooms.md) | 6 |
| 9 | 2, 6 | [SSAnne2F](SSAnne2F.md) | 7 |
| 10 | 37, 15 | [SSAnneB1F](SSAnneB1F.md) | 6 |
| 11 | 3, 16 | [SSAnneKitchen](SSAnneKitchen.md) | 1 |

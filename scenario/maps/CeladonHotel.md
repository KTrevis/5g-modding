# CeladonHotel

[Celadon City](../celadon.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 3, 1 | `CELADONHOTEL_GRANNY` | Stationary, facing south | `TEXT_CELADONHOTEL_GRANNY` | [`CeladonHotelGrannyText`](CeladonHotel.md#celadonhotelgrannytext) |
| 2, 4 | `CELADONHOTEL_BEAUTY` | Stationary, any direction | `TEXT_CELADONHOTEL_BEAUTY` | [`CeladonHotelBeautyText`](CeladonHotel.md#celadonhotelbeautytext) |
| 8, 4 | `CELADONHOTEL_SUPER_NERD` | Walks east–west | `TEXT_CELADONHOTEL_SUPER_NERD` | [`CeladonHotelSuperNerdText`](CeladonHotel.md#celadonhotelsupernerdtext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 13, 3 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |
| 0, 4 | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### CeladonHotelGrannyText

`_CeladonHotelGrannyText` · [text/CeladonHotel.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonHotel.asm#L1) · `CeladonHotelGrannyText`

~~~text
POKéMON? No, this
is a hotel for
people.

We're full up.
~~~

### CeladonHotelBeautyText

`_CeladonHotelBeautyText` · [text/CeladonHotel.asm:9](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonHotel.asm#L9) · `CeladonHotelBeautyText`

~~~text
I'm on vacation
with my brother
and boy friend.

CELADON is such a
pretty city!
~~~

### CeladonHotelSuperNerdText

`_CeladonHotelSuperNerdText` · [text/CeladonHotel.asm:18](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonHotel.asm#L18) · `CeladonHotelSuperNerdText`

~~~text
Why did she bring
her brother?
~~~

## Exits and connections

Sources · `data/maps/objects/CeladonHotel.asm` and `data/maps/headers/CeladonHotel.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 3, 7 | Dynamic return (`LAST_MAP`) | 13 |
| 2 | 4, 7 | Dynamic return (`LAST_MAP`) | 13 |

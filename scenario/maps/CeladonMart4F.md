# CeladonMart4F

[Celadon City](../celadon.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 14, 1 | Scenery | — | `TEXT_CELADONMART4F_CURRENT_FLOOR_SIGN` | [`CeladonMart4FCurrentFloorSignText`](CeladonMart4F.md#celadonmart4fcurrentfloorsigntext) |
| 5, 7 | `CELADONMART4F_CLERK` | Stationary, any direction | `TEXT_CELADONMART4F_CLERK` | `CeladonMart4FClerkText` |
| 15, 5 | `CELADONMART4F_SUPER_NERD` | Walks east–west | `TEXT_CELADONMART4F_SUPER_NERD` | [`CeladonMart4FSuperNerdText`](CeladonMart4F.md#celadonmart4fsupernerdtext) |
| 5, 2 | `CELADONMART4F_YOUNGSTER` | Walks east–west | `TEXT_CELADONMART4F_YOUNGSTER` | [`CeladonMart4FYoungsterText`](CeladonMart4F.md#celadonmart4fyoungstertext) |

### Countlers

[`_PokemartGreetingText`](text_4.md#pokemartgreetingtext) · [Selection of seller](choices.md) · `data/items/marts.asm`

- `CeladonMart4FClerkText` · POKE DOLL, FIRE STONE, THUNDER STONE, WATER STONE, LEAF STONE

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### CeladonMart4FSuperNerdText

`_CeladonMart4FSuperNerdText` · [text/CeladonMart4F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMart4F.asm#L1) · `CeladonMart4FSuperNerdText`

~~~text
I'm getting a
POKé DOLL for my
girl friend!
~~~

### CeladonMart4FYoungsterText

`_CeladonMart4FYoungsterText` · [text/CeladonMart4F.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMart4F.asm#L7) · `CeladonMart4FYoungsterText`

~~~text
I heard something
useful.

You can run from
wild POKéMON by
distracting them
with a POKé DOLL!
~~~

### CeladonMart4FCurrentFloorSignText

`_CeladonMart4FCurrentFloorSignText` · [text/CeladonMart4F.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMart4F.asm#L17) · `CeladonMart4FCurrentFloorSignText`

~~~text
Express yourself
with gifts!

4F: WISEMAN GIFTS

Evolution Special!
Element STONEs on
sale now!
~~~

## Exits and connections

Sources · `data/maps/objects/CeladonMart4F.asm` and `data/maps/headers/CeladonMart4F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 12, 1 | [CeladonMart3F](CeladonMart3F.md) | 1 |
| 2 | 16, 1 | [CeladonMart5F](CeladonMart5F.md) | 2 |
| 3 | 1, 1 | [CeladonMartElevator](CeladonMartElevator.md) | 1 |

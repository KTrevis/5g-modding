# CeladonMart2F

[Celadon City](../celadon.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 14, 1 | Scenery | — | `TEXT_CELADONMART2F_CURRENT_FLOOR_SIGN` | [`CeladonMart2FCurrentFloorSignText`](CeladonMart2F.md#celadonmart2fcurrentfloorsigntext) |
| 5, 3 | `CELADONMART2F_CLERK1` | Stationary, facing south | `TEXT_CELADONMART2F_CLERK1` | `CeladonMart2FClerk1Text` |
| 6, 3 | `CELADONMART2F_CLERK2` | Stationary, facing south | `TEXT_CELADONMART2F_CLERK2` | `CeladonMart2FClerk2Text` |
| 19, 5 | `CELADONMART2F_MIDDLE_AGED_MAN` | Stationary, any direction | `TEXT_CELADONMART2F_MIDDLE_AGED_MAN` | [`CeladonMart2FMiddleAgedManText`](CeladonMart2F.md#celadonmart2fmiddleagedmantext) |
| 14, 4 | `CELADONMART2F_GIRL` | Walks north–south | `TEXT_CELADONMART2F_GIRL` | [`CeladonMart2FGirlText`](CeladonMart2F.md#celadonmart2fgirltext) |

### Countlers

[`_PokemartGreetingText`](text_4.md#pokemartgreetingtext) · [Selection of seller](choices.md) · `data/items/marts.asm`

- `CeladonMart2FClerk1Text` · GREAT BALL, SUPER POTION, REVIVE, SUPER REPEL, ANTIDOTE, BURN HEAL, ICE HEAL, AWAKENING, PARLYZ HEAL
- `CeladonMart2FClerk2Text` · TM DOUBLE TEAM, TM REFLECT, TM RAZOR WIND, TM HORN DRILL, TM EGG BOMB, TM MEGA PUNCH, TM MEGA KICK, TM TAKE DOWN, TM SUBMISSION

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### CeladonMart2FMiddleAgedManText

`_CeladonMart2FMiddleAgedManText` · [text/CeladonMart2F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMart2F.asm#L1) · `CeladonMart2FMiddleAgedManText`

~~~text
SUPER REPEL keeps
weak POKéMON at
bay...

Hmm, it's a more
powerful REPEL!
~~~

### CeladonMart2FGirlText

`_CeladonMart2FGirlText` · [text/CeladonMart2F.asm:10](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMart2F.asm#L10) · `CeladonMart2FGirlText`

~~~text
For long outings,
you should buy
REVIVE.
~~~

### CeladonMart2FCurrentFloorSignText

`_CeladonMart2FCurrentFloorSignText` · [text/CeladonMart2F.asm:16](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMart2F.asm#L16) · `CeladonMart2FCurrentFloorSignText`

~~~text
Top Grade Items
for Trainers!

2F: TRAINER'S
    MARKET
~~~

## Exits and connections

Sources · `data/maps/objects/CeladonMart2F.asm` and `data/maps/headers/CeladonMart2F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 12, 1 | [CeladonMart1F](CeladonMart1F.md) | 5 |
| 2 | 16, 1 | [CeladonMart3F](CeladonMart3F.md) | 2 |
| 3 | 1, 1 | [CeladonMartElevator](CeladonMartElevator.md) | 1 |

# FuchsiaMart

[Fuchsia City](../fuchsia.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 0, 5 | `FUCHSIAMART_CLERK` | Stationary, facing east | `TEXT_FUCHSIAMART_CLERK` | `FuchsiaMartClerkText` |
| 4, 2 | `FUCHSIAMART_MIDDLE_AGED_MAN` | Stationary, any direction | `TEXT_FUCHSIAMART_MIDDLE_AGED_MAN` | [`FuchsiaMartMiddleAgedManText`](FuchsiaMart.md#fuchsiamartmiddleagedmantext) |
| 6, 5 | `FUCHSIAMART_COOLTRAINER_F` | Walks north–south | `TEXT_FUCHSIAMART_COOLTRAINER_F` | [`FuchsiaMartCooltrainerFText`](FuchsiaMart.md#fuchsiamartcooltrainerftext) |

### Countlers

[`_PokemartGreetingText`](text_4.md#pokemartgreetingtext) · [Selection of seller](choices.md) · `data/items/marts.asm`

- `FuchsiaMartClerkText` · ULTRA BALL, GREAT BALL, SUPER POTION, REVIVE, FULL HEAL, SUPER REPEL

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### FuchsiaMartMiddleAgedManText

`_FuchsiaMartMiddleAgedManText` · [text/FuchsiaMart.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaMart.asm#L1) · `FuchsiaMartMiddleAgedManText`

~~~text
Do you have a
SAFARI ZONE flag?

What about cards
or calendars?
~~~

### FuchsiaMartCooltrainerFText

`_FuchsiaMartCooltrainerFText` · [text/FuchsiaMart.asm:9](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaMart.asm#L9) · `FuchsiaMartCooltrainerFText`

~~~text
Did you try X
SPEED? It speeds
up a POKéMON in
battle!
~~~

## Exits and connections

Sources · `data/maps/objects/FuchsiaMart.asm` and `data/maps/headers/FuchsiaMart.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 3, 7 | Dynamic return (`LAST_MAP`) | 1 |
| 2 | 4, 7 | Dynamic return (`LAST_MAP`) | 1 |

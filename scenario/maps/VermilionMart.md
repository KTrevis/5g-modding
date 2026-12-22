# VermilionMart

[Vermilion City](../vermilion.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 0, 5 | `VERMILIONMART_CLERK` | Stationary, facing east | `TEXT_VERMILIONMART_CLERK` | `VermilionMartClerkText` |
| 5, 6 | `VERMILIONMART_COOLTRAINER_M` | Stationary, any direction | `TEXT_VERMILIONMART_COOLTRAINER_M` | [`VermilionMartCooltrainerMText`](VermilionMart.md#vermilionmartcooltrainermtext) |
| 3, 3 | `VERMILIONMART_COOLTRAINER_F` | Walks east–west | `TEXT_VERMILIONMART_COOLTRAINER_F` | [`VermilionMartCooltrainerFText`](VermilionMart.md#vermilionmartcooltrainerftext) |

### Countlers

[`_PokemartGreetingText`](text_4.md#pokemartgreetingtext) · [Selection of seller](choices.md) · `data/items/marts.asm`

- `VermilionMartClerkText` · POKE BALL, SUPER POTION, ICE HEAL, AWAKENING, PARLYZ HEAL, REPEL

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### VermilionMartCooltrainerMText

`_VermilionMartCooltrainerMText` · [text/VermilionMart.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionMart.asm#L1) · `VermilionMartCooltrainerMText`

~~~text
There are evil
people who will
use POKéMON for
criminal acts.

TEAM ROCKET
traffics in rare
POKéMON.

They also abandon
POKéMON that they
consider not to
be popular or
useful.
~~~

### VermilionMartCooltrainerFText

`_VermilionMartCooltrainerFText` · [text/VermilionMart.asm:18](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionMart.asm#L18) · `VermilionMartCooltrainerFText`

~~~text
I think POKéMON
can be good or
evil. It depends
on the trainer.
~~~

## Exits and connections

Sources · `data/maps/objects/VermilionMart.asm` and `data/maps/headers/VermilionMart.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 3, 7 | Dynamic return (`LAST_MAP`) | 3 |
| 2 | 4, 7 | Dynamic return (`LAST_MAP`) | 3 |

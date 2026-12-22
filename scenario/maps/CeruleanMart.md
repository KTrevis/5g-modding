# CeruleanMart

[Cerulean City](../cerulean.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 0, 5 | `CERULEANMART_CLERK` | Stationary, facing east | `TEXT_CERULEANMART_CLERK` | `CeruleanMartClerkText` |
| 3, 4 | `CERULEANMART_COOLTRAINER_M` | Walks north–south | `TEXT_CERULEANMART_COOLTRAINER_M` | [`CeruleanMartCooltrainerMText`](CeruleanMart.md#ceruleanmartcooltrainermtext) |
| 6, 2 | `CERULEANMART_COOLTRAINER_F` | Walks east–west | `TEXT_CERULEANMART_COOLTRAINER_F` | [`CeruleanMartCooltrainerFText`](CeruleanMart.md#ceruleanmartcooltrainerftext) |

### Countlers

[`_PokemartGreetingText`](text_4.md#pokemartgreetingtext) · [Selection of seller](choices.md) · `data/items/marts.asm`

- `CeruleanMartClerkText` · POKE BALL, POTION, REPEL, ANTIDOTE, BURN HEAL, AWAKENING, PARLYZ HEAL

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### CeruleanMartCooltrainerMText

`_CeruleanMartCooltrainerMText` · [text/CeruleanMart.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanMart.asm#L1) · `CeruleanMartCooltrainerMText`

~~~text
Use REPEL to keep
bugs and weak
POKéMON away.

Put your strongest
POKéMON at the
top of the list
for best results!
~~~

### CeruleanMartCooltrainerFText

`_CeruleanMartCooltrainerFText` · [text/CeruleanMart.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanMart.asm#L12) · `CeruleanMartCooltrainerFText`

~~~text
Have you seen any
RARE CANDY?

It's supposed to
make POKéMON go
up one level!
~~~

## Exits and connections

Sources · `data/maps/objects/CeruleanMart.asm` and `data/maps/headers/CeruleanMart.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 3, 7 | Dynamic return (`LAST_MAP`) | 6 |
| 2 | 4, 7 | Dynamic return (`LAST_MAP`) | 6 |

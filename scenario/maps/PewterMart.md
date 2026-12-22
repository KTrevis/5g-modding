# PewterMart

[Route 2, Viridian Forest and Pewter City](../pewter.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 0, 5 | `PEWTERMART_CLERK` | Stationary, facing east | `TEXT_PEWTERMART_CLERK` | `PewterMartClerkText` |
| 3, 3 | `PEWTERMART_YOUNGSTER` | Walks north–south | `TEXT_PEWTERMART_YOUNGSTER` | [`PewterMartYoungsterText`](PewterMart.md#pewtermartyoungstertext) |
| 5, 5 | `PEWTERMART_SUPER_NERD` | Stationary, any direction | `TEXT_PEWTERMART_SUPER_NERD` | [`PewterMartSuperNerdText`](PewterMart.md#pewtermartsupernerdtext) |

### Countlers

[`_PokemartGreetingText`](text_4.md#pokemartgreetingtext) · [Selection of seller](choices.md) · `data/items/marts.asm`

- `PewterMartClerkText` · POKE BALL, POTION, ESCAPE ROPE, ANTIDOTE, BURN HEAL, AWAKENING, PARLYZ HEAL

## Conditions and sequence

### `scripts/PewterMart.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| [`PewterMartYoungsterText`](PewterMart.md#pewtermartyoungstertext) | 14–17 | Text [`_PewterMartYoungsterText`](PewterMart.md#pewtermartyoungstertext) |
| [`PewterMartSuperNerdText`](PewterMart.md#pewtermartsupernerdtext) | 24–27 | Text [`_PewterMartSuperNerdText`](PewterMart.md#pewtermartsupernerdtext) |

## English dialogue

### PewterMartYoungsterText

`_PewterMartYoungsterText` · [text/PewterMart.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterMart.asm#L1) · `PewterMartYoungsterText.Text`

~~~text
A shady, old man
got me to buy
this really weird
fish POKéMON!

It's totally weak
and it cost ¥500!
~~~

### PewterMartSuperNerdText

`_PewterMartSuperNerdText` · [text/PewterMart.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterMart.asm#L11) · `PewterMartSuperNerdText.Text`

~~~text
Good things can
happen if you
raise POKéMON
diligently, even
the weak ones!
~~~

## Exits and connections

Sources · `data/maps/objects/PewterMart.asm` and `data/maps/headers/PewterMart.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 3, 7 | Dynamic return (`LAST_MAP`) | 5 |
| 2 | 4, 7 | Dynamic return (`LAST_MAP`) | 5 |

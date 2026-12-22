# LavenderMart

[Lavender Town](../lavender.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 0, 5 | `LAVENDERMART_CLERK` | Stationary, facing east | `TEXT_LAVENDERMART_CLERK` | `LavenderMartClerkText` |
| 3, 4 | `LAVENDERMART_BALDING_GUY` | Stationary, any direction | `TEXT_LAVENDERMART_BALDING_GUY` | [`LavenderMartBaldingGuyText`](LavenderMart.md#lavendermartbaldingguytext) |
| 7, 2 | `LAVENDERMART_COOLTRAINER_M` | Stationary, any direction | `TEXT_LAVENDERMART_COOLTRAINER_M` | [`LavenderMartCooltrainerMText`](LavenderMart.md#lavendermartcooltrainermrevivetext) |

### Countlers

[`_PokemartGreetingText`](text_4.md#pokemartgreetingtext) · [Selection of seller](choices.md) · `data/items/marts.asm`

- `LavenderMartClerkText` · GREAT BALL, SUPER POTION, REVIVE, ESCAPE ROPE, SUPER REPEL, ANTIDOTE, BURN HEAL, ICE HEAL, PARLYZ HEAL

## Conditions and sequence

### `scripts/LavenderMart.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| [`LavenderMartCooltrainerMText`](LavenderMart.md#lavendermartcooltrainermrevivetext) | 15–20 | Check `EVENT_RESCUED_MR_FUJI` → initially set: `.Nugget` · Text [`_LavenderMartCooltrainerMReviveText`](LavenderMart.md#lavendermartcooltrainermrevivetext) |
| `LavenderMartCooltrainerMText.Nugget` | 22–23 | Text [`_LavenderMartCooltrainerMNuggetText`](LavenderMart.md#lavendermartcooltrainermnuggettext) |

## English dialogue

### LavenderMartBaldingGuyText

`_LavenderMartBaldingGuyText` · [text/LavenderMart.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LavenderMart.asm#L1) · `LavenderMartBaldingGuyText`

~~~text
I'm searching for
items that raise
the abilities of
POKéMON during a
single battle.

X ATTACK, X
DEFEND, X SPEED
and X SPECIAL are
what I'm after.

Do you know where
I can get them?
~~~

### LavenderMartCooltrainerMReviveText

`_LavenderMartCooltrainerMReviveText` · [text/LavenderMart.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LavenderMart.asm#L17) · `LavenderMartCooltrainerMText.ReviveText`

~~~text
You know REVIVE?
It revives any
fainted POKéMON!
~~~

### LavenderMartCooltrainerMNuggetText

`_LavenderMartCooltrainerMNuggetText` · [text/LavenderMart.asm:23](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LavenderMart.asm#L23) · `LavenderMartCooltrainerMText.NuggetText`

~~~text
I found a NUGGET
in the mountains.

I thought it was
useless, but it
sold for ¥5000!
~~~

## Exits and connections

Sources · `data/maps/objects/LavenderMart.asm` and `data/maps/headers/LavenderMart.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 3, 7 | Dynamic return (`LAST_MAP`) | 4 |
| 2 | 4, 7 | Dynamic return (`LAST_MAP`) | 4 |

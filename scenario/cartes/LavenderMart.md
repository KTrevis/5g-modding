# LavenderMart

[Lavanville](../lavanville.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 0, 5 | `LAVENDERMART_CLERK` | Fixe, est | `TEXT_LAVENDERMART_CLERK` | `LavenderMartClerkText` |
| 3, 4 | `LAVENDERMART_BALDING_GUY` | Fixe, sans direction imposée | `TEXT_LAVENDERMART_BALDING_GUY` | [`LavenderMartBaldingGuyText`](LavenderMart.md#lavendermartbaldingguytext) |
| 7, 2 | `LAVENDERMART_COOLTRAINER_M` | Fixe, sans direction imposée | `TEXT_LAVENDERMART_COOLTRAINER_M` | [`LavenderMartCooltrainerMText`](LavenderMart.md#lavendermartcooltrainermrevivetext) |

### Comptoirs

[`_PokemartGreetingText`](text_4.md#pokemartgreetingtext) · [Choix du vendeur](choix.md) · `data/items/marts.asm`

- `LavenderMartClerkText` · GREAT BALL, SUPER POTION, REVIVE, ESCAPE ROPE, SUPER REPEL, ANTIDOTE, BURN HEAL, ICE HEAL, PARLYZ HEAL

## Conditions et déroulement

### `scripts/LavenderMart.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| [`LavenderMartCooltrainerMText`](LavenderMart.md#lavendermartcooltrainermrevivetext) | 15–20 | Tester `EVENT_RESCUED_MR_FUJI` → actif au départ : `.Nugget` · Texte [`_LavenderMartCooltrainerMReviveText`](LavenderMart.md#lavendermartcooltrainermrevivetext) |
| `LavenderMartCooltrainerMText.Nugget` | 22–23 | Texte [`_LavenderMartCooltrainerMNuggetText`](LavenderMart.md#lavendermartcooltrainermnuggettext) |

## Dialogues anglais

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

## Accès et passages

Sources · `data/maps/objects/LavenderMart.asm` et `data/maps/headers/LavenderMart.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 7 | Retour dynamique (`LAST_MAP`) | 4 |
| 2 | 4, 7 | Retour dynamique (`LAST_MAP`) | 4 |

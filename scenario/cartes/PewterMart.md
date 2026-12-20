# PewterMart

[Route 2, Forêt de Jade et Argenta](../argenta.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 0, 5 | `PEWTERMART_CLERK` | Fixe, est | `TEXT_PEWTERMART_CLERK` | `PewterMartClerkText` |
| 3, 3 | `PEWTERMART_YOUNGSTER` | Marche, axe nord–sud | `TEXT_PEWTERMART_YOUNGSTER` | [`PewterMartYoungsterText`](PewterMart.md#pewtermartyoungstertext) |
| 5, 5 | `PEWTERMART_SUPER_NERD` | Fixe, sans direction imposée | `TEXT_PEWTERMART_SUPER_NERD` | [`PewterMartSuperNerdText`](PewterMart.md#pewtermartsupernerdtext) |

### Comptoirs

[`_PokemartGreetingText`](text_4.md#pokemartgreetingtext) · [Choix du vendeur](choix.md) · `data/items/marts.asm`

- `PewterMartClerkText` · POKE BALL, POTION, ESCAPE ROPE, ANTIDOTE, BURN HEAL, AWAKENING, PARLYZ HEAL

## Conditions et déroulement

### `scripts/PewterMart.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| [`PewterMartYoungsterText`](PewterMart.md#pewtermartyoungstertext) | 14–17 | Texte [`_PewterMartYoungsterText`](PewterMart.md#pewtermartyoungstertext) |
| [`PewterMartSuperNerdText`](PewterMart.md#pewtermartsupernerdtext) | 24–27 | Texte [`_PewterMartSuperNerdText`](PewterMart.md#pewtermartsupernerdtext) |

## Dialogues anglais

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

## Accès et passages

Sources · `data/maps/objects/PewterMart.asm` et `data/maps/headers/PewterMart.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 7 | Retour dynamique (`LAST_MAP`) | 5 |
| 2 | 4, 7 | Retour dynamique (`LAST_MAP`) | 5 |

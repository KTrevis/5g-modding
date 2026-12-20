# VermilionMart

[Carmin sur Mer](../carmin.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 0, 5 | `VERMILIONMART_CLERK` | Fixe, est | `TEXT_VERMILIONMART_CLERK` | `VermilionMartClerkText` |
| 5, 6 | `VERMILIONMART_COOLTRAINER_M` | Fixe, sans direction imposée | `TEXT_VERMILIONMART_COOLTRAINER_M` | [`VermilionMartCooltrainerMText`](VermilionMart.md#vermilionmartcooltrainermtext) |
| 3, 3 | `VERMILIONMART_COOLTRAINER_F` | Marche, axe est–ouest | `TEXT_VERMILIONMART_COOLTRAINER_F` | [`VermilionMartCooltrainerFText`](VermilionMart.md#vermilionmartcooltrainerftext) |

### Comptoirs

[`_PokemartGreetingText`](text_4.md#pokemartgreetingtext) · [Choix du vendeur](choix.md) · `data/items/marts.asm`

- `VermilionMartClerkText` · POKE BALL, SUPER POTION, ICE HEAL, AWAKENING, PARLYZ HEAL, REPEL

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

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

## Accès et passages

Sources · `data/maps/objects/VermilionMart.asm` et `data/maps/headers/VermilionMart.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 7 | Retour dynamique (`LAST_MAP`) | 3 |
| 2 | 4, 7 | Retour dynamique (`LAST_MAP`) | 3 |

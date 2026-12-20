# CeruleanMart

[Azuria](../azuria.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 0, 5 | `CERULEANMART_CLERK` | Fixe, est | `TEXT_CERULEANMART_CLERK` | `CeruleanMartClerkText` |
| 3, 4 | `CERULEANMART_COOLTRAINER_M` | Marche, axe nord–sud | `TEXT_CERULEANMART_COOLTRAINER_M` | [`CeruleanMartCooltrainerMText`](CeruleanMart.md#ceruleanmartcooltrainermtext) |
| 6, 2 | `CERULEANMART_COOLTRAINER_F` | Marche, axe est–ouest | `TEXT_CERULEANMART_COOLTRAINER_F` | [`CeruleanMartCooltrainerFText`](CeruleanMart.md#ceruleanmartcooltrainerftext) |

### Comptoirs

[`_PokemartGreetingText`](text_4.md#pokemartgreetingtext) · [Choix du vendeur](choix.md) · `data/items/marts.asm`

- `CeruleanMartClerkText` · POKE BALL, POTION, REPEL, ANTIDOTE, BURN HEAL, AWAKENING, PARLYZ HEAL

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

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

## Accès et passages

Sources · `data/maps/objects/CeruleanMart.asm` et `data/maps/headers/CeruleanMart.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 7 | Retour dynamique (`LAST_MAP`) | 6 |
| 2 | 4, 7 | Retour dynamique (`LAST_MAP`) | 6 |

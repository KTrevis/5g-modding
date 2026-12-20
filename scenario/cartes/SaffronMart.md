# SaffronMart

[Safrania](../safrania.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 0, 5 | `SAFFRONMART_CLERK` | Fixe, est | `TEXT_SAFFRONMART_CLERK` | `SaffronMartClerkText` |
| 4, 2 | `SAFFRONMART_SUPER_NERD` | Fixe, sans direction imposée | `TEXT_SAFFRONMART_SUPER_NERD` | [`SaffronMartSuperNerdText`](SaffronMart.md#saffronmartsupernerdtext) |
| 6, 5 | `SAFFRONMART_COOLTRAINER_F` | Marche, toutes directions | `TEXT_SAFFRONMART_COOLTRAINER_F` | [`SaffronMartCooltrainerFText`](SaffronMart.md#saffronmartcooltrainerftext) |

### Comptoirs

[`_PokemartGreetingText`](text_4.md#pokemartgreetingtext) · [Choix du vendeur](choix.md) · `data/items/marts.asm`

- `SaffronMartClerkText` · GREAT BALL, HYPER POTION, MAX REPEL, ESCAPE ROPE, FULL HEAL, REVIVE

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### SaffronMartSuperNerdText

`_SaffronMartSuperNerdText` · [text/SaffronMart.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronMart.asm#L1) · `SaffronMartSuperNerdText`

~~~text
MAX REPEL lasts
longer than SUPER
REPEL for keeping
weaker POKéMON
away!
~~~

### SaffronMartCooltrainerFText

`_SaffronMartCooltrainerFText` · [text/SaffronMart.asm:9](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronMart.asm#L9) · `SaffronMartCooltrainerFText`

~~~text
REVIVE is costly,
but it revives
fainted POKéMON!
~~~

## Accès et passages

Sources · `data/maps/objects/SaffronMart.asm` et `data/maps/headers/SaffronMart.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 7 | Retour dynamique (`LAST_MAP`) | 5 |
| 2 | 4, 7 | Retour dynamique (`LAST_MAP`) | 5 |

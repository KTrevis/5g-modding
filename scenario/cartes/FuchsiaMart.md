# FuchsiaMart

[Parmanie](../parmanie.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 0, 5 | `FUCHSIAMART_CLERK` | Fixe, est | `TEXT_FUCHSIAMART_CLERK` | `FuchsiaMartClerkText` |
| 4, 2 | `FUCHSIAMART_MIDDLE_AGED_MAN` | Fixe, sans direction imposée | `TEXT_FUCHSIAMART_MIDDLE_AGED_MAN` | [`FuchsiaMartMiddleAgedManText`](FuchsiaMart.md#fuchsiamartmiddleagedmantext) |
| 6, 5 | `FUCHSIAMART_COOLTRAINER_F` | Marche, axe nord–sud | `TEXT_FUCHSIAMART_COOLTRAINER_F` | [`FuchsiaMartCooltrainerFText`](FuchsiaMart.md#fuchsiamartcooltrainerftext) |

### Comptoirs

[`_PokemartGreetingText`](text_4.md#pokemartgreetingtext) · [Choix du vendeur](choix.md) · `data/items/marts.asm`

- `FuchsiaMartClerkText` · ULTRA BALL, GREAT BALL, SUPER POTION, REVIVE, FULL HEAL, SUPER REPEL

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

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

## Accès et passages

Sources · `data/maps/objects/FuchsiaMart.asm` et `data/maps/headers/FuchsiaMart.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 7 | Retour dynamique (`LAST_MAP`) | 1 |
| 2 | 4, 7 | Retour dynamique (`LAST_MAP`) | 1 |

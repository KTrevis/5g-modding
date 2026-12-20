# CeladonMart5F

[Céladopole](../celadopole.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 14, 1 | Décor | — | `TEXT_CELADONMART5F_CURRENT_FLOOR_SIGN` | [`CeladonMart5FCurrentFloorSignText`](CeladonMart5F.md#celadonmart5fcurrentfloorsigntext) |
| 14, 5 | `CELADONMART5F_GENTLEMAN` | Marche, axe nord–sud | `TEXT_CELADONMART5F_GENTLEMAN` | [`CeladonMart5FGentlemanText`](CeladonMart5F.md#celadonmart5fgentlemantext) |
| 2, 6 | `CELADONMART5F_SAILOR` | Fixe, sans direction imposée | `TEXT_CELADONMART5F_SAILOR` | [`CeladonMart5FSailorText`](CeladonMart5F.md#celadonmart5fsailortext) |
| 5, 3 | `CELADONMART5F_CLERK1` | Fixe, sud | `TEXT_CELADONMART5F_CLERK1` | `CeladonMart5FClerk1Text` |
| 6, 3 | `CELADONMART5F_CLERK2` | Fixe, sud | `TEXT_CELADONMART5F_CLERK2` | `CeladonMart5FClerk2Text` |

### Comptoirs

[`_PokemartGreetingText`](text_4.md#pokemartgreetingtext) · [Choix du vendeur](choix.md) · `data/items/marts.asm`

- `CeladonMart5FClerk1Text` · X ACCURACY, GUARD SPEC, DIRE HIT, X ATTACK, X DEFEND, X SPEED, X SPECIAL
- `CeladonMart5FClerk2Text` · HP UP, PROTEIN, IRON, CARBOS, CALCIUM

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### CeladonMart5FGentlemanText

`_CeladonMart5FGentlemanText` · [text/CeladonMart5F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMart5F.asm#L1) · `CeladonMart5FGentlemanText`

~~~text
POKéMON ability
enhancers can be
bought only here.

Use CALCIUM to
increase SPECIAL
abilities.

Use CARBOS to
increase SPEED.
~~~

### CeladonMart5FSailorText

`_CeladonMart5FSailorText` · [text/CeladonMart5F.asm:14](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMart5F.asm#L14) · `CeladonMart5FSailorText`

~~~text
I'm here for
POKéMON ability
enhancers.

PROTEIN increases
ATTACK power.

IRON increases
DEFENSE!
~~~

### CeladonMart5FCurrentFloorSignText

`_CeladonMart5FCurrentFloorSignText` · [text/CeladonMart5F.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMart5F.asm#L26) · `CeladonMart5FCurrentFloorSignText`

~~~text
5F: DRUG STORE
~~~

## Accès et passages

Sources · `data/maps/objects/CeladonMart5F.asm` et `data/maps/headers/CeladonMart5F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 12, 1 | [CeladonMartRoof](CeladonMartRoof.md) | 1 |
| 2 | 16, 1 | [CeladonMart4F](CeladonMart4F.md) | 2 |
| 3 | 1, 1 | [CeladonMartElevator](CeladonMartElevator.md) | 1 |

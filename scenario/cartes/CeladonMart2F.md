# CeladonMart2F

[Céladopole](../celadopole.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 14, 1 | Décor | — | `TEXT_CELADONMART2F_CURRENT_FLOOR_SIGN` | [`CeladonMart2FCurrentFloorSignText`](CeladonMart2F.md#celadonmart2fcurrentfloorsigntext) |
| 5, 3 | `CELADONMART2F_CLERK1` | Fixe, sud | `TEXT_CELADONMART2F_CLERK1` | `CeladonMart2FClerk1Text` |
| 6, 3 | `CELADONMART2F_CLERK2` | Fixe, sud | `TEXT_CELADONMART2F_CLERK2` | `CeladonMart2FClerk2Text` |
| 19, 5 | `CELADONMART2F_MIDDLE_AGED_MAN` | Fixe, sans direction imposée | `TEXT_CELADONMART2F_MIDDLE_AGED_MAN` | [`CeladonMart2FMiddleAgedManText`](CeladonMart2F.md#celadonmart2fmiddleagedmantext) |
| 14, 4 | `CELADONMART2F_GIRL` | Marche, axe nord–sud | `TEXT_CELADONMART2F_GIRL` | [`CeladonMart2FGirlText`](CeladonMart2F.md#celadonmart2fgirltext) |

### Comptoirs

[`_PokemartGreetingText`](text_4.md#pokemartgreetingtext) · [Choix du vendeur](choix.md) · `data/items/marts.asm`

- `CeladonMart2FClerk1Text` · GREAT BALL, SUPER POTION, REVIVE, SUPER REPEL, ANTIDOTE, BURN HEAL, ICE HEAL, AWAKENING, PARLYZ HEAL
- `CeladonMart2FClerk2Text` · TM DOUBLE TEAM, TM REFLECT, TM RAZOR WIND, TM HORN DRILL, TM EGG BOMB, TM MEGA PUNCH, TM MEGA KICK, TM TAKE DOWN, TM SUBMISSION

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### CeladonMart2FMiddleAgedManText

`_CeladonMart2FMiddleAgedManText` · [text/CeladonMart2F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMart2F.asm#L1) · `CeladonMart2FMiddleAgedManText`

~~~text
SUPER REPEL keeps
weak POKéMON at
bay...

Hmm, it's a more
powerful REPEL!
~~~

### CeladonMart2FGirlText

`_CeladonMart2FGirlText` · [text/CeladonMart2F.asm:10](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMart2F.asm#L10) · `CeladonMart2FGirlText`

~~~text
For long outings,
you should buy
REVIVE.
~~~

### CeladonMart2FCurrentFloorSignText

`_CeladonMart2FCurrentFloorSignText` · [text/CeladonMart2F.asm:16](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMart2F.asm#L16) · `CeladonMart2FCurrentFloorSignText`

~~~text
Top Grade Items
for Trainers!

2F: TRAINER'S
    MARKET
~~~

## Accès et passages

Sources · `data/maps/objects/CeladonMart2F.asm` et `data/maps/headers/CeladonMart2F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 12, 1 | [CeladonMart1F](CeladonMart1F.md) | 5 |
| 2 | 16, 1 | [CeladonMart3F](CeladonMart3F.md) | 2 |
| 3 | 1, 1 | [CeladonMartElevator](CeladonMartElevator.md) | 1 |

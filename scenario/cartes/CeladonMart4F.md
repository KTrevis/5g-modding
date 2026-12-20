# CeladonMart4F

[Céladopole](../celadopole.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 14, 1 | Décor | — | `TEXT_CELADONMART4F_CURRENT_FLOOR_SIGN` | [`CeladonMart4FCurrentFloorSignText`](CeladonMart4F.md#celadonmart4fcurrentfloorsigntext) |
| 5, 7 | `CELADONMART4F_CLERK` | Fixe, sans direction imposée | `TEXT_CELADONMART4F_CLERK` | `CeladonMart4FClerkText` |
| 15, 5 | `CELADONMART4F_SUPER_NERD` | Marche, axe est–ouest | `TEXT_CELADONMART4F_SUPER_NERD` | [`CeladonMart4FSuperNerdText`](CeladonMart4F.md#celadonmart4fsupernerdtext) |
| 5, 2 | `CELADONMART4F_YOUNGSTER` | Marche, axe est–ouest | `TEXT_CELADONMART4F_YOUNGSTER` | [`CeladonMart4FYoungsterText`](CeladonMart4F.md#celadonmart4fyoungstertext) |

### Comptoirs

[`_PokemartGreetingText`](text_4.md#pokemartgreetingtext) · [Choix du vendeur](choix.md) · `data/items/marts.asm`

- `CeladonMart4FClerkText` · POKE DOLL, FIRE STONE, THUNDER STONE, WATER STONE, LEAF STONE

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### CeladonMart4FSuperNerdText

`_CeladonMart4FSuperNerdText` · [text/CeladonMart4F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMart4F.asm#L1) · `CeladonMart4FSuperNerdText`

~~~text
I'm getting a
POKé DOLL for my
girl friend!
~~~

### CeladonMart4FYoungsterText

`_CeladonMart4FYoungsterText` · [text/CeladonMart4F.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMart4F.asm#L7) · `CeladonMart4FYoungsterText`

~~~text
I heard something
useful.

You can run from
wild POKéMON by
distracting them
with a POKé DOLL!
~~~

### CeladonMart4FCurrentFloorSignText

`_CeladonMart4FCurrentFloorSignText` · [text/CeladonMart4F.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMart4F.asm#L17) · `CeladonMart4FCurrentFloorSignText`

~~~text
Express yourself
with gifts!

4F: WISEMAN GIFTS

Evolution Special!
Element STONEs on
sale now!
~~~

## Accès et passages

Sources · `data/maps/objects/CeladonMart4F.asm` et `data/maps/headers/CeladonMart4F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 12, 1 | [CeladonMart3F](CeladonMart3F.md) | 1 |
| 2 | 16, 1 | [CeladonMart5F](CeladonMart5F.md) | 2 |
| 3 | 1, 1 | [CeladonMartElevator](CeladonMartElevator.md) | 1 |

# SafariZoneNorth

[Parmanie](../parmanie.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 36, 4 | Décor | — | `TEXT_SAFARIZONENORTH_REST_HOUSE_SIGN` | [`SafariZoneNorthRestHouseSignText`](SafariZoneNorth.md#safarizonenorthresthousesigntext) |
| 4, 25 | Décor | — | `TEXT_SAFARIZONENORTH_TRAINER_TIPS_1` | [`SafariZoneNorthTrainerTips1Text`](SafariZoneNorth.md#safarizonenorthtrainertips1text) |
| 13, 31 | Décor | — | `TEXT_SAFARIZONENORTH_SIGN` | [`SafariZoneNorthSignText`](SafariZoneNorth.md#safarizonenorthsigntext) |
| 19, 33 | Décor | — | `TEXT_SAFARIZONENORTH_TRAINER_TIPS_2` | [`SafariZoneNorthTrainerTips2Text`](SafariZoneNorth.md#safarizonenorthtrainertips2text) |
| 26, 28 | Décor | — | `TEXT_SAFARIZONENORTH_TRAINER_TIPS_3` | [`SafariZoneNorthTrainerTips3Text`](SafariZoneNorth.md#safarizonenorthtrainertips3text) |
| 25, 1 | `SAFARIZONENORTH_PROTEIN` · visible au départ (`TOGGLE_SAFARI_ZONE_NORTH_ITEM_1`) · objet `PROTEIN` | Fixe, sans direction imposée | `TEXT_SAFARIZONENORTH_PROTEIN` | `PickUpItemText` |
| 19, 7 | `SAFARIZONENORTH_TM_SKULL_BASH` · visible au départ (`TOGGLE_SAFARI_ZONE_NORTH_ITEM_2`) · objet `TM_SKULL_BASH` | Fixe, sans direction imposée | `TEXT_SAFARIZONENORTH_TM_SKULL_BASH` | `PickUpItemText` |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### SafariZoneNorthRestHouseSignText

`_SafariZoneNorthRestHouseSignText` · [text/SafariZoneNorth.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneNorth.asm#L1) · `SafariZoneNorthRestHouseSignText`

~~~text
REST HOUSE
~~~

### SafariZoneNorthTrainerTips1Text

`_SafariZoneNorthTrainerTips1Text` · [text/SafariZoneNorth.asm:5](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneNorth.asm#L5) · `SafariZoneNorthTrainerTips1Text`

~~~text
TRAINER TIPS

The SECRET HOUSE
is still ahead!
~~~

### SafariZoneNorthSignText

`_SafariZoneNorthSignText` · [text/SafariZoneNorth.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneNorth.asm#L12) · `SafariZoneNorthSignText`

~~~text
AREA 2
~~~

### SafariZoneNorthTrainerTips2Text

`_SafariZoneNorthTrainerTips2Text` · [text/SafariZoneNorth.asm:16](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneNorth.asm#L16) · `SafariZoneNorthTrainerTips2Text`

~~~text
TRAINER TIPS

POKéMON hide in
tall grass!

Zigzag through
grassy areas to
flush them out.
~~~

### SafariZoneNorthTrainerTips3Text

`_SafariZoneNorthTrainerTips3Text` · [text/SafariZoneNorth.asm:27](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneNorth.asm#L27) · `SafariZoneNorthTrainerTips3Text`

~~~text
TRAINER TIPS

Win a free HM for
finding the
SECRET HOUSE!
~~~

## Accès et passages

Sources · `data/maps/objects/SafariZoneNorth.asm` et `data/maps/headers/SafariZoneNorth.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 35 | [SafariZoneWest](SafariZoneWest.md) | 1 |
| 2 | 3, 35 | [SafariZoneWest](SafariZoneWest.md) | 2 |
| 3 | 8, 35 | [SafariZoneWest](SafariZoneWest.md) | 3 |
| 4 | 9, 35 | [SafariZoneWest](SafariZoneWest.md) | 4 |
| 5 | 20, 35 | [SafariZoneCenter](SafariZoneCenter.md) | 5 |
| 6 | 21, 35 | [SafariZoneCenter](SafariZoneCenter.md) | 6 |
| 7 | 39, 30 | [SafariZoneEast](SafariZoneEast.md) | 1 |
| 8 | 39, 31 | [SafariZoneEast](SafariZoneEast.md) | 2 |
| 9 | 35, 3 | [SafariZoneNorthRestHouse](SafariZoneNorthRestHouse.md) | 1 |

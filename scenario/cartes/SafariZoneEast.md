# SafariZoneEast

[Parmanie](../parmanie.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 26, 10 | Décor | — | `TEXT_SAFARIZONEEAST_REST_HOUSE_SIGN` | [`SafariZoneEastRestHouseSignText`](SafariZoneEast.md#safarizoneeastresthousesigntext) |
| 6, 4 | Décor | — | `TEXT_SAFARIZONEEAST_TRAINER_TIPS` | [`SafariZoneEastTrainerTipsText`](SafariZoneEast.md#safarizoneeasttrainertipstext) |
| 5, 23 | Décor | — | `TEXT_SAFARIZONEEAST_SIGN` | [`SafariZoneEastSignText`](SafariZoneEast.md#safarizoneeastsigntext) |
| 21, 10 | `SAFARIZONEEAST_FULL_RESTORE` · visible au départ (`TOGGLE_SAFARI_ZONE_EAST_ITEM_1`) · objet `FULL_RESTORE` | Fixe, sans direction imposée | `TEXT_SAFARIZONEEAST_FULL_RESTORE` | `PickUpItemText` |
| 3, 7 | `SAFARIZONEEAST_MAX_RESTORE` · visible au départ (`TOGGLE_SAFARI_ZONE_EAST_ITEM_2`) · objet `MAX_POTION` | Fixe, sans direction imposée | `TEXT_SAFARIZONEEAST_MAX_RESTORE` | `PickUpItemText` |
| 20, 13 | `SAFARIZONEEAST_CARBOS` · visible au départ (`TOGGLE_SAFARI_ZONE_EAST_ITEM_3`) · objet `CARBOS` | Fixe, sans direction imposée | `TEXT_SAFARIZONEEAST_CARBOS` | `PickUpItemText` |
| 15, 12 | `SAFARIZONEEAST_TM_EGG_BOMB` · visible au départ (`TOGGLE_SAFARI_ZONE_EAST_ITEM_4`) · objet `TM_EGG_BOMB` | Fixe, sans direction imposée | `TEXT_SAFARIZONEEAST_TM_EGG_BOMB` | `PickUpItemText` |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### SafariZoneEastRestHouseSignText

`_SafariZoneEastRestHouseSignText` · [text/SafariZoneEast.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneEast.asm#L1) · `SafariZoneEastRestHouseSignText`

~~~text
REST HOUSE
~~~

### SafariZoneEastTrainerTipsText

`_SafariZoneEastTrainerTipsText` · [text/SafariZoneEast.asm:5](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneEast.asm#L5) · `SafariZoneEastTrainerTipsText`

~~~text
TRAINER TIPS

The remaining time
declines only
while you walk!
~~~

### SafariZoneEastSignText

`_SafariZoneEastSignText` · [text/SafariZoneEast.asm:13](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneEast.asm#L13) · `SafariZoneEastSignText`

~~~text
CENTER AREA
NORTH: AREA 2
~~~

## Accès et passages

Sources · `data/maps/objects/SafariZoneEast.asm` et `data/maps/headers/SafariZoneEast.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 0, 4 | [SafariZoneNorth](SafariZoneNorth.md) | 7 |
| 2 | 0, 5 | [SafariZoneNorth](SafariZoneNorth.md) | 8 |
| 3 | 0, 22 | [SafariZoneCenter](SafariZoneCenter.md) | 7 |
| 4 | 0, 23 | [SafariZoneCenter](SafariZoneCenter.md) | 7 |
| 5 | 25, 9 | [SafariZoneEastRestHouse](SafariZoneEastRestHouse.md) | 1 |

# SafariZoneCenter

[Parmanie](../parmanie.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 18, 20 | Décor | — | `TEXT_SAFARIZONECENTER_REST_HOUSE_SIGN` | [`SafariZoneCenterRestHouseSignText`](SafariZoneCenter.md#safarizonecenterresthousesigntext) |
| 14, 22 | Décor | — | `TEXT_SAFARIZONECENTER_TRAINER_TIPS_SIGN` | [`SafariZoneCenterTrainerTipsSignText`](SafariZoneCenter.md#safarizonecentertrainertipssigntext) |
| 14, 10 | `SAFARIZONECENTER_NUGGET` · visible au départ (`TOGGLE_SAFARI_ZONE_CENTER_ITEM`) · objet `NUGGET` | Fixe, sans direction imposée | `TEXT_SAFARIZONECENTER_NUGGET` | `PickUpItemText` |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### SafariZoneCenterRestHouseSignText

`_SafariZoneCenterRestHouseSignText` · [text/SafariZoneCenter.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneCenter.asm#L1) · `SafariZoneCenterRestHouseSignText`

~~~text
REST HOUSE
~~~

### SafariZoneCenterTrainerTipsSignText

`_SafariZoneCenterTrainerTipsSignText` · [text/SafariZoneCenter.asm:5](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneCenter.asm#L5) · `SafariZoneCenterTrainerTipsSignText`

~~~text
TRAINER TIPS

Press the START
Button to check
remaining time!
~~~

## Accès et passages

Sources · `data/maps/objects/SafariZoneCenter.asm` et `data/maps/headers/SafariZoneCenter.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 14, 25 | [SafariZoneGate](SafariZoneGate.md) | 3 |
| 2 | 15, 25 | [SafariZoneGate](SafariZoneGate.md) | 4 |
| 3 | 0, 10 | [SafariZoneWest](SafariZoneWest.md) | 5 |
| 4 | 0, 11 | [SafariZoneWest](SafariZoneWest.md) | 6 |
| 5 | 14, 0 | [SafariZoneNorth](SafariZoneNorth.md) | 5 |
| 6 | 15, 0 | [SafariZoneNorth](SafariZoneNorth.md) | 6 |
| 7 | 29, 10 | [SafariZoneEast](SafariZoneEast.md) | 3 |
| 8 | 29, 11 | [SafariZoneEast](SafariZoneEast.md) | 4 |
| 9 | 17, 19 | [SafariZoneCenterRestHouse](SafariZoneCenterRestHouse.md) | 1 |

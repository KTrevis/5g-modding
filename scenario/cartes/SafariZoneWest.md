# SafariZoneWest

[Parmanie](../parmanie.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 12, 12 | Décor | — | `TEXT_SAFARIZONEWEST_REST_HOUSE_SIGN` | [`SafariZoneWestRestHouseSignText`](SafariZoneWest.md#safarizonewestresthousesigntext) |
| 17, 3 | Décor | — | `TEXT_SAFARIZONEWEST_FIND_WARDENS_TEETH_SIGN` | [`SafariZoneWestFindWardensTeethSignText`](SafariZoneWest.md#safarizonewestfindwardensteethsigntext) |
| 26, 4 | Décor | — | `TEXT_SAFARIZONEWEST_TRAINER_TIPS` | [`SafariZoneWestTrainerTipsText`](SafariZoneWest.md#safarizonewesttrainertipstext) |
| 24, 22 | Décor | — | `TEXT_SAFARIZONEWEST_SIGN` | [`SafariZoneWestSignText`](SafariZoneWest.md#safarizonewestsigntext) |
| 8, 20 | `SAFARIZONEWEST_MAX_POTION` · visible au départ (`TOGGLE_SAFARI_ZONE_WEST_ITEM_1`) · objet `MAX_POTION` | Fixe, sans direction imposée | `TEXT_SAFARIZONEWEST_MAX_POTION` | `PickUpItemText` |
| 9, 7 | `SAFARIZONEWEST_TM_DOUBLE_TEAM` · visible au départ (`TOGGLE_SAFARI_ZONE_WEST_ITEM_2`) · objet `TM_DOUBLE_TEAM` | Fixe, sans direction imposée | `TEXT_SAFARIZONEWEST_TM_DOUBLE_TEAM` | `PickUpItemText` |
| 18, 18 | `SAFARIZONEWEST_MAX_REVIVE` · visible au départ (`TOGGLE_SAFARI_ZONE_WEST_ITEM_3`) · objet `MAX_REVIVE` | Fixe, sans direction imposée | `TEXT_SAFARIZONEWEST_MAX_REVIVE` | `PickUpItemText` |
| 19, 7 | `SAFARIZONEWEST_GOLD_TEETH` · visible au départ (`TOGGLE_SAFARI_ZONE_WEST_ITEM_4`) · objet `GOLD_TEETH` | Fixe, sans direction imposée | `TEXT_SAFARIZONEWEST_GOLD_TEETH` | `PickUpItemText` |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 6, 5 | `HiddenItems` | `REVIVE` |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### SafariZoneWestRestHouseSignText

`_SafariZoneWestRestHouseSignText` · [text/SafariZoneWest.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneWest.asm#L1) · `SafariZoneWestRestHouseSignText`

~~~text
REST HOUSE
~~~

### SafariZoneWestFindWardensTeethSignText

`_SafariZoneWestFindWardensTeethSignText` · [text/SafariZoneWest.asm:5](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneWest.asm#L5) · `SafariZoneWestFindWardensTeethSignText`

~~~text
REQUEST NOTICE

Please find the
SAFARI WARDEN's
lost GOLD TEETH.
They're around
here somewhere.

Reward offered!
Contact: WARDEN
~~~

### SafariZoneWestTrainerTipsText

`_SafariZoneWestTrainerTipsText` · [text/SafariZoneWest.asm:18](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneWest.asm#L18) · `SafariZoneWestTrainerTipsText`

~~~text
TRAINER TIPS

Zone Exploration
Campaign!

The Search for
the SECRET HOUSE!
~~~

### SafariZoneWestSignText

`_SafariZoneWestSignText` · [text/SafariZoneWest.asm:28](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneWest.asm#L28) · `SafariZoneWestSignText`

~~~text
AREA 3
EAST: CENTER AREA
~~~

## Accès et passages

Sources · `data/maps/objects/SafariZoneWest.asm` et `data/maps/headers/SafariZoneWest.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 20, 0 | [SafariZoneNorth](SafariZoneNorth.md) | 1 |
| 2 | 21, 0 | [SafariZoneNorth](SafariZoneNorth.md) | 2 |
| 3 | 26, 0 | [SafariZoneNorth](SafariZoneNorth.md) | 3 |
| 4 | 27, 0 | [SafariZoneNorth](SafariZoneNorth.md) | 4 |
| 5 | 29, 22 | [SafariZoneCenter](SafariZoneCenter.md) | 3 |
| 6 | 29, 23 | [SafariZoneCenter](SafariZoneCenter.md) | 4 |
| 7 | 3, 3 | [SafariZoneSecretHouse](SafariZoneSecretHouse.md) | 1 |
| 8 | 11, 11 | [SafariZoneWestRestHouse](SafariZoneWestRestHouse.md) | 1 |

# SafariZoneCenterRestHouse

[Parmanie](../parmanie.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 2 | `SAFARIZONECENTERRESTHOUSE_GIRL` | Fixe, sud | `TEXT_SAFARIZONECENTERRESTHOUSE_GIRL` | [`SafariZoneCenterRestHouseGirlText`](SafariZoneCenterRestHouse.md#safarizonecenterresthousegirltext) |
| 1, 4 | `SAFARIZONECENTERRESTHOUSE_SCIENTIST` | Marche, axe nord–sud | `TEXT_SAFARIZONECENTERRESTHOUSE_SCIENTIST` | [`SafariZoneCenterRestHouseScientistText`](SafariZoneCenterRestHouse.md#safarizonecenterresthousescientisttext) |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### SafariZoneCenterRestHouseGirlText

`_SafariZoneCenterRestHouseGirlText` · [text/SafariZoneCenterRestHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneCenterRestHouse.asm#L1) · `SafariZoneCenterRestHouseGirlText`

~~~text
SARA: Where did
my boy friend,
ERIK, go?
~~~

### SafariZoneCenterRestHouseScientistText

`_SafariZoneCenterRestHouseScientistText` · [text/SafariZoneCenterRestHouse.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneCenterRestHouse.asm#L7) · `SafariZoneCenterRestHouseScientistText`

~~~text
I'm catching
POKéMON to take
home as gifts!
~~~

## Accès et passages

Sources · `data/maps/objects/SafariZoneCenterRestHouse.asm` et `data/maps/headers/SafariZoneCenterRestHouse.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | [SafariZoneCenter](SafariZoneCenter.md) | 9 |
| 2 | 3, 7 | [SafariZoneCenter](SafariZoneCenter.md) | 9 |

# UndergroundPathRoute7

[Routes 5 à 8](../passages.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 2, 4 | `UNDERGROUNDPATHROUTE7_MIDDLE_AGED_MAN` | Fixe, sans direction imposée | `TEXT_UNDERGROUNDPATHROUTE7_MIDDLE_AGED_MAN` | [`UndergroundPathRoute7MiddleAgedManText`](UndergroundPathRoute7.md#undergroundpathroute7middleagedmantext) |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### UndergroundPathRoute7MiddleAgedManText

`_UndergroundPathRoute7MiddleAgedManText` · [text/UndergroundPathRoute7.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/UndergroundPathRoute7.asm#L1) · `UndergroundPathRoute7MiddleAgedManText`

~~~text
I heard a sleepy
POKéMON appeared
near CELADON CITY.
~~~

## Accès et passages

Sources · `data/maps/objects/UndergroundPathRoute7.asm` et `data/maps/headers/UndergroundPathRoute7.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 7 | Retour dynamique (`LAST_MAP`) | 5 |
| 2 | 4, 7 | Retour dynamique (`LAST_MAP`) | 5 |
| 3 | 4, 4 | [UndergroundPathWestEast](UndergroundPathWestEast.md) | 1 |

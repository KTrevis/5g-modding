# Route5

[Routes 5 à 8](../passages.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 17, 29 | Décor | — | `TEXT_ROUTE5_UNDERGROUND_PATH_SIGN` | [`Route5UndergroundPathSignText`](Route5.md#route5undergroundpathsigntext) |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### Route5UndergroundPathSignText

`_Route5UndergroundPathSignText` · [text/Route5.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route5.asm#L1) · `Route5UndergroundPathSignText`

~~~text
UNDERGROUND PATH
CERULEAN CITY -
VERMILION CITY
~~~

## Accès et passages

Sources · `data/maps/objects/Route5.asm` et `data/maps/headers/Route5.asm`

Nord → [CeruleanCity](CeruleanCity.md) · Sud → [SaffronCity](SaffronCity.md)

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 10, 29 | [Route5Gate](Route5Gate.md) | 4 |
| 2 | 9, 29 | [Route5Gate](Route5Gate.md) | 3 |
| 3 | 10, 33 | [Route5Gate](Route5Gate.md) | 1 |
| 4 | 17, 27 | [UndergroundPathRoute5](UndergroundPathRoute5.md) | 1 |
| 5 | 10, 21 | [Daycare](Daycare.md) | 1 |

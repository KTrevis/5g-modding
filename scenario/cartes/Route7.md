# Route7

[Routes 5 à 8](../passages.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 13 | Décor | — | `TEXT_ROUTE7_UNDERGROUND_PATH_SIGN` | [`Route7UndergroundPathSignText`](Route7.md#route7undergroundpathsigntext) |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### Route7UndergroundPathSignText

`_Route7UndergroundPathSignText` · [text/Route7.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route7.asm#L1) · `Route7UndergroundPathSignText`

~~~text
UNDERGROUND PATH
CELADON CITY -
LAVENDER TOWN
~~~

## Accès et passages

Sources · `data/maps/objects/Route7.asm` et `data/maps/headers/Route7.asm`

Ouest → [CeladonCity](CeladonCity.md) · Est → [SaffronCity](SaffronCity.md)

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 18, 9 | [Route7Gate](Route7Gate.md) | 3 |
| 2 | 18, 10 | [Route7Gate](Route7Gate.md) | 4 |
| 3 | 11, 9 | [Route7Gate](Route7Gate.md) | 1 |
| 4 | 11, 10 | [Route7Gate](Route7Gate.md) | 2 |
| 5 | 5, 13 | [UndergroundPathRoute7](UndergroundPathRoute7.md) | 1 |

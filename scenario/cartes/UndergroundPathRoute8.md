# UndergroundPathRoute8

[Routes 5 à 8](../passages.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 4 | `UNDERGROUNDPATHROUTE8_GIRL` | Fixe, sans direction imposée | `TEXT_UNDERGROUNDPATHROUTE8_GIRL` | [`UndergroundPathRoute8GirlText`](UndergroundPathRoute8.md#undergroundpathroute8girltext) |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### UndergroundPathRoute8GirlText

`_UndergroundPathRoute8GirlText` · [text/UndergroundPathRoute8.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/UndergroundPathRoute8.asm#L1) · `UndergroundPathRoute8GirlText`

~~~text
The dept. store
in CELADON has a
great selection!
~~~

## Accès et passages

Sources · `data/maps/objects/UndergroundPathRoute8.asm` et `data/maps/headers/UndergroundPathRoute8.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 7 | Retour dynamique (`LAST_MAP`) | 5 |
| 2 | 4, 7 | Retour dynamique (`LAST_MAP`) | 5 |
| 3 | 4, 4 | [UndergroundPathWestEast](UndergroundPathWestEast.md) | 2 |

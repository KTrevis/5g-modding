# UndergroundPathRoute6

[Routes 5 à 8](../passages.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 2, 3 | `UNDERGROUNDPATHROUTE6_GIRL` | Fixe, sans direction imposée | `TEXT_UNDERGROUNDPATHROUTE6_GIRL` | [`UndergroundPathRoute6GirlText`](UndergroundPathRoute6.md#undergroundpathroute6girltext) |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### UndergroundPathRoute6GirlText

`_UndergroundPathRoute6GirlText` · [text/UndergroundPathRoute6.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/UndergroundPathRoute6.asm#L1) · `UndergroundPathRoute6GirlText`

~~~text
People often lose
things in that
UNDERGROUND PATH.
~~~

## Accès et passages

Sources · `data/maps/objects/UndergroundPathRoute6.asm` et `data/maps/headers/UndergroundPathRoute6.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 7 | Retour dynamique (`LAST_MAP`) | 4 |
| 2 | 4, 7 | Retour dynamique (`LAST_MAP`) | 4 |
| 3 | 4, 4 | [UndergroundPathNorthSouth](UndergroundPathNorthSouth.md) | 2 |

# UndergroundPathNorthSouth

[Routes 5 à 8](../passages.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 3, 4 | `HiddenItems` | `FULL_RESTORE` |
| 4, 34 | `HiddenItems` | `X_SPECIAL` |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

Aucun bloc de texte propre à cette carte. Consulter les interactions partagées et les renvois éventuels.

## Accès et passages

Sources · `data/maps/objects/UndergroundPathNorthSouth.asm` et `data/maps/headers/UndergroundPathNorthSouth.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 5, 4 | [UndergroundPathRoute5](UndergroundPathRoute5.md) | 3 |
| 2 | 2, 41 | [UndergroundPathRoute6](UndergroundPathRoute6.md) | 3 |

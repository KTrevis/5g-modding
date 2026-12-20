# CeruleanCave1F

[Après la Ligue et objectifs facultatifs](../apres-ligue.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 7, 13 | `CERULEANCAVE1F_FULL_RESTORE` · visible au départ (`TOGGLE_CERULEAN_CAVE_1F_ITEM_1`) · objet `FULL_RESTORE` | Fixe, sans direction imposée | `TEXT_CERULEANCAVE1F_FULL_RESTORE` | `PickUpItemText` |
| 19, 3 | `CERULEANCAVE1F_MAX_ELIXER` · visible au départ (`TOGGLE_CERULEAN_CAVE_1F_ITEM_2`) · objet `MAX_ELIXER` | Fixe, sans direction imposée | `TEXT_CERULEANCAVE1F_MAX_ELIXER` | `PickUpItemText` |
| 5, 0 | `CERULEANCAVE1F_NUGGET` · visible au départ (`TOGGLE_CERULEAN_CAVE_1F_ITEM_3`) · objet `NUGGET` | Fixe, sans direction imposée | `TEXT_CERULEANCAVE1F_NUGGET` | `PickUpItemText` |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 14, 11 | `HiddenItems` | `RARE_CANDY` |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

Aucun bloc de texte propre à cette carte. Consulter les interactions partagées et les renvois éventuels.

## Accès et passages

Sources · `data/maps/objects/CeruleanCave1F.asm` et `data/maps/headers/CeruleanCave1F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 24, 17 | Retour dynamique (`LAST_MAP`) | 7 |
| 2 | 25, 17 | Retour dynamique (`LAST_MAP`) | 7 |
| 3 | 27, 1 | [CeruleanCave2F](CeruleanCave2F.md) | 1 |
| 4 | 23, 7 | [CeruleanCave2F](CeruleanCave2F.md) | 2 |
| 5 | 18, 9 | [CeruleanCave2F](CeruleanCave2F.md) | 3 |
| 6 | 7, 1 | [CeruleanCave2F](CeruleanCave2F.md) | 4 |
| 7 | 1, 3 | [CeruleanCave2F](CeruleanCave2F.md) | 5 |
| 8 | 3, 11 | [CeruleanCave2F](CeruleanCave2F.md) | 6 |
| 9 | 0, 6 | [CeruleanCaveB1F](CeruleanCaveB1F.md) | 1 |

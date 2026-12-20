# SeafoamIslands1F

[Îles Écume](../iles-ecume.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_BoulderText`](text_1.md#bouldertext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 18, 10 | `SEAFOAMISLANDS1F_BOULDER1` · visible au départ (`TOGGLE_SEAFOAM_ISLANDS_1F_BOULDER_1`) | Fixe, rocher mobile | `TEXT_SEAFOAMISLANDS1F_BOULDER1` | `BoulderText` |
| 26, 7 | `SEAFOAMISLANDS1F_BOULDER2` · visible au départ (`TOGGLE_SEAFOAM_ISLANDS_1F_BOULDER_2`) | Fixe, rocher mobile | `TEXT_SEAFOAMISLANDS1F_BOULDER2` | `BoulderText` |

## Conditions et déroulement

### `scripts/SeafoamIslands1F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `SeafoamIslands1F_Script` | 2–20 | Activer `EVENT_IN_SEAFOAM_ISLANDS` · Tester `BIT_PUSHED_BOULDER` · Effacer `BIT_PUSHED_BOULDER` · Voir `Seafoam1HolesCoords` · Tester le rocher · Comparer `wCoordIndex` à `$1` → différent : `.boulder2FellDownHole` |
| `SeafoamIslands1F_Script` | 2–20 | Activer `EVENT_SEAFOAM1_BOULDER1_DOWN_HOLE` · Présence de `TOGGLE_SEAFOAM_ISLANDS_1F_BOULDER_1` · Présence de `TOGGLE_SEAFOAM_ISLANDS_B1F_BOULDER_1` · Vers `.hideAndShowBoulderObjects` |
| `SeafoamIslands1F_Script.boulder2FellDownHole` | 22–26 | Activer `EVENT_SEAFOAM1_BOULDER2_DOWN_HOLE` · Présence de `TOGGLE_SEAFOAM_ISLANDS_1F_BOULDER_2` · Présence de `TOGGLE_SEAFOAM_ISLANDS_B1F_BOULDER_2` |
| `SeafoamIslands1F_Script.noBoulderWasPushed` | 35–38 | Voir `Seafoam1HolesCoords` · Tester le passage |
| `Seafoam1HolesCoords` | 41–43 | Cases (17, 6), (24, 6) |

## Dialogues anglais

Aucun bloc de texte propre à cette carte. Consulter les interactions partagées et les renvois éventuels.

## Accès et passages

Sources · `data/maps/objects/SeafoamIslands1F.asm` et `data/maps/headers/SeafoamIslands1F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 4, 17 | Retour dynamique (`LAST_MAP`) | 1 |
| 2 | 5, 17 | Retour dynamique (`LAST_MAP`) | 1 |
| 3 | 26, 17 | Retour dynamique (`LAST_MAP`) | 2 |
| 4 | 27, 17 | Retour dynamique (`LAST_MAP`) | 2 |
| 5 | 7, 5 | [SeafoamIslandsB1F](SeafoamIslandsB1F.md) | 2 |
| 6 | 25, 3 | [SeafoamIslandsB1F](SeafoamIslandsB1F.md) | 7 |
| 7 | 23, 15 | [SeafoamIslandsB1F](SeafoamIslandsB1F.md) | 5 |

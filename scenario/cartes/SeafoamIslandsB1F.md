# SeafoamIslandsB1F

[Îles Écume](../iles-ecume.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_BoulderText`](text_1.md#bouldertext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 17, 6 | `SEAFOAMISLANDSB1F_BOULDER1` · masqué au départ (`TOGGLE_SEAFOAM_ISLANDS_B1F_BOULDER_1`) | Fixe, rocher mobile | `TEXT_SEAFOAMISLANDSB1F_BOULDER1` | `BoulderText` |
| 22, 6 | `SEAFOAMISLANDSB1F_BOULDER2` · masqué au départ (`TOGGLE_SEAFOAM_ISLANDS_B1F_BOULDER_2`) | Fixe, rocher mobile | `TEXT_SEAFOAMISLANDSB1F_BOULDER2` | `BoulderText` |

## Conditions et déroulement

### `scripts/SeafoamIslandsB1F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `SeafoamIslandsB1F_Script` | 2–19 | Tester `BIT_PUSHED_BOULDER` · Effacer `BIT_PUSHED_BOULDER` · Voir `Seafoam2HolesCoords` · Tester le rocher · Comparer `wCoordIndex` à `$1` → différent : `.boulder2FellDownHole` · Activer `EVENT_SEAFOAM2_BOULDER1_DOWN_HOLE` |
| `SeafoamIslandsB1F_Script` | 2–19 | Présence de `TOGGLE_SEAFOAM_ISLANDS_B1F_BOULDER_1` · Présence de `TOGGLE_SEAFOAM_ISLANDS_B2F_BOULDER_1` · Vers `.hideAndShowBoulderObjects` |
| `SeafoamIslandsB1F_Script.boulder2FellDownHole` | 21–25 | Activer `EVENT_SEAFOAM2_BOULDER2_DOWN_HOLE` · Présence de `TOGGLE_SEAFOAM_ISLANDS_B1F_BOULDER_2` · Présence de `TOGGLE_SEAFOAM_ISLANDS_B2F_BOULDER_2` |
| `SeafoamIslandsB1F_Script.noBoulderWasPushed` | 34–37 | Voir `Seafoam2HolesCoords` · Tester le passage |
| `Seafoam2HolesCoords` | 40–42 | Cases (18, 6), (23, 6) |

## Dialogues anglais

Aucun bloc de texte propre à cette carte. Consulter les interactions partagées et les renvois éventuels.

## Accès et passages

Sources · `data/maps/objects/SeafoamIslandsB1F.asm` et `data/maps/headers/SeafoamIslandsB1F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 4, 2 | [SeafoamIslandsB2F](SeafoamIslandsB2F.md) | 1 |
| 2 | 7, 5 | [SeafoamIslands1F](SeafoamIslands1F.md) | 5 |
| 3 | 13, 7 | [SeafoamIslandsB2F](SeafoamIslandsB2F.md) | 3 |
| 4 | 19, 15 | [SeafoamIslandsB2F](SeafoamIslandsB2F.md) | 4 |
| 5 | 23, 15 | [SeafoamIslands1F](SeafoamIslands1F.md) | 7 |
| 6 | 25, 11 | [SeafoamIslandsB2F](SeafoamIslandsB2F.md) | 6 |
| 7 | 25, 3 | [SeafoamIslands1F](SeafoamIslands1F.md) | 6 |

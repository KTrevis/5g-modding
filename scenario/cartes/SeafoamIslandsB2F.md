# SeafoamIslandsB2F

[Îles Écume](../iles-ecume.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_BoulderText`](text_1.md#bouldertext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 18, 6 | `SEAFOAMISLANDSB2F_BOULDER1` · masqué au départ (`TOGGLE_SEAFOAM_ISLANDS_B2F_BOULDER_1`) | Fixe, rocher mobile | `TEXT_SEAFOAMISLANDSB2F_BOULDER1` | `BoulderText` |
| 23, 6 | `SEAFOAMISLANDSB2F_BOULDER2` · masqué au départ (`TOGGLE_SEAFOAM_ISLANDS_B2F_BOULDER_2`) | Fixe, rocher mobile | `TEXT_SEAFOAMISLANDSB2F_BOULDER2` | `BoulderText` |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 15, 15 | `HiddenItems` | `NUGGET` |

## Conditions et déroulement

### `scripts/SeafoamIslandsB2F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `SeafoamIslandsB2F_Script` | 2–19 | Tester `BIT_PUSHED_BOULDER` · Effacer `BIT_PUSHED_BOULDER` · Voir `Seafoam3HolesCoords` · Tester le rocher · Comparer `wCoordIndex` à `$1` → différent : `.boulder2FellDownHole` · Activer `EVENT_SEAFOAM3_BOULDER1_DOWN_HOLE` |
| `SeafoamIslandsB2F_Script` | 2–19 | Présence de `TOGGLE_SEAFOAM_ISLANDS_B2F_BOULDER_1` · Présence de `TOGGLE_SEAFOAM_ISLANDS_B3F_BOULDER_3` · Vers `.hideAndShowBoulderObjects` |
| `SeafoamIslandsB2F_Script.boulder2FellDownHole` | 21–25 | Activer `EVENT_SEAFOAM3_BOULDER2_DOWN_HOLE` · Présence de `TOGGLE_SEAFOAM_ISLANDS_B2F_BOULDER_2` · Présence de `TOGGLE_SEAFOAM_ISLANDS_B3F_BOULDER_4` |
| `SeafoamIslandsB2F_Script.noBoulderWasPushed` | 34–37 | Voir `Seafoam3HolesCoords` · Tester le passage |
| `Seafoam3HolesCoords` | 40–42 | Cases (19, 6), (22, 6) |

## Dialogues anglais

Aucun bloc de texte propre à cette carte. Consulter les interactions partagées et les renvois éventuels.

## Accès et passages

Sources · `data/maps/objects/SeafoamIslandsB2F.asm` et `data/maps/headers/SeafoamIslandsB2F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 5, 3 | [SeafoamIslandsB1F](SeafoamIslandsB1F.md) | 1 |
| 2 | 5, 13 | [SeafoamIslandsB3F](SeafoamIslandsB3F.md) | 1 |
| 3 | 13, 7 | [SeafoamIslandsB1F](SeafoamIslandsB1F.md) | 3 |
| 4 | 19, 15 | [SeafoamIslandsB1F](SeafoamIslandsB1F.md) | 4 |
| 5 | 25, 3 | [SeafoamIslandsB3F](SeafoamIslandsB3F.md) | 4 |
| 6 | 25, 11 | [SeafoamIslandsB1F](SeafoamIslandsB1F.md) | 6 |
| 7 | 25, 14 | [SeafoamIslandsB3F](SeafoamIslandsB3F.md) | 5 |

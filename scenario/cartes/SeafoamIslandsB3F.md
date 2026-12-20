# SeafoamIslandsB3F

[Îles Écume](../iles-ecume.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_BoulderText`](text_1.md#bouldertext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 5, 14 | `SEAFOAMISLANDSB3F_BOULDER1` | Fixe, rocher mobile | `TEXT_SEAFOAMISLANDSB3F_BOULDER1` | `BoulderText` |
| 3, 15 | `SEAFOAMISLANDSB3F_BOULDER2` · visible au départ (`TOGGLE_SEAFOAM_ISLANDS_B3F_BOULDER_1`) | Fixe, rocher mobile | `TEXT_SEAFOAMISLANDSB3F_BOULDER2` | `BoulderText` |
| 8, 14 | `SEAFOAMISLANDSB3F_BOULDER3` · visible au départ (`TOGGLE_SEAFOAM_ISLANDS_B3F_BOULDER_2`) | Fixe, rocher mobile | `TEXT_SEAFOAMISLANDSB3F_BOULDER3` | `BoulderText` |
| 9, 14 | `SEAFOAMISLANDSB3F_BOULDER4` | Fixe, rocher mobile | `TEXT_SEAFOAMISLANDSB3F_BOULDER4` | `BoulderText` |
| 18, 6 | `SEAFOAMISLANDSB3F_BOULDER5` · masqué au départ (`TOGGLE_SEAFOAM_ISLANDS_B3F_BOULDER_3`) | Fixe, sans direction imposée | `TEXT_SEAFOAMISLANDSB3F_BOULDER5` | `BoulderText` |
| 19, 6 | `SEAFOAMISLANDSB3F_BOULDER6` · masqué au départ (`TOGGLE_SEAFOAM_ISLANDS_B3F_BOULDER_4`) | Fixe, sans direction imposée | `TEXT_SEAFOAMISLANDSB3F_BOULDER6` | `BoulderText` |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 9, 16 | `HiddenItems` | `MAX_ELIXER` |

## Conditions et déroulement

### `scripts/SeafoamIslandsB3F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `SeafoamIslandsB3F_Script` | 2–19 | Tester `BIT_PUSHED_BOULDER` · Effacer `BIT_PUSHED_BOULDER` · Voir `Seafoam4HolesCoords` · Tester le rocher · Comparer `wCoordIndex` à `$1` → différent : `.boulder2FellDownHole` · Activer `EVENT_SEAFOAM4_BOULDER1_DOWN_HOLE` |
| `SeafoamIslandsB3F_Script` | 2–19 | Présence de `TOGGLE_SEAFOAM_ISLANDS_B3F_BOULDER_1` · Présence de `TOGGLE_SEAFOAM_ISLANDS_B4F_BOULDER_1` · Vers `.hideAndShowBoulderObjects` |
| `SeafoamIslandsB3F_Script.boulder2FellDownHole` | 21–25 | Activer `EVENT_SEAFOAM4_BOULDER2_DOWN_HOLE` · Présence de `TOGGLE_SEAFOAM_ISLANDS_B3F_BOULDER_2` · Présence de `TOGGLE_SEAFOAM_ISLANDS_B4F_BOULDER_2` |
| `SeafoamIslandsB3F_Script.hideAndShowBoulderObjects` | 27–33 | Vers `.runCurrentMapScript` |
| `SeafoamIslandsB3F_Script.noBoulderWasPushed` | 35–41 | Voir `Seafoam4HolesCoords` · Tester le passage · Tester `BIT_DUNGEON_WARP` → actif : retour |
| `Seafoam4HolesCoords` | 48–50 | Cases (3, 16), (6, 16) |
| `SeafoamIslandsB3FDefaultScript` | 61–79 | Tester `EVENT_SEAFOAM3_BOULDER1_DOWN_HOLE` et `EVENT_SEAFOAM3_BOULDER2_DOWN_HOLE` → les deux : retour · Comparer `wYCoord` à `8` → différent : retour · Comparer `wXCoord` à `15` → différent : retour · Marche imposée · Activer `BIT_FORCED_WARP` · Suite → `SeafoamIslandsB3FObjectMoving1Script` |
| `RLEList_ForcedSurfingStrongCurrentNearSteps` | 82–85 | Joueur ↓×3 →×5 ↓×6 |
| `SeafoamIslandsB3FObjectMoving1Script` | 88–93 | Suite → `SeafoamIslandsB3FDefaultScript` |
| `SeafoamIslandsB3FMoveObjectScript` | 96–105 | Tester `EVENT_SEAFOAM3_BOULDER1_DOWN_HOLE` et `EVENT_SEAFOAM3_BOULDER2_DOWN_HOLE` → les deux : retour · Comparer `wXCoord` à `18` → égal : `.playerFellThroughHoleLeft` · Suite → `SeafoamIslandsB3FDefaultScript` · Vers `.forceSurfMovement` |
| `SeafoamIslandsB3FMoveObjectScript.forceSurfMovement` | 109–119 | Activer `BIT_SCRIPTED_MOVEMENT_STATE` · Activer `BIT_FORCED_WARP` · Suite → `SeafoamIslandsB3FObjectMoving2Script` |
| `SeafoamIslandsB3FMoveObjectScript.RLEList_StrongCurrentNearRightBoulder` | 125–129 | Joueur ← ↓×4 →×2 ↓×6 |
| `SeafoamIslandsB3FMoveObjectScript.RLEList_StrongCurrentNearLeftBoulder` | 132–135 | Joueur ↓×4 →×2 ↓×6 |
| `SeafoamIslandsB3FObjectMoving2Script` | 138–143 | Suite → `SeafoamIslandsB3FDefaultScript` |

## Dialogues anglais

Aucun bloc de texte propre à cette carte. Consulter les interactions partagées et les renvois éventuels.

## Accès et passages

Sources · `data/maps/objects/SeafoamIslandsB3F.asm` et `data/maps/headers/SeafoamIslandsB3F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 5, 12 | [SeafoamIslandsB2F](SeafoamIslandsB2F.md) | 2 |
| 2 | 8, 6 | [SeafoamIslandsB4F](SeafoamIslandsB4F.md) | 3 |
| 3 | 25, 4 | [SeafoamIslandsB4F](SeafoamIslandsB4F.md) | 4 |
| 4 | 25, 3 | [SeafoamIslandsB2F](SeafoamIslandsB2F.md) | 5 |
| 5 | 25, 14 | [SeafoamIslandsB2F](SeafoamIslandsB2F.md) | 7 |
| 6 | 20, 17 | [SeafoamIslandsB4F](SeafoamIslandsB4F.md) | 1 |
| 7 | 21, 17 | [SeafoamIslandsB4F](SeafoamIslandsB4F.md) | 2 |

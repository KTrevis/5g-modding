# SeafoamIslandsB4F

[Îles Écume](../iles-ecume.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_BoulderText`](text_1.md#bouldertext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 9, 15 | Décor | — | `TEXT_SEAFOAMISLANDSB4F_BOULDERS_SIGN` | [`SeafoamIslandsB4FBouldersSignText`](SeafoamIslandsB4F.md#seafoamislandsb4fboulderssigntext) |
| 23, 1 | Décor | — | `TEXT_SEAFOAMISLANDSB4F_DANGER_SIGN` | [`SeafoamIslandsB4FDangerSignText`](SeafoamIslandsB4F.md#seafoamislandsb4fdangersigntext) |
| 4, 15 | `SEAFOAMISLANDSB4F_BOULDER1` · masqué au départ (`TOGGLE_SEAFOAM_ISLANDS_B4F_BOULDER_1`) | Fixe, sans direction imposée | `TEXT_SEAFOAMISLANDSB4F_BOULDER1` | `BoulderText` |
| 5, 15 | `SEAFOAMISLANDSB4F_BOULDER2` · masqué au départ (`TOGGLE_SEAFOAM_ISLANDS_B4F_BOULDER_2`) | Fixe, sans direction imposée | `TEXT_SEAFOAMISLANDSB4F_BOULDER2` | `BoulderText` |
| 6, 1 | `SEAFOAMISLANDSB4F_ARTICUNO` · visible au départ (`TOGGLE_ARTICUNO`) · `ARTICUNO` niv. 50 | Fixe, sud | `TEXT_SEAFOAMISLANDSB4F_ARTICUNO` | `SeafoamIslandsB4FArticunoText` |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `SEAFOAMISLANDSB4F_ARTICUNO` | 0 | `EVENT_BEAT_ARTICUNO` | [`SeafoamIslandsB4FArticunoBattleText`](SeafoamIslandsB4F.md#seafoamislandsb4farticunobattletext) | [`SeafoamIslandsB4FArticunoBattleText`](SeafoamIslandsB4F.md#seafoamislandsb4farticunobattletext) | [`SeafoamIslandsB4FArticunoBattleText`](SeafoamIslandsB4F.md#seafoamislandsb4farticunobattletext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 25, 17 | `HiddenItems` | `ULTRA_BALL` |

## Conditions et déroulement

### `scripts/SeafoamIslandsB4F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `SeafoamIslandsB4FObjectMoving3Script` | 23–29 | Comparer `wIsInBattle` à `LOST_BATTLE` → égal : `SeafoamIslandsB4FResetScript` · Suite → `SeafoamIslandsB4FDefaultScript` |
| `SeafoamIslandsB4FDefaultScript` | 32–43 | Tester `EVENT_SEAFOAM3_BOULDER1_DOWN_HOLE` et `EVENT_SEAFOAM3_BOULDER2_DOWN_HOLE` → les deux : retour · Voir `.Coords` · Tester la position → hors zone : retour · Comparer `wCoordIndex` à `$3` → supérieur ou égal : `.only1UpInputNeeded` · Direction `PAD_UP` · Vers `.forcePlayerUpFromSurfExit` |
| `SeafoamIslandsB4FDefaultScript.forcePlayerUpFromSurfExit` | 47–55 | Direction `PAD_UP` · Marche imposée · Effacer `BIT_FORCED_WARP` · Suite → `SeafoamIslandsB4FObjectMoving1Script` |
| `SeafoamIslandsB4FDefaultScript.Coords` | 58–62 | Cases (20, 17), (21, 17), (20, 16), (21, 16) |
| `SeafoamIslandsB4FObjectMoving1Script` | 65–72 | Suite → `SeafoamIslandsB4FDefaultScript` |
| `SeafoamIslandsB4FMoveObjectScript` | 75–86 | Tester `EVENT_SEAFOAM4_BOULDER1_DOWN_HOLE` et `EVENT_SEAFOAM4_BOULDER2_DOWN_HOLE` · Suite → `SeafoamIslandsB4FDefaultScript` · Voir `.Coords` · Tester la position · Suite → `SeafoamIslandsB4FDefaultScript` · Comparer `wCoordIndex` à `$1` → différent : `.nearRightBoulder` |
| `SeafoamIslandsB4FMoveObjectScript` | 75–86 | Vers `.forceSurfMovement` |
| `SeafoamIslandsB4FMoveObjectScript.forceSurfMovement` | 90–95 | Marche imposée · Suite → `SeafoamIslandsB4FObjectMoving2Script` |
| `SeafoamIslandsB4FMoveObjectScript.Coords` | 101–103 | Cases (4, 14), (5, 14) |
| `SeafoamIslandsB4FMoveObjectScript.RLEList_StrongCurrentNearRightBoulder` | 106–109 | Joueur ↑ →×2 ↑×3 |
| `SeafoamIslandsB4FMoveObjectScript.RLEList_StrongCurrentNearLeftBoulder` | 112–115 | Joueur ↑ →×3 ↑×3 |
| `SeafoamIslandsB4FObjectMoving2Script` | 118–127 | Comparer à `$1` → égal : appel `.doneForcedSurfMovement` · Suite → `SeafoamIslandsB4FDefaultScript` |
| `ArticunoTrainerHeader` | 148–149 | `EVENT_BEAT_ARTICUNO` · portée 0 · ouverture, fin, après combat → [`_SeafoamIslandsB4FArticunoBattleText`](SeafoamIslandsB4F.md#seafoamislandsb4farticunobattletext) / [`_SeafoamIslandsB4FArticunoBattleText`](SeafoamIslandsB4F.md#seafoamislandsb4farticunobattletext) / [`_SeafoamIslandsB4FArticunoBattleText`](SeafoamIslandsB4F.md#seafoamislandsb4farticunobattletext) |
| `SeafoamIslandsB4FArticunoText` | 152–157 | Suite → `SeafoamIslandsB4FObjectMoving3Script` |

## Dialogues anglais

### SeafoamIslandsB4FArticunoBattleText

`_SeafoamIslandsB4FArticunoBattleText` · [text/SeafoamIslandsB4F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SeafoamIslandsB4F.asm#L1) · `SeafoamIslandsB4FArticunoBattleText`

~~~text
Gyaoo!
~~~

### SeafoamIslandsB4FBouldersSignText

`_SeafoamIslandsB4FBouldersSignText` · [text/SeafoamIslandsB4F.asm:5](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SeafoamIslandsB4F.asm#L5) · `SeafoamIslandsB4FBouldersSignText`

~~~text
Boulders might
change the flow
of water!
~~~

### SeafoamIslandsB4FDangerSignText

`_SeafoamIslandsB4FDangerSignText` · [text/SeafoamIslandsB4F.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SeafoamIslandsB4F.asm#L11) · `SeafoamIslandsB4FDangerSignText`

~~~text
DANGER
Fast current!
~~~

## Accès et passages

Sources · `data/maps/objects/SeafoamIslandsB4F.asm` et `data/maps/headers/SeafoamIslandsB4F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 20, 17 | [SeafoamIslandsB3F](SeafoamIslandsB3F.md) | 6 |
| 2 | 21, 17 | [SeafoamIslandsB3F](SeafoamIslandsB3F.md) | 7 |
| 3 | 11, 7 | [SeafoamIslandsB3F](SeafoamIslandsB3F.md) | 2 |
| 4 | 25, 4 | [SeafoamIslandsB3F](SeafoamIslandsB3F.md) | 3 |

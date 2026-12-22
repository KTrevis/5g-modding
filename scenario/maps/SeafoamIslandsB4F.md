# SeafoamIslandsB4F

[Seafoam Islands](../seafoam-islands.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_BoulderText`](text_1.md#bouldertext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 9, 15 | Scenery | — | `TEXT_SEAFOAMISLANDSB4F_BOULDERS_SIGN` | [`SeafoamIslandsB4FBouldersSignText`](SeafoamIslandsB4F.md#seafoamislandsb4fboulderssigntext) |
| 23, 1 | Scenery | — | `TEXT_SEAFOAMISLANDSB4F_DANGER_SIGN` | [`SeafoamIslandsB4FDangerSignText`](SeafoamIslandsB4F.md#seafoamislandsb4fdangersigntext) |
| 4, 15 | `SEAFOAMISLANDSB4F_BOULDER1` · initially hidden (`TOGGLE_SEAFOAM_ISLANDS_B4F_BOULDER_1`) | Stationary, any direction | `TEXT_SEAFOAMISLANDSB4F_BOULDER1` | `BoulderText` |
| 5, 15 | `SEAFOAMISLANDSB4F_BOULDER2` · initially hidden (`TOGGLE_SEAFOAM_ISLANDS_B4F_BOULDER_2`) | Stationary, any direction | `TEXT_SEAFOAMISLANDSB4F_BOULDER2` | `BoulderText` |
| 6, 1 | `SEAFOAMISLANDSB4F_ARTICUNO` · initially visible (`TOGGLE_ARTICUNO`) · `ARTICUNO` niv. 50 | Stationary, facing south | `TEXT_SEAFOAMISLANDSB4F_ARTICUNO` | `SeafoamIslandsB4FArticunoText` |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `SEAFOAMISLANDSB4F_ARTICUNO` | 0 | `EVENT_BEAT_ARTICUNO` | [`SeafoamIslandsB4FArticunoBattleText`](SeafoamIslandsB4F.md#seafoamislandsb4farticunobattletext) | [`SeafoamIslandsB4FArticunoBattleText`](SeafoamIslandsB4F.md#seafoamislandsb4farticunobattletext) | [`SeafoamIslandsB4FArticunoBattleText`](SeafoamIslandsB4F.md#seafoamislandsb4farticunobattletext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 25, 17 | `HiddenItems` | `ULTRA_BALL` |

## Conditions and sequence

### `scripts/SeafoamIslandsB4F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `SeafoamIslandsB4FObjectMoving3Script` | 23–29 | Compare `wIsInBattle` to `LOST_BATTLE` → equal: `SeafoamIslandsB4FResetScript` · Next → `SeafoamIslandsB4FDefaultScript` |
| `SeafoamIslandsB4FDefaultScript` | 32–43 | Check `EVENT_SEAFOAM3_BOULDER1_DOWN_HOLE` and `EVENT_SEAFOAM3_BOULDER2_DOWN_HOLE` → both: back · See `.Coords` · Test Position → off zone: back · Compare `wCoordIndex` to `$3` → Not less than 50 % of the ex-works price `.only1UpInputNeeded` · Directorate `PAD_UP` · To `.forcePlayerUpFromSurfExit` |
| `SeafoamIslandsB4FDefaultScript.forcePlayerUpFromSurfExit` | 47–55 | Directorate `PAD_UP` · Impaired procedure · Clear `BIT_FORCED_WARP` · Next → `SeafoamIslandsB4FObjectMoving1Script` |
| `SeafoamIslandsB4FDefaultScript.Coords` | 58–62 | Boxes (20, 17), (21, 17), (20, 16), (21, 16) |
| `SeafoamIslandsB4FObjectMoving1Script` | 65–72 | Next → `SeafoamIslandsB4FDefaultScript` |
| `SeafoamIslandsB4FMoveObjectScript` | 75–86 | Check `EVENT_SEAFOAM4_BOULDER1_DOWN_HOLE` and `EVENT_SEAFOAM4_BOULDER2_DOWN_HOLE` · Next → `SeafoamIslandsB4FDefaultScript` · See `.Coords` · Test Position · Next → `SeafoamIslandsB4FDefaultScript` · Compare `wCoordIndex` to `$1` → different: `.nearRightBoulder` |
| `SeafoamIslandsB4FMoveObjectScript` | 75–86 | To `.forceSurfMovement` |
| `SeafoamIslandsB4FMoveObjectScript.forceSurfMovement` | 90–95 | Impaired procedure · Next → `SeafoamIslandsB4FObjectMoving2Script` |
| `SeafoamIslandsB4FMoveObjectScript.Coords` | 101–103 | Boxes (4, 14), (5, 14) |
| `SeafoamIslandsB4FMoveObjectScript.RLEList_StrongCurrentNearRightBoulder` | 106–109 | Player ↑ →×2 ↑×3 |
| `SeafoamIslandsB4FMoveObjectScript.RLEList_StrongCurrentNearLeftBoulder` | 112–115 | Player ↑ →×3 ↑×3 |
| `SeafoamIslandsB4FObjectMoving2Script` | 118–127 | Compare to `$1` → equal: appeal `.doneForcedSurfMovement` · Next → `SeafoamIslandsB4FDefaultScript` |
| `ArticunoTrainerHeader` | 148–149 | `EVENT_BEAT_ARTICUNO` · range 0 · opening, defeat, after battle → [`_SeafoamIslandsB4FArticunoBattleText`](SeafoamIslandsB4F.md#seafoamislandsb4farticunobattletext) / [`_SeafoamIslandsB4FArticunoBattleText`](SeafoamIslandsB4F.md#seafoamislandsb4farticunobattletext) / [`_SeafoamIslandsB4FArticunoBattleText`](SeafoamIslandsB4F.md#seafoamislandsb4farticunobattletext) |
| `SeafoamIslandsB4FArticunoText` | 152–157 | Next → `SeafoamIslandsB4FObjectMoving3Script` |

## English dialogue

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

## Exits and connections

Sources · `data/maps/objects/SeafoamIslandsB4F.asm` and `data/maps/headers/SeafoamIslandsB4F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 20, 17 | [SeafoamIslandsB3F](SeafoamIslandsB3F.md) | 6 |
| 2 | 21, 17 | [SeafoamIslandsB3F](SeafoamIslandsB3F.md) | 7 |
| 3 | 11, 7 | [SeafoamIslandsB3F](SeafoamIslandsB3F.md) | 2 |
| 4 | 25, 4 | [SeafoamIslandsB3F](SeafoamIslandsB3F.md) | 3 |

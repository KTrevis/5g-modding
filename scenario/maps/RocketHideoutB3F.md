# RocketHideoutB3F

[Celadon City](../celadon.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 10, 22 | `ROCKETHIDEOUTB3F_ROCKET1` | Stationary, facing east | `TEXT_ROCKETHIDEOUTB3F_ROCKET1` | `RocketHideoutB3FRocket1Text` |
| 26, 12 | `ROCKETHIDEOUTB3F_ROCKET2` | Stationary, facing north | `TEXT_ROCKETHIDEOUTB3F_ROCKET2` | `RocketHideoutB3FRocket2Text` |
| 26, 17 | `ROCKETHIDEOUTB3F_TM_DOUBLE_EDGE` · initially visible (`TOGGLE_ROCKET_HIDEOUT_B3F_ITEM_1`) · item `TM_DOUBLE_EDGE` | Stationary, any direction | `TEXT_ROCKETHIDEOUTB3F_TM_DOUBLE_EDGE` | `PickUpItemText` |
| 20, 14 | `ROCKETHIDEOUTB3F_RARE_CANDY` · initially visible (`TOGGLE_ROCKET_HIDEOUT_B3F_ITEM_2`) · item `RARE_CANDY` | Stationary, any direction | `TEXT_ROCKETHIDEOUTB3F_RARE_CANDY` | `PickUpItemText` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `ROCKETHIDEOUTB3F_ROCKET1` | `OPP_ROCKET` 14 | Rattata 20, Raticate 20, Drowzee 20 |
| `ROCKETHIDEOUTB3F_ROCKET2` | `OPP_ROCKET` 15 | Machop 21, Machop 21 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `ROCKETHIDEOUTB3F_ROCKET1` | 2 | `EVENT_BEAT_ROCKET_HIDEOUT_3_TRAINER_0` | [`RocketHideoutB3FRocket1BattleText`](RocketHideoutB3F.md#rockethideoutb3frocket1battletext) | [`RocketHideoutB3FRocket1EndBattleText`](RocketHideoutB3F.md#rockethideoutb3frocket1endbattletext) | [`RocketHideoutB3FRocket1AfterBattleText`](RocketHideoutB3F.md#rockethideoutb3frocket1afterbattletext) |
| `ROCKETHIDEOUTB3F_ROCKET2` | 4 | `EVENT_BEAT_ROCKET_HIDEOUT_3_TRAINER_1` | [`RocketHideoutB3FRocket2BattleText`](RocketHideoutB3F.md#rockethideout3battletext) | [`RocketHideoutB3FRocket2EndBattleText`](RocketHideoutB3F.md#rockethideout3endbattletext3) | [`RocketHideoutB3FRocket2AfterBattleText`](RocketHideoutB3F.md#rockethide3afterbattletext3) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 27, 17 | `HiddenItems` | `NUGGET` |

## Conditions and sequence

### `scripts/RocketHideoutB3F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `RocketHideoutB3FDefaultScript` | 18–35 | Read `wYCoord` · Read `wXCoord` · See `RocketHideout3ArrowTilePlayerMovement` · Compare to `$ff` → equal: `CheckFightingMapTrainers` · Set `BIT_SPINNING` · Impaired procedure |
| `RocketHideoutB3FDefaultScript` | 18–35 | Next → `RocketHideoutB3FPlayerSpinningScript` |
| `RocketHideout3ArrowTilePlayerMovement` | 38–54 | (10, 13) → `RocketHideout3ArrowMovement6` · (10, 19) → `RocketHideout3ArrowMovement1` · (11, 18) → `RocketHideout3ArrowMovement2` · (12, 11) → `RocketHideout3ArrowMovement3` · (12, 17) → `RocketHideout3ArrowMovement4` · (12, 20) → `RocketHideout3ArrowMovement5` |
| `RocketHideout3ArrowTilePlayerMovement` | 38–54 | (13, 16) → `RocketHideout3ArrowMovement6` · (14, 11) → `RocketHideout3ArrowMovement7` · (14, 15) → `RocketHideout3ArrowMovement6` · (14, 17) → `RocketHideout3ArrowMovement8` · (14, 19) → `RocketHideout3ArrowMovement9` · (15, 16) → `RocketHideout3ArrowMovement7` |
| `RocketHideout3ArrowTilePlayerMovement` | 38–54 | (15, 18) → `RocketHideout3ArrowMovement10` · (16, 13) → `RocketHideout3ArrowMovement11` · (17, 12) → `RocketHideout3ArrowMovement10` · (18, 16) → `RocketHideout3ArrowMovement12` |
| `RocketHideout3ArrowMovement1` | 59–62 | Player →×4 ↑×4 →×4 |
| `RocketHideout3ArrowMovement2` | 65–67 | Player →×4 ▼×4 |
| `RocketHideout3ArrowMovement3` | 70–71 | Player ←×2 |
| `RocketHideout3ArrowMovement4` | 74–77 | Player →×2 ↑×2 →×4 |
| `RocketHideout3ArrowMovement5` | 80–84 | Player ↑×3 →×2 ↑×2 →×4 |
| `RocketHideout3ArrowMovement6` | 87–88 | Player →×4 |
| `RocketHideout3ArrowMovement7` | 91–92 | Player →×2 |
| `RocketHideout3ArrowMovement8` | 95–97 | Player ↑×2 →×4 |
| `RocketHideout3ArrowMovement9` | 100–102 | Player ↑×4 →×4 |
| `RocketHideout3ArrowMovement10` | 105–106 | Player ▼×4 |
| `RocketHideout3ArrowMovement11` | 109–110 | Player ↑×2 |
| `RocketHideout3ArrowMovement12` | 113–114 | Player ↑ |
| `RocketHideoutB3FPlayerSpinningScript` | 117–126 | If not zero → `LoadSpinnerArrowTiles` · Clear `BIT_SPINNING` · Next → `RocketHideoutB3FDefaultScript` |
| `RocketHideout3TrainerHeader0` | 138 | `EVENT_BEAT_ROCKET_HIDEOUT_3_TRAINER_0` · range 2 · opening, defeat, after battle → [`_RocketHideoutB3FRocket1BattleText`](RocketHideoutB3F.md#rockethideoutb3frocket1battletext) / [`_RocketHideoutB3FRocket1EndBattleText`](RocketHideoutB3F.md#rockethideoutb3frocket1endbattletext) / [`_RocketHideoutB3FRocket1AfterBattleText`](RocketHideoutB3F.md#rockethideoutb3frocket1afterbattletext) |
| `RocketHideout3TrainerHeader1` | 140–141 | `EVENT_BEAT_ROCKET_HIDEOUT_3_TRAINER_1` · range 4 · opening, defeat, after battle → [`_RocketHideout3BattleText`](RocketHideoutB3F.md#rockethideout3battletext) / [`_RocketHideout3EndBattleText3`](RocketHideoutB3F.md#rockethideout3endbattletext3) / [`_RocketHide3AfterBattleText3`](RocketHideoutB3F.md#rockethide3afterbattletext3) |

## English dialogue

### RocketHideoutB3FRocket1BattleText

`_RocketHideoutB3FRocket1BattleText` · [text/RocketHideoutB3F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB3F.asm#L1) · `RocketHideoutB3FRocket1BattleText`

~~~text
Stop meddling in
TEAM ROCKET's
affairs!
~~~

### RocketHideoutB3FRocket1EndBattleText

`_RocketHideoutB3FRocket1EndBattleText` · [text/RocketHideoutB3F.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB3F.asm#L7) · `RocketHideoutB3FRocket1EndBattleText`

~~~text
Oof!
Taken down!
~~~

### RocketHideoutB3FRocket1AfterBattleText

`_RocketHideoutB3FRocket1AfterBattleText` · [text/RocketHideoutB3F.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB3F.asm#L12) · `RocketHideoutB3FRocket1AfterBattleText`

~~~text
SILPH SCOPE?
The machine the
BOSS stole. It's
here somewhere.
~~~

### RocketHideout3BattleText

`_RocketHideout3BattleText` · [text/RocketHideoutB3F.asm:19](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB3F.asm#L19) · `RocketHideoutB3FRocket2BattleText`

~~~text
We got word from
upstairs that you
were coming!
~~~

### RocketHideout3EndBattleText3

`_RocketHideout3EndBattleText3` · [text/RocketHideoutB3F.asm:25](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB3F.asm#L25) · `RocketHideoutB3FRocket2EndBattleText`

~~~text
What?
I lost? No!
~~~

### RocketHide3AfterBattleText3

`_RocketHide3AfterBattleText3` · [text/RocketHideoutB3F.asm:30](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB3F.asm#L30) · `RocketHideoutB3FRocket2AfterBattleText`

~~~text
Go ahead and go!
But, you need the
LIFT KEY to run
the elevator!
~~~

## Exits and connections

Sources · `data/maps/objects/RocketHideoutB3F.asm` and `data/maps/headers/RocketHideoutB3F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 25, 6 | [RocketHideoutB2F](RocketHideoutB2F.md) | 2 |
| 2 | 19, 18 | [RocketHideoutB4F](RocketHideoutB4F.md) | 1 |

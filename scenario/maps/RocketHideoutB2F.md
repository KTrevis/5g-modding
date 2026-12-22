# RocketHideoutB2F

[Celadon City](../celadon.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 20, 12 | `ROCKETHIDEOUTB2F_ROCKET` | Stationary, facing south | `TEXT_ROCKETHIDEOUTB2F_ROCKET` | `RocketHideoutB2FRocketText` |
| 1, 11 | `ROCKETHIDEOUTB2F_MOON_STONE` · initially visible (`TOGGLE_ROCKET_HIDEOUT_B2F_ITEM_1`) · item `MOON_STONE` | Stationary, any direction | `TEXT_ROCKETHIDEOUTB2F_MOON_STONE` | `PickUpItemText` |
| 16, 8 | `ROCKETHIDEOUTB2F_NUGGET` · initially visible (`TOGGLE_ROCKET_HIDEOUT_B2F_ITEM_2`) · item `NUGGET` | Stationary, any direction | `TEXT_ROCKETHIDEOUTB2F_NUGGET` | `PickUpItemText` |
| 6, 12 | `ROCKETHIDEOUTB2F_TM_HORN_DRILL` · initially visible (`TOGGLE_ROCKET_HIDEOUT_B2F_ITEM_3`) · item `TM_HORN_DRILL` | Stationary, any direction | `TEXT_ROCKETHIDEOUTB2F_TM_HORN_DRILL` | `PickUpItemText` |
| 3, 21 | `ROCKETHIDEOUTB2F_SUPER_POTION` · initially visible (`TOGGLE_ROCKET_HIDEOUT_B2F_ITEM_4`) · item `SUPER_POTION` | Stationary, any direction | `TEXT_ROCKETHIDEOUTB2F_SUPER_POTION` | `PickUpItemText` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `ROCKETHIDEOUTB2F_ROCKET` | `OPP_ROCKET` 13 | Zubat 17, Koffing 17, Grimer 17, Zubat 17, Raticate 17 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `ROCKETHIDEOUTB2F_ROCKET` | 4 | `EVENT_BEAT_ROCKET_HIDEOUT_2_TRAINER_0` | [`RocketHideoutB2FRocketBattleText`](RocketHideoutB2F.md#rockethideoutb2frocketbattletext) | [`RocketHideoutB2FRocketEndBattleText`](RocketHideoutB2F.md#rockethideoutb2frocketendbattletext) | [`RocketHideoutB2FRocketAfterBattleText`](RocketHideoutB2F.md#rockethideoutb2frocketafterbattletext) |

## Conditions and sequence

### `scripts/RocketHideoutB2F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `RocketHideoutB2FDefaultScript` | 18–35 | Read `wYCoord` · Read `wXCoord` · See `RocketHideout2ArrowTilePlayerMovement` · Compare to `$ff` → equal: `CheckFightingMapTrainers` · Set `BIT_SPINNING` · Impaired procedure |
| `RocketHideoutB2FDefaultScript` | 18–35 | Next → `RocketHideoutB2FPlayerSpinningScript` |
| `RocketHideout2ArrowTilePlayerMovement` | 38–81 | (4, 9) → `RocketHideout2ArrowMovement1` · (4, 11) → `RocketHideout2ArrowMovement2` · (4, 15) → `RocketHideout2ArrowMovement3` · (4, 16) → `RocketHideout2ArrowMovement4` · (4, 19) → `RocketHideout2ArrowMovement1` · (4, 22) → `RocketHideout2ArrowMovement5` |
| `RocketHideout2ArrowTilePlayerMovement` | 38–81 | (5, 14) → `RocketHideout2ArrowMovement6` · (6, 22) → `RocketHideout2ArrowMovement7` · (6, 24) → `RocketHideout2ArrowMovement8` · (8, 9) → `RocketHideout2ArrowMovement9` · (8, 12) → `RocketHideout2ArrowMovement10` · (8, 15) → `RocketHideout2ArrowMovement8` |
| `RocketHideout2ArrowTilePlayerMovement` | 38–81 | (8, 19) → `RocketHideout2ArrowMovement9` · (8, 23) → `RocketHideout2ArrowMovement11` · (9, 14) → `RocketHideout2ArrowMovement12` · (9, 22) → `RocketHideout2ArrowMovement12` · (10, 9) → `RocketHideout2ArrowMovement13` · (10, 10) → `RocketHideout2ArrowMovement14` |
| `RocketHideout2ArrowTilePlayerMovement` | 38–81 | (10, 15) → `RocketHideout2ArrowMovement15` · (10, 17) → `RocketHideout2ArrowMovement16` · (10, 19) → `RocketHideout2ArrowMovement17` · (10, 25) → `RocketHideout2ArrowMovement2` · (11, 14) → `RocketHideout2ArrowMovement18` · (11, 16) → `RocketHideout2ArrowMovement19` |
| `RocketHideout2ArrowTilePlayerMovement` | 38–81 | (11, 18) → `RocketHideout2ArrowMovement12` · (12, 9) → `RocketHideout2ArrowMovement20` · (12, 11) → `RocketHideout2ArrowMovement21` · (12, 13) → `RocketHideout2ArrowMovement22` · (12, 17) → `RocketHideout2ArrowMovement23` · (13, 10) → `RocketHideout2ArrowMovement24` |
| `RocketHideout2ArrowTilePlayerMovement` | 38–81 | (13, 12) → `RocketHideout2ArrowMovement25` · (13, 16) → `RocketHideout2ArrowMovement26` · (13, 18) → `RocketHideout2ArrowMovement27` · (13, 19) → `RocketHideout2ArrowMovement28` · (13, 22) → `RocketHideout2ArrowMovement29` · (13, 23) → `RocketHideout2ArrowMovement30` |
| `RocketHideout2ArrowTilePlayerMovement` | 38–81 | (14, 17) → `RocketHideout2ArrowMovement31` · (15, 16) → `RocketHideout2ArrowMovement12` · (16, 14) → `RocketHideout2ArrowMovement32` · (16, 16) → `RocketHideout2ArrowMovement33` · (16, 18) → `RocketHideout2ArrowMovement34` · (17, 10) → `RocketHideout2ArrowMovement35` |
| `RocketHideout2ArrowTilePlayerMovement` | 38–81 | (17, 11) → `RocketHideout2ArrowMovement36` |
| `RocketHideout2ArrowMovement1` | 86–87 | Player ←×2 |
| `RocketHideout2ArrowMovement2` | 90–91 | Player →×4 |
| `RocketHideout2ArrowMovement3` | 94–96 | Player →×4 ↑×4 |
| `RocketHideout2ArrowMovement4` | 99–102 | Player ↑ →×4 ↑×4 |
| `RocketHideout2ArrowMovement5` | 105–107 | Player ↑×3 ←×2 |
| `RocketHideout2ArrowMovement6` | 110–112 | Player →×4 ▼×2 |
| `RocketHideout2ArrowMovement7` | 115–116 | Player ↑×2 |
| `RocketHideout2ArrowMovement8` | 119–120 | Player ↑×4 |
| `RocketHideout2ArrowMovement9` | 123–124 | Player ←×6 |
| `RocketHideout2ArrowMovement10` | 127–128 | Player ↑ |
| `RocketHideout2ArrowMovement11` | 131–133 | Player ↑×4 ←×6 |
| `RocketHideout2ArrowMovement12` | 136–137 | Player ▼×2 |
| `RocketHideout2ArrowMovement13` | 140–141 | Player ←×8 |
| `RocketHideout2ArrowMovement14` | 144–146 | Player ↑ ←×8 |
| `RocketHideout2ArrowMovement15` | 149–151 | Player ↑×6 ←×8 |
| `RocketHideout2ArrowMovement16` | 154–156 | Player →×4 ↑×2 |
| `RocketHideout2ArrowMovement17` | 159–162 | Player ↑×2 →×4 ↑× 2 |
| `RocketHideout2ArrowMovement18` | 165–168 | Player ▼×2 →×4 ю×2 |
| `RocketHideout2ArrowMovement19` | 171–173 | Player →×4 ▼×2 |
| `RocketHideout2ArrowMovement20` | 176–177 | Player ←×10 |
| `RocketHideout2ArrowMovement21` | 180–182 | Player ↑×2 ←×10 |
| `RocketHideout2ArrowMovement22` | 185–187 | Player ↑×4 ←×10 |
| `RocketHideout2ArrowMovement23` | 190–192 | Player →×2 ↑×2 |
| `RocketHideout2ArrowMovement24` | 195–197 | Player ▼×2 → |
| `RocketHideout2ArrowMovement25` | 200–201 | Player → |
| `RocketHideout2ArrowMovement26` | 204–206 | Player →×2 ▼×2 |
| `RocketHideout2ArrowMovement27` | 209–211 | Player ←×2 ▼×2 |
| `RocketHideout2ArrowMovement28` | 214–218 | Player ←×3 ↑×2 →×4 ↑×1 |
| `RocketHideout2ArrowMovement29` | 221–223 | Player ←×4 ▼×2 |
| `RocketHideout2ArrowMovement30` | 226–229 | Player ←×5 ↑×4 ←×6 |
| `RocketHideout2ArrowMovement31` | 232–233 | Player ↑×2 |
| `RocketHideout2ArrowMovement32` | 236–237 | Player ↑ |
| `RocketHideout2ArrowMovement33` | 240–241 | Player ↑×3 |
| `RocketHideout2ArrowMovement34` | 244–245 | Player ↑×5 |
| `RocketHideout2ArrowMovement35` | 248–251 | Player ←×4 ▼×2 → |
| `RocketHideout2ArrowMovement36` | 254–257 | Player ←×5 ↑×2 ←×10 |
| `RocketHideoutB2FPlayerSpinningScript` | 260–271 | If not zero → `LoadSpinnerArrowTiles` · Clear `BIT_SPINNING` · Next → `RocketHideoutB2FDefaultScript` |
| `RocketHideout2TrainerHeader0` | 284–285 | `EVENT_BEAT_ROCKET_HIDEOUT_2_TRAINER_0` · range 4 · opening, defeat, after battle → [`_RocketHideoutB2FRocketBattleText`](RocketHideoutB2F.md#rockethideoutb2frocketbattletext) / [`_RocketHideoutB2FRocketEndBattleText`](RocketHideoutB2F.md#rockethideoutb2frocketendbattletext) / [`_RocketHideoutB2FRocketAfterBattleText`](RocketHideoutB2F.md#rockethideoutb2frocketafterbattletext) |

## English dialogue

### RocketHideoutB2FRocketBattleText

`_RocketHideoutB2FRocketBattleText` · [text/RocketHideoutB2F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB2F.asm#L1) · `RocketHideoutB2FRocketBattleText`

~~~text
BOSS said you can
see GHOSTs with
the SILPH SCOPE!
~~~

### RocketHideoutB2FRocketEndBattleText

`_RocketHideoutB2FRocketEndBattleText` · [text/RocketHideoutB2F.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB2F.asm#L7) · `RocketHideoutB2FRocketEndBattleText`

~~~text
I
surrender!
~~~

### RocketHideoutB2FRocketAfterBattleText

`_RocketHideoutB2FRocketAfterBattleText` · [text/RocketHideoutB2F.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB2F.asm#L12) · `RocketHideoutB2FRocketAfterBattleText`

~~~text
The TEAM ROCKET
HQ has 4 basement
floors. Can you
reach the BOSS?
~~~

## Exits and connections

Sources · `data/maps/objects/RocketHideoutB2F.asm` and `data/maps/headers/RocketHideoutB2F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 27, 8 | [RocketHideoutB1F](RocketHideoutB1F.md) | 1 |
| 2 | 21, 8 | [RocketHideoutB3F](RocketHideoutB3F.md) | 1 |
| 3 | 24, 19 | [RocketHideoutElevator](RocketHideoutElevator.md) | 1 |
| 4 | 21, 22 | [RocketHideoutB1F](RocketHideoutB1F.md) | 4 |
| 5 | 25, 19 | [RocketHideoutElevator](RocketHideoutElevator.md) | 2 |

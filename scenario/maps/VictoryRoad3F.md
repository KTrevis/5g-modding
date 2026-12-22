# VictoryRoad3F

[Back to Viridian City and Victory Road](../victory-road.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext) · [`_BoulderText`](text_1.md#bouldertext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 28, 5 | `VICTORYROAD3F_COOLTRAINER_M1` | Stationary, facing west | `TEXT_VICTORYROAD3F_COOLTRAINER_M1` | `VictoryRoad3FCooltrainerM1Text` |
| 7, 13 | `VICTORYROAD3F_COOLTRAINER_F1` | Stationary, facing east | `TEXT_VICTORYROAD3F_COOLTRAINER_F1` | `VictoryRoad3FCooltrainerF1Text` |
| 6, 14 | `VICTORYROAD3F_COOLTRAINER_M2` | Stationary, facing west | `TEXT_VICTORYROAD3F_COOLTRAINER_M2` | `VictoryRoad3FCooltrainerM2Text` |
| 13, 3 | `VICTORYROAD3F_COOLTRAINER_F2` | Stationary, facing east | `TEXT_VICTORYROAD3F_COOLTRAINER_F2` | `VictoryRoad3FCooltrainerF2Text` |
| 26, 5 | `VICTORYROAD3F_MAX_REVIVE` · initially visible (`TOGGLE_VICTORY_ROAD_3F_ITEM_1`) · item `MAX_REVIVE` | Stationary, any direction | `TEXT_VICTORYROAD3F_MAX_REVIVE` | `PickUpItemText` |
| 7, 7 | `VICTORYROAD3F_TM_EXPLOSION` · initially visible (`TOGGLE_VICTORY_ROAD_3F_ITEM_2`) · item `TM_EXPLOSION` | Stationary, any direction | `TEXT_VICTORYROAD3F_TM_EXPLOSION` | `PickUpItemText` |
| 22, 3 | `VICTORYROAD3F_BOULDER1` | Fixed, moving rock | `TEXT_VICTORYROAD3F_BOULDER1` | `BoulderText` |
| 13, 12 | `VICTORYROAD3F_BOULDER2` | Fixed, moving rock | `TEXT_VICTORYROAD3F_BOULDER2` | `BoulderText` |
| 24, 10 | `VICTORYROAD3F_BOULDER3` | Fixed, moving rock | `TEXT_VICTORYROAD3F_BOULDER3` | `BoulderText` |
| 22, 15 | `VICTORYROAD3F_BOULDER4` · initially visible (`TOGGLE_VICTORY_ROAD_3F_BOULDER`) | Fixed, moving rock | `TEXT_VICTORYROAD3F_BOULDER4` | `BoulderText` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `VICTORYROAD3F_COOLTRAINER_M1` | `OPP_COOLTRAINER_M` 2 | Exeggutor 43, Cloyster 43, Arcanine 43 |
| `VICTORYROAD3F_COOLTRAINER_F1` | `OPP_COOLTRAINER_F` 2 | Bellsprout 43, Weepinbell 43, Victreebel 43 |
| `VICTORYROAD3F_COOLTRAINER_M2` | `OPP_COOLTRAINER_M` 3 | Kingler 43, Tentacruel 43, Blastoise 43 |
| `VICTORYROAD3F_COOLTRAINER_F2` | `OPP_COOLTRAINER_F` 3 | Parasect 43, Dewgong 43, Chansey 43 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `VICTORYROAD3F_COOLTRAINER_M1` | 1 | `EVENT_BEAT_VICTORY_ROAD_3_TRAINER_0` | [`VictoryRoad3FCooltrainerM1BattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerm1battletext) | [`VictoryRoad3FCooltrainerM1EndBattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerm1endbattletext) | [`VictoryRoad3FCooltrainerM1AfterBattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerm1afterbattletext) |
| `VICTORYROAD3F_COOLTRAINER_F1` | 4 | `EVENT_BEAT_VICTORY_ROAD_3_TRAINER_1` | [`VictoryRoad3FCooltrainerF1BattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerf1battletext) | [`VictoryRoad3FCooltrainerF1EndBattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerf1endbattletext) | [`VictoryRoad3FCooltrainerF1AfterBattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerf1afterbattletext) |
| `VICTORYROAD3F_COOLTRAINER_M2` | 4 | `EVENT_BEAT_VICTORY_ROAD_3_TRAINER_2` | [`VictoryRoad3FCooltrainerM2BattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerm2battletext) | [`VictoryRoad3FCooltrainerM2EndBattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerm2endbattletext) | [`VictoryRoad3FCooltrainerM2AfterBattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerm2afterbattletext) |
| `VICTORYROAD3F_COOLTRAINER_F2` | 4 | `EVENT_BEAT_VICTORY_ROAD_3_TRAINER_3` | [`VictoryRoad3FCooltrainerF2BattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerf2battletext) | [`VictoryRoad3FCooltrainerF2EndBattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerf2endbattletext) | [`VictoryRoad3FCooltrainerF2AfterBattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerf2afterbattletext) |

## Conditions and sequence

### `scripts/VictoryRoad3F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `VictoryRoad3F_Script` | 2–9 | To `VictoryRoad3FCheckBoulderEventScript` |
| `VictoryRoad3FCheckBoulderEventScript` | 12–21 | Check `EVENT_VICTORY_ROAD_3_BOULDER_ON_SWITCH1` → inactive at departure: return · Edit decor |
| `VictoryRoad3FDefaultScript` | 30–43 | Check `BIT_PUSHED_BOULDER` · Clear `BIT_PUSHED_BOULDER` · See `.SwitchOrHoleCoords` · Test the rock · Compare `wCoordIndex` to `$1` → different: `.handle_hole` · Set `EVENT_VICTORY_ROAD_3_BOULDER_ON_SWITCH1` |
| `VictoryRoad3FDefaultScript.handle_hole` | 45–52 | Check, then set `EVENT_VICTORY_ROAD_3_BOULDER_ON_SWITCH2` → initially set: `.check_switch_hole` · Hide `TOGGLE_VICTORY_ROAD_3F_BOULDER` · Show `TOGGLE_VICTORY_ROAD_2F_BOULDER` |
| `VictoryRoad3FDefaultScript.SwitchOrHoleCoords` | 55–57 | Boxes (3, 5), (23, 15) |
| `VictoryRoad3FDefaultScript.check_switch_hole` | 60–71 | See `.SwitchOrHoleCoords` · Test the passage · Compare `wCoordIndex` to `$1` → different: `.hole` · Clear `BIT_ON_DUNGEON_WARP` · Clear `BIT_DUNGEON_WARP` |
| `VictoryRoad3FDefaultScript.hole` | 73–76 | Check `BIT_ON_DUNGEON_WARP` → Inactive: `CheckFightingMapTrainers` |
| `VictoryRoad3TrainerHeader0` | 94 | `EVENT_BEAT_VICTORY_ROAD_3_TRAINER_0` · range 1 · opening, defeat, after battle → [`_VictoryRoad3FCooltrainerM1BattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerm1battletext) / [`_VictoryRoad3FCooltrainerM1EndBattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerm1endbattletext) / [`_VictoryRoad3FCooltrainerM1AfterBattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerm1afterbattletext) |
| `VictoryRoad3TrainerHeader1` | 96 | `EVENT_BEAT_VICTORY_ROAD_3_TRAINER_1` · range 4 · opening, defeat, after battle → [`_VictoryRoad3FCooltrainerF1BattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerf1battletext) / [`_VictoryRoad3FCooltrainerF1EndBattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerf1endbattletext) / [`_VictoryRoad3FCooltrainerF1AfterBattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerf1afterbattletext) |
| `VictoryRoad3TrainerHeader2` | 98 | `EVENT_BEAT_VICTORY_ROAD_3_TRAINER_2` · range 4 · opening, defeat, after battle → [`_VictoryRoad3FCooltrainerM2BattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerm2battletext) / [`_VictoryRoad3FCooltrainerM2EndBattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerm2endbattletext) / [`_VictoryRoad3FCooltrainerM2AfterBattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerm2afterbattletext) |
| `VictoryRoad3TrainerHeader3` | 100–101 | `EVENT_BEAT_VICTORY_ROAD_3_TRAINER_3` · range 4 · opening, defeat, after battle → [`_VictoryRoad3FCooltrainerF2BattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerf2battletext) / [`_VictoryRoad3FCooltrainerF2EndBattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerf2endbattletext) / [`_VictoryRoad3FCooltrainerF2AfterBattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerf2afterbattletext) |

## English dialogue

### VictoryRoad3FCooltrainerM1BattleText

`_VictoryRoad3FCooltrainerM1BattleText` · [text/VictoryRoad3F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad3F.asm#L1) · `VictoryRoad3FCooltrainerM1BattleText`

~~~text
I heard rumors of
a child prodigy!
~~~

### VictoryRoad3FCooltrainerM1EndBattleText

`_VictoryRoad3FCooltrainerM1EndBattleText` · [text/VictoryRoad3F.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad3F.asm#L6) · `VictoryRoad3FCooltrainerM1EndBattleText`

~~~text
The
rumors were true!
~~~

### VictoryRoad3FCooltrainerM1AfterBattleText

`_VictoryRoad3FCooltrainerM1AfterBattleText` · [text/VictoryRoad3F.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad3F.asm#L11) · `VictoryRoad3FCooltrainerM1AfterBattleText`

~~~text
You beat GIOVANNI
of TEAM ROCKET?
~~~

### VictoryRoad3FCooltrainerF1BattleText

`_VictoryRoad3FCooltrainerF1BattleText` · [text/VictoryRoad3F.asm:16](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad3F.asm#L16) · `VictoryRoad3FCooltrainerF1BattleText`

~~~text
I'll show you just
how good you are!
~~~

### VictoryRoad3FCooltrainerF1EndBattleText

`_VictoryRoad3FCooltrainerF1EndBattleText` · [text/VictoryRoad3F.asm:21](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad3F.asm#L21) · `VictoryRoad3FCooltrainerF1EndBattleText`

~~~text
I'm
furious!
~~~

### VictoryRoad3FCooltrainerF1AfterBattleText

`_VictoryRoad3FCooltrainerF1AfterBattleText` · [text/VictoryRoad3F.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad3F.asm#L26) · `VictoryRoad3FCooltrainerF1AfterBattleText`

~~~text
You showed me just
how good I was!
~~~

### VictoryRoad3FCooltrainerM2BattleText

`_VictoryRoad3FCooltrainerM2BattleText` · [text/VictoryRoad3F.asm:31](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad3F.asm#L31) · `VictoryRoad3FCooltrainerM2BattleText`

~~~text
Only the chosen
can pass here!
~~~

### VictoryRoad3FCooltrainerM2EndBattleText

`_VictoryRoad3FCooltrainerM2EndBattleText` · [text/VictoryRoad3F.asm:36](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad3F.asm#L36) · `VictoryRoad3FCooltrainerM2EndBattleText`

~~~text
I
don't believe it!
~~~

### VictoryRoad3FCooltrainerM2AfterBattleText

`_VictoryRoad3FCooltrainerM2AfterBattleText` · [text/VictoryRoad3F.asm:41](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad3F.asm#L41) · `VictoryRoad3FCooltrainerM2AfterBattleText`

~~~text
All trainers here
are headed to the
POKéMON LEAGUE!
Be careful!
~~~

### VictoryRoad3FCooltrainerF2BattleText

`_VictoryRoad3FCooltrainerF2BattleText` · [text/VictoryRoad3F.asm:48](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad3F.asm#L48) · `VictoryRoad3FCooltrainerF2BattleText`

~~~text
Trainers live to
seek stronger
opponents!
~~~

### VictoryRoad3FCooltrainerF2EndBattleText

`_VictoryRoad3FCooltrainerF2EndBattleText` · [text/VictoryRoad3F.asm:54](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad3F.asm#L54) · `VictoryRoad3FCooltrainerF2EndBattleText`

~~~text
Oh!
So strong!
~~~

### VictoryRoad3FCooltrainerF2AfterBattleText

`_VictoryRoad3FCooltrainerF2AfterBattleText` · [text/VictoryRoad3F.asm:59](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad3F.asm#L59) · `VictoryRoad3FCooltrainerF2AfterBattleText`

~~~text
By fighting tough
battles, you get
stronger!
~~~

## Exits and connections

Sources · `data/maps/objects/VictoryRoad3F.asm` and `data/maps/headers/VictoryRoad3F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 23, 7 | [VictoryRoad2F](VictoryRoad2F.md) | 4 |
| 2 | 26, 8 | [VictoryRoad2F](VictoryRoad2F.md) | 6 |
| 3 | 27, 15 | [VictoryRoad2F](VictoryRoad2F.md) | 5 |
| 4 | 2, 0 | [VictoryRoad2F](VictoryRoad2F.md) | 7 |

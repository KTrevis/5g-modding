# VictoryRoad2F

[Back to Viridian City and Victory Road](../victory-road.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext) · [`_BoulderText`](text_1.md#bouldertext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 12, 9 | `VICTORYROAD2F_HIKER` | Stationary, facing west | `TEXT_VICTORYROAD2F_HIKER` | `VictoryRoad2FHikerText` |
| 21, 13 | `VICTORYROAD2F_SUPER_NERD1` | Stationary, facing west | `TEXT_VICTORYROAD2F_SUPER_NERD1` | `VictoryRoad2FSuperNerd1Text` |
| 19, 8 | `VICTORYROAD2F_COOLTRAINER_M` | Stationary, facing south | `TEXT_VICTORYROAD2F_COOLTRAINER_M` | `VictoryRoad2FCooltrainerMText` |
| 4, 2 | `VICTORYROAD2F_SUPER_NERD2` | Stationary, facing south | `TEXT_VICTORYROAD2F_SUPER_NERD2` | `VictoryRoad2FSuperNerd2Text` |
| 26, 3 | `VICTORYROAD2F_SUPER_NERD3` | Stationary, facing west | `TEXT_VICTORYROAD2F_SUPER_NERD3` | `VictoryRoad2FSuperNerd3Text` |
| 11, 5 | `VICTORYROAD2F_MOLTRES` · initially visible (`TOGGLE_MOLTRES`) · `MOLTRES` niv. 50 | Stationary, facing north | `TEXT_VICTORYROAD2F_MOLTRES` | `VictoryRoad2FMoltresText` |
| 27, 5 | `VICTORYROAD2F_TM_SUBMISSION` · initially visible (`TOGGLE_VICTORY_ROAD_2F_ITEM_1`) · item `TM_SUBMISSION` | Stationary, any direction | `TEXT_VICTORYROAD2F_TM_SUBMISSION` | `PickUpItemText` |
| 18, 9 | `VICTORYROAD2F_FULL_HEAL` · initially visible (`TOGGLE_VICTORY_ROAD_2F_ITEM_2`) · item `FULL_HEAL` | Stationary, any direction | `TEXT_VICTORYROAD2F_FULL_HEAL` | `PickUpItemText` |
| 9, 11 | `VICTORYROAD2F_TM_MEGA_KICK` · initially visible (`TOGGLE_VICTORY_ROAD_2F_ITEM_3`) · item `TM_MEGA_KICK` | Stationary, any direction | `TEXT_VICTORYROAD2F_TM_MEGA_KICK` | `PickUpItemText` |
| 11, 0 | `VICTORYROAD2F_GUARD_SPEC` · initially visible (`TOGGLE_VICTORY_ROAD_2F_ITEM_4`) · item `GUARD_SPEC` | Stationary, any direction | `TEXT_VICTORYROAD2F_GUARD_SPEC` | `PickUpItemText` |
| 4, 14 | `VICTORYROAD2F_BOULDER1` | Fixed, moving rock | `TEXT_VICTORYROAD2F_BOULDER1` | `BoulderText` |
| 5, 5 | `VICTORYROAD2F_BOULDER2` | Fixed, moving rock | `TEXT_VICTORYROAD2F_BOULDER2` | `BoulderText` |
| 23, 16 | `VICTORYROAD2F_BOULDER3` · initially visible (`TOGGLE_VICTORY_ROAD_2F_BOULDER`) | Fixed, moving rock | `TEXT_VICTORYROAD2F_BOULDER3` | `BoulderText` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `VICTORYROAD2F_HIKER` | `OPP_BLACKBELT` 9 | Machoke 43, Machop 43, Machoke 43 |
| `VICTORYROAD2F_SUPER_NERD1` | `OPP_JUGGLER` 2 | Drowzee 41, Hypno 41, Kadabra 41, Kadabra 41 |
| `VICTORYROAD2F_COOLTRAINER_M` | `OPP_TAMER` 5 | Persian 44, Golduck 44 |
| `VICTORYROAD2F_SUPER_NERD2` | `OPP_POKEMANIAC` 6 | Charmeleon 40, Lapras 40, Lickitung 40 |
| `VICTORYROAD2F_SUPER_NERD3` | `OPP_JUGGLER` 5 | Mr Mime 48 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `VICTORYROAD2F_HIKER` | 4 | `EVENT_BEAT_VICTORY_ROAD_2_TRAINER_0` | [`VictoryRoad2FHikerBattleText`](VictoryRoad2F.md#victoryroad2fhikerbattletext) | [`VictoryRoad2FHikerEndBattleText`](VictoryRoad2F.md#victoryroad2fhikerendbattletext) | [`VictoryRoad2FHikerAfterBattleText`](VictoryRoad2F.md#victoryroad2fhikerafterbattletext) |
| `VICTORYROAD2F_SUPER_NERD1` | 3 | `EVENT_BEAT_VICTORY_ROAD_2_TRAINER_1` | [`VictoryRoad2FSuperNerd1BattleText`](VictoryRoad2F.md#victoryroad2fsupernerd1battletext) | [`VictoryRoad2FSuperNerd1EndBattleText`](VictoryRoad2F.md#victoryroad2fsupernerd1endbattletext) | [`VictoryRoad2FSuperNerd1AfterBattleText`](VictoryRoad2F.md#victoryroad2fsupernerd1afterbattletext) |
| `VICTORYROAD2F_COOLTRAINER_M` | 3 | `EVENT_BEAT_VICTORY_ROAD_2_TRAINER_2` | [`VictoryRoad2FCooltrainerMBattleText`](VictoryRoad2F.md#victoryroad2fcooltrainermbattletext) | [`VictoryRoad2FCooltrainerMEndBattleText`](VictoryRoad2F.md#victoryroad2fcooltrainermendbattletext) | [`VictoryRoad2FCooltrainerMAfterBattleText`](VictoryRoad2F.md#victoryroad2fcooltrainermafterbattletext) |
| `VICTORYROAD2F_SUPER_NERD2` | 1 | `EVENT_BEAT_VICTORY_ROAD_2_TRAINER_3` | [`VictoryRoad2FSuperNerd2BattleText`](VictoryRoad2F.md#victoryroad2fsupernerd2battletext) | [`VictoryRoad2FSuperNerd2EndBattleText`](VictoryRoad2F.md#victoryroad2fsupernerd2endbattletext) | [`VictoryRoad2FSuperNerd2AfterBattleText`](VictoryRoad2F.md#victoryroad2fsupernerd2afterbattletext) |
| `VICTORYROAD2F_SUPER_NERD3` | 3 | `EVENT_BEAT_VICTORY_ROAD_2_TRAINER_4` | [`VictoryRoad2FSuperNerd3BattleText`](VictoryRoad2F.md#victoryroad2fsupernerd3battletext) | [`VictoryRoad2FSuperNerd3EndBattleText`](VictoryRoad2F.md#victoryroad2fsupernerd3endbattletext) | [`VictoryRoad2FSuperNerd3AfterBattleText`](VictoryRoad2F.md#victoryroad2fsupernerd3afterbattletext) |
| `VICTORYROAD2F_MOLTRES` | 0 | `EVENT_BEAT_MOLTRES` | [`VictoryRoad2FMoltresBattleText`](VictoryRoad2F.md#victoryroad2fmoltresbattletext) | [`VictoryRoad2FMoltresBattleText`](VictoryRoad2F.md#victoryroad2fmoltresbattletext) | [`VictoryRoad2FMoltresBattleText`](VictoryRoad2F.md#victoryroad2fmoltresbattletext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 5, 2 | `HiddenItems` | `ULTRA_BALL` |
| 26, 7 | `HiddenItems` | `FULL_RESTORE` |

## Conditions and sequence

### `scripts/VictoryRoad2F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `VictoryRoad2FResetBoulderEventScript` | 19 | Clear `EVENT_VICTORY_ROAD_1_BOULDER_ON_SWITCH` |
| `VictoryRoad2FCheckBoulderEventScript` | 22–28 | Check `EVENT_VICTORY_ROAD_2_BOULDER_ON_SWITCH1` → initially clear: `.not_on_switch` · To `VictoryRoad2FReplaceTileBlockScript` |
| `VictoryRoad2FCheckBoulderEventScript.not_on_switch` | 30–33 | Check `EVENT_VICTORY_ROAD_2_BOULDER_ON_SWITCH2` → inactive at departure: return |
| `VictoryRoad2FReplaceTileBlockScript` | 35–37 | Edit decor |
| `VictoryRoad2FDefaultScript` | 46–56 | See `.SwitchCoords` · Test the rock · Compare `wCoordIndex` to `$2` → equal: `.second_switch` · Check `EVENT_VICTORY_ROAD_2_BOULDER_ON_SWITCH1` · Set `EVENT_VICTORY_ROAD_2_BOULDER_ON_SWITCH1` · To `.set_script_flag` |
| `VictoryRoad2FDefaultScript.second_switch` | 58–60 | Check `EVENT_VICTORY_ROAD_2_BOULDER_ON_SWITCH2` · Set `EVENT_VICTORY_ROAD_2_BOULDER_ON_SWITCH2` |
| `VictoryRoad2FDefaultScript.SwitchCoords` | 67–69 | Boxes (1, 16), (9, 16) |
| `VictoryRoad2TrainerHeader0` | 90 | `EVENT_BEAT_VICTORY_ROAD_2_TRAINER_0` · range 4 · opening, defeat, after battle → [`_VictoryRoad2FHikerBattleText`](VictoryRoad2F.md#victoryroad2fhikerbattletext) / [`_VictoryRoad2FHikerEndBattleText`](VictoryRoad2F.md#victoryroad2fhikerendbattletext) / [`_VictoryRoad2FHikerAfterBattleText`](VictoryRoad2F.md#victoryroad2fhikerafterbattletext) |
| `VictoryRoad2TrainerHeader1` | 92 | `EVENT_BEAT_VICTORY_ROAD_2_TRAINER_1` · range 3 · opening, defeat, after battle → [`_VictoryRoad2FSuperNerd1BattleText`](VictoryRoad2F.md#victoryroad2fsupernerd1battletext) / [`_VictoryRoad2FSuperNerd1EndBattleText`](VictoryRoad2F.md#victoryroad2fsupernerd1endbattletext) / [`_VictoryRoad2FSuperNerd1AfterBattleText`](VictoryRoad2F.md#victoryroad2fsupernerd1afterbattletext) |
| `VictoryRoad2TrainerHeader2` | 94 | `EVENT_BEAT_VICTORY_ROAD_2_TRAINER_2` · range 3 · opening, defeat, after battle → [`_VictoryRoad2FCooltrainerMBattleText`](VictoryRoad2F.md#victoryroad2fcooltrainermbattletext) / [`_VictoryRoad2FCooltrainerMEndBattleText`](VictoryRoad2F.md#victoryroad2fcooltrainermendbattletext) / [`_VictoryRoad2FCooltrainerMAfterBattleText`](VictoryRoad2F.md#victoryroad2fcooltrainermafterbattletext) |
| `VictoryRoad2TrainerHeader3` | 96 | `EVENT_BEAT_VICTORY_ROAD_2_TRAINER_3` · range 1 · opening, defeat, after battle → [`_VictoryRoad2FSuperNerd2BattleText`](VictoryRoad2F.md#victoryroad2fsupernerd2battletext) / [`_VictoryRoad2FSuperNerd2EndBattleText`](VictoryRoad2F.md#victoryroad2fsupernerd2endbattletext) / [`_VictoryRoad2FSuperNerd2AfterBattleText`](VictoryRoad2F.md#victoryroad2fsupernerd2afterbattletext) |
| `VictoryRoad2TrainerHeader4` | 98 | `EVENT_BEAT_VICTORY_ROAD_2_TRAINER_4` · range 3 · opening, defeat, after battle → [`_VictoryRoad2FSuperNerd3BattleText`](VictoryRoad2F.md#victoryroad2fsupernerd3battletext) / [`_VictoryRoad2FSuperNerd3EndBattleText`](VictoryRoad2F.md#victoryroad2fsupernerd3endbattletext) / [`_VictoryRoad2FSuperNerd3AfterBattleText`](VictoryRoad2F.md#victoryroad2fsupernerd3afterbattletext) |
| `MoltresTrainerHeader` | 100–101 | `EVENT_BEAT_MOLTRES` · range 0 · opening, defeat, after battle → [`_VictoryRoad2FMoltresBattleText`](VictoryRoad2F.md#victoryroad2fmoltresbattletext) / [`_VictoryRoad2FMoltresBattleText`](VictoryRoad2F.md#victoryroad2fmoltresbattletext) / [`_VictoryRoad2FMoltresBattleText`](VictoryRoad2F.md#victoryroad2fmoltresbattletext) |

## English dialogue

### VictoryRoad2FMoltresBattleText

`_VictoryRoad2FMoltresBattleText` · [text/VictoryRoad2F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad2F.asm#L1) · `VictoryRoad2FMoltresBattleText`

~~~text
Gyaoo!
~~~

### VictoryRoad2FHikerBattleText

`_VictoryRoad2FHikerBattleText` · [text/VictoryRoad2F.asm:5](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad2F.asm#L5) · `VictoryRoad2FHikerBattleText`

~~~text
VICTORY ROAD is
the final test
for trainers!
~~~

### VictoryRoad2FHikerEndBattleText

`_VictoryRoad2FHikerEndBattleText` · [text/VictoryRoad2F.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad2F.asm#L11) · `VictoryRoad2FHikerEndBattleText`

~~~text
Aiyah!
~~~

### VictoryRoad2FHikerAfterBattleText

`_VictoryRoad2FHikerAfterBattleText` · [text/VictoryRoad2F.asm:15](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad2F.asm#L15) · `VictoryRoad2FHikerAfterBattleText`

~~~text
If you get stuck,
try moving some
boulders around!
~~~

### VictoryRoad2FSuperNerd1BattleText

`_VictoryRoad2FSuperNerd1BattleText` · [text/VictoryRoad2F.asm:21](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad2F.asm#L21) · `VictoryRoad2FSuperNerd1BattleText`

~~~text
Ah, so you wish
to challenge the
ELITE FOUR?
~~~

### VictoryRoad2FSuperNerd1EndBattleText

`_VictoryRoad2FSuperNerd1EndBattleText` · [text/VictoryRoad2F.asm:27](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad2F.asm#L27) · `VictoryRoad2FSuperNerd1EndBattleText`

~~~text
You
got me!
~~~

### VictoryRoad2FSuperNerd1AfterBattleText

`_VictoryRoad2FSuperNerd1AfterBattleText` · [text/VictoryRoad2F.asm:32](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad2F.asm#L32) · `VictoryRoad2FSuperNerd1AfterBattleText`

~~~text
<RIVAL> also came
through here!
~~~

### VictoryRoad2FCooltrainerMBattleText

`_VictoryRoad2FCooltrainerMBattleText` · [text/VictoryRoad2F.asm:37](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad2F.asm#L37) · `VictoryRoad2FCooltrainerMBattleText`

~~~text
Come on!
I'll whip you!
~~~

### VictoryRoad2FCooltrainerMEndBattleText

`_VictoryRoad2FCooltrainerMEndBattleText` · [text/VictoryRoad2F.asm:42](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad2F.asm#L42) · `VictoryRoad2FCooltrainerMEndBattleText`

~~~text
I got
whipped!
~~~

### VictoryRoad2FCooltrainerMAfterBattleText

`_VictoryRoad2FCooltrainerMAfterBattleText` · [text/VictoryRoad2F.asm:47](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad2F.asm#L47) · `VictoryRoad2FCooltrainerMAfterBattleText`

~~~text
You earned the
right to be on
VICTORY ROAD!
~~~

### VictoryRoad2FSuperNerd2BattleText

`_VictoryRoad2FSuperNerd2BattleText` · [text/VictoryRoad2F.asm:53](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad2F.asm#L53) · `VictoryRoad2FSuperNerd2BattleText`

~~~text
If you can get
through here, you
can go meet the
ELITE FOUR!
~~~

### VictoryRoad2FSuperNerd2EndBattleText

`_VictoryRoad2FSuperNerd2EndBattleText` · [text/VictoryRoad2F.asm:60](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad2F.asm#L60) · `VictoryRoad2FSuperNerd2EndBattleText`

~~~text
No!
Unbelievable!
~~~

### VictoryRoad2FSuperNerd2AfterBattleText

`_VictoryRoad2FSuperNerd2AfterBattleText` · [text/VictoryRoad2F.asm:65](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad2F.asm#L65) · `VictoryRoad2FSuperNerd2AfterBattleText`

~~~text
I can beat you
when it comes to
knowledge about
POKéMON!
~~~

### VictoryRoad2FSuperNerd3BattleText

`_VictoryRoad2FSuperNerd3BattleText` · [text/VictoryRoad2F.asm:72](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad2F.asm#L72) · `VictoryRoad2FSuperNerd3BattleText`

~~~text
Is VICTORY ROAD
too tough?
~~~

### VictoryRoad2FSuperNerd3EndBattleText

`_VictoryRoad2FSuperNerd3EndBattleText` · [text/VictoryRoad2F.asm:77](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad2F.asm#L77) · `VictoryRoad2FSuperNerd3EndBattleText`

~~~text
Well
done!
~~~

### VictoryRoad2FSuperNerd3AfterBattleText

`_VictoryRoad2FSuperNerd3AfterBattleText` · [text/VictoryRoad2F.asm:82](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad2F.asm#L82) · `VictoryRoad2FSuperNerd3AfterBattleText`

~~~text
Many trainers give
up the challenge
here.
~~~

## Exits and connections

Sources · `data/maps/objects/VictoryRoad2F.asm` and `data/maps/headers/VictoryRoad2F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 0, 8 | [VictoryRoad1F](VictoryRoad1F.md) | 3 |
| 2 | 29, 7 | Dynamic return (`LAST_MAP`) | 4 |
| 3 | 29, 8 | Dynamic return (`LAST_MAP`) | 4 |
| 4 | 23, 7 | [VictoryRoad3F](VictoryRoad3F.md) | 1 |
| 5 | 25, 14 | [VictoryRoad3F](VictoryRoad3F.md) | 3 |
| 6 | 27, 7 | [VictoryRoad3F](VictoryRoad3F.md) | 2 |
| 7 | 1, 1 | [VictoryRoad3F](VictoryRoad3F.md) | 4 |

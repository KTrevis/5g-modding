# VictoryRoad1F

[Back to Viridian City and Victory Road](../victory-road.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext) · [`_BoulderText`](text_1.md#bouldertext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 7, 5 | `VICTORYROAD1F_COOLTRAINER_F` | Stationary, facing east | `TEXT_VICTORYROAD1F_COOLTRAINER_F` | `VictoryRoad1FCooltrainerFText` |
| 3, 2 | `VICTORYROAD1F_COOLTRAINER_M` | Stationary, facing south | `TEXT_VICTORYROAD1F_COOLTRAINER_M` | `VictoryRoad1FCooltrainerMText` |
| 11, 0 | `VICTORYROAD1F_TM_SKY_ATTACK` · initially visible (`TOGGLE_VICTORY_ROAD_1F_ITEM_1`) · item `TM_SKY_ATTACK` | Stationary, any direction | `TEXT_VICTORYROAD1F_TM_SKY_ATTACK` | `PickUpItemText` |
| 9, 2 | `VICTORYROAD1F_RARE_CANDY` · initially visible (`TOGGLE_VICTORY_ROAD_1F_ITEM_2`) · item `RARE_CANDY` | Stationary, any direction | `TEXT_VICTORYROAD1F_RARE_CANDY` | `PickUpItemText` |
| 5, 15 | `VICTORYROAD1F_BOULDER1` | Fixed, moving rock | `TEXT_VICTORYROAD1F_BOULDER1` | `BoulderText` |
| 14, 2 | `VICTORYROAD1F_BOULDER2` | Fixed, moving rock | `TEXT_VICTORYROAD1F_BOULDER2` | `BoulderText` |
| 2, 10 | `VICTORYROAD1F_BOULDER3` | Fixed, moving rock | `TEXT_VICTORYROAD1F_BOULDER3` | `BoulderText` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `VICTORYROAD1F_COOLTRAINER_F` | `OPP_COOLTRAINER_F` 5 | Persian 44, Ninetales 44 |
| `VICTORYROAD1F_COOLTRAINER_M` | `OPP_COOLTRAINER_M` 5 | Ivysaur 42, Wartortle 42, Charmeleon 42, Charizard 42 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `VICTORYROAD1F_COOLTRAINER_F` | 2 | `EVENT_BEAT_VICTORY_ROAD_1_TRAINER_0` | [`VictoryRoad1FCooltrainerFBattleText`](VictoryRoad1F.md#victoryroad1fcooltrainerfbattletext) | [`VictoryRoad1FCooltrainerFEndBattleText`](VictoryRoad1F.md#victoryroad1fcooltrainerfendbattletext) | [`VictoryRoad1FCooltrainerFAfterBattleText`](VictoryRoad1F.md#victoryroad1fcooltrainerfafterbattletext) |
| `VICTORYROAD1F_COOLTRAINER_M` | 2 | `EVENT_BEAT_VICTORY_ROAD_1_TRAINER_1` | [`VictoryRoad1FCooltrainerMBattleText`](VictoryRoad1F.md#victoryroad1fcooltrainermbattletext) | [`VictoryRoad1FCooltrainerMEndBattleText`](VictoryRoad1F.md#victoryroad1fcooltrainermendbattletext) | [`VictoryRoad1FCooltrainerMAfterBattleText`](VictoryRoad1F.md#victoryroad1fcooltrainermafterbattletext) |

## Conditions and sequence

### `scripts/VictoryRoad1F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `VictoryRoad1F_Script.next` | 14–19 | Check `EVENT_VICTORY_ROAD_1_BOULDER_ON_SWITCH` → inactive at departure: return · Edit decor |
| `VictoryRoad1FDefaultScript` | 28–36 | Check `EVENT_VICTORY_ROAD_1_BOULDER_ON_SWITCH` → initially set: `CheckFightingMapTrainers` · See `.SwitchCoords` · Test the rock · Set `EVENT_VICTORY_ROAD_1_BOULDER_ON_SWITCH` |
| `VictoryRoad1FDefaultScript.SwitchCoords` | 39–40 | Boxes (17, 13) |
| `VictoryRoad1TrainerHeader0` | 55 | `EVENT_BEAT_VICTORY_ROAD_1_TRAINER_0` · range 2 · opening, defeat, after battle → [`_VictoryRoad1FCooltrainerFBattleText`](VictoryRoad1F.md#victoryroad1fcooltrainerfbattletext) / [`_VictoryRoad1FCooltrainerFEndBattleText`](VictoryRoad1F.md#victoryroad1fcooltrainerfendbattletext) / [`_VictoryRoad1FCooltrainerFAfterBattleText`](VictoryRoad1F.md#victoryroad1fcooltrainerfafterbattletext) |
| `VictoryRoad1TrainerHeader1` | 57–58 | `EVENT_BEAT_VICTORY_ROAD_1_TRAINER_1` · range 2 · opening, defeat, after battle → [`_VictoryRoad1FCooltrainerMBattleText`](VictoryRoad1F.md#victoryroad1fcooltrainermbattletext) / [`_VictoryRoad1FCooltrainerMEndBattleText`](VictoryRoad1F.md#victoryroad1fcooltrainermendbattletext) / [`_VictoryRoad1FCooltrainerMAfterBattleText`](VictoryRoad1F.md#victoryroad1fcooltrainermafterbattletext) |

## English dialogue

### VictoryRoad1FCooltrainerFBattleText

`_VictoryRoad1FCooltrainerFBattleText` · [text/VictoryRoad1F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad1F.asm#L1) · `VictoryRoad1FCooltrainerFBattleText`

~~~text
I wonder if you
are good enough
for me!
~~~

### VictoryRoad1FCooltrainerFEndBattleText

`_VictoryRoad1FCooltrainerFEndBattleText` · [text/VictoryRoad1F.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad1F.asm#L7) · `VictoryRoad1FCooltrainerFEndBattleText`

~~~text
I
lost out!
~~~

### VictoryRoad1FCooltrainerFAfterBattleText

`_VictoryRoad1FCooltrainerFAfterBattleText` · [text/VictoryRoad1F.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad1F.asm#L12) · `VictoryRoad1FCooltrainerFAfterBattleText`

~~~text
I never wanted to
lose to anybody!
~~~

### VictoryRoad1FCooltrainerMBattleText

`_VictoryRoad1FCooltrainerMBattleText` · [text/VictoryRoad1F.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad1F.asm#L17) · `VictoryRoad1FCooltrainerMBattleText`

~~~text
I can see you're
good! Let me see
exactly how good!
~~~

### VictoryRoad1FCooltrainerMEndBattleText

`_VictoryRoad1FCooltrainerMEndBattleText` · [text/VictoryRoad1F.asm:23](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad1F.asm#L23) · `VictoryRoad1FCooltrainerMEndBattleText`

~~~text
I
had a chance...
~~~

### VictoryRoad1FCooltrainerMAfterBattleText

`_VictoryRoad1FCooltrainerMAfterBattleText` · [text/VictoryRoad1F.asm:28](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad1F.asm#L28) · `VictoryRoad1FCooltrainerMAfterBattleText`

~~~text
I concede, you're
better than me!
~~~

## Exits and connections

Sources · `data/maps/objects/VictoryRoad1F.asm` and `data/maps/headers/VictoryRoad1F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 8, 17 | Dynamic return (`LAST_MAP`) | 3 |
| 2 | 9, 17 | Dynamic return (`LAST_MAP`) | 3 |
| 3 | 1, 1 | [VictoryRoad2F](VictoryRoad2F.md) | 1 |

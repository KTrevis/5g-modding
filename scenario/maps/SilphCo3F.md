# SilphCo3F

[Saffron City](../saffron.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 24, 8 | `SILPHCO3F_SILPH_WORKER_M` | Stationary, any direction | `TEXT_SILPHCO3F_SILPH_WORKER_M` | [`SilphCo3FSilphWorkerMText`](SilphCo3F.md#silphco3fsilphworkermwhatshouldidotext) |
| 20, 7 | `SILPHCO3F_ROCKET` · initially visible (`TOGGLE_SILPH_CO_3F_1`) | Stationary, facing west | `TEXT_SILPHCO3F_ROCKET` | `SilphCo3FRocketText` |
| 7, 9 | `SILPHCO3F_SCIENTIST` · initially visible (`TOGGLE_SILPH_CO_3F_2`) | Stationary, facing south | `TEXT_SILPHCO3F_SCIENTIST` | `SilphCo3FScientistText` |
| 8, 5 | `SILPHCO3F_HYPER_POTION` · initially visible (`TOGGLE_SILPH_CO_3F_ITEM`) · item `HYPER_POTION` | Stationary, any direction | `TEXT_SILPHCO3F_HYPER_POTION` | `PickUpItemText` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `SILPHCO3F_ROCKET` | `OPP_ROCKET` 25 | Raticate 28, Hypno 28, Raticate 28 |
| `SILPHCO3F_SCIENTIST` | `OPP_SCIENTIST` 4 | Electrode 29, Weezing 29 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `SILPHCO3F_ROCKET` | 2 | `EVENT_BEAT_SILPH_CO_3F_TRAINER_0` | [`SilphCo3FRocketBattleText`](SilphCo3F.md#silphco3frocketbattletext) | [`SilphCo3FRocketEndBattleText`](SilphCo3F.md#silphco3frocketendbattletext) | [`SilphCo3FRocketAfterBattleText`](SilphCo3F.md#silphco3frocketafterbattletext) |
| `SILPHCO3F_SCIENTIST` | 3 | `EVENT_BEAT_SILPH_CO_3F_TRAINER_1` | [`SilphCo3FScientistBattleText`](SilphCo3F.md#silphco3fscientistbattletext) | [`SilphCo3FScientistEndBattleText`](SilphCo3F.md#silphco3fscientistendbattletext) | [`SilphCo3FScientistAfterBattleText`](SilphCo3F.md#silphco3fscientistafterbattletext) |

## Conditions and sequence

### `scripts/SilphCo3F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `SilphCo3F_Script` | 2–9 | To `SilphCo3FGateCallbackScript` |
| `SilphCo3FGateCallbackScript` | 12–26 | See `.GateCoordinates` · To `SilphCo2F_SetCardKeyDoorYScript` · To `SilphCo3F_UnlockedDoorEventScript` · Check `EVENT_SILPH_CO_3_UNLOCKED_DOOR1` → initially set: `.unlock_door1` · Edit decor |
| `SilphCo3FGateCallbackScript.unlock_door1` | 28–33 | Check `EVENT_SILPH_CO_3_UNLOCKED_DOOR2` → active at the start: return · Edit decor |
| `SilphCo3FGateCallbackScript.GateCoordinates` | 36–38 | Boxes (4, 4), (8, 4) |
| `SilphCo3F_UnlockedDoorEventScript` | 41–48 | Compare to `$1` → different: `.unlock_door1` · Set `EVENT_SILPH_CO_3_UNLOCKED_DOOR1` |
| `SilphCo3F_UnlockedDoorEventScript.unlock_door1` | 50–51 | Set `EVENT_SILPH_CO_3_UNLOCKED_DOOR2` |
| `SilphCo3TrainerHeader0` | 69 | `EVENT_BEAT_SILPH_CO_3F_TRAINER_0` · range 2 · opening, defeat, after battle → [`_SilphCo3FRocketBattleText`](SilphCo3F.md#silphco3frocketbattletext) / [`_SilphCo3FRocketEndBattleText`](SilphCo3F.md#silphco3frocketendbattletext) / [`_SilphCo3FRocketAfterBattleText`](SilphCo3F.md#silphco3frocketafterbattletext) |
| `SilphCo3TrainerHeader1` | 71–72 | `EVENT_BEAT_SILPH_CO_3F_TRAINER_1` · range 3 · opening, defeat, after battle → [`_SilphCo3FScientistBattleText`](SilphCo3F.md#silphco3fscientistbattletext) / [`_SilphCo3FScientistEndBattleText`](SilphCo3F.md#silphco3fscientistendbattletext) / [`_SilphCo3FScientistAfterBattleText`](SilphCo3F.md#silphco3fscientistafterbattletext) |
| [`SilphCo3FSilphWorkerMText`](SilphCo3F.md#silphco3fsilphworkermwhatshouldidotext) | 75–79 | Check `EVENT_BEAT_SILPH_CO_GIOVANNI` · Text [`_SilphCo3FSilphWorkerMYouSavedUsText`](SilphCo3F.md#silphco3fsilphworkermyousavedustext) · Text [`_SilphCo3FSilphWorkerMWhatShouldIDoText`](SilphCo3F.md#silphco3fsilphworkermwhatshouldidotext) |

## English dialogue

### SilphCo3FSilphWorkerMWhatShouldIDoText

`_SilphCo3FSilphWorkerMWhatShouldIDoText` · [text/SilphCo3F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo3F.asm#L1) · `SilphCo3FSilphWorkerMText.WhatShouldIDoText`

~~~text
I work for SILPH.
What should I do?
~~~

### SilphCo3FSilphWorkerMYouSavedUsText

`_SilphCo3FSilphWorkerMYouSavedUsText` · [text/SilphCo3F.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo3F.asm#L6) · `SilphCo3FSilphWorkerMText.YouSavedUsText`

~~~text
<PLAYER>! You and
your POKéMON
saved us!
~~~

### SilphCo3FRocketBattleText

`_SilphCo3FRocketBattleText` · [text/SilphCo3F.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo3F.asm#L12) · `SilphCo3FRocketBattleText`

~~~text
Quit messing with
us, kid!
~~~

### SilphCo3FRocketEndBattleText

`_SilphCo3FRocketEndBattleText` · [text/SilphCo3F.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo3F.asm#L17) · `SilphCo3FRocketEndBattleText`

~~~text
I give
up!
~~~

### SilphCo3FRocketAfterBattleText

`_SilphCo3FRocketAfterBattleText` · [text/SilphCo3F.asm:22](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo3F.asm#L22) · `SilphCo3FRocketAfterBattleText`

~~~text
A hint? You can
open doors with a
CARD KEY!
~~~

### SilphCo3FScientistBattleText

`_SilphCo3FScientistBattleText` · [text/SilphCo3F.asm:28](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo3F.asm#L28) · `SilphCo3FScientistBattleText`

~~~text
I support TEAM
ROCKET more than
I support SILPH!
~~~

### SilphCo3FScientistEndBattleText

`_SilphCo3FScientistEndBattleText` · [text/SilphCo3F.asm:34](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo3F.asm#L34) · `SilphCo3FScientistEndBattleText`

~~~text
You
really got me!
~~~

### SilphCo3FScientistAfterBattleText

`_SilphCo3FScientistAfterBattleText` · [text/SilphCo3F.asm:39](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo3F.asm#L39) · `SilphCo3FScientistAfterBattleText`

~~~text
Humph...

TEAM ROCKET said
that if I helped
them, they'd let
me study POKéMON!
~~~

## Exits and connections

Sources · `data/maps/objects/SilphCo3F.asm` and `data/maps/headers/SilphCo3F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 26, 0 | [SilphCo2F](SilphCo2F.md) | 2 |
| 2 | 24, 0 | [SilphCo4F](SilphCo4F.md) | 1 |
| 3 | 20, 0 | [SilphCoElevator](SilphCoElevator.md) | 1 |
| 4 | 23, 11 | [SilphCo3F](SilphCo3F.md) | 10 |
| 5 | 3, 3 | [SilphCo5F](SilphCo5F.md) | 6 |
| 6 | 3, 15 | [SilphCo5F](SilphCo5F.md) | 7 |
| 7 | 27, 3 | [SilphCo2F](SilphCo2F.md) | 4 |
| 8 | 3, 11 | [SilphCo9F](SilphCo9F.md) | 4 |
| 9 | 11, 11 | [SilphCo7F](SilphCo7F.md) | 5 |
| 10 | 27, 15 | [SilphCo3F](SilphCo3F.md) | 4 |

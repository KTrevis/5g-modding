# SilphCo6F

[Saffron City](../saffron.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 10, 6 | `SILPHCO6F_SILPH_WORKER_M1` | Stationary, any direction | `TEXT_SILPHCO6F_SILPH_WORKER_M1` | [`SilphCo6FSilphWorkerM1Text`](SilphCo6F.md#silphco6fsilphworkerm1tookoverthebuildingtext) |
| 20, 6 | `SILPHCO6F_SILPH_WORKER_M2` | Stationary, any direction | `TEXT_SILPHCO6F_SILPH_WORKER_M2` | [`SilphCo6FSilphWorkerM2Text`](SilphCo6F.md#silphco6fsilphworkermhelpmepleasetext) |
| 21, 6 | `SILPHCO6F_SILPH_WORKER_F1` | Stationary, facing south | `TEXT_SILPHCO6F_SILPH_WORKER_F1` | [`SilphCo6FSilphWorkerF1Text`](SilphCo6F.md#silphco6fsilphworkerf1suchacowardtext) |
| 11, 10 | `SILPHCO6F_SILPH_WORKER_F2` | Stationary, facing east | `TEXT_SILPHCO6F_SILPH_WORKER_F2` | [`SilphCo6FSilphWorkerF2Text`](SilphCo6F.md#silphco6fsilphworkerf2teamrocketconquerworldtext) |
| 18, 13 | `SILPHCO6F_SILPH_WORKER_M3` | Stationary, facing north | `TEXT_SILPHCO6F_SILPH_WORKER_M3` | [`SilphCo6FSilphWorkerM3Text`](SilphCo6F.md#silphco6fsilphworkerm3targetedsilphtext) |
| 17, 3 | `SILPHCO6F_ROCKET1` · initially visible (`TOGGLE_SILPH_CO_6F_1`) | Stationary, facing east | `TEXT_SILPHCO6F_ROCKET1` | `SilphCo6FRocket1Text` |
| 7, 8 | `SILPHCO6F_SCIENTIST` · initially visible (`TOGGLE_SILPH_CO_6F_2`) | Stationary, facing south | `TEXT_SILPHCO6F_SCIENTIST` | `SilphCo6FScientistText` |
| 14, 15 | `SILPHCO6F_ROCKET2` · initially visible (`TOGGLE_SILPH_CO_6F_3`) | Stationary, facing west | `TEXT_SILPHCO6F_ROCKET2` | `SilphCo6FRocket2Text` |
| 3, 12 | `SILPHCO6F_HP_UP` · initially visible (`TOGGLE_SILPH_CO_6F_ITEM_1`) · item `HP_UP` | Stationary, any direction | `TEXT_SILPHCO6F_HP_UP` | `PickUpItemText` |
| 2, 15 | `SILPHCO6F_X_ACCURACY` · initially visible (`TOGGLE_SILPH_CO_6F_ITEM_2`) · item `X_ACCURACY` | Stationary, any direction | `TEXT_SILPHCO6F_X_ACCURACY` | `PickUpItemText` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `SILPHCO6F_ROCKET1` | `OPP_ROCKET` 30 | Machop 29, Machoke 29 |
| `SILPHCO6F_SCIENTIST` | `OPP_SCIENTIST` 7 | Voltorb 25, Koffing 25, Magneton 25, Magnemite 25, Koffing 25 |
| `SILPHCO6F_ROCKET2` | `OPP_ROCKET` 31 | Zubat 28, Zubat 28, Golbat 28 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `SILPHCO6F_ROCKET1` | 2 | `EVENT_BEAT_SILPH_CO_6F_TRAINER_0` | [`SilphCo6FRocket1BattleText`](SilphCo6F.md#silphco6frocket1battletext) | [`SilphCo6FRocket1EndBattleText`](SilphCo6F.md#silphco6frocket1endbattletext) | [`SilphCo6FRocket1AfterBattleText`](SilphCo6F.md#silphco6frocket1afterbattletext) |
| `SILPHCO6F_SCIENTIST` | 3 | `EVENT_BEAT_SILPH_CO_6F_TRAINER_1` | [`SilphCo6FScientistBattleText`](SilphCo6F.md#silphco6fscientistbattletext) | [`SilphCo6FScientistEndBattleText`](SilphCo6F.md#silphco6fscientistendbattletext) | [`SilphCo6FScientistAfterBattleText`](SilphCo6F.md#silphco6fscientistafterbattletext) |
| `SILPHCO6F_ROCKET2` | 2 | `EVENT_BEAT_SILPH_CO_6F_TRAINER_2` | [`SilphCo6FRocket2BattleText`](SilphCo6F.md#silphco6frocket2battletext) | [`SilphCo6FRocket2EndBattleText`](SilphCo6F.md#silphco6frocket2endbattletext) | [`SilphCo6FRocket2AfterBattleText`](SilphCo6F.md#silphco6frocket2afterbattletext) |

## Conditions and sequence

### `scripts/SilphCo6F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `SilphCo6F_Script` | 2–9 | To `SilphCo6F_GateCallbackScript` |
| `SilphCo6F_GateCallbackScript` | 12–24 | See `.GateCoordinates` · To `SilphCo4F_SetCardKeyDoorYScript` · To `SilphCo6F_UnlockedDoorEventScript` · Check `EVENT_SILPH_CO_6_UNLOCKED_DOOR` → active at the start: return · Edit decor |
| `SilphCo6F_GateCallbackScript.GateCoordinates` | 27–28 | Boxes (2, 6) |
| `SilphCo6F_UnlockedDoorEventScript` | 31–35 | Set `EVENT_SILPH_CO_6_UNLOCKED_DOOR` |
| `SilphCo6TrainerHeader0` | 59 | `EVENT_BEAT_SILPH_CO_6F_TRAINER_0` · range 2 · opening, defeat, after battle → [`_SilphCo6FRocket1BattleText`](SilphCo6F.md#silphco6frocket1battletext) / [`_SilphCo6FRocket1EndBattleText`](SilphCo6F.md#silphco6frocket1endbattletext) / [`_SilphCo6FRocket1AfterBattleText`](SilphCo6F.md#silphco6frocket1afterbattletext) |
| `SilphCo6TrainerHeader1` | 61 | `EVENT_BEAT_SILPH_CO_6F_TRAINER_1` · range 3 · opening, defeat, after battle → [`_SilphCo6FScientistBattleText`](SilphCo6F.md#silphco6fscientistbattletext) / [`_SilphCo6FScientistEndBattleText`](SilphCo6F.md#silphco6fscientistendbattletext) / [`_SilphCo6FScientistAfterBattleText`](SilphCo6F.md#silphco6fscientistafterbattletext) |
| `SilphCo6TrainerHeader2` | 63–64 | `EVENT_BEAT_SILPH_CO_6F_TRAINER_2` · range 2 · opening, defeat, after battle → [`_SilphCo6FRocket2BattleText`](SilphCo6F.md#silphco6frocket2battletext) / [`_SilphCo6FRocket2EndBattleText`](SilphCo6F.md#silphco6frocket2endbattletext) / [`_SilphCo6FRocket2AfterBattleText`](SilphCo6F.md#silphco6frocket2afterbattletext) |
| `SilphCo6FBeatGiovanniPrintDEOrPrintHLScript` | 67–69 | Check `EVENT_BEAT_SILPH_CO_GIOVANNI` → initially set: `.beat_giovanni` · To `.print_text` |
| [`SilphCo6FSilphWorkerM1Text`](SilphCo6F.md#silphco6fsilphworkerm1tookoverthebuildingtext) | 77–81 | Text [`_SilphCo6FSilphWorkerM1TookOverTheBuildingText`](SilphCo6F.md#silphco6fsilphworkerm1tookoverthebuildingtext) · Text [`_SilphCo6FSilphWorkerM1BackToWorkText`](SilphCo6F.md#silphco6fsilphworkerm1backtoworktext) · To `SilphCo6FBeatGiovanniPrintDEOrPrintHLScript` |
| [`SilphCo6FSilphWorkerM2Text`](SilphCo6F.md#silphco6fsilphworkermhelpmepleasetext) | 92–96 | Text [`_SilphCo6FSilphWorkerMHelpMePleaseText`](SilphCo6F.md#silphco6fsilphworkermhelpmepleasetext) · Text [`_SilphCo6FSilphWorkerMWeGotEngagedText`](SilphCo6F.md#silphco6fsilphworkermwegotengagedtext) · To `SilphCo6FBeatGiovanniPrintDEOrPrintHLScript` |
| [`SilphCo6FSilphWorkerF1Text`](SilphCo6F.md#silphco6fsilphworkerf1suchacowardtext) | 107–111 | Text [`_SilphCo6FSilphWorkerF1SuchACowardText`](SilphCo6F.md#silphco6fsilphworkerf1suchacowardtext) · Text [`_SilphCo6FSilphWorkerF1HaveToMarryHimText`](SilphCo6F.md#silphco6fsilphworkerf1havetomarryhimtext) · To `SilphCo6FBeatGiovanniPrintDEOrPrintHLScript` |
| [`SilphCo6FSilphWorkerF2Text`](SilphCo6F.md#silphco6fsilphworkerf2teamrocketconquerworldtext) | 122–126 | Text [`_SilphCo6FSilphWorkerF2TeamRocketConquerWorldText`](SilphCo6F.md#silphco6fsilphworkerf2teamrocketconquerworldtext) · Text [`_SilphCo6FSilphWorkerF2TeamRocketRanText`](SilphCo6F.md#silphco6fsilphworkerf2teamrocketrantext) · To `SilphCo6FBeatGiovanniPrintDEOrPrintHLScript` |
| [`SilphCo6FSilphWorkerM3Text`](SilphCo6F.md#silphco6fsilphworkerm3targetedsilphtext) | 137–141 | Text [`_SilphCo6FSilphWorkerM3TargetedSilphText`](SilphCo6F.md#silphco6fsilphworkerm3targetedsilphtext) · Text [`_SilphCo6FSilphWorkerM3WorkForSilphText`](SilphCo6F.md#silphco6fsilphworkerm3workforsilphtext) · To `SilphCo6FBeatGiovanniPrintDEOrPrintHLScript` |

## English dialogue

### SilphCo6FSilphWorkerM1TookOverTheBuildingText

`_SilphCo6FSilphWorkerM1TookOverTheBuildingText` · [text/SilphCo6F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L1) · `SilphCo6FSilphWorkerM1Text.TookOverTheBuildingText`

~~~text
The ROCKETs came
and took over the
building!
~~~

### SilphCo6FSilphWorkerM1BackToWorkText

`_SilphCo6FSilphWorkerM1BackToWorkText` · [text/SilphCo6F.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L7) · `SilphCo6FSilphWorkerM1Text.BackToWorkText`

~~~text
Well, better get
back to work!
~~~

### SilphCo6FSilphWorkerMHelpMePleaseText

`_SilphCo6FSilphWorkerMHelpMePleaseText` · [text/SilphCo6F.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L12) · `SilphCo6FSilphWorkerM2Text.HelpMePleaseText`

~~~text
Oh dear, oh dear.
Help me please!
~~~

### SilphCo6FSilphWorkerMWeGotEngagedText

`_SilphCo6FSilphWorkerMWeGotEngagedText` · [text/SilphCo6F.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L17) · `SilphCo6FSilphWorkerM2Text.WeGotEngagedText`

~~~text
We got engaged!
Heheh!
~~~

### SilphCo6FSilphWorkerF1SuchACowardText

`_SilphCo6FSilphWorkerF1SuchACowardText` · [text/SilphCo6F.asm:22](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L22) · `SilphCo6FSilphWorkerF1Text.SuchACowardText`

~~~text
Look at him! He's
such a coward!
~~~

### SilphCo6FSilphWorkerF1HaveToMarryHimText

`_SilphCo6FSilphWorkerF1HaveToMarryHimText` · [text/SilphCo6F.asm:27](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L27) · `SilphCo6FSilphWorkerF1Text.HaveToMarryHimText`

~~~text
I feel so sorry
for him, I have
to marry him!
~~~

### SilphCo6FSilphWorkerF2TeamRocketConquerWorldText

`_SilphCo6FSilphWorkerF2TeamRocketConquerWorldText` · [text/SilphCo6F.asm:33](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L33) · `SilphCo6FSilphWorkerF2Text.TeamRocketConquerWorldText`

~~~text
TEAM ROCKET is
trying to conquer
the world with
POKéMON!
~~~

### SilphCo6FSilphWorkerF2TeamRocketRanText

`_SilphCo6FSilphWorkerF2TeamRocketRanText` · [text/SilphCo6F.asm:40](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L40) · `SilphCo6FSilphWorkerF2Text.TeamRocketRanText`

~~~text
TEAM ROCKET ran
because of you!
~~~

### SilphCo6FSilphWorkerM3TargetedSilphText

`_SilphCo6FSilphWorkerM3TargetedSilphText` · [text/SilphCo6F.asm:45](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L45) · `SilphCo6FSilphWorkerM3Text.TargetedSilphText`

~~~text
They must have
targeted SILPH
for our POKéMON
products.
~~~

### SilphCo6FSilphWorkerM3WorkForSilphText

`_SilphCo6FSilphWorkerM3WorkForSilphText` · [text/SilphCo6F.asm:52](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L52) · `SilphCo6FSilphWorkerM3Text.WorkForSilphText`

~~~text
Come work for
SILPH when you
get older!
~~~

### SilphCo6FRocket1BattleText

`_SilphCo6FRocket1BattleText` · [text/SilphCo6F.asm:58](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L58) · `SilphCo6FRocket1BattleText`

~~~text
I am one of the 4
ROCKET BROTHERS!
~~~

### SilphCo6FRocket1EndBattleText

`_SilphCo6FRocket1EndBattleText` · [text/SilphCo6F.asm:63](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L63) · `SilphCo6FRocket1EndBattleText`

~~~text
Flame
out!
~~~

### SilphCo6FRocket1AfterBattleText

`_SilphCo6FRocket1AfterBattleText` · [text/SilphCo6F.asm:68](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L68) · `SilphCo6FRocket1AfterBattleText`

~~~text
No matter!
My brothers will
avenge me!
~~~

### SilphCo6FScientistBattleText

`_SilphCo6FScientistBattleText` · [text/SilphCo6F.asm:74](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L74) · `SilphCo6FScientistBattleText`

~~~text
That rotten
PRESIDENT!

He shouldn't have
sent me to the
TIKSI BRANCH!
~~~

### SilphCo6FScientistEndBattleText

`_SilphCo6FScientistEndBattleText` · [text/SilphCo6F.asm:83](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L83) · `SilphCo6FScientistEndBattleText`

~~~text
Shoot!
~~~

### SilphCo6FScientistAfterBattleText

`_SilphCo6FScientistAfterBattleText` · [text/SilphCo6F.asm:87](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L87) · `SilphCo6FScientistAfterBattleText`

~~~text
TIKSI BRANCH?
It's in Russian
no man's land!
~~~

### SilphCo6FRocket2BattleText

`_SilphCo6FRocket2BattleText` · [text/SilphCo6F.asm:93](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L93) · `SilphCo6FRocket2BattleText`

~~~text
You dare betray
TEAM ROCKET?
~~~

### SilphCo6FRocket2EndBattleText

`_SilphCo6FRocket2EndBattleText` · [text/SilphCo6F.asm:98](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L98) · `SilphCo6FRocket2EndBattleText`

~~~text
You
traitor!
~~~

### SilphCo6FRocket2AfterBattleText

`_SilphCo6FRocket2AfterBattleText` · [text/SilphCo6F.asm:103](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L103) · `SilphCo6FRocket2AfterBattleText`

~~~text
If you stand for
justice, you
betray evil!
~~~

## Exits and connections

Sources · `data/maps/objects/SilphCo6F.asm` and `data/maps/headers/SilphCo6F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 16, 0 | [SilphCo7F](SilphCo7F.md) | 2 |
| 2 | 14, 0 | [SilphCo5F](SilphCo5F.md) | 1 |
| 3 | 18, 0 | [SilphCoElevator](SilphCoElevator.md) | 1 |
| 4 | 3, 3 | [SilphCo4F](SilphCo4F.md) | 5 |
| 5 | 23, 3 | [SilphCo2F](SilphCo2F.md) | 7 |

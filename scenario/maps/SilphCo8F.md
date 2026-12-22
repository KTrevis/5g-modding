# SilphCo8F

[Saffron City](../saffron.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 4, 2 | `SILPHCO8F_SILPH_WORKER_M` | Stationary, any direction | `TEXT_SILPHCO8F_SILPH_WORKER_M` | [`SilphCo8FSilphWorkerMText`](SilphCo8F.md#silphco8fsilphworkermsilphisfinishedtext) |
| 19, 2 | `SILPHCO8F_ROCKET1` · initially visible (`TOGGLE_SILPH_CO_8F_1`) | Stationary, facing west | `TEXT_SILPHCO8F_ROCKET1` | `SilphCo8FRocket1Text` |
| 10, 2 | `SILPHCO8F_SCIENTIST` · initially visible (`TOGGLE_SILPH_CO_8F_2`) | Stationary, facing south | `TEXT_SILPHCO8F_SCIENTIST` | `SilphCo8FScientistText` |
| 12, 15 | `SILPHCO8F_ROCKET2` · initially visible (`TOGGLE_SILPH_CO_8F_3`) | Stationary, facing east | `TEXT_SILPHCO8F_ROCKET2` | `SilphCo8FRocket2Text` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `SILPHCO8F_ROCKET1` | `OPP_ROCKET` 35 | Raticate 26, Zubat 26, Golbat 26, Rattata 26 |
| `SILPHCO8F_SCIENTIST` | `OPP_SCIENTIST` 9 | Grimer 29, Electrode 29 |
| `SILPHCO8F_ROCKET2` | `OPP_ROCKET` 36 | Weezing 28, Golbat 28, Koffing 28 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `SILPHCO8F_ROCKET1` | 4 | `EVENT_BEAT_SILPH_CO_8F_TRAINER_0` | [`SilphCo8FRocket1BattleText`](SilphCo8F.md#silphco8frocket1battletext) | [`SilphCo8FRocket1EndBattleText`](SilphCo8F.md#silphco8frocket1endbattletext) | [`SilphCo8FRocket1AfterBattleText`](SilphCo8F.md#silphco8frocket1afterbattletext) |
| `SILPHCO8F_SCIENTIST` | 4 | `EVENT_BEAT_SILPH_CO_8F_TRAINER_1` | [`SilphCo8FScientistBattleText`](SilphCo8F.md#silphco8fscientistbattletext) | [`SilphCo8FScientistEndBattleText`](SilphCo8F.md#silphco8fscientistendbattletext) | [`SilphCo8FScientistAfterBattleText`](SilphCo8F.md#silphco8fscientistafterbattletext) |
| `SILPHCO8F_ROCKET2` | 4 | `EVENT_BEAT_SILPH_CO_8F_TRAINER_2` | [`SilphCo8FRocket2BattleText`](SilphCo8F.md#silphco8frocket2battletext) | [`SilphCo8FRocket2EndBattleText`](SilphCo8F.md#silphco8frocket2endbattletext) | [`SilphCo8FRocket2AfterBattleText`](SilphCo8F.md#silphco8frocket2afterbattletext) |

## Conditions and sequence

### `scripts/SilphCo8F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `SilphCo8F_Script` | 2–9 | To `SilphCo8FGateCallbackScript` |
| `SilphCo8FGateCallbackScript` | 12–24 | See `.GateCoordinates` · To `SilphCo8F_SetCardKeyDoorYScript` · To `SilphCo8F_UnlockedDoorEventScript` · Check `EVENT_SILPH_CO_8_UNLOCKED_DOOR` → active at the start: return · Edit decor |
| `SilphCo8FGateCallbackScript.GateCoordinates` | 27–28 | Boxes (3, 4) |
| `SilphCo8F_SetCardKeyDoorYScript.loop_check_doors` | 41–51 | Compare `hli` to `$ff` → equal: `.exit_loop` · To `.loop_check_doors` |
| `SilphCo8F_UnlockedDoorEventScript` | 67–71 | Set `EVENT_SILPH_CO_8_UNLOCKED_DOOR` |
| `SilphCo8TrainerHeader0` | 89 | `EVENT_BEAT_SILPH_CO_8F_TRAINER_0` · range 4 · opening, defeat, after battle → [`_SilphCo8FRocket1BattleText`](SilphCo8F.md#silphco8frocket1battletext) / [`_SilphCo8FRocket1EndBattleText`](SilphCo8F.md#silphco8frocket1endbattletext) / [`_SilphCo8FRocket1AfterBattleText`](SilphCo8F.md#silphco8frocket1afterbattletext) |
| `SilphCo8TrainerHeader1` | 91 | `EVENT_BEAT_SILPH_CO_8F_TRAINER_1` · range 4 · opening, defeat, after battle → [`_SilphCo8FScientistBattleText`](SilphCo8F.md#silphco8fscientistbattletext) / [`_SilphCo8FScientistEndBattleText`](SilphCo8F.md#silphco8fscientistendbattletext) / [`_SilphCo8FScientistAfterBattleText`](SilphCo8F.md#silphco8fscientistafterbattletext) |
| `SilphCo8TrainerHeader2` | 93–94 | `EVENT_BEAT_SILPH_CO_8F_TRAINER_2` · range 4 · opening, defeat, after battle → [`_SilphCo8FRocket2BattleText`](SilphCo8F.md#silphco8frocket2battletext) / [`_SilphCo8FRocket2EndBattleText`](SilphCo8F.md#silphco8frocket2endbattletext) / [`_SilphCo8FRocket2AfterBattleText`](SilphCo8F.md#silphco8frocket2afterbattletext) |
| [`SilphCo8FSilphWorkerMText`](SilphCo8F.md#silphco8fsilphworkermsilphisfinishedtext) | 97–101 | Check `EVENT_BEAT_SILPH_CO_GIOVANNI` · Text [`_SilphCo8FSilphWorkerMThanksForSavingUsText`](SilphCo8F.md#silphco8fsilphworkermthanksforsavingustext) · Text [`_SilphCo8FSilphWorkerMSilphIsFinishedText`](SilphCo8F.md#silphco8fsilphworkermsilphisfinishedtext) |

## English dialogue

### SilphCo8FSilphWorkerMSilphIsFinishedText

`_SilphCo8FSilphWorkerMSilphIsFinishedText` · [text/SilphCo8F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo8F.asm#L1) · `SilphCo8FSilphWorkerMText.SilphIsFinishedText`

~~~text
I wonder if SILPH
is finished...
~~~

### SilphCo8FSilphWorkerMThanksForSavingUsText

`_SilphCo8FSilphWorkerMThanksForSavingUsText` · [text/SilphCo8F.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo8F.asm#L6) · `SilphCo8FSilphWorkerMText.ThanksForSavingUsText`

~~~text
Thanks for saving
us!
~~~

### SilphCo8FRocket1BattleText

`_SilphCo8FRocket1BattleText` · [text/SilphCo8F.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo8F.asm#L11) · `SilphCo8FRocket1BattleText`

~~~text
That's as far as
you'll go!
~~~

### SilphCo8FRocket1EndBattleText

`_SilphCo8FRocket1EndBattleText` · [text/SilphCo8F.asm:16](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo8F.asm#L16) · `SilphCo8FRocket1EndBattleText`

~~~text
Not
enough grit!
~~~

### SilphCo8FRocket1AfterBattleText

`_SilphCo8FRocket1AfterBattleText` · [text/SilphCo8F.asm:21](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo8F.asm#L21) · `SilphCo8FRocket1AfterBattleText`

~~~text
If you don't turn
back, I'll call
for backup!
~~~

### SilphCo8FScientistBattleText

`_SilphCo8FScientistBattleText` · [text/SilphCo8F.asm:27](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo8F.asm#L27) · `SilphCo8FScientistBattleText`

~~~text
You're causing us
problems!
~~~

### SilphCo8FScientistEndBattleText

`_SilphCo8FScientistEndBattleText` · [text/SilphCo8F.asm:32](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo8F.asm#L32) · `SilphCo8FScientistEndBattleText`

~~~text
Huh?
I lost?
~~~

### SilphCo8FScientistAfterBattleText

`_SilphCo8FScientistAfterBattleText` · [text/SilphCo8F.asm:37](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo8F.asm#L37) · `SilphCo8FScientistAfterBattleText`

~~~text
So, what do you
think of SILPH
BUILDING's maze?
~~~

### SilphCo8FRocket2BattleText

`_SilphCo8FRocket2BattleText` · [text/SilphCo8F.asm:43](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo8F.asm#L43) · `SilphCo8FRocket2BattleText`

~~~text
I am one of the 4
ROCKET BROTHERS!
~~~

### SilphCo8FRocket2EndBattleText

`_SilphCo8FRocket2EndBattleText` · [text/SilphCo8F.asm:48](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo8F.asm#L48) · `SilphCo8FRocket2EndBattleText`

~~~text
Whoo!
Oh brothers!
~~~

### SilphCo8FRocket2AfterBattleText

`_SilphCo8FRocket2AfterBattleText` · [text/SilphCo8F.asm:53](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo8F.asm#L53) · `SilphCo8FRocket2AfterBattleText`

~~~text
I'll leave you up
to my brothers!
~~~

## Exits and connections

Sources · `data/maps/objects/SilphCo8F.asm` and `data/maps/headers/SilphCo8F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 16, 0 | [SilphCo9F](SilphCo9F.md) | 2 |
| 2 | 14, 0 | [SilphCo7F](SilphCo7F.md) | 1 |
| 3 | 18, 0 | [SilphCoElevator](SilphCoElevator.md) | 1 |
| 4 | 3, 11 | [SilphCo8F](SilphCo8F.md) | 7 |
| 5 | 3, 15 | [SilphCo2F](SilphCo2F.md) | 5 |
| 6 | 11, 5 | [SilphCo2F](SilphCo2F.md) | 6 |
| 7 | 11, 9 | [SilphCo8F](SilphCo8F.md) | 4 |

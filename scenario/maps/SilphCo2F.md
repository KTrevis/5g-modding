# SilphCo2F

[Saffron City](../saffron.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 10, 1 | `SILPHCO2F_SILPH_WORKER_F` · initially visible (`TOGGLE_SILPH_CO_2F_1`) | Stationary, facing north | `TEXT_SILPHCO2F_SILPH_WORKER_F` | [`SilphCo2FSilphWorkerFText`](SilphCo2F.md#silphco2fsilphworkerfpleasetakethistext) |
| 5, 12 | `SILPHCO2F_SCIENTIST1` · initially visible (`TOGGLE_SILPH_CO_2F_2`) | Stationary, facing south | `TEXT_SILPHCO2F_SCIENTIST1` | `SilphCo2FScientist1Text` |
| 24, 13 | `SILPHCO2F_SCIENTIST2` · initially visible (`TOGGLE_SILPH_CO_2F_3`) | Stationary, facing west | `TEXT_SILPHCO2F_SCIENTIST2` | `SilphCo2FScientist2Text` |
| 16, 11 | `SILPHCO2F_ROCKET1` · initially visible (`TOGGLE_SILPH_CO_2F_4`) | Stationary, facing north | `TEXT_SILPHCO2F_ROCKET1` | `SilphCo2FRocket1Text` |
| 24, 7 | `SILPHCO2F_ROCKET2` · initially visible (`TOGGLE_SILPH_CO_2F_5`) | Stationary, facing north | `TEXT_SILPHCO2F_ROCKET2` | `SilphCo2FRocket2Text` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `SILPHCO2F_SCIENTIST1` | `OPP_SCIENTIST` 2 | Grimer 26, Weezing 26, Koffing 26, Weezing 26 |
| `SILPHCO2F_SCIENTIST2` | `OPP_SCIENTIST` 3 | Magnemite 28, Voltorb 28, Magneton 28 |
| `SILPHCO2F_ROCKET1` | `OPP_ROCKET` 23 | Cubone 29, Zubat 29 |
| `SILPHCO2F_ROCKET2` | `OPP_ROCKET` 24 | Golbat 25, Zubat 25, Zubat 25, Raticate 25, Zubat 25 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `SILPHCO2F_SCIENTIST1` | 3 | `EVENT_BEAT_SILPH_CO_2F_TRAINER_0` | [`SilphCo2FScientist1BattleText`](SilphCo2F.md#silphco2fscientist1battletext) | [`SilphCo2FScientist1EndBattleText`](SilphCo2F.md#silphco2fscientist1endbattletext) | [`SilphCo2FScientist1AfterBattleText`](SilphCo2F.md#silphco2fscientist1afterbattletext) |
| `SILPHCO2F_SCIENTIST2` | 4 | `EVENT_BEAT_SILPH_CO_2F_TRAINER_1` | [`SilphCo2FScientist2BattleText`](SilphCo2F.md#silphco2fscientist2battletext) | [`SilphCo2FScientist2EndBattleText`](SilphCo2F.md#silphco2fscientist2endbattletext) | [`SilphCo2FScientist2AfterBattleText`](SilphCo2F.md#silphco2fscientist2afterbattletext) |
| `SILPHCO2F_ROCKET1` | 3 | `EVENT_BEAT_SILPH_CO_2F_TRAINER_2` | [`SilphCo2FRocket1BattleText`](SilphCo2F.md#silphco2frocket1battletext) | [`SilphCo2FRocket1EndBattleText`](SilphCo2F.md#silphco2frocket1endbattletext) | [`SilphCo2FRocket1AfterBattleText`](SilphCo2F.md#silphco2frocket1afterbattletext) |
| `SILPHCO2F_ROCKET2` | 3 | `EVENT_BEAT_SILPH_CO_2F_TRAINER_3` | [`SilphCo2FRocket2BattleText`](SilphCo2F.md#silphco2frocket2battletext) | [`SilphCo2FRocket2EndBattleText`](SilphCo2F.md#silphco2frocket2endbattletext) | [`SilphCo2FRocket2AfterBattleText`](SilphCo2F.md#silphco2frocket2afterbattletext) |

## Conditions and sequence

### `scripts/SilphCo2F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `SilphCo2F_Script` | 2–9 | To `SilphCo2FGateCallbackScript` |
| `SilphCo2FGateCallbackScript` | 12–26 | See `.GateCoordinates` · To `SilphCo2F_SetCardKeyDoorYScript` · To `SilphCo2F_UnlockedDoorEventScript` · Check `EVENT_SILPH_CO_2_UNLOCKED_DOOR1` → initially set: `.unlock_door1` · Edit decor |
| `SilphCo2FGateCallbackScript.unlock_door1` | 28–33 | Check `EVENT_SILPH_CO_2_UNLOCKED_DOOR2` → active at the start: return · Edit decor |
| `SilphCo2FGateCallbackScript.GateCoordinates` | 36–38 | Boxes (2, 2), (2, 5) |
| `SilphCo2F_SetCardKeyDoorYScript.loop_check_doors` | 51–61 | Compare `hli` to `$ff` → equal: `.exit_loop` · To `.loop_check_doors` |
| `SilphCo2F_UnlockedDoorEventScript` | 77–84 | Compare to `$1` → different: `.unlock_door1` · Set `EVENT_SILPH_CO_2_UNLOCKED_DOOR1` |
| `SilphCo2F_UnlockedDoorEventScript.unlock_door1` | 86–87 | Set `EVENT_SILPH_CO_2_UNLOCKED_DOOR2` |
| `SilphCo2TrainerHeader0` | 106 | `EVENT_BEAT_SILPH_CO_2F_TRAINER_0` · range 3 · opening, defeat, after battle → [`_SilphCo2FScientist1BattleText`](SilphCo2F.md#silphco2fscientist1battletext) / [`_SilphCo2FScientist1EndBattleText`](SilphCo2F.md#silphco2fscientist1endbattletext) / [`_SilphCo2FScientist1AfterBattleText`](SilphCo2F.md#silphco2fscientist1afterbattletext) |
| `SilphCo2TrainerHeader1` | 108 | `EVENT_BEAT_SILPH_CO_2F_TRAINER_1` · range 4 · opening, defeat, after battle → [`_SilphCo2FScientist2BattleText`](SilphCo2F.md#silphco2fscientist2battletext) / [`_SilphCo2FScientist2EndBattleText`](SilphCo2F.md#silphco2fscientist2endbattletext) / [`_SilphCo2FScientist2AfterBattleText`](SilphCo2F.md#silphco2fscientist2afterbattletext) |
| `SilphCo2TrainerHeader2` | 110 | `EVENT_BEAT_SILPH_CO_2F_TRAINER_2` · range 3 · opening, defeat, after battle → [`_SilphCo2FRocket1BattleText`](SilphCo2F.md#silphco2frocket1battletext) / [`_SilphCo2FRocket1EndBattleText`](SilphCo2F.md#silphco2frocket1endbattletext) / [`_SilphCo2FRocket1AfterBattleText`](SilphCo2F.md#silphco2frocket1afterbattletext) |
| `SilphCo2TrainerHeader3` | 112–113 | `EVENT_BEAT_SILPH_CO_2F_TRAINER_3` · range 3 · opening, defeat, after battle → [`_SilphCo2FRocket2BattleText`](SilphCo2F.md#silphco2frocket2battletext) / [`_SilphCo2FRocket2EndBattleText`](SilphCo2F.md#silphco2frocket2endbattletext) / [`_SilphCo2FRocket2AfterBattleText`](SilphCo2F.md#silphco2frocket2afterbattletext) |
| [`SilphCo2FSilphWorkerFText`](SilphCo2F.md#silphco2fsilphworkerfpleasetakethistext) | 116–127 | Check `EVENT_GOT_TM36` → initially set: `.already_have_tm` · Text [`SilphCo2FSilphWorkerFPleaseTakeThisText`](SilphCo2F.md#silphco2fsilphworkerfpleasetakethistext) · Offer `TM_SELFDESTRUCT` × 1 · Text [`_SilphCo2FSilphWorkerFTM36NoRoomText`](SilphCo2F.md#silphco2fsilphworkerftm36noroomtext) · Set `EVENT_GOT_TM36` · Text [`_SilphCo2FSilphWorkerFReceivedTM36Text`](SilphCo2F.md#silphco2fsilphworkerfreceivedtm36text) |
| [`SilphCo2FSilphWorkerFText`](SilphCo2F.md#silphco2fsilphworkerfpleasetakethistext) | 116–127 | To `.print_text` |
| `SilphCo2FSilphWorkerFText.already_have_tm` | 129 | Text [`_SilphCo2FSilphWorkerFTM36ExplanationText`](SilphCo2F.md#silphco2fsilphworkerftm36explanationtext) |

## English dialogue

### SilphCo2FSilphWorkerFPleaseTakeThisText

`SilphCo2FSilphWorkerFPleaseTakeThisText` · [text/SilphCo2F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo2F.asm#L1) · `SilphCo2FSilphWorkerFText.PleaseTakeThisText`

~~~text
Eeek!
No! Stop! Help!

Oh, you're not
with TEAM ROCKET.
I thought...
I'm sorry. Here,
please take this!
~~~

### SilphCo2FSilphWorkerFReceivedTM36Text

`_SilphCo2FSilphWorkerFReceivedTM36Text` · [text/SilphCo2F.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo2F.asm#L12) · `SilphCo2FSilphWorkerFText.ReceivedTM36Text`

~~~text
<PLAYER> got
<wStringBuffer>!
~~~

### SilphCo2FSilphWorkerFTM36ExplanationText

`_SilphCo2FSilphWorkerFTM36ExplanationText` · [text/SilphCo2F.asm:19](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo2F.asm#L19) · `SilphCo2FSilphWorkerFText.TM36ExplanationText`

~~~text
TM36 is
SELFDESTRUCT!

It's powerful, but
the POKéMON that
uses it faints!
Be careful.
~~~

### SilphCo2FSilphWorkerFTM36NoRoomText

`_SilphCo2FSilphWorkerFTM36NoRoomText` · [text/SilphCo2F.asm:29](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo2F.asm#L29) · `SilphCo2FSilphWorkerFText.TM36NoRoomText`

~~~text
You don't have any
room for this.
~~~

### SilphCo2FScientist1BattleText

`_SilphCo2FScientist1BattleText` · [text/SilphCo2F.asm:34](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo2F.asm#L34) · `SilphCo2FScientist1BattleText`

~~~text
Help! I'm a SILPH
employee.
~~~

### SilphCo2FScientist1EndBattleText

`_SilphCo2FScientist1EndBattleText` · [text/SilphCo2F.asm:39](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo2F.asm#L39) · `SilphCo2FScientist1EndBattleText`

~~~text
How
did you know I
was a ROCKET?
~~~

### SilphCo2FScientist1AfterBattleText

`_SilphCo2FScientist1AfterBattleText` · [text/SilphCo2F.asm:45](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo2F.asm#L45) · `SilphCo2FScientist1AfterBattleText`

~~~text
I work for both
SILPH and TEAM
ROCKET!
~~~

### SilphCo2FScientist2BattleText

`_SilphCo2FScientist2BattleText` · [text/SilphCo2F.asm:51](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo2F.asm#L51) · `SilphCo2FScientist2BattleText`

~~~text
It's off limits
here! Go home!
~~~

### SilphCo2FScientist2EndBattleText

`_SilphCo2FScientist2EndBattleText` · [text/SilphCo2F.asm:56](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo2F.asm#L56) · `SilphCo2FScientist2EndBattleText`

~~~text
You're
good.
~~~

### SilphCo2FScientist2AfterBattleText

`_SilphCo2FScientist2AfterBattleText` · [text/SilphCo2F.asm:61](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo2F.asm#L61) · `SilphCo2FScientist2AfterBattleText`

~~~text
Can you solve the
maze in here?
~~~

### SilphCo2FRocket1BattleText

`_SilphCo2FRocket1BattleText` · [text/SilphCo2F.asm:66](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo2F.asm#L66) · `SilphCo2FRocket1BattleText`

~~~text
No kids are
allowed in here!
~~~

### SilphCo2FRocket1EndBattleText

`_SilphCo2FRocket1EndBattleText` · [text/SilphCo2F.asm:71](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo2F.asm#L71) · `SilphCo2FRocket1EndBattleText`

~~~text
Tough!
~~~

### SilphCo2FRocket1AfterBattleText

`_SilphCo2FRocket1AfterBattleText` · [text/SilphCo2F.asm:75](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo2F.asm#L75) · `SilphCo2FRocket1AfterBattleText`

~~~text
Diamond shaped
tiles are
teleport blocks!

They're hi-tech
transporters!
~~~

### SilphCo2FRocket2BattleText

`_SilphCo2FRocket2BattleText` · [text/SilphCo2F.asm:84](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo2F.asm#L84) · `SilphCo2FRocket2BattleText`

~~~text
Hey kid! What are
you doing here?
~~~

### SilphCo2FRocket2EndBattleText

`_SilphCo2FRocket2EndBattleText` · [text/SilphCo2F.asm:89](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo2F.asm#L89) · `SilphCo2FRocket2EndBattleText`

~~~text
I goofed!
~~~

### SilphCo2FRocket2AfterBattleText

`_SilphCo2FRocket2AfterBattleText` · [text/SilphCo2F.asm:93](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo2F.asm#L93) · `SilphCo2FRocket2AfterBattleText`

~~~text
SILPH CO. will
be merged with
TEAM ROCKET!
~~~

## Exits and connections

Sources · `data/maps/objects/SilphCo2F.asm` and `data/maps/headers/SilphCo2F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 24, 0 | [SilphCo1F](SilphCo1F.md) | 3 |
| 2 | 26, 0 | [SilphCo3F](SilphCo3F.md) | 1 |
| 3 | 20, 0 | [SilphCoElevator](SilphCoElevator.md) | 1 |
| 4 | 3, 3 | [SilphCo3F](SilphCo3F.md) | 7 |
| 5 | 13, 3 | [SilphCo8F](SilphCo8F.md) | 5 |
| 6 | 27, 15 | [SilphCo8F](SilphCo8F.md) | 6 |
| 7 | 9, 15 | [SilphCo6F](SilphCo6F.md) | 5 |

# SilphCo9F

[Saffron City](../saffron.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 3, 14 | `SILPHCO9F_NURSE` | Stationary, facing south | `TEXT_SILPHCO9F_NURSE` | [`SilphCo9FNurseText`](SilphCo9F.md#silphco9fnurseyoulooktiredtext) |
| 2, 4 | `SILPHCO9F_ROCKET1` · initially visible (`TOGGLE_SILPH_CO_9F_1`) | Stationary, facing north | `TEXT_SILPHCO9F_ROCKET1` | `SilphCo9FRocket1Text` |
| 21, 13 | `SILPHCO9F_SCIENTIST` · initially visible (`TOGGLE_SILPH_CO_9F_2`) | Stationary, facing south | `TEXT_SILPHCO9F_SCIENTIST` | `SilphCo9FScientistText` |
| 13, 16 | `SILPHCO9F_ROCKET2` · initially visible (`TOGGLE_SILPH_CO_9F_3`) | Stationary, facing north | `TEXT_SILPHCO9F_ROCKET2` | `SilphCo9FRocket2Text` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `SILPHCO9F_ROCKET1` | `OPP_ROCKET` 37 | Drowzee 28, Grimer 28, Machop 28 |
| `SILPHCO9F_SCIENTIST` | `OPP_SCIENTIST` 10 | Voltorb 28, Koffing 28, Magneton 28 |
| `SILPHCO9F_ROCKET2` | `OPP_ROCKET` 38 | Golbat 28, Drowzee 28, Hypno 28 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `SILPHCO9F_ROCKET1` | 4 | `EVENT_BEAT_SILPH_CO_9F_TRAINER_0` | [`SilphCo9FRocket1BattleText`](SilphCo9F.md#silphco9frocket1battletext) | [`SilphCo9FRocket1EndBattleText`](SilphCo9F.md#silphco9frocket1endbattletext) | [`SilphCo9FRocket1AfterBattleText`](SilphCo9F.md#silphco9frocket1afterbattletext) |
| `SILPHCO9F_SCIENTIST` | 2 | `EVENT_BEAT_SILPH_CO_9F_TRAINER_1` | [`SilphCo9FScientistBattleText`](SilphCo9F.md#silphco9fscientistbattletext) | [`SilphCo9FScientistEndBattleText`](SilphCo9F.md#silphco9fscientistendbattletext) | [`SilphCo9FScientistAfterBattleText`](SilphCo9F.md#silphco9fscientistafterbattletext) |
| `SILPHCO9F_ROCKET2` | 4 | `EVENT_BEAT_SILPH_CO_9F_TRAINER_2` | [`SilphCo9FRocket2BattleText`](SilphCo9F.md#silphco9frocket2battletext) | [`SilphCo9FRocket2EndBattleText`](SilphCo9F.md#silphco9frocket2endbattletext) | [`SilphCo9FRocket2AfterBattleText`](SilphCo9F.md#silphco9frocket2afterbattletext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 2, 15 | `HiddenItems` | `MAX_POTION` |

## Conditions and sequence

### `scripts/SilphCo9F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `SilphCo9F_Script` | 2–9 | To `SilphCo9FGateCallbackScript` |
| `SilphCo9FGateCallbackScript` | 12–26 | See `.GateCoordinates` · To `SilphCo9F_SetCardKeyDoorYScript` · To `SilphCo9F_SetUnlockedSilphCoDoorsScript` · Check `EVENT_SILPH_CO_9_UNLOCKED_DOOR1` → initially set: `.unlock_door1` · Edit decor |
| `SilphCo9FGateCallbackScript.unlock_door1` | 28–35 | Check `EVENT_SILPH_CO_9_UNLOCKED_DOOR2` → initially set: `.unlock_door2` · Edit decor |
| `SilphCo9FGateCallbackScript.unlock_door2` | 37–44 | Check `EVENT_SILPH_CO_9_UNLOCKED_DOOR3` → initially set: `.unlock_door3` · Edit decor |
| `SilphCo9FGateCallbackScript.unlock_door3` | 46–51 | Check `EVENT_SILPH_CO_9_UNLOCKED_DOOR4` → active at the start: return · Edit decor |
| `SilphCo9FGateCallbackScript.GateCoordinates` | 54–58 | Boxes (1, 4), (9, 2), (9, 5), (5, 6) |
| `SilphCo9F_SetCardKeyDoorYScript.loop_card_key_doors` | 71–81 | Compare `hli` to `$ff` → equal: `.exit_loop` · To `.loop_card_key_doors` |
| `SilphCo9F_SetUnlockedSilphCoDoorsScript` | 97–104 | Compare to `$1` → different: `.unlock_door1` · Set `EVENT_SILPH_CO_9_UNLOCKED_DOOR1` |
| `SilphCo9F_SetUnlockedSilphCoDoorsScript.unlock_door1` | 106–109 | Compare to `$2` → different: `.unlock_door2` · Set `EVENT_SILPH_CO_9_UNLOCKED_DOOR2` |
| `SilphCo9F_SetUnlockedSilphCoDoorsScript.unlock_door2` | 111–114 | Compare to `$3` → different: `.unlock_door3` · Set `EVENT_SILPH_CO_9_UNLOCKED_DOOR3` |
| `SilphCo9F_SetUnlockedSilphCoDoorsScript.unlock_door3` | 116–119 | Compare to `$4` → different: back · Set `EVENT_SILPH_CO_9_UNLOCKED_DOOR4` |
| `SilphCo9TrainerHeader0` | 137 | `EVENT_BEAT_SILPH_CO_9F_TRAINER_0` · range 4 · opening, defeat, after battle → [`_SilphCo9FRocket1BattleText`](SilphCo9F.md#silphco9frocket1battletext) / [`_SilphCo9FRocket1EndBattleText`](SilphCo9F.md#silphco9frocket1endbattletext) / [`_SilphCo9FRocket1AfterBattleText`](SilphCo9F.md#silphco9frocket1afterbattletext) |
| `SilphCo9TrainerHeader1` | 139 | `EVENT_BEAT_SILPH_CO_9F_TRAINER_1` · range 2 · opening, defeat, after battle → [`_SilphCo9FScientistBattleText`](SilphCo9F.md#silphco9fscientistbattletext) / [`_SilphCo9FScientistEndBattleText`](SilphCo9F.md#silphco9fscientistendbattletext) / [`_SilphCo9FScientistAfterBattleText`](SilphCo9F.md#silphco9fscientistafterbattletext) |
| `SilphCo9TrainerHeader2` | 141–142 | `EVENT_BEAT_SILPH_CO_9F_TRAINER_2` · range 4 · opening, defeat, after battle → [`_SilphCo9FRocket2BattleText`](SilphCo9F.md#silphco9frocket2battletext) / [`_SilphCo9FRocket2EndBattleText`](SilphCo9F.md#silphco9frocket2endbattletext) / [`_SilphCo9FRocket2AfterBattleText`](SilphCo9F.md#silphco9frocket2afterbattletext) |
| [`SilphCo9FNurseText`](SilphCo9F.md#silphco9fnurseyoulooktiredtext) | 145–156 | Check `EVENT_BEAT_SILPH_CO_GIOVANNI` → initially set: `.beat_giovanni` · Text [`SilphCo9FNurseYouLookTiredText`](SilphCo9F.md#silphco9fnurseyoulooktiredtext) · Care Team · Text [`SilphCo9FNurseDontGiveUpText`](SilphCo9F.md#silphco9fnursedontgiveuptext) |
| `SilphCo9FNurseText.beat_giovanni` | 158–159 | Text [`SilphCo9FNurseThankYouText`](SilphCo9F.md#silphco9fnursethankyoutext) |

## English dialogue

### SilphCo9FNurseYouLookTiredText

`SilphCo9FNurseYouLookTiredText` · [text/SilphCo9F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo9F.asm#L1) · `SilphCo9FNurseText.YouLookTiredText`

~~~text
You look tired!
You should take a
quick nap!
~~~

### SilphCo9FNurseDontGiveUpText

`SilphCo9FNurseDontGiveUpText` · [text/SilphCo9F.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo9F.asm#L7) · `SilphCo9FNurseText.DontGiveUpText`

~~~text
Don't give up!
~~~

### SilphCo9FNurseThankYouText

`SilphCo9FNurseThankYouText` · [text/SilphCo9F.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo9F.asm#L11) · `SilphCo9FNurseText.ThankYouText`

~~~text
Thank you so
much!
~~~

### SilphCo9FRocket1BattleText

`_SilphCo9FRocket1BattleText` · [text/SilphCo9F.asm:16](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo9F.asm#L16) · `SilphCo9FRocket1BattleText`

~~~text
Your POKéMON seem
to adore you, kid!
~~~

### SilphCo9FRocket1EndBattleText

`_SilphCo9FRocket1EndBattleText` · [text/SilphCo9F.asm:21](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo9F.asm#L21) · `SilphCo9FRocket1EndBattleText`

~~~text
Ghaaah!
~~~

### SilphCo9FRocket1AfterBattleText

`_SilphCo9FRocket1AfterBattleText` · [text/SilphCo9F.asm:25](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo9F.asm#L25) · `SilphCo9FRocket1AfterBattleText`

~~~text
If I had started
as a trainer at
your age...
~~~

### SilphCo9FScientistBattleText

`_SilphCo9FScientistBattleText` · [text/SilphCo9F.asm:31](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo9F.asm#L31) · `SilphCo9FScientistBattleText`

~~~text
Your POKéMON have
weak points! I
can nail them!
~~~

### SilphCo9FScientistEndBattleText

`_SilphCo9FScientistEndBattleText` · [text/SilphCo9F.asm:37](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo9F.asm#L37) · `SilphCo9FScientistEndBattleText`

~~~text
You
hammered me!
~~~

### SilphCo9FScientistAfterBattleText

`_SilphCo9FScientistAfterBattleText` · [text/SilphCo9F.asm:42](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo9F.asm#L42) · `SilphCo9FScientistAfterBattleText`

~~~text
Exploiting weak
spots does work!
Think about
element types!
~~~

### SilphCo9FRocket2BattleText

`_SilphCo9FRocket2BattleText` · [text/SilphCo9F.asm:49](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo9F.asm#L49) · `SilphCo9FRocket2BattleText`

~~~text
I am one of the 4
ROCKET BROTHERS!
~~~

### SilphCo9FRocket2EndBattleText

`_SilphCo9FRocket2EndBattleText` · [text/SilphCo9F.asm:54](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo9F.asm#L54) · `SilphCo9FRocket2EndBattleText`

~~~text
Warg!
Brothers, I lost!
~~~

### SilphCo9FRocket2AfterBattleText

`_SilphCo9FRocket2AfterBattleText` · [text/SilphCo9F.asm:59](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo9F.asm#L59) · `SilphCo9FRocket2AfterBattleText`

~~~text
My brothers will
avenge me!
~~~

## Exits and connections

Sources · `data/maps/objects/SilphCo9F.asm` and `data/maps/headers/SilphCo9F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 14, 0 | [SilphCo10F](SilphCo10F.md) | 1 |
| 2 | 16, 0 | [SilphCo8F](SilphCo8F.md) | 1 |
| 3 | 18, 0 | [SilphCoElevator](SilphCoElevator.md) | 1 |
| 4 | 9, 3 | [SilphCo3F](SilphCo3F.md) | 8 |
| 5 | 17, 15 | [SilphCo5F](SilphCo5F.md) | 5 |

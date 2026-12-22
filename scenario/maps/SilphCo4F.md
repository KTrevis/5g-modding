# SilphCo4F

[Saffron City](../saffron.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 6, 2 | `SILPHCO4F_SILPH_WORKER_M` | Stationary, any direction | `TEXT_SILPHCO4F_SILPH_WORKER_M` | [`SilphCo4FSilphWorkerMText`](SilphCo4F.md#silphco4fsilphworkermimhidingtext) |
| 9, 14 | `SILPHCO4F_ROCKET1` · initially visible (`TOGGLE_SILPH_CO_4F_1`) | Stationary, facing east | `TEXT_SILPHCO4F_ROCKET1` | `SilphCo4FRocket1Text` |
| 14, 6 | `SILPHCO4F_SCIENTIST` · initially visible (`TOGGLE_SILPH_CO_4F_2`) | Stationary, facing west | `TEXT_SILPHCO4F_SCIENTIST` | `SilphCo4FScientistText` |
| 26, 10 | `SILPHCO4F_ROCKET2` · initially visible (`TOGGLE_SILPH_CO_4F_3`) | Stationary, facing north | `TEXT_SILPHCO4F_ROCKET2` | `SilphCo4FRocket2Text` |
| 3, 9 | `SILPHCO4F_FULL_HEAL` · initially visible (`TOGGLE_SILPH_CO_4F_ITEM_1`) · item `FULL_HEAL` | Stationary, any direction | `TEXT_SILPHCO4F_FULL_HEAL` | `PickUpItemText` |
| 4, 7 | `SILPHCO4F_MAX_REVIVE` · initially visible (`TOGGLE_SILPH_CO_4F_ITEM_2`) · item `MAX_REVIVE` | Stationary, any direction | `TEXT_SILPHCO4F_MAX_REVIVE` | `PickUpItemText` |
| 5, 8 | `SILPHCO4F_ESCAPE_ROPE` · initially visible (`TOGGLE_SILPH_CO_4F_ITEM_3`) · item `ESCAPE_ROPE` | Stationary, any direction | `TEXT_SILPHCO4F_ESCAPE_ROPE` | `PickUpItemText` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `SILPHCO4F_ROCKET1` | `OPP_ROCKET` 26 | Machop 29, Drowzee 29 |
| `SILPHCO4F_SCIENTIST` | `OPP_SCIENTIST` 5 | Electrode 33 |
| `SILPHCO4F_ROCKET2` | `OPP_ROCKET` 27 | Ekans 28, Zubat 28, Cubone 28 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `SILPHCO4F_ROCKET1` | 4 | `EVENT_BEAT_SILPH_CO_4F_TRAINER_0` | [`SilphCo4FRocket1BattleText`](SilphCo4F.md#silphco4frocket1battletext) | [`SilphCo4FRocket1EndBattleText`](SilphCo4F.md#silphco4frocket1endbattletext) | [`SilphCo4FRocket1AfterBattleText`](SilphCo4F.md#silphco4frocket1afterbattletext) |
| `SILPHCO4F_SCIENTIST` | 3 | `EVENT_BEAT_SILPH_CO_4F_TRAINER_1` | [`SilphCo4FScientistBattleText`](SilphCo4F.md#silphco4fscientistbattletext) | [`SilphCo4FScientistEndBattleText`](SilphCo4F.md#silphco4fscientistendbattletext) | [`SilphCo4FScientistAfterBattleText`](SilphCo4F.md#silphco4fscientistafterbattletext) |
| `SILPHCO4F_ROCKET2` | 4 | `EVENT_BEAT_SILPH_CO_4F_TRAINER_2` | [`SilphCo4FRocket2BattleText`](SilphCo4F.md#silphco4frocket2battletext) | [`SilphCo4FRocket2EndBattleText`](SilphCo4F.md#silphco4frocket2endbattletext) | [`SilphCo4FRocket2AfterBattleText`](SilphCo4F.md#silphco4frocket2afterbattletext) |

## Conditions and sequence

### `scripts/SilphCo4F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `SilphCo4F_Script` | 2–9 | To `SilphCo4FGateCallbackScript` |
| `SilphCo4FGateCallbackScript` | 12–26 | See `.GateCoordinates` · To `SilphCo4F_SetCardKeyDoorYScript` · To `SilphCo4FUnlockedDoorEventScript` · Check `EVENT_SILPH_CO_4_UNLOCKED_DOOR1` → initially set: `.unlock_door1` · Edit decor |
| `SilphCo4FGateCallbackScript.unlock_door1` | 28–33 | Check `EVENT_SILPH_CO_4_UNLOCKED_DOOR2` → active at the start: return · Edit decor |
| `SilphCo4FGateCallbackScript.GateCoordinates` | 36–38 | Boxes (2, 6), (6, 4) |
| `SilphCo4F_SetCardKeyDoorYScript.loop_check_doors` | 51–61 | Compare `hli` to `$ff` → equal: `.exit_loop` · To `.loop_check_doors` |
| `SilphCo4FUnlockedDoorEventScript` | 77–84 | Compare to `$1` → different: `.unlock_door1` · Set `EVENT_SILPH_CO_4_UNLOCKED_DOOR1` |
| `SilphCo4FUnlockedDoorEventScript.unlock_door1` | 86–87 | Set `EVENT_SILPH_CO_4_UNLOCKED_DOOR2` |
| `SilphCo4TrainerHeader0` | 108 | `EVENT_BEAT_SILPH_CO_4F_TRAINER_0` · range 4 · opening, defeat, after battle → [`_SilphCo4FRocket1BattleText`](SilphCo4F.md#silphco4frocket1battletext) / [`_SilphCo4FRocket1EndBattleText`](SilphCo4F.md#silphco4frocket1endbattletext) / [`_SilphCo4FRocket1AfterBattleText`](SilphCo4F.md#silphco4frocket1afterbattletext) |
| `SilphCo4TrainerHeader1` | 110 | `EVENT_BEAT_SILPH_CO_4F_TRAINER_1` · range 3 · opening, defeat, after battle → [`_SilphCo4FScientistBattleText`](SilphCo4F.md#silphco4fscientistbattletext) / [`_SilphCo4FScientistEndBattleText`](SilphCo4F.md#silphco4fscientistendbattletext) / [`_SilphCo4FScientistAfterBattleText`](SilphCo4F.md#silphco4fscientistafterbattletext) |
| `SilphCo4TrainerHeader2` | 112–113 | `EVENT_BEAT_SILPH_CO_4F_TRAINER_2` · range 4 · opening, defeat, after battle → [`_SilphCo4FRocket2BattleText`](SilphCo4F.md#silphco4frocket2battletext) / [`_SilphCo4FRocket2EndBattleText`](SilphCo4F.md#silphco4frocket2endbattletext) / [`_SilphCo4FRocket2AfterBattleText`](SilphCo4F.md#silphco4frocket2afterbattletext) |
| [`SilphCo4FSilphWorkerMText`](SilphCo4F.md#silphco4fsilphworkermimhidingtext) | 116–120 | Text [`_SilphCo4FSilphWorkerMImHidingText`](SilphCo4F.md#silphco4fsilphworkermimhidingtext) · Text [`_SilphCo4FSilphWorkerMTeamRocketIsGoneText`](SilphCo4F.md#silphco4fsilphworkermteamrocketisgonetext) · To `SilphCo6FBeatGiovanniPrintDEOrPrintHLScript` |

## English dialogue

### SilphCo4FSilphWorkerMImHidingText

`_SilphCo4FSilphWorkerMImHidingText` · [text/SilphCo4F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo4F.asm#L1) · `SilphCo4FSilphWorkerMText.ImHidingText`

~~~text
Sssh! Can't you
see I'm hiding?
~~~

### SilphCo4FSilphWorkerMTeamRocketIsGoneText

`_SilphCo4FSilphWorkerMTeamRocketIsGoneText` · [text/SilphCo4F.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo4F.asm#L6) · `SilphCo4FSilphWorkerMText.TeamRocketIsGoneText`

~~~text
Huh? TEAM ROCKET
is gone?
~~~

### SilphCo4FRocket1BattleText

`_SilphCo4FRocket1BattleText` · [text/SilphCo4F.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo4F.asm#L11) · `SilphCo4FRocket1BattleText`

~~~text
TEAM ROCKET has
taken command of
SILPH CO.!
~~~

### SilphCo4FRocket1EndBattleText

`_SilphCo4FRocket1EndBattleText` · [text/SilphCo4F.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo4F.asm#L17) · `SilphCo4FRocket1EndBattleText`

~~~text
Arrgh!
~~~

### SilphCo4FRocket1AfterBattleText

`_SilphCo4FRocket1AfterBattleText` · [text/SilphCo4F.asm:21](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo4F.asm#L21) · `SilphCo4FRocket1AfterBattleText`

~~~text
Fwahahaha!
My BOSS has been
after this place!
~~~

### SilphCo4FScientistBattleText

`_SilphCo4FScientistBattleText` · [text/SilphCo4F.asm:27](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo4F.asm#L27) · `SilphCo4FScientistBattleText`

~~~text
My POKéMON are my
loyal soldiers!
~~~

### SilphCo4FScientistEndBattleText

`_SilphCo4FScientistEndBattleText` · [text/SilphCo4F.asm:32](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo4F.asm#L32) · `SilphCo4FScientistEndBattleText`

~~~text
Darn!
You weak POKéMON!
~~~

### SilphCo4FScientistAfterBattleText

`_SilphCo4FScientistAfterBattleText` · [text/SilphCo4F.asm:37](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo4F.asm#L37) · `SilphCo4FScientistAfterBattleText`

~~~text
The doors are
electronically
locked! A CARD
KEY opens them!
~~~

### SilphCo4FRocket2BattleText

`_SilphCo4FRocket2BattleText` · [text/SilphCo4F.asm:44](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo4F.asm#L44) · `SilphCo4FRocket2BattleText`

~~~text
Intruder spotted!
~~~

### SilphCo4FRocket2EndBattleText

`_SilphCo4FRocket2EndBattleText` · [text/SilphCo4F.asm:48](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo4F.asm#L48) · `SilphCo4FRocket2EndBattleText`

~~~text
Who
are you?
~~~

### SilphCo4FRocket2AfterBattleText

`_SilphCo4FRocket2AfterBattleText` · [text/SilphCo4F.asm:53](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo4F.asm#L53) · `SilphCo4FRocket2AfterBattleText`

~~~text
I better tell the
BOSS on 11F!
~~~

## Exits and connections

Sources · `data/maps/objects/SilphCo4F.asm` and `data/maps/headers/SilphCo4F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 24, 0 | [SilphCo3F](SilphCo3F.md) | 2 |
| 2 | 26, 0 | [SilphCo5F](SilphCo5F.md) | 2 |
| 3 | 20, 0 | [SilphCoElevator](SilphCoElevator.md) | 1 |
| 4 | 11, 7 | [SilphCo10F](SilphCo10F.md) | 4 |
| 5 | 17, 3 | [SilphCo6F](SilphCo6F.md) | 4 |
| 6 | 3, 15 | [SilphCo10F](SilphCo10F.md) | 5 |
| 7 | 17, 11 | [SilphCo10F](SilphCo10F.md) | 6 |

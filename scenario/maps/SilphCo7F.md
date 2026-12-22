# SilphCo7F

[Saffron City](../saffron.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 1, 5 | `SILPHCO7F_SILPH_WORKER_M1` | Stationary, any direction | `TEXT_SILPHCO7F_SILPH_WORKER_M1` | [`SilphCo7FSilphWorkerM1Text`](SilphCo7F.md#silphco7fsilphworkerm1havethispokemontext) |
| 13, 13 | `SILPHCO7F_SILPH_WORKER_M2` | Stationary, facing north | `TEXT_SILPHCO7F_SILPH_WORKER_M2` | [`SilphCo7FSilphWorkerM2Text`](SilphCo7F.md#silphco7fsilphworkerm2afterthemasterballtext) |
| 7, 10 | `SILPHCO7F_SILPH_WORKER_M3` | Stationary, any direction | `TEXT_SILPHCO7F_SILPH_WORKER_M3` | [`SilphCo7FSilphWorkerM3Text`](SilphCo7F.md#silphco7fsilphworkerm3itwouldbebadtext) |
| 10, 8 | `SILPHCO7F_SILPH_WORKER_M4` | Stationary, any direction | `TEXT_SILPHCO7F_SILPH_WORKER_M4` | [`SilphCo7FSilphWorkerM4Text`](SilphCo7F.md#silphco7fsilphworkerm4itsreallydangerousheretext) |
| 13, 1 | `SILPHCO7F_ROCKET1` · initially visible (`TOGGLE_SILPH_CO_7F_1`) | Stationary, facing south | `TEXT_SILPHCO7F_ROCKET1` | `SilphCo7FRocket1Text` |
| 2, 13 | `SILPHCO7F_SCIENTIST` · initially visible (`TOGGLE_SILPH_CO_7F_2`) | Stationary, facing south | `TEXT_SILPHCO7F_SCIENTIST` | `SilphCo7FScientistText` |
| 20, 2 | `SILPHCO7F_ROCKET2` · initially visible (`TOGGLE_SILPH_CO_7F_3`) | Stationary, facing west | `TEXT_SILPHCO7F_ROCKET2` | `SilphCo7FRocket2Text` |
| 19, 14 | `SILPHCO7F_ROCKET3` · initially visible (`TOGGLE_SILPH_CO_7F_4`) | Stationary, facing east | `TEXT_SILPHCO7F_ROCKET3` | `SilphCo7FRocket3Text` |
| 3, 7 | `SILPHCO7F_RIVAL` · initially visible (`TOGGLE_SILPH_CO_7F_RIVAL`) | Stationary, facing north | `TEXT_SILPHCO7F_RIVAL` | [`SilphCo7FRivalText`](SilphCo7F.md#silphco7frivaltext) |
| 1, 9 | `SILPHCO7F_CALCIUM` · initially visible (`TOGGLE_SILPH_CO_7F_ITEM_1`) · item `CALCIUM` | Stationary, any direction | `TEXT_SILPHCO7F_CALCIUM` | `PickUpItemText` |
| 24, 11 | `SILPHCO7F_TM_SWORDS_DANCE` · initially visible (`TOGGLE_SILPH_CO_7F_ITEM_2`) · item `TM_SWORDS_DANCE` | Stationary, any direction | `TEXT_SILPHCO7F_TM_SWORDS_DANCE` | `PickUpItemText` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.
The three variants of each duel follow the initial choice of the rival, in the order Squirtle, Bulbasaur, Charmander.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `SILPHCO7F_ROCKET1` | `OPP_ROCKET` 32 | Raticate 26, Arbok 26, Koffing 26, Golbat 26 |
| `SILPHCO7F_SCIENTIST` | `OPP_SCIENTIST` 8 | Electrode 29, Muk 29 |
| `SILPHCO7F_ROCKET2` | `OPP_ROCKET` 33 | Cubone 29, Cubone 29 |
| `SILPHCO7F_ROCKET3` | `OPP_ROCKET` 34 | Sandshrew 29, Sandslash 29 |
| `SILPHCO7F_RIVAL` | `OPP_RIVAL2` 7 | Pidgeot 37, Growlithe 38, Exeggcute 35, Alakazam 35, Blastoise 40 |
| `SILPHCO7F_RIVAL` | `OPP_RIVAL2` 8 | Pidgeot 37, Gyarados 38, Growlithe 35, Alakazam 35, Venusaur 40 |
| `SILPHCO7F_RIVAL` | `OPP_RIVAL2` 9 | Pidgeot 37, Exeggcute 38, Gyarados 35, Alakazam 35, Charizard 40 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `SILPHCO7F_ROCKET1` | 2 | `EVENT_BEAT_SILPH_CO_7F_TRAINER_0` | [`SilphCo7FRocket1BattleText`](SilphCo7F.md#silphco7frocket1battletext) | [`SilphCo7FRocket1EndBattleText`](SilphCo7F.md#silphco7frocket1endbattletext) | [`SilphCo7FRocket1AfterBattleText`](SilphCo7F.md#silphco7frocket1afterbattletext) |
| `SILPHCO7F_SCIENTIST` | 3 | `EVENT_BEAT_SILPH_CO_7F_TRAINER_1` | [`SilphCo7FScientistBattleText`](SilphCo7F.md#silphco7fscientistbattletext) | [`SilphCo7FScientistEndBattleText`](SilphCo7F.md#silphco7fscientistendbattletext) | [`SilphCo7FScientistAfterBattleText`](SilphCo7F.md#silphco7fscientistafterbattletext) |
| `SILPHCO7F_ROCKET2` | 3 | `EVENT_BEAT_SILPH_CO_7F_TRAINER_2` | [`SilphCo7FRocket2BattleText`](SilphCo7F.md#silphco7frocket2battletext) | [`SilphCo7FRocket2EndBattleText`](SilphCo7F.md#silphco7frocket2endbattletext) | [`SilphCo7FRocket2AfterBattleText`](SilphCo7F.md#silphco7frocket2afterbattletext) |
| `SILPHCO7F_ROCKET3` | 4 | `EVENT_BEAT_SILPH_CO_7F_TRAINER_3` | [`SilphCo7FRocket3BattleText`](SilphCo7F.md#silphco7frocket3battletext) | [`SilphCo7FRocket3EndBattleText`](SilphCo7F.md#silphco7frocket3endbattletext) | [`SilphCo7FRocket3AfterBattleText`](SilphCo7F.md#silphco7frocket3afterbattletext) |

## Conditions and sequence

### `scripts/SilphCo7F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `SilphCo7F_Script` | 2–9 | To `SilphCo7F_GateCallbackScript` |
| `SilphCo7F_GateCallbackScript` | 12–26 | See `.GateCoordinates` · To `SilphCo7F_SetCardKeyDoorYScript` · To `SilphCo7F_UnlockedDoorEventScript` · Check `EVENT_SILPH_CO_7_UNLOCKED_DOOR1` → initially set: `.unlock_door1` · Edit decor |
| `SilphCo7F_GateCallbackScript.unlock_door1` | 28–35 | Check `EVENT_SILPH_CO_7_UNLOCKED_DOOR2` → initially set: `.unlock_door2` · Edit decor |
| `SilphCo7F_GateCallbackScript.unlock_door2` | 37–42 | Check `EVENT_SILPH_CO_7_UNLOCKED_DOOR3` → active at the start: return · Edit decor |
| `SilphCo7F_GateCallbackScript.GateCoordinates` | 45–48 | Boxes (5, 3), (10, 2), (10, 6) |
| `SilphCo7F_SetCardKeyDoorYScript.loop_check_doors` | 61–71 | Compare `hli` to `$ff` → equal: `.exit_loop` · To `.loop_check_doors` |
| `SilphCo7F_UnlockedDoorEventScript` | 87–94 | Compare to `$1` → different: `.unlock_door1` · Set `EVENT_SILPH_CO_7_UNLOCKED_DOOR1` |
| `SilphCo7F_UnlockedDoorEventScript.unlock_door1` | 96–99 | Compare to `$2` → different: `.unlock_door2` · Set `EVENT_SILPH_CO_7_UNLOCKED_DOOR2` |
| `SilphCo7F_UnlockedDoorEventScript.unlock_door2` | 101–102 | Set `EVENT_SILPH_CO_7_UNLOCKED_DOOR3` |
| `SilphCo7FDefaultScript` | 123–151 | Check `EVENT_BEAT_SILPH_CO_RIVAL` → initially set: `CheckFightingMapTrainers` · See `.RivalEncounterCoordinates` · Test Position → Off-area: `CheckFightingMapTrainers` · Facing `PLAYER_DIR_DOWN` · Text [`SilphCo7FRivalText`](SilphCo7F.md#silphco7frivaltext) · Compare to `1` → equal: `.full_rival_movement` |
| `SilphCo7FDefaultScript.full_rival_movement` | 153–157 | Move NPC · Next → `SilphCo7FRivalStartBattleScript` · To `SilphCo7FSetCurScript` |
| `SilphCo7FDefaultScript.RivalEncounterCoordinates` | 160–162 | Boxes (3, 2), (3, 3) |
| `SilphCo7FDefaultScript.RivalMovementUp` | 165–169 | PNJ ↑×4 |
| `SilphCo7FRivalStartBattleScript` | 172–193 | Text [`_SilphCo7FRivalWaitedHereText`](SilphCo7F.md#silphco7frivalwaitedheretext) · Text [`_SilphCo7FRivalDefeatedText`](SilphCo7F.md#silphco7frivaldefeatedtext) · Text [`_SilphCo7FRivalVictoryText`](SilphCo7F.md#silphco7frivalvictorytext) · Duel `OPP_RIVAL2` · Compare `wRivalStarter` to `STARTER2` → different: `.not_starter_2` · To `.set_trainer_no` |
| `SilphCo7FRivalStartBattleScript.not_starter_2` | 195–198 | Compare to `STARTER3` → different: `.no_starter_3` · To `.set_trainer_no` |
| `SilphCo7FRivalStartBattleScript.set_trainer_no` | 202–204 | Next → `SilphCo7FRivalAfterBattleScript` · To `SilphCo7FSetCurScript` |
| `SilphCo7FRivalAfterBattleScript` | 207–231 | Compare `wIsInBattle` to `LOST_BATTLE` → equal: `SilphCo7FSetDefaultScript` · Set `EVENT_BEAT_SILPH_CO_RIVAL` · Facing `PLAYER_DIR_DOWN` · Facing `SPRITE_FACING_UP` · Text [`_SilphCo7FRivalGoodLuckToYouText`](SilphCo7F.md#silphco7frivalgoodlucktoyoutext) · See `.RivalWalkAroundPlayerMovement` |
| `SilphCo7FRivalAfterBattleScript` | 207–231 | Compare `wSavedCoordIndex` to `1` → different: `.walk_around_player` · See `.RivalExitRightMovement` |
| `SilphCo7FRivalAfterBattleScript.walk_around_player` | 233–237 | Move NPC · Next → `SilphCo7FRivalExitScript` · To `SilphCo7FSetCurScript` |
| `SilphCo7FRivalAfterBattleScript.RivalExitRightMovement` | 240–242 | PNJ →×2 |
| `SilphCo7FRivalAfterBattleScript.RivalWalkAroundPlayerMovement` | 245–252 | PNJ ← ↑×2 →×3 ↓ |
| `SilphCo7FRivalExitScript` | 255–264 | Hide `TOGGLE_SILPH_CO_7F_RIVAL` · To `SilphCo7FSetCurScript` |
| `SilphCo7TrainerHeader0` | 287 | `EVENT_BEAT_SILPH_CO_7F_TRAINER_0` · range 2 · opening, defeat, after battle → [`_SilphCo7FRocket1BattleText`](SilphCo7F.md#silphco7frocket1battletext) / [`_SilphCo7FRocket1EndBattleText`](SilphCo7F.md#silphco7frocket1endbattletext) / [`_SilphCo7FRocket1AfterBattleText`](SilphCo7F.md#silphco7frocket1afterbattletext) |
| `SilphCo7TrainerHeader1` | 289 | `EVENT_BEAT_SILPH_CO_7F_TRAINER_1` · range 3 · opening, defeat, after battle → [`_SilphCo7FScientistBattleText`](SilphCo7F.md#silphco7fscientistbattletext) / [`_SilphCo7FScientistEndBattleText`](SilphCo7F.md#silphco7fscientistendbattletext) / [`_SilphCo7FScientistAfterBattleText`](SilphCo7F.md#silphco7fscientistafterbattletext) |
| `SilphCo7TrainerHeader2` | 291 | `EVENT_BEAT_SILPH_CO_7F_TRAINER_2` · range 3 · opening, defeat, after battle → [`_SilphCo7FRocket2BattleText`](SilphCo7F.md#silphco7frocket2battletext) / [`_SilphCo7FRocket2EndBattleText`](SilphCo7F.md#silphco7frocket2endbattletext) / [`_SilphCo7FRocket2AfterBattleText`](SilphCo7F.md#silphco7frocket2afterbattletext) |
| `SilphCo7TrainerHeader3` | 293–294 | `EVENT_BEAT_SILPH_CO_7F_TRAINER_3` · range 4 · opening, defeat, after battle → [`_SilphCo7FRocket3BattleText`](SilphCo7F.md#silphco7frocket3battletext) / [`_SilphCo7FRocket3EndBattleText`](SilphCo7F.md#silphco7frocket3endbattletext) / [`_SilphCo7FRocket3AfterBattleText`](SilphCo7F.md#silphco7frocket3afterbattletext) |
| [`SilphCo7FSilphWorkerM1Text`](SilphCo7F.md#silphco7fsilphworkerm1havethispokemontext) | 298–306 | Check `BIT_GOT_LAPRAS` → Inactive: `.give_lapras` · Check `EVENT_BEAT_SILPH_CO_GIOVANNI` → initially set: `.saved_silph` · Text [`_SilphCo7FSilphWorkerM1IsOurPresidentOkText`](SilphCo7F.md#silphco7fsilphworkerm1isourpresidentoktext) |
| `SilphCo7FSilphWorkerM1Text.give_lapras` | 308–321 | Text [`_SilphCo7FSilphWorkerM1HaveThisPokemonText`](SilphCo7F.md#silphco7fsilphworkerm1havethispokemontext) · Offer `LAPRAS` niv.15 · If zero → `WaitForTextScrollButtonPress` · Text [`_SilphCo7FSilphWorkerM1LaprasDescriptionText`](SilphCo7F.md#silphco7fsilphworkerm1laprasdescriptiontext) · Set `BIT_GOT_LAPRAS` |
| `SilphCo7FSilphWorkerM1Text.saved_silph` | 323–324 | Text [`_SilphCo7FSilphWorkerM1SavedText`](SilphCo7F.md#silphco7fsilphworkerm1savedtext) |
| [`SilphCo7FSilphWorkerM2Text`](SilphCo7F.md#silphco7fsilphworkerm2afterthemasterballtext) | 345–350 | Check `EVENT_BEAT_SILPH_CO_GIOVANNI` → initially set: `.saved_silph` · Text [`_SilphCo7FSilphWorkerM2AfterTheMasterBallText`](SilphCo7F.md#silphco7fsilphworkerm2afterthemasterballtext) |
| `SilphCo7FSilphWorkerM2Text.saved_silph` | 352–353 | Text [`_SilphCo7FSilphWorkerM2CancelledMasterBallText`](SilphCo7F.md#silphco7fsilphworkerm2cancelledmasterballtext) |
| [`SilphCo7FSilphWorkerM3Text`](SilphCo7F.md#silphco7fsilphworkerm3itwouldbebadtext) | 366–371 | Check `EVENT_BEAT_SILPH_CO_GIOVANNI` → initially set: `.saved_silph` · Text [`_SilphCo7FSilphWorkerM3ItWouldBeBadText`](SilphCo7F.md#silphco7fsilphworkerm3itwouldbebadtext) |
| `SilphCo7FSilphWorkerM3Text.saved_silph` | 373–374 | Text [`_SilphCo7FSilphWorkerM3YouChasedOffTeamRocketText`](SilphCo7F.md#silphco7fsilphworkerm3youchasedoffteamrockettext) |
| [`SilphCo7FSilphWorkerM4Text`](SilphCo7F.md#silphco7fsilphworkerm4itsreallydangerousheretext) | 387–392 | Check `EVENT_BEAT_SILPH_CO_GIOVANNI` → initially set: `.saved_silph` · Text [`_SilphCo7FSilphWorkerM4ItsReallyDangerousHereText`](SilphCo7F.md#silphco7fsilphworkerm4itsreallydangerousheretext) |
| `SilphCo7FSilphWorkerM4Text.saved_silph` | 394–395 | Text [`_SilphCo7FSilphWorkerM4SafeAtLastText`](SilphCo7F.md#silphco7fsilphworkerm4safeatlasttext) |
| [`SilphCo7FRivalText`](SilphCo7F.md#silphco7frivaltext) | 480–483 | Text [`_SilphCo7FRivalText`](SilphCo7F.md#silphco7frivaltext) |

## English dialogue

### SilphCo7FSilphWorkerM1HaveThisPokemonText

`_SilphCo7FSilphWorkerM1HaveThisPokemonText` · [text/SilphCo7F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L1) · `SilphCo7FSilphWorkerM1Text.HaveThisPokemonText`

~~~text
Oh! Hi! You're
not a ROCKET! You
came to save us?
Why, thank you!

I want you to
have this POKéMON
for saving us.
~~~

### SilphCo7FSilphWorkerM1LaprasDescriptionText

`_SilphCo7FSilphWorkerM1LaprasDescriptionText` · [text/SilphCo7F.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L12) · `SilphCo7FSilphWorkerM1Text.LaprasDescriptionText`

~~~text
It's LAPRAS. It's
very intelligent.

We kept it in our
lab, but it will
be much better
off with you!

I think you will
be a good trainer
for LAPRAS!

It's a good
swimmer. It'll
give you a lift!
~~~

### SilphCo7FSilphWorkerM1IsOurPresidentOkText

`_SilphCo7FSilphWorkerM1IsOurPresidentOkText` · [text/SilphCo7F.asm:30](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L30) · `SilphCo7FSilphWorkerM1Text.IsOurPresidentOkText`

~~~text
TEAM ROCKET's
BOSS went to the
boardroom! Is our
PRESIDENT OK?
~~~

### SilphCo7FSilphWorkerM1SavedText

`_SilphCo7FSilphWorkerM1SavedText` · [text/SilphCo7F.asm:37](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L37) · `SilphCo7FSilphWorkerM1Text.SavedText`

~~~text
Saved at last!
Thank you!
~~~

### SilphCo7FSilphWorkerM2AfterTheMasterBallText

`_SilphCo7FSilphWorkerM2AfterTheMasterBallText` · [text/SilphCo7F.asm:42](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L42) · `SilphCo7FSilphWorkerM2Text.AfterTheMasterBallText`

~~~text
TEAM ROCKET was
after the MASTER
BALL which will
catch any POKéMON!
~~~

### SilphCo7FSilphWorkerM2CancelledMasterBallText

`_SilphCo7FSilphWorkerM2CancelledMasterBallText` · [text/SilphCo7F.asm:49](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L49) · `SilphCo7FSilphWorkerM2Text.CancelledTheMasterBallText`

~~~text
We canceled the
MASTER BALL
project because
of TEAM ROCKET.
~~~

### SilphCo7FSilphWorkerM3ItWouldBeBadText

`_SilphCo7FSilphWorkerM3ItWouldBeBadText` · [text/SilphCo7F.asm:56](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L56) · `SilphCo7FSilphWorkerM3Text.ItWouldBeBadText`

~~~text
It would be bad
if TEAM ROCKET
took over SILPH
or our POKéMON!
~~~

### SilphCo7FSilphWorkerM3YouChasedOffTeamRocketText

`_SilphCo7FSilphWorkerM3YouChasedOffTeamRocketText` · [text/SilphCo7F.asm:63](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L63) · `SilphCo7FSilphWorkerM3Text.YouChasedOffTeamRocketText`

~~~text
Wow! You chased
off TEAM ROCKET
all by yourself?
~~~

### SilphCo7FSilphWorkerM4ItsReallyDangerousHereText

`_SilphCo7FSilphWorkerM4ItsReallyDangerousHereText` · [text/SilphCo7F.asm:69](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L69) · `SilphCo7FSilphWorkerM4Text.ItsReallyDangerousHereText`

~~~text
You! It's really
dangerous here!
You came to save
me? You can't!
~~~

### SilphCo7FSilphWorkerM4SafeAtLastText

`_SilphCo7FSilphWorkerM4SafeAtLastText` · [text/SilphCo7F.asm:76](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L76) · `SilphCo7FSilphWorkerM4Text.SafeAtLastText`

~~~text
Safe at last!
Oh thank you!
~~~

### SilphCo7FRocket1BattleText

`_SilphCo7FRocket1BattleText` · [text/SilphCo7F.asm:81](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L81) · `SilphCo7FRocket1BattleText`

~~~text
Oh ho! I smell a
little rat!
~~~

### SilphCo7FRocket1EndBattleText

`_SilphCo7FRocket1EndBattleText` · [text/SilphCo7F.asm:86](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L86) · `SilphCo7FRocket1EndBattleText`

~~~text
Lights
out!
~~~

### SilphCo7FRocket1AfterBattleText

`_SilphCo7FRocket1AfterBattleText` · [text/SilphCo7F.asm:91](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L91) · `SilphCo7FRocket1AfterBattleText`

~~~text
You won't find my
BOSS by just
scurrying around!
~~~

### SilphCo7FScientistBattleText

`_SilphCo7FScientistBattleText` · [text/SilphCo7F.asm:97](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L97) · `SilphCo7FScientistBattleText`

~~~text
Heheh!

You mistook me for
a SILPH worker?
~~~

### SilphCo7FScientistEndBattleText

`_SilphCo7FScientistEndBattleText` · [text/SilphCo7F.asm:104](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L104) · `SilphCo7FScientistEndBattleText`

~~~text
I'm
done!
~~~

### SilphCo7FScientistAfterBattleText

`_SilphCo7FScientistAfterBattleText` · [text/SilphCo7F.asm:109](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L109) · `SilphCo7FScientistAfterBattleText`

~~~text
Despite your age,
you are a skilled
trainer!
~~~

### SilphCo7FRocket2BattleText

`_SilphCo7FRocket2BattleText` · [text/SilphCo7F.asm:115](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L115) · `SilphCo7FRocket2BattleText`

~~~text
I am one of the 4
ROCKET BROTHERS!
~~~

### SilphCo7FRocket2EndBattleText

`_SilphCo7FRocket2EndBattleText` · [text/SilphCo7F.asm:120](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L120) · `SilphCo7FRocket2EndBattleText`

~~~text
Aack!
Brothers, I lost!
~~~

### SilphCo7FRocket2AfterBattleText

`_SilphCo7FRocket2AfterBattleText` · [text/SilphCo7F.asm:125](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L125) · `SilphCo7FRocket2AfterBattleText`

~~~text
Doesn't matter.
My brothers will
repay the favor!
~~~

### SilphCo7FRocket3BattleText

`_SilphCo7FRocket3BattleText` · [text/SilphCo7F.asm:131](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L131) · `SilphCo7FRocket3BattleText`

~~~text
A child intruder?
That must be you!
~~~

### SilphCo7FRocket3EndBattleText

`_SilphCo7FRocket3EndBattleText` · [text/SilphCo7F.asm:136](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L136) · `SilphCo7FRocket3EndBattleText`

~~~text
Fine!
I lost!
~~~

### SilphCo7FRocket3AfterBattleText

`_SilphCo7FRocket3AfterBattleText` · [text/SilphCo7F.asm:141](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L141) · `SilphCo7FRocket3AfterBattleText`

~~~text
Go on home
before my BOSS
gets ticked off!
~~~

### SilphCo7FRivalText

`_SilphCo7FRivalText` · [text/SilphCo7F.asm:147](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L147) · `SilphCo7FRivalText.Text`

~~~text
<RIVAL>: What
kept you <PLAYER>?
~~~

### SilphCo7FRivalWaitedHereText

`_SilphCo7FRivalWaitedHereText` · [text/SilphCo7F.asm:152](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L152) · `SilphCo7FRivalWaitedHereText`

~~~text
<RIVAL>: Hahaha!
I thought you'd
turn up if I
waited here!

I guess TEAM
ROCKET slowed you
down! Not that I
care!

I saw you in
SAFFRON, so I
decided to see if
you got better!
~~~

### SilphCo7FRivalDefeatedText

`_SilphCo7FRivalDefeatedText` · [text/SilphCo7F.asm:169](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L169) · `SilphCo7FRivalDefeatedText`

~~~text
Oh ho!
So, you are ready
for BOSS ROCKET!
~~~

### SilphCo7FRivalVictoryText

`_SilphCo7FRivalVictoryText` · [text/SilphCo7F.asm:175](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L175) · `SilphCo7FRivalVictoryText`

~~~text
<RIVAL>: How can
I put this?

You're not good
enough to play
with us big boys!
~~~

### SilphCo7FRivalGoodLuckToYouText

`_SilphCo7FRivalGoodLuckToYouText` · [text/SilphCo7F.asm:184](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L184) · `SilphCo7FRivalGoodLuckToYouText`

~~~text
Well, <PLAYER>!

I'm moving on up
and ahead!

By checking my
POKéDEX, I'm
starting to see
what's strong and
how they evolve!

I'm going to the
POKéMON LEAGUE
to boot out the
ELITE FOUR!

I'll become the
world's most
powerful trainer!

<PLAYER>, well
good luck to you!
Don't sweat it!
Smell ya!
~~~

## Exits and connections

Sources · `data/maps/objects/SilphCo7F.asm` and `data/maps/headers/SilphCo7F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 16, 0 | [SilphCo8F](SilphCo8F.md) | 2 |
| 2 | 22, 0 | [SilphCo6F](SilphCo6F.md) | 1 |
| 3 | 18, 0 | [SilphCoElevator](SilphCoElevator.md) | 1 |
| 4 | 5, 7 | [SilphCo11F](SilphCo11F.md) | 4 |
| 5 | 5, 3 | [SilphCo3F](SilphCo3F.md) | 9 |
| 6 | 21, 15 | [SilphCo5F](SilphCo5F.md) | 4 |

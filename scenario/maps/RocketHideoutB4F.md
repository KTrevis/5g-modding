# RocketHideoutB4F

[Celadon City](../celadon.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 25, 3 | `ROCKETHIDEOUTB4F_GIOVANNI` · initially visible (`TOGGLE_ROCKET_HIDEOUT_B4F_GIOVANNI`) | Stationary, facing south | `TEXT_ROCKETHIDEOUTB4F_GIOVANNI` | [`RocketHideoutB4FGiovanniText`](RocketHideoutB4F.md#rockethideoutb4fgiovanniimpressedyougotheretext) |
| 23, 12 | `ROCKETHIDEOUTB4F_ROCKET1` | Stationary, facing south | `TEXT_ROCKETHIDEOUTB4F_ROCKET1` | `RocketHideoutB4FRocket1Text` |
| 26, 12 | `ROCKETHIDEOUTB4F_ROCKET2` | Stationary, facing south | `TEXT_ROCKETHIDEOUTB4F_ROCKET2` | `RocketHideoutB4FRocket2Text` |
| 11, 2 | `ROCKETHIDEOUTB4F_ROCKET3` | Stationary, facing south | `TEXT_ROCKETHIDEOUTB4F_ROCKET3` | `RocketHideoutB4FRocket3Text` |
| 10, 12 | `ROCKETHIDEOUTB4F_HP_UP` · initially visible (`TOGGLE_ROCKET_HIDEOUT_B4F_ITEM_1`) · item `HP_UP` | Stationary, any direction | `TEXT_ROCKETHIDEOUTB4F_HP_UP` | `PickUpItemText` |
| 9, 4 | `ROCKETHIDEOUTB4F_TM_RAZOR_WIND` · initially visible (`TOGGLE_ROCKET_HIDEOUT_B4F_ITEM_2`) · item `TM_RAZOR_WIND` | Stationary, any direction | `TEXT_ROCKETHIDEOUTB4F_TM_RAZOR_WIND` | `PickUpItemText` |
| 12, 20 | `ROCKETHIDEOUTB4F_IRON` · initially visible (`TOGGLE_ROCKET_HIDEOUT_B4F_ITEM_3`) · item `IRON` | Stationary, any direction | `TEXT_ROCKETHIDEOUTB4F_IRON` | `PickUpItemText` |
| 25, 2 | `ROCKETHIDEOUTB4F_SILPH_SCOPE` · initially hidden (`TOGGLE_ROCKET_HIDEOUT_B4F_ITEM_4`) · item `SILPH_SCOPE` | Stationary, any direction | `TEXT_ROCKETHIDEOUTB4F_SILPH_SCOPE` | `PickUpItemText` |
| 10, 2 | `ROCKETHIDEOUTB4F_LIFT_KEY` · initially hidden (`TOGGLE_ROCKET_HIDEOUT_B4F_ITEM_5`) · item `LIFT_KEY` | Stationary, any direction | `TEXT_ROCKETHIDEOUTB4F_LIFT_KEY` | `PickUpItemText` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `ROCKETHIDEOUTB4F_GIOVANNI` | `OPP_GIOVANNI` 1 | Onix 25, Rhyhorn 24, Kangaskhan 29 |
| `ROCKETHIDEOUTB4F_ROCKET1` | `OPP_ROCKET` 16 | Sandshrew 23, Ekans 23, Sandslash 23 |
| `ROCKETHIDEOUTB4F_ROCKET2` | `OPP_ROCKET` 17 | Ekans 23, Sandshrew 23, Arbok 23 |
| `ROCKETHIDEOUTB4F_ROCKET3` | `OPP_ROCKET` 18 | Koffing 21, Zubat 21 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `ROCKETHIDEOUTB4F_ROCKET1` | 0 | `EVENT_BEAT_ROCKET_HIDEOUT_4_TRAINER_0` | [`RocketHideoutB4FRocket1BattleText`](RocketHideoutB4F.md#rockethideoutb4frocket1battletext) | [`RocketHideoutB4FRocket1EndBattleText`](RocketHideoutB4F.md#rockethideoutb4frocket1endbattletext) | [`RocketHideoutB4FRocket1AfterBattleText`](RocketHideoutB4F.md#rockethideoutb4frocket1afterbattletext) |
| `ROCKETHIDEOUTB4F_ROCKET2` | 0 | `EVENT_BEAT_ROCKET_HIDEOUT_4_TRAINER_1` | [`RocketHideoutB4FRocket2BattleText`](RocketHideoutB4F.md#rockethideoutb4frocket2battletext) | [`RocketHideoutB4FRocket2EndBattleText`](RocketHideoutB4F.md#rockethideoutb4frocket2endbattletext) | [`RocketHideoutB4FRocket2AfterBattleText`](RocketHideoutB4F.md#rockethideoutb4frocket2afterbattletext) |
| `ROCKETHIDEOUTB4F_ROCKET3` | 1 | `EVENT_BEAT_ROCKET_HIDEOUT_4_TRAINER_2` | [`RocketHideoutB4FRocket3BattleText`](RocketHideoutB4F.md#rockethideoutb4frocket3battletext) | [`RocketHideoutB4FRocket3EndBattleText`](RocketHideoutB4F.md#rockethideoutb4frocket3endbattletext) | [`RocketHideoutB4FRocket3AfterBattleText`](RocketHideoutB4F.md#rockethideoutb4frocket3afterbattletext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 25, 1 | `HiddenItems` | `SUPER_POTION` |

## Conditions and sequence

### `scripts/RocketHideoutB4F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `RocketHideoutB4F_Script` | 2–9 | To `RocketHideoutB4FDoorCallbackScript` |
| `RocketHideoutB4FDoorCallbackScript` | 12–21 | Check `EVENT_ROCKET_HIDEOUT_4_DOOR_UNLOCKED` → initially set: `.door_already_unlocked` · Check `EVENT_BEAT_ROCKET_HIDEOUT_4_TRAINER_0` and `EVENT_BEAT_ROCKET_HIDEOUT_4_TRAINER_1` → both: `.unlock_door` · To `.set_block` |
| `RocketHideoutB4FDoorCallbackScript.unlock_door` | 23–25 | Set `EVENT_ROCKET_HIDEOUT_4_DOOR_UNLOCKED` |
| `RocketHideoutB4FDoorCallbackScript.set_block` | 29–31 | Edit decor |
| `RocketHideoutB4FBeatGiovanniScript` | 48–74 | Compare `wIsInBattle` to `LOST_BATTLE` → equal: `RocketHideoutB4FSetDefaultScript` · Set `EVENT_BEAT_ROCKET_HIDEOUT_GIOVANNI` · Text [`_RocketHideoutB4FGiovanniHopeWeMeetAgainText`](RocketHideoutB4F.md#rockethideoutb4fgiovannihopewemeetagaintext) · Hide `TOGGLE_ROCKET_HIDEOUT_B4F_GIOVANNI` · Show `TOGGLE_ROCKET_HIDEOUT_B4F_ITEM_4` · Next → `CheckFightingMapTrainers` |
| `RocketHideout4TrainerHeader0` | 92 | `EVENT_BEAT_ROCKET_HIDEOUT_4_TRAINER_0` · range 0 · opening, defeat, after battle → [`_RocketHideoutB4FRocket1BattleText`](RocketHideoutB4F.md#rockethideoutb4frocket1battletext) / [`_RocketHideoutB4FRocket1EndBattleText`](RocketHideoutB4F.md#rockethideoutb4frocket1endbattletext) / [`_RocketHideoutB4FRocket1AfterBattleText`](RocketHideoutB4F.md#rockethideoutb4frocket1afterbattletext) |
| `RocketHideout4TrainerHeader1` | 94 | `EVENT_BEAT_ROCKET_HIDEOUT_4_TRAINER_1` · range 0 · opening, defeat, after battle → [`_RocketHideoutB4FRocket2BattleText`](RocketHideoutB4F.md#rockethideoutb4frocket2battletext) / [`_RocketHideoutB4FRocket2EndBattleText`](RocketHideoutB4F.md#rockethideoutb4frocket2endbattletext) / [`_RocketHideoutB4FRocket2AfterBattleText`](RocketHideoutB4F.md#rockethideoutb4frocket2afterbattletext) |
| `RocketHideout4TrainerHeader2` | 96–97 | `EVENT_BEAT_ROCKET_HIDEOUT_4_TRAINER_2` · range 1 · opening, defeat, after battle → [`_RocketHideoutB4FRocket3BattleText`](RocketHideoutB4F.md#rockethideoutb4frocket3battletext) / [`_RocketHideoutB4FRocket3EndBattleText`](RocketHideoutB4F.md#rockethideoutb4frocket3endbattletext) / [`RocketHideoutB4FRocket3AfterBattleText`](RocketHideoutB4F.md#rockethideoutb4frocket3afterbattletext) |
| [`RocketHideoutB4FGiovanniText`](RocketHideoutB4F.md#rockethideoutb4fgiovanniimpressedyougotheretext) | 100–120 | Check `EVENT_BEAT_ROCKET_HIDEOUT_GIOVANNI` → initially set: `.beat_giovanni` · Text [`_RocketHideoutB4FGiovanniImpressedYouGotHereText`](RocketHideoutB4F.md#rockethideoutb4fgiovanniimpressedyougotheretext) · Text [`_RocketHideoutB4FGiovanniWhatCannotBeText`](RocketHideoutB4F.md#rockethideoutb4fgiovanniwhatcannotbetext) · Engage in the fight · Next → `RocketHideoutB4FBeatGiovanniScript` |
| `RocketHideoutB4FGiovanniText.beat_giovanni` | 122–123 | Text [`_RocketHideoutB4FGiovanniHopeWeMeetAgainText`](RocketHideoutB4F.md#rockethideoutb4fgiovannihopewemeetagaintext) |
| [`RocketHideoutB4FRocket3AfterBattleText`](RocketHideoutB4F.md#rockethideoutb4frocket3afterbattletext) | 190–197 | Text [`_RocketHideoutB4FRocket3AfterBattleText`](RocketHideoutB4F.md#rockethideoutb4frocket3afterbattletext) · Check, then set `EVENT_ROCKET_DROPPED_LIFT_KEY` → initially set: `.done` · Show `TOGGLE_ROCKET_HIDEOUT_B4F_ITEM_5` |

## English dialogue

### RocketHideoutB4FGiovanniImpressedYouGotHereText

`_RocketHideoutB4FGiovanniImpressedYouGotHereText` · [text/RocketHideoutB4F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB4F.asm#L1) · `RocketHideoutB4FGiovanniText.ImpressedYouGotHereText`

~~~text
So! I must say, I
am impressed you
got here!
~~~

### RocketHideoutB4FGiovanniWhatCannotBeText

`_RocketHideoutB4FGiovanniWhatCannotBeText` · [text/RocketHideoutB4F.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB4F.asm#L7) · `RocketHideoutB4FGiovanniText.WhatCannotBeText`

~~~text
WHAT!
This cannot be!
~~~

### RocketHideoutB4FGiovanniHopeWeMeetAgainText

`_RocketHideoutB4FGiovanniHopeWeMeetAgainText` · [text/RocketHideoutB4F.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB4F.asm#L12) · `RocketHideoutB4FGiovanniHopeWeMeetAgainText`

~~~text
I see that you
raise POKéMON
with utmost care.

A child like you
would never
understand what I
hope to achieve.

I shall step
aside this time!

I hope we meet
again...
~~~

### RocketHideoutB4FRocket1BattleText

`_RocketHideoutB4FRocket1BattleText` · [text/RocketHideoutB4F.asm:29](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB4F.asm#L29) · `RocketHideoutB4FRocket1BattleText`

~~~text
I know you! You
ruined our plans
at MT.MOON!
~~~

### RocketHideoutB4FRocket1EndBattleText

`_RocketHideoutB4FRocket1EndBattleText` · [text/RocketHideoutB4F.asm:35](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB4F.asm#L35) · `RocketHideoutB4FRocket1EndBattleText`

~~~text
Burned
again!
~~~

### RocketHideoutB4FRocket1AfterBattleText

`_RocketHideoutB4FRocket1AfterBattleText` · [text/RocketHideoutB4F.asm:40](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB4F.asm#L40) · `RocketHideoutB4FRocket1AfterBattleText`

~~~text
Do you have
something against
TEAM ROCKET?
~~~

### RocketHideoutB4FRocket2BattleText

`_RocketHideoutB4FRocket2BattleText` · [text/RocketHideoutB4F.asm:46](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB4F.asm#L46) · `RocketHideoutB4FRocket2BattleText`

~~~text
How can you not
see the beauty of
our evil?
~~~

### RocketHideoutB4FRocket2EndBattleText

`_RocketHideoutB4FRocket2EndBattleText` · [text/RocketHideoutB4F.asm:52](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB4F.asm#L52) · `RocketHideoutB4FRocket2EndBattleText`

~~~text
Ayaya!
~~~

### RocketHideoutB4FRocket2AfterBattleText

`_RocketHideoutB4FRocket2AfterBattleText` · [text/RocketHideoutB4F.asm:56](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB4F.asm#L56) · `RocketHideoutB4FRocket2AfterBattleText`

~~~text
BOSS! I'm sorry I
failed you!
~~~

### RocketHideoutB4FRocket3BattleText

`_RocketHideoutB4FRocket3BattleText` · [text/RocketHideoutB4F.asm:61](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB4F.asm#L61) · `RocketHideoutB4FRocket3BattleText`

~~~text
The elevator
doesn't work? Who
has the LIFT KEY?
~~~

### RocketHideoutB4FRocket3EndBattleText

`_RocketHideoutB4FRocket3EndBattleText` · [text/RocketHideoutB4F.asm:67](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB4F.asm#L67) · `RocketHideoutB4FRocket3EndBattleText`

~~~text
No!
~~~

### RocketHideoutB4FRocket3AfterBattleText

`_RocketHideoutB4FRocket3AfterBattleText` · [text/RocketHideoutB4F.asm:71](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB4F.asm#L71) · `RocketHideoutB4FRocket3AfterBattleText.Text`

~~~text
Oh no! I dropped
the LIFT KEY!
~~~

## Exits and connections

Sources · `data/maps/objects/RocketHideoutB4F.asm` and `data/maps/headers/RocketHideoutB4F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 19, 10 | [RocketHideoutB3F](RocketHideoutB3F.md) | 2 |
| 2 | 24, 15 | [RocketHideoutElevator](RocketHideoutElevator.md) | 1 |
| 3 | 25, 15 | [RocketHideoutElevator](RocketHideoutElevator.md) | 2 |

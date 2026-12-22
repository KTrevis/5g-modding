# RocketHideoutB1F

[Celadon City](../celadon.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 26, 8 | `ROCKETHIDEOUTB1F_ROCKET1` | Stationary, facing west | `TEXT_ROCKETHIDEOUTB1F_ROCKET1` | `RocketHideoutB1FRocket1Text` |
| 12, 6 | `ROCKETHIDEOUTB1F_ROCKET2` | Stationary, facing east | `TEXT_ROCKETHIDEOUTB1F_ROCKET2` | `RocketHideoutB1FRocket2Text` |
| 18, 17 | `ROCKETHIDEOUTB1F_ROCKET3` | Stationary, facing south | `TEXT_ROCKETHIDEOUTB1F_ROCKET3` | `RocketHideoutB1FRocket3Text` |
| 15, 25 | `ROCKETHIDEOUTB1F_ROCKET4` | Stationary, facing east | `TEXT_ROCKETHIDEOUTB1F_ROCKET4` | `RocketHideoutB1FRocket4Text` |
| 28, 18 | `ROCKETHIDEOUTB1F_ROCKET5` | Stationary, facing west | `TEXT_ROCKETHIDEOUTB1F_ROCKET5` | `RocketHideoutB1FRocket5Text` |
| 11, 14 | `ROCKETHIDEOUTB1F_ESCAPE_ROPE` · initially visible (`TOGGLE_ROCKET_HIDEOUT_B1F_ITEM_1`) · item `ESCAPE_ROPE` | Stationary, any direction | `TEXT_ROCKETHIDEOUTB1F_ESCAPE_ROPE` | `PickUpItemText` |
| 9, 17 | `ROCKETHIDEOUTB1F_HYPER_POTION` · initially visible (`TOGGLE_ROCKET_HIDEOUT_B1F_ITEM_2`) · item `HYPER_POTION` | Stationary, any direction | `TEXT_ROCKETHIDEOUTB1F_HYPER_POTION` | `PickUpItemText` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `ROCKETHIDEOUTB1F_ROCKET1` | `OPP_ROCKET` 8 | Drowzee 21, Machop 21 |
| `ROCKETHIDEOUTB1F_ROCKET2` | `OPP_ROCKET` 9 | Raticate 21, Raticate 21 |
| `ROCKETHIDEOUTB1F_ROCKET3` | `OPP_ROCKET` 10 | Grimer 20, Koffing 20, Koffing 20 |
| `ROCKETHIDEOUTB1F_ROCKET4` | `OPP_ROCKET` 11 | Rattata 19, Raticate 19, Raticate 19, Rattata 19 |
| `ROCKETHIDEOUTB1F_ROCKET5` | `OPP_ROCKET` 12 | Grimer 22, Koffing 22 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `ROCKETHIDEOUTB1F_ROCKET1` | 3 | `EVENT_BEAT_ROCKET_HIDEOUT_1_TRAINER_0` | [`RocketHideoutB1FRocket1BattleText`](RocketHideoutB1F.md#rockethideoutb1frocket1battletext) | [`RocketHideoutB1FRocket1EndBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket1endbattletext) | [`RocketHideoutB1FRocket1AfterBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket1afterbattletext) |
| `ROCKETHIDEOUTB1F_ROCKET2` | 2 | `EVENT_BEAT_ROCKET_HIDEOUT_1_TRAINER_1` | [`RocketHideoutB1FRocket2BattleText`](RocketHideoutB1F.md#rockethideoutb1frocket2battletext) | [`RocketHideoutB1FRocket2EndBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket2endbattletext) | [`RocketHideoutB1FRocket2AfterBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket2afterbattletext) |
| `ROCKETHIDEOUTB1F_ROCKET3` | 2 | `EVENT_BEAT_ROCKET_HIDEOUT_1_TRAINER_2` | [`RocketHideoutB1FRocket3BattleText`](RocketHideoutB1F.md#rockethideoutb1frocket3battletext) | [`RocketHideoutB1FRocket3EndBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket3endbattletext) | [`RocketHideoutB1FRocket3AfterBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket3afterbattletext) |
| `ROCKETHIDEOUTB1F_ROCKET4` | 3 | `EVENT_BEAT_ROCKET_HIDEOUT_1_TRAINER_3` | [`RocketHideoutB1FRocket4BattleText`](RocketHideoutB1F.md#rockethideoutb1frocket4battletext) | [`RocketHideoutB1FRocket4EndBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket4endbattletext) | [`RocketHideoutB1FRocket4AfterBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket4afterbattletext) |
| `ROCKETHIDEOUTB1F_ROCKET5` | 3 | `EVENT_BEAT_ROCKET_HIDEOUT_1_TRAINER_4` | [`RocketHideoutB1FRocket5BattleText`](RocketHideoutB1F.md#rockethideoutb1frocket5battletext) | [`RocketHideoutB1FRocket5EndBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket5endbattletext) | [`RocketHideoutB1FRocket5AfterBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket5afterbattletext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 21, 15 | `HiddenItems` | `PP_UP` |

## Conditions and sequence

### `scripts/RocketHideoutB1F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `RocketHideoutB1F_Script` | 2–9 | To `RocketHideoutB1FDoorCallbackScript` |
| `RocketHideoutB1FDoorCallbackScript` | 12–21 | Check `EVENT_ENTERED_ROCKET_HIDEOUT` → initially set: `.door_open` · Check `EVENT_BEAT_ROCKET_HIDEOUT_1_TRAINER_4` → initially set: `.play_sound_door_open` · To `.set_door_block` |
| `RocketHideoutB1FDoorCallbackScript.play_sound_door_open` | 23–26 | Check `EVENT_ENTERED_ROCKET_HIDEOUT` |
| `RocketHideoutB1FDoorCallbackScript.set_door_block` | 30–32 | Edit decor |
| `RocketHideout1TrainerHeader0` | 53 | `EVENT_BEAT_ROCKET_HIDEOUT_1_TRAINER_0` · range 3 · opening, defeat, after battle → [`_RocketHideoutB1FRocket1BattleText`](RocketHideoutB1F.md#rockethideoutb1frocket1battletext) / [`_RocketHideoutB1FRocket1EndBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket1endbattletext) / [`_RocketHideoutB1FRocket1AfterBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket1afterbattletext) |
| `RocketHideout1TrainerHeader1` | 55 | `EVENT_BEAT_ROCKET_HIDEOUT_1_TRAINER_1` · range 2 · opening, defeat, after battle → [`_RocketHideoutB1FRocket2BattleText`](RocketHideoutB1F.md#rockethideoutb1frocket2battletext) / [`_RocketHideoutB1FRocket2EndBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket2endbattletext) / [`_RocketHideoutB1FRocket2AfterBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket2afterbattletext) |
| `RocketHideout1TrainerHeader2` | 57 | `EVENT_BEAT_ROCKET_HIDEOUT_1_TRAINER_2` · range 2 · opening, defeat, after battle → [`_RocketHideoutB1FRocket3BattleText`](RocketHideoutB1F.md#rockethideoutb1frocket3battletext) / [`_RocketHideoutB1FRocket3EndBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket3endbattletext) / [`_RocketHideoutB1FRocket3AfterBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket3afterbattletext) |
| `RocketHideout1TrainerHeader3` | 59 | `EVENT_BEAT_ROCKET_HIDEOUT_1_TRAINER_3` · range 3 · opening, defeat, after battle → [`_RocketHideoutB1FRocket4BattleText`](RocketHideoutB1F.md#rockethideoutb1frocket4battletext) / [`_RocketHideoutB1FRocket4EndBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket4endbattletext) / [`_RocketHideoutB1FRocket4AfterBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket4afterbattletext) |
| `RocketHideout1TrainerHeader4` | 61–62 | `EVENT_BEAT_ROCKET_HIDEOUT_1_TRAINER_4` · range 3 · opening, defeat, after battle → [`_RocketHideoutB1FRocket5BattleText`](RocketHideoutB1F.md#rockethideoutb1frocket5battletext) / [`_RocketHideoutB1FRocket5EndBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket5endbattletext) / [`_RocketHideoutB1FRocket5AfterBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket5afterbattletext) |
| [`RocketHideoutB1FRocket5EndBattleText`](RocketHideoutB1F.md#rockethideoutb1frocket5endbattletext) | 95–99 | Set `EVENT_BEAT_ROCKET_HIDEOUT_1_TRAINER_4` |

## English dialogue

### RocketHideoutB1FRocket5EndBattleText

`_RocketHideoutB1FRocket5EndBattleText` · [text/RocketHideoutB1F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB1F.asm#L1) · `RocketHideoutB1FRocket5EndBattleText`

~~~text
Why...?
~~~

### RocketHideoutB1FRocket1BattleText

`_RocketHideoutB1FRocket1BattleText` · [text/RocketHideoutB1F.asm:5](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB1F.asm#L5) · `RocketHideoutB1FRocket1BattleText`

~~~text
Who are you? How
did you get here?
~~~

### RocketHideoutB1FRocket1EndBattleText

`_RocketHideoutB1FRocket1EndBattleText` · [text/RocketHideoutB1F.asm:10](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB1F.asm#L10) · `RocketHideoutB1FRocket1EndBattleText`

~~~text
Oww!
Beaten!
~~~

### RocketHideoutB1FRocket1AfterBattleText

`_RocketHideoutB1FRocket1AfterBattleText` · [text/RocketHideoutB1F.asm:15](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB1F.asm#L15) · `RocketHideoutB1FRocket1AfterBattleText`

~~~text
Are you dissing
TEAM ROCKET?
~~~

### RocketHideoutB1FRocket2BattleText

`_RocketHideoutB1FRocket2BattleText` · [text/RocketHideoutB1F.asm:20](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB1F.asm#L20) · `RocketHideoutB1FRocket2BattleText`

~~~text
You broke into
our operation?
~~~

### RocketHideoutB1FRocket2EndBattleText

`_RocketHideoutB1FRocket2EndBattleText` · [text/RocketHideoutB1F.asm:25](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB1F.asm#L25) · `RocketHideoutB1FRocket2EndBattleText`

~~~text
Burnt!
~~~

### RocketHideoutB1FRocket2AfterBattleText

`_RocketHideoutB1FRocket2AfterBattleText` · [text/RocketHideoutB1F.asm:29](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB1F.asm#L29) · `RocketHideoutB1FRocket2AfterBattleText`

~~~text
You're not going
to get away with
this, brat!
~~~

### RocketHideoutB1FRocket3BattleText

`_RocketHideoutB1FRocket3BattleText` · [text/RocketHideoutB1F.asm:35](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB1F.asm#L35) · `RocketHideoutB1FRocket3BattleText`

~~~text
Intruder alert!
~~~

### RocketHideoutB1FRocket3EndBattleText

`_RocketHideoutB1FRocket3EndBattleText` · [text/RocketHideoutB1F.asm:39](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB1F.asm#L39) · `RocketHideoutB1FRocket3EndBattleText`

~~~text
I
can't do it!
~~~

### RocketHideoutB1FRocket3AfterBattleText

`_RocketHideoutB1FRocket3AfterBattleText` · [text/RocketHideoutB1F.asm:44](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB1F.asm#L44) · `RocketHideoutB1FRocket3AfterBattleText`

~~~text
SILPH SCOPE?
I don't know
where it is!
~~~

### RocketHideoutB1FRocket4BattleText

`_RocketHideoutB1FRocket4BattleText` · [text/RocketHideoutB1F.asm:50](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB1F.asm#L50) · `RocketHideoutB1FRocket4BattleText`

~~~text
Why did you come
here?
~~~

### RocketHideoutB1FRocket4EndBattleText

`_RocketHideoutB1FRocket4EndBattleText` · [text/RocketHideoutB1F.asm:55](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB1F.asm#L55) · `RocketHideoutB1FRocket4EndBattleText`

~~~text
This
won't do!
~~~

### RocketHideoutB1FRocket4AfterBattleText

`_RocketHideoutB1FRocket4AfterBattleText` · [text/RocketHideoutB1F.asm:60](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB1F.asm#L60) · `RocketHideoutB1FRocket4AfterBattleText`

~~~text
OK, I'll talk!
Take the elevator
to see my BOSS!
~~~

### RocketHideoutB1FRocket5BattleText

`_RocketHideoutB1FRocket5BattleText` · [text/RocketHideoutB1F.asm:66](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB1F.asm#L66) · `RocketHideoutB1FRocket5BattleText`

~~~text
Are you lost, you
little rat?
~~~

### RocketHideoutB1FRocket5AfterBattleText

`_RocketHideoutB1FRocket5AfterBattleText` · [text/RocketHideoutB1F.asm:71](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB1F.asm#L71) · `RocketHideoutB1FRocket5AfterBattleText`

~~~text
Uh-oh, that fight
opened the door!
~~~

## Exits and connections

Sources · `data/maps/objects/RocketHideoutB1F.asm` and `data/maps/headers/RocketHideoutB1F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 23, 2 | [RocketHideoutB2F](RocketHideoutB2F.md) | 1 |
| 2 | 21, 2 | [GameCorner](GameCorner.md) | 3 |
| 3 | 24, 19 | [RocketHideoutElevator](RocketHideoutElevator.md) | 1 |
| 4 | 21, 24 | [RocketHideoutB2F](RocketHideoutB2F.md) | 4 |
| 5 | 25, 19 | [RocketHideoutElevator](RocketHideoutElevator.md) | 2 |

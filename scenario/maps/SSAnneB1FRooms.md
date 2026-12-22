# SSAnneB1FRooms

[Vermilion City](../vermilion.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 0, 13 | `SSANNEB1FROOMS_SAILOR1` | Stationary, facing south | `TEXT_SSANNEB1FROOMS_SAILOR1` | `SSAnneB1FRoomsSailor1Text` |
| 2, 11 | `SSANNEB1FROOMS_SAILOR2` | Stationary, facing south | `TEXT_SSANNEB1FROOMS_SAILOR2` | `SSAnneB1FRoomsSailor2Text` |
| 12, 3 | `SSANNEB1FROOMS_SAILOR3` | Stationary, facing west | `TEXT_SSANNEB1FROOMS_SAILOR3` | `SSAnneB1FRoomsSailor3Text` |
| 22, 2 | `SSANNEB1FROOMS_SAILOR4` | Stationary, facing south | `TEXT_SSANNEB1FROOMS_SAILOR4` | `SSAnneB1FRoomsSailor4Text` |
| 0, 2 | `SSANNEB1FROOMS_SAILOR5` | Stationary, facing east | `TEXT_SSANNEB1FROOMS_SAILOR5` | `SSAnneB1FRoomsSailor5Text` |
| 0, 4 | `SSANNEB1FROOMS_FISHER` | Stationary, facing east | `TEXT_SSANNEB1FROOMS_FISHER` | `SSAnneB1FRoomsFisherText` |
| 10, 13 | `SSANNEB1FROOMS_SUPER_NERD` | Stationary, facing east | `TEXT_SSANNEB1FROOMS_SUPER_NERD` | [`SSAnneB1FRoomsSuperNerdText`](SSAnneB1FRooms.md#ssanneb1froomssupernerdtext) |
| 11, 12 | `SSANNEB1FROOMS_MACHOKE` | Stationary, any direction | `TEXT_SSANNEB1FROOMS_MACHOKE` | [`SSAnneB1FRoomsMachokeText`](SSAnneB1FRooms.md#ssanneb1froomsmachoketext) |
| 20, 2 | `SSANNEB1FROOMS_ETHER` · initially visible (`TOGGLE_SS_ANNE_B1F_ROOMS_ITEM_1`) · item `ETHER` | Stationary, any direction | `TEXT_SSANNEB1FROOMS_ETHER` | `PickUpItemText` |
| 10, 2 | `SSANNEB1FROOMS_TM_REST` · initially visible (`TOGGLE_SS_ANNE_B1F_ROOMS_ITEM_2`) · item `TM_REST` | Stationary, any direction | `TEXT_SSANNEB1FROOMS_TM_REST` | `PickUpItemText` |
| 12, 11 | `SSANNEB1FROOMS_MAX_POTION` · initially visible (`TOGGLE_SS_ANNE_B1F_ROOMS_ITEM_3`) · item `MAX_POTION` | Stationary, any direction | `TEXT_SSANNEB1FROOMS_MAX_POTION` | `PickUpItemText` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `SSANNEB1FROOMS_SAILOR1` | `OPP_SAILOR` 3 | Shellder 21 |
| `SSANNEB1FROOMS_SAILOR2` | `OPP_SAILOR` 4 | Horsea 17, Shellder 17, Tentacool 17 |
| `SSANNEB1FROOMS_SAILOR3` | `OPP_SAILOR` 5 | Tentacool 18, Staryu 18 |
| `SSANNEB1FROOMS_SAILOR4` | `OPP_SAILOR` 6 | Horsea 17, Horsea 17, Horsea 17 |
| `SSANNEB1FROOMS_SAILOR5` | `OPP_SAILOR` 7 | Machop 20 |
| `SSANNEB1FROOMS_FISHER` | `OPP_FISHER` 2 | Tentacool 17, Staryu 17, Shellder 17 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `SSANNEB1FROOMS_SAILOR1` | 2 | `EVENT_BEAT_SS_ANNE_10_TRAINER_0` | [`SSAnneB1FRoomsSailor1BattleText`](SSAnneB1FRooms.md#ssanneb1froomssailor1battletext) | [`SSAnneB1FRoomsSailor1EndBattleText`](SSAnneB1FRooms.md#ssanneb1froomssailor1endbattletext) | [`SSAnneB1FRoomsSailor1AfterBattleText`](SSAnneB1FRooms.md#ssanneb1froomssailor1afterbattletext) |
| `SSANNEB1FROOMS_SAILOR2` | 3 | `EVENT_BEAT_SS_ANNE_10_TRAINER_1` | [`SSAnneB1FRoomsSailor2BattleText`](SSAnneB1FRooms.md#ssanneb1froomssailor2battletext) | [`SSAnneB1FRoomsSailor2EndBattleText`](SSAnneB1FRooms.md#ssanneb1froomssailor2endbattletext) | [`SSAnneB1FRoomsSailor2AfterBattleText`](SSAnneB1FRooms.md#ssanneb1froomssailor2afterbattletext) |
| `SSANNEB1FROOMS_SAILOR3` | 2 | `EVENT_BEAT_SS_ANNE_10_TRAINER_2` | [`SSAnneB1FRoomsSailor3BattleText`](SSAnneB1FRooms.md#ssanneb1froomssailor3battletext) | [`SSAnneB1FRoomsSailor3EndBattleText`](SSAnneB1FRooms.md#ssanneb1froomssailor3endbattletext) | [`SSAnneB1FRoomsSailor3AfterBattleText`](SSAnneB1FRooms.md#ssanneb1froomssailor3afterbattletext) |
| `SSANNEB1FROOMS_SAILOR4` | 2 | `EVENT_BEAT_SS_ANNE_10_TRAINER_3` | [`SSAnneB1FRoomsSailor4BattleText`](SSAnneB1FRooms.md#ssanneb1froomssailor4battletext) | [`SSAnneB1FRoomsSailor4EndBattleText`](SSAnneB1FRooms.md#ssanneb1froomssailor4endbattletext) | [`SSAnneB1FRoomsSailor4AfterBattleText`](SSAnneB1FRooms.md#ssanneb1froomssailor4afterbattletext) |
| `SSANNEB1FROOMS_SAILOR5` | 2 | `EVENT_BEAT_SS_ANNE_10_TRAINER_4` | [`SSAnneB1FRoomsSailor5BattleText`](SSAnneB1FRooms.md#ssanneb1froomssailor5battletext) | [`SSAnneB1FRoomsSailor5EndBattleText`](SSAnneB1FRooms.md#ssanneb1froomssailor5endbattletext) | [`SSAnneB1FRoomsSailor5AfterBattleText`](SSAnneB1FRooms.md#ssanneb1froomssailor5afterbattletext) |
| `SSANNEB1FROOMS_FISHER` | 3 | `EVENT_BEAT_SS_ANNE_10_TRAINER_5` | [`SSAnneB1FRoomsFisherBattleText`](SSAnneB1FRooms.md#ssanneb1froomsfisherbattletext) | [`SSAnneB1FRoomsFisherEndBattleText`](SSAnneB1FRooms.md#ssanneb1froomsfisherendbattletext) | [`SSAnneB1FRoomsFisherAfterBattleText`](SSAnneB1FRooms.md#ssanneb1froomsfisherafterbattletext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 3, 1 | `HiddenItems` | `HYPER_POTION` |

## Conditions and sequence

### `scripts/SSAnneB1FRooms.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `SSAnne10TrainerHeader0` | 33 | `EVENT_BEAT_SS_ANNE_10_TRAINER_0` · range 2 · opening, defeat, after battle → [`_SSAnneB1FRoomsSailor1BattleText`](SSAnneB1FRooms.md#ssanneb1froomssailor1battletext) / [`_SSAnneB1FRoomsSailor1EndBattleText`](SSAnneB1FRooms.md#ssanneb1froomssailor1endbattletext) / [`_SSAnneB1FRoomsSailor1AfterBattleText`](SSAnneB1FRooms.md#ssanneb1froomssailor1afterbattletext) |
| `SSAnne10TrainerHeader1` | 35 | `EVENT_BEAT_SS_ANNE_10_TRAINER_1` · range 3 · opening, defeat, after battle → [`_SSAnneB1FRoomsSailor2BattleText`](SSAnneB1FRooms.md#ssanneb1froomssailor2battletext) / [`_SSAnneB1FRoomsSailor2EndBattleText`](SSAnneB1FRooms.md#ssanneb1froomssailor2endbattletext) / [`_SSAnneB1FRoomsSailor2AfterBattleText`](SSAnneB1FRooms.md#ssanneb1froomssailor2afterbattletext) |
| `SSAnne10TrainerHeader2` | 37 | `EVENT_BEAT_SS_ANNE_10_TRAINER_2` · range 2 · opening, defeat, after battle → [`_SSAnneB1FRoomsSailor3BattleText`](SSAnneB1FRooms.md#ssanneb1froomssailor3battletext) / [`_SSAnneB1FRoomsSailor3EndBattleText`](SSAnneB1FRooms.md#ssanneb1froomssailor3endbattletext) / [`_SSAnneB1FRoomsSailor3AfterBattleText`](SSAnneB1FRooms.md#ssanneb1froomssailor3afterbattletext) |
| `SSAnne10TrainerHeader3` | 39 | `EVENT_BEAT_SS_ANNE_10_TRAINER_3` · range 2 · opening, defeat, after battle → [`_SSAnneB1FRoomsSailor4BattleText`](SSAnneB1FRooms.md#ssanneb1froomssailor4battletext) / [`_SSAnneB1FRoomsSailor4EndBattleText`](SSAnneB1FRooms.md#ssanneb1froomssailor4endbattletext) / [`_SSAnneB1FRoomsSailor4AfterBattleText`](SSAnneB1FRooms.md#ssanneb1froomssailor4afterbattletext) |
| `SSAnne10TrainerHeader4` | 41 | `EVENT_BEAT_SS_ANNE_10_TRAINER_4` · range 2 · opening, defeat, after battle → [`_SSAnneB1FRoomsSailor5BattleText`](SSAnneB1FRooms.md#ssanneb1froomssailor5battletext) / [`_SSAnneB1FRoomsSailor5EndBattleText`](SSAnneB1FRooms.md#ssanneb1froomssailor5endbattletext) / [`_SSAnneB1FRoomsSailor5AfterBattleText`](SSAnneB1FRooms.md#ssanneb1froomssailor5afterbattletext) |
| `SSAnne10TrainerHeader5` | 43–44 | `EVENT_BEAT_SS_ANNE_10_TRAINER_5` · range 3 · opening, defeat, after battle → [`_SSAnneB1FRoomsFisherBattleText`](SSAnneB1FRooms.md#ssanneb1froomsfisherbattletext) / [`_SSAnneB1FRoomsFisherEndBattleText`](SSAnneB1FRooms.md#ssanneb1froomsfisherendbattletext) / [`_SSAnneB1FRoomsFisherAfterBattleText`](SSAnneB1FRooms.md#ssanneb1froomsfisherafterbattletext) |

## English dialogue

### SSAnneB1FRoomsMachokeText

`_SSAnneB1FRoomsMachokeText` · [text/SSAnneB1FRooms.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneB1FRooms.asm#L1) · `SSAnneB1FRoomsMachokeText`

~~~text
MACHOKE: Gwoh!
Goggoh!
~~~

### SSAnneB1FRoomsSailor1BattleText

`_SSAnneB1FRoomsSailor1BattleText` · [text/SSAnneB1FRooms.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneB1FRooms.asm#L6) · `SSAnneB1FRoomsSailor1BattleText`

~~~text
You know what they
say about sailors
and fighting!
~~~

### SSAnneB1FRoomsSailor1EndBattleText

`_SSAnneB1FRoomsSailor1EndBattleText` · [text/SSAnneB1FRooms.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneB1FRooms.asm#L12) · `SSAnneB1FRoomsSailor1EndBattleText`

~~~text
Right!
Good fight, mate!
~~~

### SSAnneB1FRoomsSailor1AfterBattleText

`_SSAnneB1FRoomsSailor1AfterBattleText` · [text/SSAnneB1FRooms.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneB1FRooms.asm#L17) · `SSAnneB1FRoomsSailor1AfterBattleText`

~~~text
Haha! Want to be
a sailor, mate?
~~~

### SSAnneB1FRoomsSailor2BattleText

`_SSAnneB1FRoomsSailor2BattleText` · [text/SSAnneB1FRooms.asm:22](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneB1FRooms.asm#L22) · `SSAnneB1FRoomsSailor2BattleText`

~~~text
My sailor's pride
is at stake!
~~~

### SSAnneB1FRoomsSailor2EndBattleText

`_SSAnneB1FRoomsSailor2EndBattleText` · [text/SSAnneB1FRooms.asm:27](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneB1FRooms.asm#L27) · `SSAnneB1FRoomsSailor2EndBattleText`

~~~text
Your
spirit sank me!
~~~

### SSAnneB1FRoomsSailor2AfterBattleText

`_SSAnneB1FRoomsSailor2AfterBattleText` · [text/SSAnneB1FRooms.asm:32](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneB1FRooms.asm#L32) · `SSAnneB1FRoomsSailor2AfterBattleText`

~~~text
Did you see the
FISHING GURU in
VERMILION CITY?
~~~

### SSAnneB1FRoomsSailor3BattleText

`_SSAnneB1FRoomsSailor3BattleText` · [text/SSAnneB1FRooms.asm:38](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneB1FRooms.asm#L38) · `SSAnneB1FRoomsSailor3BattleText`

~~~text
Us sailors have
POKéMON too!
~~~

### SSAnneB1FRoomsSailor3EndBattleText

`_SSAnneB1FRoomsSailor3EndBattleText` · [text/SSAnneB1FRooms.asm:43](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneB1FRooms.asm#L43) · `SSAnneB1FRoomsSailor3EndBattleText`

~~~text
OK,
you're not bad.
~~~

### SSAnneB1FRoomsSailor3AfterBattleText

`_SSAnneB1FRoomsSailor3AfterBattleText` · [text/SSAnneB1FRooms.asm:48](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneB1FRooms.asm#L48) · `SSAnneB1FRoomsSailor3AfterBattleText`

~~~text
We caught all our
POKéMON while
out at sea!
~~~

### SSAnneB1FRoomsSailor4BattleText

`_SSAnneB1FRoomsSailor4BattleText` · [text/SSAnneB1FRooms.asm:54](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneB1FRooms.asm#L54) · `SSAnneB1FRoomsSailor4BattleText`

~~~text
I like feisty
kids like you!
~~~

### SSAnneB1FRoomsSailor4EndBattleText

`_SSAnneB1FRoomsSailor4EndBattleText` · [text/SSAnneB1FRooms.asm:59](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneB1FRooms.asm#L59) · `SSAnneB1FRoomsSailor4EndBattleText`

~~~text
Argh!
Lost it!
~~~

### SSAnneB1FRoomsSailor4AfterBattleText

`_SSAnneB1FRoomsSailor4AfterBattleText` · [text/SSAnneB1FRooms.asm:64](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneB1FRooms.asm#L64) · `SSAnneB1FRoomsSailor4AfterBattleText`

~~~text
Sea POKéMON live
in deep water.
You'll need a ROD!
~~~

### SSAnneB1FRoomsSailor5BattleText

`_SSAnneB1FRoomsSailor5BattleText` · [text/SSAnneB1FRooms.asm:70](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneB1FRooms.asm#L70) · `SSAnneB1FRoomsSailor5BattleText`

~~~text
Matey, you're
walking the plank
if you lose!
~~~

### SSAnneB1FRoomsSailor5EndBattleText

`_SSAnneB1FRoomsSailor5EndBattleText` · [text/SSAnneB1FRooms.asm:76](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneB1FRooms.asm#L76) · `SSAnneB1FRoomsSailor5EndBattleText`

~~~text
Argh!
Beaten by a kid!
~~~

### SSAnneB1FRoomsSailor5AfterBattleText

`_SSAnneB1FRoomsSailor5AfterBattleText` · [text/SSAnneB1FRooms.asm:81](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneB1FRooms.asm#L81) · `SSAnneB1FRoomsSailor5AfterBattleText`

~~~text
Jellyfish some-
times drift into
the ship.
~~~

### SSAnneB1FRoomsFisherBattleText

`_SSAnneB1FRoomsFisherBattleText` · [text/SSAnneB1FRooms.asm:87](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneB1FRooms.asm#L87) · `SSAnneB1FRoomsFisherBattleText`

~~~text
Hello stranger!
Stop and chat!

All my POKéMON
are from the sea!
~~~

### SSAnneB1FRoomsFisherEndBattleText

`_SSAnneB1FRoomsFisherEndBattleText` · [text/SSAnneB1FRooms.asm:95](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneB1FRooms.asm#L95) · `SSAnneB1FRoomsFisherEndBattleText`

~~~text
Darn!
I let that one
get away!
~~~

### SSAnneB1FRoomsFisherAfterBattleText

`_SSAnneB1FRoomsFisherAfterBattleText` · [text/SSAnneB1FRooms.asm:101](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneB1FRooms.asm#L101) · `SSAnneB1FRoomsFisherAfterBattleText`

~~~text
I was going to
make you my
assistant too!
~~~

### SSAnneB1FRoomsSuperNerdText

`_SSAnneB1FRoomsSuperNerdText` · [text/SSAnneB1FRooms.asm:107](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneB1FRooms.asm#L107) · `SSAnneB1FRoomsSuperNerdText`

~~~text
My buddy, MACHOKE,
is super strong!

He has enough
STRENGTH to move
big rocks!
~~~

## Exits and connections

Sources · `data/maps/objects/SSAnneB1FRooms.asm` and `data/maps/headers/SSAnneB1FRooms.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 5 | [SSAnneB1F](SSAnneB1F.md) | 5 |
| 2 | 3, 5 | [SSAnneB1F](SSAnneB1F.md) | 5 |
| 3 | 12, 5 | [SSAnneB1F](SSAnneB1F.md) | 4 |
| 4 | 13, 5 | [SSAnneB1F](SSAnneB1F.md) | 4 |
| 5 | 22, 5 | [SSAnneB1F](SSAnneB1F.md) | 3 |
| 6 | 23, 5 | [SSAnneB1F](SSAnneB1F.md) | 3 |
| 7 | 2, 15 | [SSAnneB1F](SSAnneB1F.md) | 2 |
| 8 | 3, 15 | [SSAnneB1F](SSAnneB1F.md) | 2 |
| 9 | 12, 15 | [SSAnneB1F](SSAnneB1F.md) | 1 |
| 10 | 13, 15 | [SSAnneB1F](SSAnneB1F.md) | 1 |

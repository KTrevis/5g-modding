# SSAnne1FRooms

[Vermilion City](../vermilion.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 2, 3 | `SSANNE1FROOMS_GENTLEMAN1` | Stationary, facing west | `TEXT_SSANNE1FROOMS_GENTLEMAN1` | `SSAnne1FRoomsGentleman1Text` |
| 11, 4 | `SSANNE1FROOMS_GENTLEMAN2` | Stationary, facing north | `TEXT_SSANNE1FROOMS_GENTLEMAN2` | `SSAnne1FRoomsGentleman2Text` |
| 11, 14 | `SSANNE1FROOMS_YOUNGSTER` | Stationary, facing north | `TEXT_SSANNE1FROOMS_YOUNGSTER` | `SSAnne1FRoomsYoungsterText` |
| 13, 11 | `SSANNE1FROOMS_COOLTRAINER_F` | Stationary, facing west | `TEXT_SSANNE1FROOMS_COOLTRAINER_F` | `SSAnne1FRoomsCooltrainerFText` |
| 22, 3 | `SSANNE1FROOMS_GIRL1` | Walks north–south | `TEXT_SSANNE1FROOMS_GIRL1` | [`SSAnne1FRoomsGirl1Text`](SSAnne1FRooms.md#ssanne1froomsgirl1text) |
| 0, 14 | `SSANNE1FROOMS_MIDDLE_AGED_MAN` | Stationary, any direction | `TEXT_SSANNE1FROOMS_MIDDLE_AGED_MAN` | [`SSAnne1FRoomsMiddleAgedManText`](SSAnne1FRooms.md#ssanne1froomsmiddleagedmantext) |
| 2, 11 | `SSANNE1FROOMS_LITTLE_GIRL` | Stationary, facing south | `TEXT_SSANNE1FROOMS_LITTLE_GIRL` | [`SSAnne1FRoomsLittleGirlText`](SSAnne1FRooms.md#ssanne1froomslittlegirltext) |
| 3, 11 | `SSANNE1FROOMS_WIGGLYTUFF` | Stationary, facing south | `TEXT_SSANNE1FROOMS_WIGGLYTUFF` | [`SSAnne1FRoomsWigglytuffText`](SSAnne1FRooms.md#ssanne1froomswigglytufftext) |
| 10, 13 | `SSANNE1FROOMS_GIRL2` | Stationary, facing east | `TEXT_SSANNE1FROOMS_GIRL2` | [`SSAnne1FRoomsGirl2Text`](SSAnne1FRooms.md#ssanne1froomsgirl2text) |
| 12, 15 | `SSANNE1FROOMS_TM_BODY_SLAM` · initially visible (`TOGGLE_SS_ANNE_1F_ROOMS_ITEM`) · item `TM_BODY_SLAM` | Stationary, any direction | `TEXT_SSANNE1FROOMS_TM_BODY_SLAM` | `PickUpItemText` |
| 21, 13 | `SSANNE1FROOMS_GENTLEMAN3` | Walks east–west | `TEXT_SSANNE1FROOMS_GENTLEMAN3` | [`SSAnne1FRoomsGentleman3Text`](SSAnne1FRooms.md#ssanne1froomsgentleman3text) |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `SSANNE1FROOMS_GENTLEMAN1` | `OPP_GENTLEMAN` 1 | Growlithe 18, Growlithe 18 |
| `SSANNE1FROOMS_GENTLEMAN2` | `OPP_GENTLEMAN` 2 | Nidoran M 19, Nidoran F 19 |
| `SSANNE1FROOMS_YOUNGSTER` | `OPP_YOUNGSTER` 8 | Nidoran M 21 |
| `SSANNE1FROOMS_COOLTRAINER_F` | `OPP_LASS` 11 | Pidgey 18, Nidoran F 18 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `SSANNE1FROOMS_GENTLEMAN1` | 2 | `EVENT_BEAT_SS_ANNE_8_TRAINER_0` | [`SSAnne1FRoomsGentleman1BattleText`](SSAnne1FRooms.md#ssanne1froomsgentleman1battletext) | [`SSAnne1FRoomsGentleman1EndBattleText`](SSAnne1FRooms.md#ssanne1froomsgentleman1endbattletext) | [`SSAnne1FRoomsGentleman1AfterBattleText`](SSAnne1FRooms.md#ssanne1froomsgentleman1afterbattletext) |
| `SSANNE1FROOMS_GENTLEMAN2` | 3 | `EVENT_BEAT_SS_ANNE_8_TRAINER_1` | [`SSAnne1FRoomsGentleman2BattleText`](SSAnne1FRooms.md#ssanne1froomsgentleman2battletext) | [`SSAnne1FRoomsGentleman2EndBattleText`](SSAnne1FRooms.md#ssanne1froomsgentleman2endbattletext) | [`SSAnne1FRoomsGentleman2AfterBattleText`](SSAnne1FRooms.md#ssanne1froomsgentleman2afterbattletext) |
| `SSANNE1FROOMS_YOUNGSTER` | 2 | `EVENT_BEAT_SS_ANNE_8_TRAINER_2` | [`SSAnne1FRoomsYoungsterBattleText`](SSAnne1FRooms.md#ssanne1froomsyoungsterbattletext) | [`SSAnne1FRoomsYoungsterEndBattleText`](SSAnne1FRooms.md#ssanne1froomsyoungsterendbattletext) | [`SSAnne1FRoomsYoungsterAfterBattleText`](SSAnne1FRooms.md#ssanne1froomsyoungsterafterbattletext) |
| `SSANNE1FROOMS_COOLTRAINER_F` | 2 | `EVENT_BEAT_SS_ANNE_8_TRAINER_3` | [`SSAnne1FRoomsCooltrainerFBattleText`](SSAnne1FRooms.md#ssanne1froomscooltrainerfbattletext) | [`SSAnne1FRoomsCooltrainerFEndBattleText`](SSAnne1FRooms.md#ssanne1froomscooltrainerfendbattletext) | [`SSAnne1FRoomsCooltrainerFAfterBattleText`](SSAnne1FRooms.md#ssanne1froomscooltrainerfafterbattletext) |

## Conditions and sequence

### `scripts/SSAnne1FRooms.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `SSAnne8TrainerHeader0` | 33 | `EVENT_BEAT_SS_ANNE_8_TRAINER_0` · range 2 · opening, defeat, after battle → [`_SSAnne1FRoomsGentleman1BattleText`](SSAnne1FRooms.md#ssanne1froomsgentleman1battletext) / [`_SSAnne1FRoomsGentleman1EndBattleText`](SSAnne1FRooms.md#ssanne1froomsgentleman1endbattletext) / [`_SSAnne1FRoomsGentleman1AfterBattleText`](SSAnne1FRooms.md#ssanne1froomsgentleman1afterbattletext) |
| `SSAnne8TrainerHeader1` | 35 | `EVENT_BEAT_SS_ANNE_8_TRAINER_1` · range 3 · opening, defeat, after battle → [`_SSAnne1FRoomsGentleman2BattleText`](SSAnne1FRooms.md#ssanne1froomsgentleman2battletext) / [`_SSAnne1FRoomsGentleman2EndBattleText`](SSAnne1FRooms.md#ssanne1froomsgentleman2endbattletext) / [`_SSAnne1FRoomsGentleman2AfterBattleText`](SSAnne1FRooms.md#ssanne1froomsgentleman2afterbattletext) |
| `SSAnne8TrainerHeader2` | 37 | `EVENT_BEAT_SS_ANNE_8_TRAINER_2` · range 2 · opening, defeat, after battle → [`_SSAnne1FRoomsYoungsterBattleText`](SSAnne1FRooms.md#ssanne1froomsyoungsterbattletext) / [`_SSAnne1FRoomsYoungsterEndBattleText`](SSAnne1FRooms.md#ssanne1froomsyoungsterendbattletext) / [`_SSAnne1FRoomsYoungsterAfterBattleText`](SSAnne1FRooms.md#ssanne1froomsyoungsterafterbattletext) |
| `SSAnne8TrainerHeader3` | 39–40 | `EVENT_BEAT_SS_ANNE_8_TRAINER_3` · range 2 · opening, defeat, after battle → [`_SSAnne1FRoomsCooltrainerFBattleText`](SSAnne1FRooms.md#ssanne1froomscooltrainerfbattletext) / [`_SSAnne1FRoomsCooltrainerFEndBattleText`](SSAnne1FRooms.md#ssanne1froomscooltrainerfendbattletext) / [`_SSAnne1FRoomsCooltrainerFAfterBattleText`](SSAnne1FRooms.md#ssanne1froomscooltrainerfafterbattletext) |

## English dialogue

### SSAnne1FRoomsWigglytuffText

`_SSAnne1FRoomsWigglytuffText` · [text/SSAnne1FRooms.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne1FRooms.asm#L1) · `SSAnne1FRoomsWigglytuffText`

~~~text
WIGGLYTUFF: Puup
pupuu!
~~~

### SSAnne1FRoomsGentleman1BattleText

`_SSAnne1FRoomsGentleman1BattleText` · [text/SSAnne1FRooms.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne1FRooms.asm#L6) · `SSAnne1FRoomsGentleman1BattleText`

~~~text
I travel alone
on my journeys!

My POKéMON are my
only friends!
~~~

### SSAnne1FRoomsGentleman1EndBattleText

`_SSAnne1FRoomsGentleman1EndBattleText` · [text/SSAnne1FRooms.asm:14](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne1FRooms.asm#L14) · `SSAnne1FRoomsGentleman1EndBattleText`

~~~text
My, my
friends...
~~~

### SSAnne1FRoomsGentleman1AfterBattleText

`_SSAnne1FRoomsGentleman1AfterBattleText` · [text/SSAnne1FRooms.asm:19](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne1FRooms.asm#L19) · `SSAnne1FRoomsGentleman1AfterBattleText`

~~~text
You should be
nice to friends!
~~~

### SSAnne1FRoomsGentleman2BattleText

`_SSAnne1FRoomsGentleman2BattleText` · [text/SSAnne1FRooms.asm:24](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne1FRooms.asm#L24) · `SSAnne1FRoomsGentleman2BattleText`

~~~text
You pup! How dare
you barge in!
~~~

### SSAnne1FRoomsGentleman2EndBattleText

`_SSAnne1FRoomsGentleman2EndBattleText` · [text/SSAnne1FRooms.asm:29](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne1FRooms.asm#L29) · `SSAnne1FRoomsGentleman2EndBattleText`

~~~text
Humph!
You rude child!
~~~

### SSAnne1FRoomsGentleman2AfterBattleText

`_SSAnne1FRoomsGentleman2AfterBattleText` · [text/SSAnne1FRooms.asm:34](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne1FRooms.asm#L34) · `SSAnne1FRoomsGentleman2AfterBattleText`

~~~text
I wish to be left
alone! Get out!
~~~

### SSAnne1FRoomsYoungsterBattleText

`_SSAnne1FRoomsYoungsterBattleText` · [text/SSAnne1FRooms.asm:39](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne1FRooms.asm#L39) · `SSAnne1FRoomsYoungsterBattleText`

~~~text
I love POKéMON!
Do you?
~~~

### SSAnne1FRoomsYoungsterEndBattleText

`_SSAnne1FRoomsYoungsterEndBattleText` · [text/SSAnne1FRooms.asm:44](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne1FRooms.asm#L44) · `SSAnne1FRoomsYoungsterEndBattleText`

~~~text
Wow!
You're great!
~~~

### SSAnne1FRoomsYoungsterAfterBattleText

`_SSAnne1FRoomsYoungsterAfterBattleText` · [text/SSAnne1FRooms.asm:49](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne1FRooms.asm#L49) · `SSAnne1FRoomsYoungsterAfterBattleText`

~~~text
Let me be your
friend, OK?

Then we can trade
POKéMON!
~~~

### SSAnne1FRoomsCooltrainerFBattleText

`_SSAnne1FRoomsCooltrainerFBattleText` · [text/SSAnne1FRooms.asm:57](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne1FRooms.asm#L57) · `SSAnne1FRoomsCooltrainerFBattleText`

~~~text
I collected these
POKéMON from all
around the world!
~~~

### SSAnne1FRoomsCooltrainerFEndBattleText

`_SSAnne1FRoomsCooltrainerFEndBattleText` · [text/SSAnne1FRooms.asm:63](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne1FRooms.asm#L63) · `SSAnne1FRoomsCooltrainerFEndBattleText`

~~~text
Oh no!
I went around the
world for these!
~~~

### SSAnne1FRoomsCooltrainerFAfterBattleText

`_SSAnne1FRoomsCooltrainerFAfterBattleText` · [text/SSAnne1FRooms.asm:69](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne1FRooms.asm#L69) · `SSAnne1FRoomsCooltrainerFAfterBattleText`

~~~text
You hurt my poor
worldly POKéMON!

I demand that you
heal them at a
POKéMON CENTER!
~~~

### SSAnne1FRoomsGirl1Text

`_SSAnne1FRoomsGirl1Text` · [text/SSAnne1FRooms.asm:78](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne1FRooms.asm#L78) · `SSAnne1FRoomsGirl1Text`

~~~text
Waiter, I would
like a cherry pie
please!
~~~

### SSAnne1FRoomsMiddleAgedManText

`_SSAnne1FRoomsMiddleAgedManText` · [text/SSAnne1FRooms.asm:84](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne1FRooms.asm#L84) · `SSAnne1FRoomsMiddleAgedManText`

~~~text
A cruise is so
elegant yet cozy!
~~~

### SSAnne1FRoomsLittleGirlText

`_SSAnne1FRoomsLittleGirlText` · [text/SSAnne1FRooms.asm:89](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne1FRooms.asm#L89) · `SSAnne1FRoomsLittleGirlText`

~~~text
I always travel
with WIGGLYTUFF!
~~~

### SSAnne1FRoomsGirl2Text

`_SSAnne1FRoomsGirl2Text` · [text/SSAnne1FRooms.asm:94](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne1FRooms.asm#L94) · `SSAnne1FRoomsGirl2Text`

~~~text
We are cruising
around the world.
~~~

### SSAnne1FRoomsGentleman3Text

`_SSAnne1FRoomsGentleman3Text` · [text/SSAnne1FRooms.asm:99](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne1FRooms.asm#L99) · `SSAnne1FRoomsGentleman3Text`

~~~text
Ssh! I'm a GLOBAL
POLICE agent!

I'm on the trail
of TEAM ROCKET!
~~~

## Exits and connections

Sources · `data/maps/objects/SSAnne1FRooms.asm` and `data/maps/headers/SSAnne1FRooms.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 0, 0 | [SSAnne1F](SSAnne1F.md) | 3 |
| 2 | 10, 0 | [SSAnne1F](SSAnne1F.md) | 4 |
| 3 | 20, 0 | [SSAnne1F](SSAnne1F.md) | 5 |
| 4 | 0, 10 | [SSAnne1F](SSAnne1F.md) | 6 |
| 5 | 10, 10 | [SSAnne1F](SSAnne1F.md) | 7 |
| 6 | 20, 10 | [SSAnne1F](SSAnne1F.md) | 8 |

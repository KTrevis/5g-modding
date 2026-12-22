# SSAnne2FRooms

[Vermilion City](../vermilion.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 10, 2 | `SSANNE2FROOMS_GENTLEMAN1` | Stationary, facing east | `TEXT_SSANNE2FROOMS_GENTLEMAN1` | `SSAnne2FRoomsGentleman1Text` |
| 13, 4 | `SSANNE2FROOMS_FISHER` | Stationary, facing west | `TEXT_SSANNE2FROOMS_FISHER` | `SSAnne2FRoomsFisherText` |
| 0, 14 | `SSANNE2FROOMS_GENTLEMAN2` | Stationary, facing east | `TEXT_SSANNE2FROOMS_GENTLEMAN2` | `SSAnne2FRoomsGentleman2Text` |
| 2, 11 | `SSANNE2FROOMS_COOLTRAINER_F` | Stationary, facing south | `TEXT_SSANNE2FROOMS_COOLTRAINER_F` | `SSAnne2FRoomsCooltrainerFText` |
| 1, 2 | `SSANNE2FROOMS_GENTLEMAN3` | Stationary, facing south | `TEXT_SSANNE2FROOMS_GENTLEMAN3` | [`SSAnne2FRoomsGentleman3Text`](SSAnne2FRooms.md#ssanne2froomsgentleman3text) |
| 12, 1 | `SSANNE2FROOMS_MAX_ETHER` · initially visible (`TOGGLE_SS_ANNE_2F_ROOMS_ITEM_1`) · item `MAX_ETHER` | Stationary, any direction | `TEXT_SSANNE2FROOMS_MAX_ETHER` | `PickUpItemText` |
| 21, 2 | `SSANNE2FROOMS_GENTLEMAN4` | Stationary, facing south | `TEXT_SSANNE2FROOMS_GENTLEMAN4` | [`SSAnne2FRoomsGentleman4Text`](SSAnne2FRooms.md#ssanne2froomsgentleman4text) |
| 22, 1 | `SSANNE2FROOMS_GRAMPS` | Stationary, facing south | `TEXT_SSANNE2FROOMS_GRAMPS` | [`SSAnne2FRoomsGrampsText`](SSAnne2FRooms.md#ssanne2froomsgrampstext) |
| 0, 12 | `SSANNE2FROOMS_RARE_CANDY` · initially visible (`TOGGLE_SS_ANNE_2F_ROOMS_ITEM_2`) · item `RARE_CANDY` | Stationary, any direction | `TEXT_SSANNE2FROOMS_RARE_CANDY` | `PickUpItemText` |
| 12, 12 | `SSANNE2FROOMS_GENTLEMAN5` | Stationary, facing south | `TEXT_SSANNE2FROOMS_GENTLEMAN5` | [`SSAnne2FRoomsGentleman5Text`](SSAnne2FRooms.md#ssanne2froomsgentleman5text) |
| 11, 14 | `SSANNE2FROOMS_LITTLE_BOY` | Stationary, any direction | `TEXT_SSANNE2FROOMS_LITTLE_BOY` | [`SSAnne2FRoomsLittleBoyText`](SSAnne2FRooms.md#ssanne2froomslittleboytext) |
| 22, 12 | `SSANNE2FROOMS_BRUNETTE_GIRL` | Stationary, facing west | `TEXT_SSANNE2FROOMS_BRUNETTE_GIRL` | [`SSAnne2FRoomsBrunetteGirlText`](SSAnne2FRooms.md#ssanne2froomsbrunettegirltext) |
| 20, 12 | `SSANNE2FROOMS_BEAUTY` | Stationary, facing east | `TEXT_SSANNE2FROOMS_BEAUTY` | [`SSAnne2FRoomsBeautyText`](SSAnne2FRooms.md#ssanne2froomsbeautytext) |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `SSANNE2FROOMS_GENTLEMAN1` | `OPP_GENTLEMAN` 3 | Pikachu 23 |
| `SSANNE2FROOMS_FISHER` | `OPP_FISHER` 1 | Goldeen 17, Tentacool 17, Goldeen 17 |
| `SSANNE2FROOMS_GENTLEMAN2` | `OPP_GENTLEMAN` 5 | Growlithe 17, Ponyta 17 |
| `SSANNE2FROOMS_COOLTRAINER_F` | `OPP_LASS` 12 | Rattata 18, Pikachu 18 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `SSANNE2FROOMS_GENTLEMAN1` | 2 | `EVENT_BEAT_SS_ANNE_9_TRAINER_0` | [`SSAnne2FRoomsGentleman1BattleText`](SSAnne2FRooms.md#ssanne2froomsgentleman1battletext) | [`SSAnne2FRoomsGentleman1EndBattleText`](SSAnne2FRooms.md#ssanne2froomsgentleman1endbattletext) | [`SSAnne2FRoomsGentleman1AfterBattleText`](SSAnne2FRooms.md#ssanne2froomsgentleman1afterbattletext) |
| `SSANNE2FROOMS_FISHER` | 3 | `EVENT_BEAT_SS_ANNE_9_TRAINER_1` | [`SSAnne2FRoomsFisherBattleText`](SSAnne2FRooms.md#ssanne2froomsfisherbattletext) | [`SSAnne2FRoomsFisherEndBattleText`](SSAnne2FRooms.md#ssanne2froomsfisherendbattletext) | [`SSAnne2FRoomsFisherAfterBattleText`](SSAnne2FRooms.md#ssanne2froomsfisherafterbattletext) |
| `SSANNE2FROOMS_GENTLEMAN2` | 3 | `EVENT_BEAT_SS_ANNE_9_TRAINER_2` | [`SSAnne2FRoomsGentleman2BattleText`](SSAnne2FRooms.md#ssanne2froomsgentleman2battletext) | [`SSAnne2FRoomsGentleman2EndBattleText`](SSAnne2FRooms.md#ssanne2froomsgentleman2endbattletext) | [`SSAnne2FRoomsGentleman2AfterBattleText`](SSAnne2FRooms.md#ssanne2froomsgentleman2afterbattletext) |
| `SSANNE2FROOMS_COOLTRAINER_F` | 2 | `EVENT_BEAT_SS_ANNE_9_TRAINER_3` | [`SSAnne2FRoomsCooltrainerFBattleText`](SSAnne2FRooms.md#ssanne2froomscooltrainerfbattletext) | [`SSAnne2FRoomsCooltrainerFEndBattleText`](SSAnne2FRooms.md#ssanne2froomscooltrainerfendbattletext) | [`SSAnne2FRoomsCooltrainerFAfterBattleText`](SSAnne2FRooms.md#ssanne2froomscooltrainerfafterbattletext) |

## Conditions and sequence

### `scripts/SSAnne2FRooms.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `SSAnne9TrainerHeader0` | 38 | `EVENT_BEAT_SS_ANNE_9_TRAINER_0` · range 2 · opening, defeat, after battle → [`_SSAnne2FRoomsGentleman1BattleText`](SSAnne2FRooms.md#ssanne2froomsgentleman1battletext) / [`_SSAnne2FRoomsGentleman1EndBattleText`](SSAnne2FRooms.md#ssanne2froomsgentleman1endbattletext) / [`_SSAnne2FRoomsGentleman1AfterBattleText`](SSAnne2FRooms.md#ssanne2froomsgentleman1afterbattletext) |
| `SSAnne9TrainerHeader1` | 40 | `EVENT_BEAT_SS_ANNE_9_TRAINER_1` · range 3 · opening, defeat, after battle → [`_SSAnne2FRoomsFisherBattleText`](SSAnne2FRooms.md#ssanne2froomsfisherbattletext) / [`_SSAnne2FRoomsFisherEndBattleText`](SSAnne2FRooms.md#ssanne2froomsfisherendbattletext) / [`_SSAnne2FRoomsFisherAfterBattleText`](SSAnne2FRooms.md#ssanne2froomsfisherafterbattletext) |
| `SSAnne9TrainerHeader2` | 42 | `EVENT_BEAT_SS_ANNE_9_TRAINER_2` · range 3 · opening, defeat, after battle → [`_SSAnne2FRoomsGentleman2BattleText`](SSAnne2FRooms.md#ssanne2froomsgentleman2battletext) / [`_SSAnne2FRoomsGentleman2EndBattleText`](SSAnne2FRooms.md#ssanne2froomsgentleman2endbattletext) / [`_SSAnne2FRoomsGentleman2AfterBattleText`](SSAnne2FRooms.md#ssanne2froomsgentleman2afterbattletext) |
| `SSAnne9TrainerHeader3` | 44–45 | `EVENT_BEAT_SS_ANNE_9_TRAINER_3` · range 2 · opening, defeat, after battle → [`_SSAnne2FRoomsCooltrainerFBattleText`](SSAnne2FRooms.md#ssanne2froomscooltrainerfbattletext) / [`_SSAnne2FRoomsCooltrainerFEndBattleText`](SSAnne2FRooms.md#ssanne2froomscooltrainerfendbattletext) / [`_SSAnne2FRoomsCooltrainerFAfterBattleText`](SSAnne2FRooms.md#ssanne2froomscooltrainerfafterbattletext) |
| [`SSAnne2FRoomsGentleman3Text`](SSAnne2FRooms.md#ssanne2froomsgentleman3text) | 72–79 | Text [`_SSAnne2FRoomsGentleman3Text`](SSAnne2FRooms.md#ssanne2froomsgentleman3text) |
| [`SSAnne2FRoomsGentleman4Text`](SSAnne2FRooms.md#ssanne2froomsgentleman4text) | 86–89 | Text [`_SSAnne2FRoomsGentleman4Text`](SSAnne2FRooms.md#ssanne2froomsgentleman4text) |
| [`SSAnne2FRoomsGrampsText`](SSAnne2FRooms.md#ssanne2froomsgrampstext) | 96–99 | Text [`_SSAnne2FRoomsGrampsText`](SSAnne2FRooms.md#ssanne2froomsgrampstext) |
| [`SSAnne2FRoomsGentleman5Text`](SSAnne2FRooms.md#ssanne2froomsgentleman5text) | 106–109 | Text [`_SSAnne2FRoomsGentleman5Text`](SSAnne2FRooms.md#ssanne2froomsgentleman5text) |
| [`SSAnne2FRoomsLittleBoyText`](SSAnne2FRooms.md#ssanne2froomslittleboytext) | 116–119 | Text [`_SSAnne2FRoomsLittleBoyText`](SSAnne2FRooms.md#ssanne2froomslittleboytext) |
| [`SSAnne2FRoomsBrunetteGirlText`](SSAnne2FRooms.md#ssanne2froomsbrunettegirltext) | 126–129 | Text [`_SSAnne2FRoomsBrunetteGirlText`](SSAnne2FRooms.md#ssanne2froomsbrunettegirltext) |
| [`SSAnne2FRoomsBeautyText`](SSAnne2FRooms.md#ssanne2froomsbeautytext) | 136–139 | Text [`_SSAnne2FRoomsBeautyText`](SSAnne2FRooms.md#ssanne2froomsbeautytext) |

## English dialogue

### SSAnne2FRoomsGentleman3Text

`_SSAnne2FRoomsGentleman3Text` · [text/SSAnne2FRooms.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne2FRooms.asm#L1) · `SSAnne2FRoomsGentleman3Text.Text`

~~~text
In all my travels
I've never seen
any POKéMON sleep
like this one!

It was something
like this!
~~~

### SSAnne2FRoomsGentleman4Text

`_SSAnne2FRoomsGentleman4Text` · [text/SSAnne2FRooms.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne2FRooms.asm#L11) · `SSAnne2FRoomsGentleman4Text.Text`

~~~text
Ah yes, I have
seen some POKéMON
ferry people
across the water!
~~~

### SSAnne2FRoomsGrampsText

`_SSAnne2FRoomsGrampsText` · [text/SSAnne2FRooms.asm:18](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne2FRooms.asm#L18) · `SSAnne2FRoomsGrampsText.Text`

~~~text
POKéMON can CUT
down small bushes.
~~~

### SSAnne2FRoomsGentleman5Text

`_SSAnne2FRoomsGentleman5Text` · [text/SSAnne2FRooms.asm:23](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne2FRooms.asm#L23) · `SSAnne2FRoomsGentleman5Text.Text`

~~~text
Have you gone to
the SAFARI ZONE
in FUCHSIA CITY?

It had many rare
kinds of POKéMON!!
~~~

### SSAnne2FRoomsLittleBoyText

`_SSAnne2FRoomsLittleBoyText` · [text/SSAnne2FRooms.asm:32](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne2FRooms.asm#L32) · `SSAnne2FRoomsLittleBoyText.Text`

~~~text
Me and my Daddy
think the SAFARI
ZONE is awesome!
~~~

### SSAnne2FRoomsBrunetteGirlText

`_SSAnne2FRoomsBrunetteGirlText` · [text/SSAnne2FRooms.asm:38](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne2FRooms.asm#L38) · `SSAnne2FRoomsBrunetteGirlText.Text`

~~~text
The CAPTAIN looked
really sick and
pale!
~~~

### SSAnne2FRoomsBeautyText

`_SSAnne2FRoomsBeautyText` · [text/SSAnne2FRooms.asm:44](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne2FRooms.asm#L44) · `SSAnne2FRoomsBeautyText.Text`

~~~text
I hear many people
get seasick!
~~~

### SSAnne2FRoomsGentleman1BattleText

`_SSAnne2FRoomsGentleman1BattleText` · [text/SSAnne2FRooms.asm:49](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne2FRooms.asm#L49) · `SSAnne2FRoomsGentleman1BattleText`

~~~text
Competing against
the young keeps
me youthful.
~~~

### SSAnne2FRoomsGentleman1EndBattleText

`_SSAnne2FRoomsGentleman1EndBattleText` · [text/SSAnne2FRooms.asm:55](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne2FRooms.asm#L55) · `SSAnne2FRoomsGentleman1EndBattleText`

~~~text
Good
fight! Ah, I feel
young again!
~~~

### SSAnne2FRoomsGentleman1AfterBattleText

`_SSAnne2FRoomsGentleman1AfterBattleText` · [text/SSAnne2FRooms.asm:61](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne2FRooms.asm#L61) · `SSAnne2FRoomsGentleman1AfterBattleText`

~~~text
15 years ago, I
would have won!
~~~

### SSAnne2FRoomsFisherBattleText

`_SSAnne2FRoomsFisherBattleText` · [text/SSAnne2FRooms.asm:66](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne2FRooms.asm#L66) · `SSAnne2FRoomsFisherBattleText`

~~~text
Check out what I
fished up!
~~~

### SSAnne2FRoomsFisherEndBattleText

`_SSAnne2FRoomsFisherEndBattleText` · [text/SSAnne2FRooms.asm:71](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne2FRooms.asm#L71) · `SSAnne2FRoomsFisherEndBattleText`

~~~text
I'm
all out!
~~~

### SSAnne2FRoomsFisherAfterBattleText

`_SSAnne2FRoomsFisherAfterBattleText` · [text/SSAnne2FRooms.asm:76](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne2FRooms.asm#L76) · `SSAnne2FRoomsFisherAfterBattleText`

~~~text
Party?

The cruise ship's
party should be
over by now.
~~~

### SSAnne2FRoomsGentleman2BattleText

`_SSAnne2FRoomsGentleman2BattleText` · [text/SSAnne2FRooms.asm:84](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne2FRooms.asm#L84) · `SSAnne2FRoomsGentleman2BattleText`

~~~text
Which do you like,
a strong or a
rare POKéMON?
~~~

### SSAnne2FRoomsGentleman2EndBattleText

`_SSAnne2FRoomsGentleman2EndBattleText` · [text/SSAnne2FRooms.asm:90](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne2FRooms.asm#L90) · `SSAnne2FRoomsGentleman2EndBattleText`

~~~text
I must
salute you!
~~~

### SSAnne2FRoomsGentleman2AfterBattleText

`_SSAnne2FRoomsGentleman2AfterBattleText` · [text/SSAnne2FRooms.asm:95](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne2FRooms.asm#L95) · `SSAnne2FRoomsGentleman2AfterBattleText`

~~~text
I prefer strong
and rare POKéMON.
~~~

### SSAnne2FRoomsCooltrainerFBattleText

`_SSAnne2FRoomsCooltrainerFBattleText` · [text/SSAnne2FRooms.asm:100](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne2FRooms.asm#L100) · `SSAnne2FRoomsCooltrainerFBattleText`

~~~text
I never saw you
at the party.
~~~

### SSAnne2FRoomsCooltrainerFEndBattleText

`_SSAnne2FRoomsCooltrainerFEndBattleText` · [text/SSAnne2FRooms.asm:105](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne2FRooms.asm#L105) · `SSAnne2FRoomsCooltrainerFEndBattleText`

~~~text
Take
it easy!
~~~

### SSAnne2FRoomsCooltrainerFAfterBattleText

`_SSAnne2FRoomsCooltrainerFAfterBattleText` · [text/SSAnne2FRooms.asm:110](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne2FRooms.asm#L110) · `SSAnne2FRoomsCooltrainerFAfterBattleText`

~~~text
Oh, I adore your
strong POKéMON!
~~~

## Exits and connections

Sources · `data/maps/objects/SSAnne2FRooms.asm` and `data/maps/headers/SSAnne2FRooms.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 5 | [SSAnne2F](SSAnne2F.md) | 1 |
| 2 | 3, 5 | [SSAnne2F](SSAnne2F.md) | 1 |
| 3 | 12, 5 | [SSAnne2F](SSAnne2F.md) | 2 |
| 4 | 13, 5 | [SSAnne2F](SSAnne2F.md) | 2 |
| 5 | 22, 5 | [SSAnne2F](SSAnne2F.md) | 3 |
| 6 | 23, 5 | [SSAnne2F](SSAnne2F.md) | 3 |
| 7 | 2, 15 | [SSAnne2F](SSAnne2F.md) | 4 |
| 8 | 3, 15 | [SSAnne2F](SSAnne2F.md) | 4 |
| 9 | 12, 15 | [SSAnne2F](SSAnne2F.md) | 5 |
| 10 | 13, 15 | [SSAnne2F](SSAnne2F.md) | 5 |
| 11 | 22, 15 | [SSAnne2F](SSAnne2F.md) | 6 |
| 12 | 23, 15 | [SSAnne2F](SSAnne2F.md) | 6 |

# Route3

[Routes 3 and 4](../mt-moon.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 59, 9 | Scenery | — | `TEXT_ROUTE3_SIGN` | [`Route3SignText`](Route3.md#route3signtext) |
| 57, 11 | `ROUTE3_SUPER_NERD` | Stationary, any direction | `TEXT_ROUTE3_SUPER_NERD` | [`Route3SuperNerdText`](Route3.md#route3text1) |
| 10, 6 | `ROUTE3_YOUNGSTER1` | Stationary, facing east | `TEXT_ROUTE3_YOUNGSTER1` | `Route3Youngster1Text` |
| 14, 4 | `ROUTE3_YOUNGSTER2` | Stationary, facing south | `TEXT_ROUTE3_YOUNGSTER2` | `Route3Youngster2Text` |
| 16, 9 | `ROUTE3_COOLTRAINER_F1` | Stationary, facing west | `TEXT_ROUTE3_COOLTRAINER_F1` | `Route3CooltrainerF1Text` |
| 19, 5 | `ROUTE3_YOUNGSTER3` | Stationary, facing south | `TEXT_ROUTE3_YOUNGSTER3` | `Route3Youngster3Text` |
| 23, 4 | `ROUTE3_COOLTRAINER_F2` | Stationary, facing west | `TEXT_ROUTE3_COOLTRAINER_F2` | `Route3CooltrainerF2Text` |
| 22, 9 | `ROUTE3_YOUNGSTER4` | Stationary, facing west | `TEXT_ROUTE3_YOUNGSTER4` | `Route3Youngster4Text` |
| 24, 6 | `ROUTE3_YOUNGSTER5` | Stationary, facing east | `TEXT_ROUTE3_YOUNGSTER5` | `Route3Youngster5Text` |
| 33, 10 | `ROUTE3_COOLTRAINER_F3` | Stationary, facing north | `TEXT_ROUTE3_COOLTRAINER_F3` | `Route3CooltrainerF3Text` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `ROUTE3_YOUNGSTER1` | `OPP_BUG_CATCHER` 4 | Caterpie 10, Weedle 10, Caterpie 10 |
| `ROUTE3_YOUNGSTER2` | `OPP_YOUNGSTER` 1 | Rattata 11, Ekans 11 |
| `ROUTE3_COOLTRAINER_F1` | `OPP_LASS` 1 | Pidgey 9, Pidgey 9 |
| `ROUTE3_YOUNGSTER3` | `OPP_BUG_CATCHER` 5 | Weedle 9, Kakuna 9, Caterpie 9, Metapod 9 |
| `ROUTE3_COOLTRAINER_F2` | `OPP_LASS` 2 | Rattata 10, Nidoran M 10 |
| `ROUTE3_YOUNGSTER4` | `OPP_YOUNGSTER` 2 | Spearow 14 |
| `ROUTE3_YOUNGSTER5` | `OPP_BUG_CATCHER` 6 | Caterpie 11, Metapod 11 |
| `ROUTE3_COOLTRAINER_F3` | `OPP_LASS` 3 | Jigglypuff 14 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `ROUTE3_YOUNGSTER1` | 2 | `EVENT_BEAT_ROUTE_3_TRAINER_0` | [`Route3Youngster1BattleText`](Route3.md#route3youngster1battletext) | [`Route3Youngster1EndBattleText`](Route3.md#route3youngster1endbattletext) | [`Route3Youngster1AfterBattleText`](Route3.md#route3youngster1afterbattletext) |
| `ROUTE3_YOUNGSTER2` | 3 | `EVENT_BEAT_ROUTE_3_TRAINER_1` | [`Route3Youngster2BattleText`](Route3.md#route3youngster2battletext) | [`Route3Youngster2EndBattleText`](Route3.md#route3youngster2endbattletext) | [`Route3Youngster2AfterBattleText`](Route3.md#route3youngster2afterbattletext) |
| `ROUTE3_COOLTRAINER_F1` | 2 | `EVENT_BEAT_ROUTE_3_TRAINER_2` | [`Route3CooltrainerF1BattleText`](Route3.md#route3cooltrainerf1battletext) | [`Route3CooltrainerF1EndBattleText`](Route3.md#route3cooltrainerf1endbattletext) | [`Route3CooltrainerF1AfterBattleText`](Route3.md#route3cooltrainerf1afterbattletext) |
| `ROUTE3_YOUNGSTER3` | 1 | `EVENT_BEAT_ROUTE_3_TRAINER_3` | [`Route3Youngster3BattleText`](Route3.md#route3youngster3battletext) | [`Route3Youngster3EndBattleText`](Route3.md#route3youngster3endbattletext) | [`Route3Youngster3AfterBattleText`](Route3.md#route3youngster3afterbattletext) |
| `ROUTE3_COOLTRAINER_F2` | 4 | `EVENT_BEAT_ROUTE_3_TRAINER_4` | [`Route3CooltrainerF2BattleText`](Route3.md#route3cooltrainerf2battletext) | [`Route3CooltrainerF2EndBattleText`](Route3.md#route3cooltrainerf2endbattletext) | [`Route3CooltrainerF2AfterBattleText`](Route3.md#route3cooltrainerf2afterbattletext) |
| `ROUTE3_YOUNGSTER4` | 3 | `EVENT_BEAT_ROUTE_3_TRAINER_5` | [`Route3Youngster4BattleText`](Route3.md#route3youngster4battletext) | [`Route3Youngster4EndBattleText`](Route3.md#route3youngster4endbattletext) | [`Route3Youngster4AfterBattleText`](Route3.md#route3youngster4afterbattletext) |
| `ROUTE3_YOUNGSTER5` | 3 | `EVENT_BEAT_ROUTE_3_TRAINER_6` | [`Route3Youngster5BattleText`](Route3.md#route3youngster5battletext) | [`Route3Youngster5EndBattleText`](Route3.md#route3youngster5endbattletext) | [`Route3Youngster5AfterBattleText`](Route3.md#route3youngster5afterbattletext) |
| `ROUTE3_COOLTRAINER_F3` | 2 | `EVENT_BEAT_ROUTE_3_TRAINER_7` | [`Route3CooltrainerF3BattleText`](Route3.md#route3cooltrainerf3battletext) | [`Route3CooltrainerF3EndBattleText`](Route3.md#route3cooltrainerf3endbattletext) | [`Route3CooltrainerF3AfterBattleText`](Route3.md#route3cooltrainerf3afterbattletext) |

## Conditions and sequence

### `scripts/Route3.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `Route3TrainerHeader0` | 32 | `EVENT_BEAT_ROUTE_3_TRAINER_0` · range 2 · opening, defeat, after battle → [`_Route3Youngster1BattleText`](Route3.md#route3youngster1battletext) / [`_Route3Youngster1EndBattleText`](Route3.md#route3youngster1endbattletext) / [`_Route3Youngster1AfterBattleText`](Route3.md#route3youngster1afterbattletext) |
| `Route3TrainerHeader1` | 34 | `EVENT_BEAT_ROUTE_3_TRAINER_1` · range 3 · opening, defeat, after battle → [`_Route3Youngster2BattleText`](Route3.md#route3youngster2battletext) / [`_Route3Youngster2EndBattleText`](Route3.md#route3youngster2endbattletext) / [`_Route3Youngster2AfterBattleText`](Route3.md#route3youngster2afterbattletext) |
| `Route3TrainerHeader2` | 36 | `EVENT_BEAT_ROUTE_3_TRAINER_2` · range 2 · opening, defeat, after battle → [`_Route3CooltrainerF1BattleText`](Route3.md#route3cooltrainerf1battletext) / [`_Route3CooltrainerF1EndBattleText`](Route3.md#route3cooltrainerf1endbattletext) / [`_Route3CooltrainerF1AfterBattleText`](Route3.md#route3cooltrainerf1afterbattletext) |
| `Route3TrainerHeader3` | 38 | `EVENT_BEAT_ROUTE_3_TRAINER_3` · range 1 · opening, defeat, after battle → [`_Route3Youngster3BattleText`](Route3.md#route3youngster3battletext) / [`_Route3Youngster3EndBattleText`](Route3.md#route3youngster3endbattletext) / [`_Route3Youngster3AfterBattleText`](Route3.md#route3youngster3afterbattletext) |
| `Route3TrainerHeader4` | 40 | `EVENT_BEAT_ROUTE_3_TRAINER_4` · range 4 · opening, defeat, after battle → [`_Route3CooltrainerF2BattleText`](Route3.md#route3cooltrainerf2battletext) / [`_Route3CooltrainerF2EndBattleText`](Route3.md#route3cooltrainerf2endbattletext) / [`_Route3CooltrainerF2AfterBattleText`](Route3.md#route3cooltrainerf2afterbattletext) |
| `Route3TrainerHeader5` | 42 | `EVENT_BEAT_ROUTE_3_TRAINER_5` · range 3 · opening, defeat, after battle → [`_Route3Youngster4BattleText`](Route3.md#route3youngster4battletext) / [`_Route3Youngster4EndBattleText`](Route3.md#route3youngster4endbattletext) / [`_Route3Youngster4AfterBattleText`](Route3.md#route3youngster4afterbattletext) |
| `Route3TrainerHeader6` | 44 | `EVENT_BEAT_ROUTE_3_TRAINER_6` · range 3 · opening, defeat, after battle → [`_Route3Youngster5BattleText`](Route3.md#route3youngster5battletext) / [`_Route3Youngster5EndBattleText`](Route3.md#route3youngster5endbattletext) / [`_Route3Youngster5AfterBattleText`](Route3.md#route3youngster5afterbattletext) |
| `Route3TrainerHeader7` | 46–47 | `EVENT_BEAT_ROUTE_3_TRAINER_7` · range 2 · opening, defeat, after battle → [`_Route3CooltrainerF3BattleText`](Route3.md#route3cooltrainerf3battletext) / [`_Route3CooltrainerF3EndBattleText`](Route3.md#route3cooltrainerf3endbattletext) / [`_Route3CooltrainerF3AfterBattleText`](Route3.md#route3cooltrainerf3afterbattletext) |

## English dialogue

### Route3Text1

`_Route3Text1` · [text/Route3.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route3.asm#L1) · `Route3SuperNerdText`

~~~text
Whew... I better
take a rest...
Groan...

That tunnel from
CERULEAN takes a
lot out of you!
~~~

### Route3Youngster1BattleText

`_Route3Youngster1BattleText` · [text/Route3.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route3.asm#L11) · `Route3Youngster1BattleText`

~~~text
Hey! I met you in
VIRIDIAN FOREST!
~~~

### Route3Youngster1EndBattleText

`_Route3Youngster1EndBattleText` · [text/Route3.asm:16](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route3.asm#L16) · `Route3Youngster1EndBattleText`

~~~text
You
beat me again!
~~~

### Route3Youngster1AfterBattleText

`_Route3Youngster1AfterBattleText` · [text/Route3.asm:21](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route3.asm#L21) · `Route3Youngster1AfterBattleText`

~~~text
There are other
kinds of POKéMON
than those found
in the forest!
~~~

### Route3Youngster2BattleText

`_Route3Youngster2BattleText` · [text/Route3.asm:28](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route3.asm#L28) · `Route3Youngster2BattleText`

~~~text
Hi! I like shorts!
They're comfy and
easy to wear!
~~~

### Route3Youngster2EndBattleText

`_Route3Youngster2EndBattleText` · [text/Route3.asm:34](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route3.asm#L34) · `Route3Youngster2EndBattleText`

~~~text
I don't
believe it!
~~~

### Route3Youngster2AfterBattleText

`_Route3Youngster2AfterBattleText` · [text/Route3.asm:39](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route3.asm#L39) · `Route3Youngster2AfterBattleText`

~~~text
Are you storing
your POKéMON on
PC? Each BOX can
hold 20 POKéMON!
~~~

### Route3CooltrainerF1BattleText

`_Route3CooltrainerF1BattleText` · [text/Route3.asm:46](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route3.asm#L46) · `Route3CooltrainerF1BattleText`

~~~text
You looked at me,
didn't you?
~~~

### Route3CooltrainerF1EndBattleText

`_Route3CooltrainerF1EndBattleText` · [text/Route3.asm:51](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route3.asm#L51) · `Route3CooltrainerF1EndBattleText`

~~~text
You're
mean!
~~~

### Route3CooltrainerF1AfterBattleText

`_Route3CooltrainerF1AfterBattleText` · [text/Route3.asm:56](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route3.asm#L56) · `Route3CooltrainerF1AfterBattleText`

~~~text
Quit staring if
you don't want to
fight!
~~~

### Route3Youngster3BattleText

`_Route3Youngster3BattleText` · [text/Route3.asm:62](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route3.asm#L62) · `Route3Youngster3BattleText`

~~~text
Are you a trainer?
Let's fight!
~~~

### Route3Youngster3EndBattleText

`_Route3Youngster3EndBattleText` · [text/Route3.asm:67](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route3.asm#L67) · `Route3Youngster3EndBattleText`

~~~text
If I
had new POKéMON I
would've won!
~~~

### Route3Youngster3AfterBattleText

`_Route3Youngster3AfterBattleText` · [text/Route3.asm:73](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route3.asm#L73) · `Route3Youngster3AfterBattleText`

~~~text
If a POKéMON BOX
on the PC gets
full, just switch
to another BOX!
~~~

### Route3CooltrainerF2BattleText

`_Route3CooltrainerF2BattleText` · [text/Route3.asm:80](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route3.asm#L80) · `Route3CooltrainerF2BattleText`

~~~text
That look you
gave me, it's so
intriguing!
~~~

### Route3CooltrainerF2EndBattleText

`_Route3CooltrainerF2EndBattleText` · [text/Route3.asm:86](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route3.asm#L86) · `Route3CooltrainerF2EndBattleText`

~~~text
Be nice!
~~~

### Route3CooltrainerF2AfterBattleText

`_Route3CooltrainerF2AfterBattleText` · [text/Route3.asm:90](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route3.asm#L90) · `Route3CooltrainerF2AfterBattleText`

~~~text
Avoid fights by
not letting
people see you!
~~~

### Route3Youngster4BattleText

`_Route3Youngster4BattleText` · [text/Route3.asm:96](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route3.asm#L96) · `Route3Youngster4BattleText`

~~~text
Hey! You're not
wearing shorts!
~~~

### Route3Youngster4EndBattleText

`_Route3Youngster4EndBattleText` · [text/Route3.asm:101](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route3.asm#L101) · `Route3Youngster4EndBattleText`

~~~text
Lost!
Lost! Lost!
~~~

### Route3Youngster4AfterBattleText

`_Route3Youngster4AfterBattleText` · [text/Route3.asm:106](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route3.asm#L106) · `Route3Youngster4AfterBattleText`

~~~text
I always wear
shorts, even in
winter!
~~~

### Route3Youngster5BattleText

`_Route3Youngster5BattleText` · [text/Route3.asm:112](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route3.asm#L112) · `Route3Youngster5BattleText`

~~~text
You can fight my
new POKéMON!
~~~

### Route3Youngster5EndBattleText

`_Route3Youngster5EndBattleText` · [text/Route3.asm:117](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route3.asm#L117) · `Route3Youngster5EndBattleText`

~~~text
Done
like dinner!
~~~

### Route3Youngster5AfterBattleText

`_Route3Youngster5AfterBattleText` · [text/Route3.asm:122](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route3.asm#L122) · `Route3Youngster5AfterBattleText`

~~~text
Trained POKéMON
are stronger than
the wild ones!
~~~

### Route3CooltrainerF3BattleText

`_Route3CooltrainerF3BattleText` · [text/Route3.asm:128](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route3.asm#L128) · `Route3CooltrainerF3BattleText`

~~~text
Eek! Did you
touch me?
~~~

### Route3CooltrainerF3EndBattleText

`_Route3CooltrainerF3EndBattleText` · [text/Route3.asm:133](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route3.asm#L133) · `Route3CooltrainerF3EndBattleText`

~~~text
That's it?
~~~

### Route3CooltrainerF3AfterBattleText

`_Route3CooltrainerF3AfterBattleText` · [text/Route3.asm:137](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route3.asm#L137) · `Route3CooltrainerF3AfterBattleText`

~~~text
ROUTE 4 is at the
foot of MT.MOON.
~~~

### Route3SignText

`_Route3SignText` · [text/Route3.asm:142](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route3.asm#L142) · `Route3SignText`

~~~text
ROUTE 3
MT.MOON AHEAD
~~~

## Exits and connections

Sources · `data/maps/objects/Route3.asm` and `data/maps/headers/Route3.asm`

North → [Route4](Route4.md) · West → [PewterCity](PewterCity.md)

# Route15

[To Fuchsia City](../routes-12-18.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 39, 9 | Scenery | — | `TEXT_ROUTE15_SIGN` | [`Route15SignText`](Route15.md#route15signtext) |
| 41, 11 | `ROUTE15_COOLTRAINER_F1` | Stationary, facing south | `TEXT_ROUTE15_COOLTRAINER_F1` | `Route15CooltrainerF1Text` |
| 53, 10 | `ROUTE15_COOLTRAINER_F2` | Stationary, facing west | `TEXT_ROUTE15_COOLTRAINER_F2` | `Route15CooltrainerF2Text` |
| 31, 13 | `ROUTE15_COOLTRAINER_M1` | Stationary, facing north | `TEXT_ROUTE15_COOLTRAINER_M1` | `Route15CooltrainerM1Text` |
| 35, 13 | `ROUTE15_COOLTRAINER_M2` | Stationary, facing north | `TEXT_ROUTE15_COOLTRAINER_M2` | `Route15CooltrainerM2Text` |
| 53, 11 | `ROUTE15_BEAUTY1` | Stationary, facing south | `TEXT_ROUTE15_BEAUTY1` | `Route15Beauty1Text` |
| 41, 10 | `ROUTE15_BEAUTY2` | Stationary, facing east | `TEXT_ROUTE15_BEAUTY2` | `Route15Beauty2Text` |
| 48, 10 | `ROUTE15_BIKER1` | Stationary, facing south | `TEXT_ROUTE15_BIKER1` | `Route15Biker1Text` |
| 46, 10 | `ROUTE15_BIKER2` | Stationary, facing south | `TEXT_ROUTE15_BIKER2` | `Route15Biker2Text` |
| 37, 5 | `ROUTE15_COOLTRAINER_F3` | Stationary, facing east | `TEXT_ROUTE15_COOLTRAINER_F3` | `Route15CooltrainerF3Text` |
| 18, 13 | `ROUTE15_COOLTRAINER_F4` | Stationary, facing north | `TEXT_ROUTE15_COOLTRAINER_F4` | `Route15CooltrainerF4Text` |
| 18, 5 | `ROUTE15_TM_RAGE` · initially visible (`TOGGLE_ROUTE_15_ITEM`) · item `TM_RAGE` | Stationary, any direction | `TEXT_ROUTE15_TM_RAGE` | `PickUpItemText` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `ROUTE15_COOLTRAINER_F1` | `OPP_JR_TRAINER_F` 20 | Gloom 28, Oddish 28, Oddish 28 |
| `ROUTE15_COOLTRAINER_F2` | `OPP_JR_TRAINER_F` 21 | Pikachu 29, Raichu 29 |
| `ROUTE15_COOLTRAINER_M1` | `OPP_BIRD_KEEPER` 6 | Pidgeotto 26, Farfetchd 26, Doduo 26, Pidgey 26 |
| `ROUTE15_COOLTRAINER_M2` | `OPP_BIRD_KEEPER` 7 | Dodrio 28, Doduo 28, Doduo 28 |
| `ROUTE15_BEAUTY1` | `OPP_BEAUTY` 9 | Pidgeotto 29, Wigglytuff 29 |
| `ROUTE15_BEAUTY2` | `OPP_BEAUTY` 10 | Bulbasaur 29, Ivysaur 29 |
| `ROUTE15_BIKER1` | `OPP_BIKER` 3 | Koffing 25, Koffing 25, Weezing 25, Koffing 25, Grimer 25 |
| `ROUTE15_BIKER2` | `OPP_BIKER` 4 | Koffing 28, Grimer 28, Weezing 28 |
| `ROUTE15_COOLTRAINER_F3` | `OPP_JR_TRAINER_F` 22 | Clefairy 33 |
| `ROUTE15_COOLTRAINER_F4` | `OPP_JR_TRAINER_F` 23 | Bellsprout 29, Oddish 29, Tangela 29 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `ROUTE15_COOLTRAINER_F1` | 2 | `EVENT_BEAT_ROUTE_15_TRAINER_0` | [`Route15CooltrainerF1BattleText`](Route15.md#route15cooltrainerf1battletext) | [`Route15CooltrainerF1EndBattleText`](Route15.md#route15cooltrainerf1endbattletext) | [`Route15CooltrainerF1AfterBattleText`](Route15.md#route15cooltrainerf1afterbattletext) |
| `ROUTE15_COOLTRAINER_F2` | 3 | `EVENT_BEAT_ROUTE_15_TRAINER_1` | [`Route15CooltrainerF2BattleText`](Route15.md#route15cooltrainerf2battletext) | [`Route15CooltrainerF2EndBattleText`](Route15.md#route15cooltrainerf2endbattletext) | [`Route15CooltrainerF2AfterBattleText`](Route15.md#route15cooltrainerf2afterbattletext) |
| `ROUTE15_COOLTRAINER_M1` | 3 | `EVENT_BEAT_ROUTE_15_TRAINER_2` | [`Route15CooltrainerM1BattleText`](Route15.md#route15cooltrainerm1battletext) | [`Route15CooltrainerM1EndBattleText`](Route15.md#route15cooltrainerm1endbattletext) | [`Route15CooltrainerM1AfterBattleText`](Route15.md#route15cooltrainerm1afterbattletext) |
| `ROUTE15_COOLTRAINER_M2` | 3 | `EVENT_BEAT_ROUTE_15_TRAINER_3` | [`Route15CooltrainerM2BattleText`](Route15.md#route15cooltrainerm2battletext) | [`Route15CooltrainerM2EndBattleText`](Route15.md#route15cooltrainerm2endbattletext) | [`Route15CooltrainerM2AfterBattleText`](Route15.md#route15cooltrainerm2afterbattletext) |
| `ROUTE15_BEAUTY1` | 2 | `EVENT_BEAT_ROUTE_15_TRAINER_4` | [`Route15Beauty1BattleText`](Route15.md#route15beauty1battletext) | [`Route15Beauty1EndBattleText`](Route15.md#route15beauty1endbattletext) | [`Route15Beauty1AfterBattleText`](Route15.md#route15beauty1afterbattletext) |
| `ROUTE15_BEAUTY2` | 3 | `EVENT_BEAT_ROUTE_15_TRAINER_5` | [`Route15Beauty2BattleText`](Route15.md#route15beauty2battletext) | [`Route15Beauty2EndBattleText`](Route15.md#route15beauty2endbattletext) | [`Route15Beauty2AfterBattleText`](Route15.md#route15beauty2afterbattletext) |
| `ROUTE15_BIKER1` | 3 | `EVENT_BEAT_ROUTE_15_TRAINER_6` | [`Route15Biker1BattleText`](Route15.md#route15biker1battletext) | [`Route15Biker1EndBattleText`](Route15.md#route15biker1endbattletext) | [`Route15Biker1AfterBattleText`](Route15.md#route15biker1afterbattletext) |
| `ROUTE15_BIKER2` | 3 | `EVENT_BEAT_ROUTE_15_TRAINER_7` | [`Route15Biker2BattleText`](Route15.md#route15biker2battletext) | [`Route15Biker2EndBattleText`](Route15.md#route15biker2endbattletext) | [`Route15Biker2AfterBattleText`](Route15.md#route15biker2afterbattletext) |
| `ROUTE15_COOLTRAINER_F3` | 3 | `EVENT_BEAT_ROUTE_15_TRAINER_8` | [`Route15CooltrainerF3BattleText`](Route15.md#route15cooltrainerf3battletext) | [`Route15CooltrainerF3EndBattleText`](Route15.md#route15cooltrainerf3endbattletext) | [`Route15CooltrainerF3AfterBattleText`](Route15.md#route15cooltrainerf3afterbattletext) |
| `ROUTE15_COOLTRAINER_F4` | 3 | `EVENT_BEAT_ROUTE_15_TRAINER_9` | [`Route15CooltrainerF4BattleText`](Route15.md#route15cooltrainerf4battletext) | [`Route15CooltrainerF4EndBattleText`](Route15.md#route15cooltrainerf4endbattletext) | [`Route15CooltrainerF4AfterBattleText`](Route15.md#route15cooltrainerf4afterbattletext) |

## Conditions and sequence

### `scripts/Route15.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `Route15TrainerHeader0` | 34 | `EVENT_BEAT_ROUTE_15_TRAINER_0` · range 2 · opening, defeat, after battle → [`_Route15CooltrainerF1BattleText`](Route15.md#route15cooltrainerf1battletext) / [`_Route15CooltrainerF1EndBattleText`](Route15.md#route15cooltrainerf1endbattletext) / [`_Route15CooltrainerF1AfterBattleText`](Route15.md#route15cooltrainerf1afterbattletext) |
| `Route15TrainerHeader1` | 36 | `EVENT_BEAT_ROUTE_15_TRAINER_1` · range 3 · opening, defeat, after battle → [`_Route15CooltrainerF2BattleText`](Route15.md#route15cooltrainerf2battletext) / [`_Route15CooltrainerF2EndBattleText`](Route15.md#route15cooltrainerf2endbattletext) / [`_Route15CooltrainerF2AfterBattleText`](Route15.md#route15cooltrainerf2afterbattletext) |
| `Route15TrainerHeader2` | 38 | `EVENT_BEAT_ROUTE_15_TRAINER_2` · range 3 · opening, defeat, after battle → [`_Route15CooltrainerM1BattleText`](Route15.md#route15cooltrainerm1battletext) / [`_Route15CooltrainerM1EndBattleText`](Route15.md#route15cooltrainerm1endbattletext) / [`_Route15CooltrainerM1AfterBattleText`](Route15.md#route15cooltrainerm1afterbattletext) |
| `Route15TrainerHeader3` | 40 | `EVENT_BEAT_ROUTE_15_TRAINER_3` · range 3 · opening, defeat, after battle → [`_Route15CooltrainerM2BattleText`](Route15.md#route15cooltrainerm2battletext) / [`_Route15CooltrainerM2EndBattleText`](Route15.md#route15cooltrainerm2endbattletext) / [`_Route15CooltrainerM2AfterBattleText`](Route15.md#route15cooltrainerm2afterbattletext) |
| `Route15TrainerHeader4` | 42 | `EVENT_BEAT_ROUTE_15_TRAINER_4` · range 2 · opening, defeat, after battle → [`_Route15Beauty1BattleText`](Route15.md#route15beauty1battletext) / [`_Route15Beauty1EndBattleText`](Route15.md#route15beauty1endbattletext) / [`_Route15Beauty1AfterBattleText`](Route15.md#route15beauty1afterbattletext) |
| `Route15TrainerHeader5` | 44 | `EVENT_BEAT_ROUTE_15_TRAINER_5` · range 3 · opening, defeat, after battle → [`_Route15Beauty2BattleText`](Route15.md#route15beauty2battletext) / [`_Route15Beauty2EndBattleText`](Route15.md#route15beauty2endbattletext) / [`_Route15Beauty2AfterBattleText`](Route15.md#route15beauty2afterbattletext) |
| `Route15TrainerHeader6` | 46 | `EVENT_BEAT_ROUTE_15_TRAINER_6` · range 3 · opening, defeat, after battle → [`_Route15Biker1BattleText`](Route15.md#route15biker1battletext) / [`_Route15Biker1EndBattleText`](Route15.md#route15biker1endbattletext) / [`_Route15Biker1AfterBattleText`](Route15.md#route15biker1afterbattletext) |
| `Route15TrainerHeader7` | 48 | `EVENT_BEAT_ROUTE_15_TRAINER_7` · range 3 · opening, defeat, after battle → [`_Route15Biker2BattleText`](Route15.md#route15biker2battletext) / [`_Route15Biker2EndBattleText`](Route15.md#route15biker2endbattletext) / [`_Route15Biker2AfterBattleText`](Route15.md#route15biker2afterbattletext) |
| `Route15TrainerHeader8` | 50 | `EVENT_BEAT_ROUTE_15_TRAINER_8` · range 3 · opening, defeat, after battle → [`_Route15CooltrainerF3BattleText`](Route15.md#route15cooltrainerf3battletext) / [`_Route15CooltrainerF3EndBattleText`](Route15.md#route15cooltrainerf3endbattletext) / [`_Route15CooltrainerF3AfterBattleText`](Route15.md#route15cooltrainerf3afterbattletext) |
| `Route15TrainerHeader9` | 52–53 | `EVENT_BEAT_ROUTE_15_TRAINER_9` · range 3 · opening, defeat, after battle → [`_Route15CooltrainerF4BattleText`](Route15.md#route15cooltrainerf4battletext) / [`_Route15CooltrainerF4EndBattleText`](Route15.md#route15cooltrainerf4endbattletext) / [`_Route15CooltrainerF4AfterBattleText`](Route15.md#route15cooltrainerf4afterbattletext) |

## English dialogue

### Route15CooltrainerF1BattleText

`_Route15CooltrainerF1BattleText` · [text/Route15.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15.asm#L1) · `Route15CooltrainerF1BattleText`

~~~text
Let me try out the
POKéMON I just
got in a trade!
~~~

### Route15CooltrainerF1EndBattleText

`_Route15CooltrainerF1EndBattleText` · [text/Route15.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15.asm#L7) · `Route15CooltrainerF1EndBattleText`

~~~text
Not
good enough!
~~~

### Route15CooltrainerF1AfterBattleText

`_Route15CooltrainerF1AfterBattleText` · [text/Route15.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15.asm#L12) · `Route15CooltrainerF1AfterBattleText`

~~~text
You can't change
the nickname of
any POKéMON you
get in a trade.

Only the Original
Trainer can.
~~~

### Route15CooltrainerF2BattleText

`_Route15CooltrainerF2BattleText` · [text/Route15.asm:22](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15.asm#L22) · `Route15CooltrainerF2BattleText`

~~~text
You look gentle,
so I think I can
beat you!
~~~

### Route15CooltrainerF2EndBattleText

`_Route15CooltrainerF2EndBattleText` · [text/Route15.asm:28](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15.asm#L28) · `Route15CooltrainerF2EndBattleText`

~~~text
No,
wrong!
~~~

### Route15CooltrainerF2AfterBattleText

`_Route15CooltrainerF2AfterBattleText` · [text/Route15.asm:33](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15.asm#L33) · `Route15CooltrainerF2AfterBattleText`

~~~text
I'm afraid of
BIKERs, they look
so ugly and mean!
~~~

### Route15CooltrainerM1BattleText

`_Route15CooltrainerM1BattleText` · [text/Route15.asm:39](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15.asm#L39) · `Route15CooltrainerM1BattleText`

~~~text
When I whistle, I
can summon bird
POKéMON!
~~~

### Route15CooltrainerM1EndBattleText

`_Route15CooltrainerM1EndBattleText` · [text/Route15.asm:45](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15.asm#L45) · `Route15CooltrainerM1EndBattleText`

~~~text
Ow!
That's tragic!
~~~

### Route15CooltrainerM1AfterBattleText

`_Route15CooltrainerM1AfterBattleText` · [text/Route15.asm:50](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15.asm#L50) · `Route15CooltrainerM1AfterBattleText`

~~~text
Maybe I'm not cut
out for battles.
~~~

### Route15CooltrainerM2BattleText

`_Route15CooltrainerM2BattleText` · [text/Route15.asm:55](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15.asm#L55) · `Route15CooltrainerM2BattleText`

~~~text
Hmm? My birds are
shivering! You're
good, aren't you?
~~~

### Route15CooltrainerM2EndBattleText

`_Route15CooltrainerM2EndBattleText` · [text/Route15.asm:61](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15.asm#L61) · `Route15CooltrainerM2EndBattleText`

~~~text
Just
as I thought!
~~~

### Route15CooltrainerM2AfterBattleText

`_Route15CooltrainerM2AfterBattleText` · [text/Route15.asm:66](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15.asm#L66) · `Route15CooltrainerM2AfterBattleText`

~~~text
Did you know moves
like EARTHQUAKE
don't have any
effect on birds?
~~~

### Route15Beauty1BattleText

`_Route15Beauty1BattleText` · [text/Route15.asm:73](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15.asm#L73) · `Route15Beauty1BattleText`

~~~text
Oh, you're a
little cutie!
~~~

### Route15Beauty1EndBattleText

`_Route15Beauty1EndBattleText` · [text/Route15.asm:78](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15.asm#L78) · `Route15Beauty1EndBattleText`

~~~text
You looked
so cute too!
~~~

### Route15Beauty1AfterBattleText

`_Route15Beauty1AfterBattleText` · [text/Route15.asm:83](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15.asm#L83) · `Route15Beauty1AfterBattleText`

~~~text
I forgive you!
I can take it!
~~~

### Route15Beauty2BattleText

`_Route15Beauty2BattleText` · [text/Route15.asm:88](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15.asm#L88) · `Route15Beauty2BattleText`

~~~text
I raise POKéMON
because I live
alone!
~~~

### Route15Beauty2EndBattleText

`_Route15Beauty2EndBattleText` · [text/Route15.asm:94](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15.asm#L94) · `Route15Beauty2EndBattleText`

~~~text
I didn't
ask for this!
~~~

### Route15Beauty2AfterBattleText

`_Route15Beauty2AfterBattleText` · [text/Route15.asm:99](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15.asm#L99) · `Route15Beauty2AfterBattleText`

~~~text
I just like going
home to be with
my POKéMON!
~~~

### Route15Biker1BattleText

`_Route15Biker1BattleText` · [text/Route15.asm:105](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15.asm#L105) · `Route15Biker1BattleText`

~~~text
Hey kid! C'mon!
I just got these!
~~~

### Route15Biker1EndBattleText

`_Route15Biker1EndBattleText` · [text/Route15.asm:110](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15.asm#L110) · `Route15Biker1EndBattleText`

~~~text
Why
not?
~~~

### Route15Biker1AfterBattleText

`_Route15Biker1AfterBattleText` · [text/Route15.asm:115](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15.asm#L115) · `Route15Biker1AfterBattleText`

~~~text
You only live
once, so I live
as an outlaw!
TEAM ROCKET RULES!
~~~

### Route15Biker2BattleText

`_Route15Biker2BattleText` · [text/Route15.asm:122](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15.asm#L122) · `Route15Biker2BattleText`

~~~text
Fork over all your
cash when you
lose to me, kid!
~~~

### Route15Biker2EndBattleText

`_Route15Biker2EndBattleText` · [text/Route15.asm:128](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15.asm#L128) · `Route15Biker2EndBattleText`

~~~text
That
can't be true!
~~~

### Route15Biker2AfterBattleText

`_Route15Biker2AfterBattleText` · [text/Route15.asm:133](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15.asm#L133) · `Route15Biker2AfterBattleText`

~~~text
I was just joking
about the money!
~~~

### Route15CooltrainerF3BattleText

`_Route15CooltrainerF3BattleText` · [text/Route15.asm:138](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15.asm#L138) · `Route15CooltrainerF3BattleText`

~~~text
What's cool?
Trading POKéMON!
~~~

### Route15CooltrainerF3EndBattleText

`_Route15CooltrainerF3EndBattleText` · [text/Route15.asm:143](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15.asm#L143) · `Route15CooltrainerF3EndBattleText`

~~~text
I
said trade!
~~~

### Route15CooltrainerF3AfterBattleText

`_Route15CooltrainerF3AfterBattleText` · [text/Route15.asm:148](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15.asm#L148) · `Route15CooltrainerF3AfterBattleText`

~~~text
I trade POKéMON
with my friends!
~~~

### Route15CooltrainerF4BattleText

`_Route15CooltrainerF4BattleText` · [text/Route15.asm:153](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15.asm#L153) · `Route15CooltrainerF4BattleText`

~~~text
Want to play with
my POKéMON?
~~~

### Route15CooltrainerF4EndBattleText

`_Route15CooltrainerF4EndBattleText` · [text/Route15.asm:158](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15.asm#L158) · `Route15CooltrainerF4EndBattleText`

~~~text
I was
too impatient!
~~~

### Route15CooltrainerF4AfterBattleText

`_Route15CooltrainerF4AfterBattleText` · [text/Route15.asm:163](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15.asm#L163) · `Route15CooltrainerF4AfterBattleText`

~~~text
I'll go train with
weaker people.
~~~

### Route15SignText

`_Route15SignText` · [text/Route15.asm:168](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15.asm#L168) · `Route15SignText`

~~~text
ROUTE 15
West to FUCHSIA
CITY
~~~

## Exits and connections

Sources · `data/maps/objects/Route15.asm` and `data/maps/headers/Route15.asm`

West → [FuchsiaCity](FuchsiaCity.md) · East → [Route14](Route14.md)

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 7, 8 | [Route15Gate1F](Route15Gate1F.md) | 1 |
| 2 | 7, 9 | [Route15Gate1F](Route15Gate1F.md) | 2 |
| 3 | 14, 8 | [Route15Gate1F](Route15Gate1F.md) | 3 |
| 4 | 14, 9 | [Route15Gate1F](Route15Gate1F.md) | 4 |

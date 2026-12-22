# Route14

[To Fuchsia City](../routes-12-18.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 17, 13 | Scenery | — | `TEXT_ROUTE14_SIGN` | [`Route14SignText`](Route14.md#route14signtext) |
| 4, 4 | `ROUTE14_COOLTRAINER_M1` | Stationary, facing south | `TEXT_ROUTE14_COOLTRAINER_M1` | `Route14CooltrainerM1Text` |
| 15, 6 | `ROUTE14_COOLTRAINER_M2` | Stationary, facing south | `TEXT_ROUTE14_COOLTRAINER_M2` | `Route14CooltrainerM2Text` |
| 12, 11 | `ROUTE14_COOLTRAINER_M3` | Stationary, facing south | `TEXT_ROUTE14_COOLTRAINER_M3` | `Route14CooltrainerM3Text` |
| 14, 15 | `ROUTE14_COOLTRAINER_M4` | Stationary, facing north | `TEXT_ROUTE14_COOLTRAINER_M4` | `Route14CooltrainerM4Text` |
| 15, 31 | `ROUTE14_COOLTRAINER_M5` | Stationary, facing west | `TEXT_ROUTE14_COOLTRAINER_M5` | `Route14CooltrainerM5Text` |
| 6, 49 | `ROUTE14_COOLTRAINER_M6` | Stationary, facing north | `TEXT_ROUTE14_COOLTRAINER_M6` | `Route14CooltrainerM6Text` |
| 5, 39 | `ROUTE14_BIKER1` | Stationary, facing south | `TEXT_ROUTE14_BIKER1` | `Route14Biker1Text` |
| 4, 30 | `ROUTE14_BIKER2` | Stationary, facing east | `TEXT_ROUTE14_BIKER2` | `Route14Biker2Text` |
| 15, 30 | `ROUTE14_BIKER3` | Stationary, facing west | `TEXT_ROUTE14_BIKER3` | `Route14Biker3Text` |
| 4, 31 | `ROUTE14_BIKER4` | Stationary, facing east | `TEXT_ROUTE14_BIKER4` | `Route14Biker4Text` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `ROUTE14_COOLTRAINER_M1` | `OPP_BIRD_KEEPER` 14 | Pidgey 28, Doduo 28, Pidgeotto 28 |
| `ROUTE14_COOLTRAINER_M2` | `OPP_BIRD_KEEPER` 15 | Pidgey 26, Spearow 26, Pidgey 26, Fearow 26 |
| `ROUTE14_COOLTRAINER_M3` | `OPP_BIRD_KEEPER` 16 | Pidgeotto 29, Fearow 29 |
| `ROUTE14_COOLTRAINER_M4` | `OPP_BIRD_KEEPER` 17 | Spearow 28, Doduo 28, Fearow 28 |
| `ROUTE14_COOLTRAINER_M5` | `OPP_BIRD_KEEPER` 4 | Farfetchd 33 |
| `ROUTE14_COOLTRAINER_M6` | `OPP_BIRD_KEEPER` 5 | Spearow 29, Fearow 29 |
| `ROUTE14_BIKER1` | `OPP_BIKER` 13 | Koffing 26, Koffing 26, Grimer 26, Koffing 26 |
| `ROUTE14_BIKER2` | `OPP_BIKER` 14 | Grimer 28, Grimer 28, Koffing 28 |
| `ROUTE14_BIKER3` | `OPP_BIKER` 15 | Koffing 29, Muk 29 |
| `ROUTE14_BIKER4` | `OPP_BIKER` 2 | Koffing 29, Grimer 29 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `ROUTE14_COOLTRAINER_M1` | 2 | `EVENT_BEAT_ROUTE_14_TRAINER_0` | [`Route14CooltrainerM1BattleText`](Route14.md#route14cooltrainerm1battletext) | [`Route14CooltrainerM1EndBattleText`](Route14.md#route14cooltrainerm1endbattletext) | [`Route14CooltrainerM1AfterBattleText`](Route14.md#route14cooltrainerm1afterbattletext) |
| `ROUTE14_COOLTRAINER_M2` | 2 | `EVENT_BEAT_ROUTE_14_TRAINER_1` | [`Route14CooltrainerM2BattleText`](Route14.md#route14cooltrainerm2battletext) | [`Route14CooltrainerM2EndBattleText`](Route14.md#route14cooltrainerm2endbattletext) | [`Route14CooltrainerM2AfterBattleText`](Route14.md#route14cooltrainerm2afterbattletext) |
| `ROUTE14_COOLTRAINER_M3` | 4 | `EVENT_BEAT_ROUTE_14_TRAINER_2` | [`Route14CooltrainerM3BattleText`](Route14.md#route14cooltrainerm3battletext) | [`Route14CooltrainerM3EndBattleText`](Route14.md#route14cooltrainerm3endbattletext) | [`Route14CooltrainerM3AfterBattleText`](Route14.md#route14cooltrainerm3afterbattletext) |
| `ROUTE14_COOLTRAINER_M4` | 3 | `EVENT_BEAT_ROUTE_14_TRAINER_3` | [`Route14CooltrainerM4BattleText`](Route14.md#route14cooltrainerm4battletext) | [`Route14CooltrainerM4EndBattleText`](Route14.md#route14cooltrainerm4endbattletext) | [`Route14CooltrainerM4AfterBattleText`](Route14.md#route14cooltrainerm4afterbattletext) |
| `ROUTE14_COOLTRAINER_M5` | 3 | `EVENT_BEAT_ROUTE_14_TRAINER_4` | [`Route14CooltrainerM5BattleText`](Route14.md#route14cooltrainerm5battletext) | [`Route14CooltrainerM5EndBattleText`](Route14.md#route14cooltrainerm5endbattletext) | [`Route14CooltrainerM5AfterBattleText`](Route14.md#route14cooltrainerm5afterbattletext) |
| `ROUTE14_COOLTRAINER_M6` | 4 | `EVENT_BEAT_ROUTE_14_TRAINER_5` | [`Route14CooltrainerM6BattleText`](Route14.md#route14cooltrainerm6battletext) | [`Route14CooltrainerM6EndBattleText`](Route14.md#route14cooltrainerm6endbattletext) | [`Route14CooltrainerM6AfterBattleText`](Route14.md#route14cooltrainerm6afterbattletext) |
| `ROUTE14_BIKER1` | 4 | `EVENT_BEAT_ROUTE_14_TRAINER_6` | [`Route14Biker1BattleText`](Route14.md#route14biker1battletext) | [`Route14Biker1EndBattleText`](Route14.md#route14biker1endbattletext) | [`Route14Biker1AfterBattleText`](Route14.md#route14biker1afterbattletext) |
| `ROUTE14_BIKER2` | 4 | `EVENT_BEAT_ROUTE_14_TRAINER_7` | [`Route14Biker2BattleText`](Route14.md#route14biker2battletext) | [`Route14Biker2EndBattleText`](Route14.md#route14biker2endbattletext) | [`Route14Biker2AfterBattleText`](Route14.md#route14biker2afterbattletext) |
| `ROUTE14_BIKER3` | 3 | `EVENT_BEAT_ROUTE_14_TRAINER_8` | [`Route14Biker3BattleText`](Route14.md#route14biker3battletext) | [`Route14Biker3EndBattleText`](Route14.md#route14biker3endbattletext) | [`Route14Biker3AfterBattleText`](Route14.md#route14biker3afterbattletext) |
| `ROUTE14_BIKER4` | 4 | `EVENT_BEAT_ROUTE_14_TRAINER_9` | [`Route14Biker4BattleText`](Route14.md#route14biker4battletext) | [`Route14Biker4EndBattleText`](Route14.md#route14biker4endbattletext) | [`Route14Biker4AfterBattleText`](Route14.md#route14biker4afterbattletext) |

## Conditions and sequence

### `scripts/Route14.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `Route14TrainerHeader0` | 33 | `EVENT_BEAT_ROUTE_14_TRAINER_0` · range 2 · opening, defeat, after battle → [`_Route14CooltrainerM1BattleText`](Route14.md#route14cooltrainerm1battletext) / [`_Route14CooltrainerM1EndBattleText`](Route14.md#route14cooltrainerm1endbattletext) / [`_Route14CooltrainerM1AfterBattleText`](Route14.md#route14cooltrainerm1afterbattletext) |
| `Route14TrainerHeader1` | 35 | `EVENT_BEAT_ROUTE_14_TRAINER_1` · range 2 · opening, defeat, after battle → [`_Route14CooltrainerM2BattleText`](Route14.md#route14cooltrainerm2battletext) / [`_Route14CooltrainerM2EndBattleText`](Route14.md#route14cooltrainerm2endbattletext) / [`_Route14CooltrainerM2AfterBattleText`](Route14.md#route14cooltrainerm2afterbattletext) |
| `Route14TrainerHeader2` | 37 | `EVENT_BEAT_ROUTE_14_TRAINER_2` · range 4 · opening, defeat, after battle → [`_Route14CooltrainerM3BattleText`](Route14.md#route14cooltrainerm3battletext) / [`_Route14CooltrainerM3EndBattleText`](Route14.md#route14cooltrainerm3endbattletext) / [`_Route14CooltrainerM3AfterBattleText`](Route14.md#route14cooltrainerm3afterbattletext) |
| `Route14TrainerHeader3` | 39 | `EVENT_BEAT_ROUTE_14_TRAINER_3` · range 3 · opening, defeat, after battle → [`_Route14CooltrainerM4BattleText`](Route14.md#route14cooltrainerm4battletext) / [`_Route14CooltrainerM4EndBattleText`](Route14.md#route14cooltrainerm4endbattletext) / [`_Route14CooltrainerM4AfterBattleText`](Route14.md#route14cooltrainerm4afterbattletext) |
| `Route14TrainerHeader4` | 41 | `EVENT_BEAT_ROUTE_14_TRAINER_4` · range 3 · opening, defeat, after battle → [`_Route14CooltrainerM5BattleText`](Route14.md#route14cooltrainerm5battletext) / [`_Route14CooltrainerM5EndBattleText`](Route14.md#route14cooltrainerm5endbattletext) / [`_Route14CooltrainerM5AfterBattleText`](Route14.md#route14cooltrainerm5afterbattletext) |
| `Route14TrainerHeader5` | 43 | `EVENT_BEAT_ROUTE_14_TRAINER_5` · range 4 · opening, defeat, after battle → [`_Route14CooltrainerM6BattleText`](Route14.md#route14cooltrainerm6battletext) / [`_Route14CooltrainerM6EndBattleText`](Route14.md#route14cooltrainerm6endbattletext) / [`_Route14CooltrainerM6AfterBattleText`](Route14.md#route14cooltrainerm6afterbattletext) |
| `Route14TrainerHeader6` | 45 | `EVENT_BEAT_ROUTE_14_TRAINER_6` · range 4 · opening, defeat, after battle → [`_Route14Biker1BattleText`](Route14.md#route14biker1battletext) / [`_Route14Biker1EndBattleText`](Route14.md#route14biker1endbattletext) / [`_Route14Biker1AfterBattleText`](Route14.md#route14biker1afterbattletext) |
| `Route14TrainerHeader7` | 47 | `EVENT_BEAT_ROUTE_14_TRAINER_7` · range 4 · opening, defeat, after battle → [`_Route14Biker2BattleText`](Route14.md#route14biker2battletext) / [`_Route14Biker2EndBattleText`](Route14.md#route14biker2endbattletext) / [`_Route14Biker2AfterBattleText`](Route14.md#route14biker2afterbattletext) |
| `Route14TrainerHeader8` | 49 | `EVENT_BEAT_ROUTE_14_TRAINER_8` · range 3 · opening, defeat, after battle → [`_Route14Biker3BattleText`](Route14.md#route14biker3battletext) / [`_Route14Biker3EndBattleText`](Route14.md#route14biker3endbattletext) / [`_Route14Biker3AfterBattleText`](Route14.md#route14biker3afterbattletext) |
| `Route14TrainerHeader9` | 51–52 | `EVENT_BEAT_ROUTE_14_TRAINER_9` · range 4 · opening, defeat, after battle → [`_Route14Biker4BattleText`](Route14.md#route14biker4battletext) / [`_Route14Biker4EndBattleText`](Route14.md#route14biker4endbattletext) / [`_Route14Biker4AfterBattleText`](Route14.md#route14biker4afterbattletext) |

## English dialogue

### Route14CooltrainerM1BattleText

`_Route14CooltrainerM1BattleText` · [text/Route14.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route14.asm#L1) · `Route14CooltrainerM1BattleText`

~~~text
You need to use
TMs to teach good
moves to POKéMON!
~~~

### Route14CooltrainerM1EndBattleText

`_Route14CooltrainerM1EndBattleText` · [text/Route14.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route14.asm#L7) · `Route14CooltrainerM1EndBattleText`

~~~text
Not
good enough!
~~~

### Route14CooltrainerM1AfterBattleText

`_Route14CooltrainerM1AfterBattleText` · [text/Route14.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route14.asm#L12) · `Route14CooltrainerM1AfterBattleText`

~~~text
You have some HMs
right? POKéMON
can't ever forget
those moves.
~~~

### Route14CooltrainerM2BattleText

`_Route14CooltrainerM2BattleText` · [text/Route14.asm:19](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route14.asm#L19) · `Route14CooltrainerM2BattleText`

~~~text
My bird POKéMON
should be ready
for battle.
~~~

### Route14CooltrainerM2EndBattleText

`_Route14CooltrainerM2EndBattleText` · [text/Route14.asm:25](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route14.asm#L25) · `Route14CooltrainerM2EndBattleText`

~~~text
Not
ready yet!
~~~

### Route14CooltrainerM2AfterBattleText

`_Route14CooltrainerM2AfterBattleText` · [text/Route14.asm:30](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route14.asm#L30) · `Route14CooltrainerM2AfterBattleText`

~~~text
They need to learn
better moves.
~~~

### Route14CooltrainerM3BattleText

`_Route14CooltrainerM3BattleText` · [text/Route14.asm:35](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route14.asm#L35) · `Route14CooltrainerM3BattleText`

~~~text
TMs are on sale
in CELADON!
But, only a few
people have HMs!
~~~

### Route14CooltrainerM3EndBattleText

`_Route14CooltrainerM3EndBattleText` · [text/Route14.asm:42](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route14.asm#L42) · `Route14CooltrainerM3EndBattleText`

~~~text
Aww,
bummer!
~~~

### Route14CooltrainerM3AfterBattleText

`_Route14CooltrainerM3AfterBattleText` · [text/Route14.asm:47](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route14.asm#L47) · `Route14CooltrainerM3AfterBattleText`

~~~text
Teach POKéMON
moves of the same
element type for
more power.
~~~

### Route14CooltrainerM4BattleText

`_Route14CooltrainerM4BattleText` · [text/Route14.asm:54](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route14.asm#L54) · `Route14CooltrainerM4BattleText`

~~~text
Have you taught
your bird POKéMON
how to FLY?
~~~

### Route14CooltrainerM4EndBattleText

`_Route14CooltrainerM4EndBattleText` · [text/Route14.asm:60](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route14.asm#L60) · `Route14CooltrainerM4EndBattleText`

~~~text
Shot
down in flames!
~~~

### Route14CooltrainerM4AfterBattleText

`_Route14CooltrainerM4AfterBattleText` · [text/Route14.asm:65](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route14.asm#L65) · `Route14CooltrainerM4AfterBattleText`

~~~text
Bird POKéMON are
my true love!
~~~

### Route14CooltrainerM5BattleText

`_Route14CooltrainerM5BattleText` · [text/Route14.asm:70](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route14.asm#L70) · `Route14CooltrainerM5BattleText`

~~~text
Have you heard of
the legendary
POKéMON?
~~~

### Route14CooltrainerM5EndBattleText

`_Route14CooltrainerM5EndBattleText` · [text/Route14.asm:76](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route14.asm#L76) · `Route14CooltrainerM5EndBattleText`

~~~text
Why?
Why'd I lose?
~~~

### Route14CooltrainerM5AfterBattleText

`_Route14CooltrainerM5AfterBattleText` · [text/Route14.asm:81](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route14.asm#L81) · `Route14CooltrainerM5AfterBattleText`

~~~text
The 3 legendary
POKéMON are all
birds of prey.
~~~

### Route14CooltrainerM6BattleText

`_Route14CooltrainerM6BattleText` · [text/Route14.asm:87](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route14.asm#L87) · `Route14CooltrainerM6BattleText`

~~~text
I'm not into it,
but OK! Let's go!
~~~

### Route14CooltrainerM6EndBattleText

`_Route14CooltrainerM6EndBattleText` · [text/Route14.asm:92](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route14.asm#L92) · `Route14CooltrainerM6EndBattleText`

~~~text
I
knew it!
~~~

### Route14CooltrainerM6AfterBattleText

`_Route14CooltrainerM6AfterBattleText` · [text/Route14.asm:97](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route14.asm#L97) · `Route14CooltrainerM6AfterBattleText`

~~~text
Winning, losing,
it doesn't matter
in the long run!
~~~

### Route14Biker1BattleText

`_Route14Biker1BattleText` · [text/Route14.asm:103](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route14.asm#L103) · `Route14Biker1BattleText`

~~~text
C'mon, c'mon.
Let's go, let's
go, let's go!
~~~

### Route14Biker1EndBattleText

`_Route14Biker1EndBattleText` · [text/Route14.asm:109](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route14.asm#L109) · `Route14Biker1EndBattleText`

~~~text
Arrg!
Lost! Get lost!
~~~

### Route14Biker1AfterBattleText

`_Route14Biker1AfterBattleText` · [text/Route14.asm:114](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route14.asm#L114) · `Route14Biker1AfterBattleText`

~~~text
What, what, what?
What do you want?
~~~

### Route14Biker2BattleText

`_Route14Biker2BattleText` · [text/Route14.asm:119](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route14.asm#L119) · `Route14Biker2BattleText`

~~~text
Perfect! I need to
burn some time!
~~~

### Route14Biker2EndBattleText

`_Route14Biker2EndBattleText` · [text/Route14.asm:124](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route14.asm#L124) · `Route14Biker2EndBattleText`

~~~text
What?
You!?
~~~

### Route14Biker2AfterBattleText

`_Route14Biker2AfterBattleText` · [text/Route14.asm:129](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route14.asm#L129) · `Route14Biker2AfterBattleText`

~~~text
Raising POKéMON
is a drag, man.
~~~

### Route14Biker3BattleText

`_Route14Biker3BattleText` · [text/Route14.asm:134](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route14.asm#L134) · `Route14Biker3BattleText`

~~~text
We ride out here
because there's
more room!
~~~

### Route14Biker3EndBattleText

`_Route14Biker3EndBattleText` · [text/Route14.asm:140](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route14.asm#L140) · `Route14Biker3EndBattleText`

~~~text
Wipe out!
~~~

### Route14Biker3AfterBattleText

`_Route14Biker3AfterBattleText` · [text/Route14.asm:144](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route14.asm#L144) · `Route14Biker3AfterBattleText`

~~~text
It's cool you
made your POKéMON
so strong!

Might is right!
And you know it!
~~~

### Route14Biker4BattleText

`_Route14Biker4BattleText` · [text/Route14.asm:153](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route14.asm#L153) · `Route14Biker4BattleText`

~~~text
POKéMON fight?
Cool! Rumble!
~~~

### Route14Biker4EndBattleText

`_Route14Biker4EndBattleText` · [text/Route14.asm:158](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route14.asm#L158) · `Route14Biker4EndBattleText`

~~~text
Blown
away!
~~~

### Route14Biker4AfterBattleText

`_Route14Biker4AfterBattleText` · [text/Route14.asm:163](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route14.asm#L163) · `Route14Biker4AfterBattleText`

~~~text
You know who'd
win, you and me
one on one!
~~~

### Route14SignText

`_Route14SignText` · [text/Route14.asm:169](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route14.asm#L169) · `Route14SignText`

~~~text
ROUTE 14
West to FUCHSIA
CITY
~~~

## Exits and connections

Sources · `data/maps/objects/Route14.asm` and `data/maps/headers/Route14.asm`

West → [Route15](Route15.md) · East → [Route13](Route13.md)

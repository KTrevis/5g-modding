# Route19

[Seafoam Islands](../seafoam-islands.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 11, 9 | Scenery | — | `TEXT_ROUTE19_SIGN` | [`Route19SignText`](Route19.md#route19signtext) |
| 8, 7 | `ROUTE19_COOLTRAINER_M1` | Stationary, facing west | `TEXT_ROUTE19_COOLTRAINER_M1` | `Route19CooltrainerM1Text` |
| 13, 7 | `ROUTE19_COOLTRAINER_M2` | Stationary, facing west | `TEXT_ROUTE19_COOLTRAINER_M2` | `Route19CooltrainerM2Text` |
| 13, 25 | `ROUTE19_SWIMMER1` | Stationary, facing west | `TEXT_ROUTE19_SWIMMER1` | `Route19Swimmer1Text` |
| 4, 27 | `ROUTE19_SWIMMER2` | Stationary, facing east | `TEXT_ROUTE19_SWIMMER2` | `Route19Swimmer2Text` |
| 16, 31 | `ROUTE19_SWIMMER3` | Stationary, facing north | `TEXT_ROUTE19_SWIMMER3` | `Route19Swimmer3Text` |
| 9, 11 | `ROUTE19_SWIMMER4` | Stationary, facing south | `TEXT_ROUTE19_SWIMMER4` | `Route19Swimmer4Text` |
| 8, 43 | `ROUTE19_SWIMMER5` | Stationary, facing west | `TEXT_ROUTE19_SWIMMER5` | `Route19Swimmer5Text` |
| 11, 43 | `ROUTE19_SWIMMER6` | Stationary, facing east | `TEXT_ROUTE19_SWIMMER6` | `Route19Swimmer6Text` |
| 9, 42 | `ROUTE19_SWIMMER7` | Stationary, facing north | `TEXT_ROUTE19_SWIMMER7` | `Route19Swimmer7Text` |
| 10, 44 | `ROUTE19_SWIMMER8` | Stationary, facing south | `TEXT_ROUTE19_SWIMMER8` | `Route19Swimmer8Text` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `ROUTE19_COOLTRAINER_M1` | `OPP_SWIMMER` 2 | Tentacool 30, Shellder 30 |
| `ROUTE19_COOLTRAINER_M2` | `OPP_SWIMMER` 3 | Goldeen 29, Horsea 29, Staryu 29 |
| `ROUTE19_SWIMMER1` | `OPP_SWIMMER` 4 | Poliwag 30, Poliwhirl 30 |
| `ROUTE19_SWIMMER2` | `OPP_SWIMMER` 5 | Horsea 27, Tentacool 27, Tentacool 27, Goldeen 27 |
| `ROUTE19_SWIMMER3` | `OPP_SWIMMER` 6 | Goldeen 29, Shellder 29, Seaking 29 |
| `ROUTE19_SWIMMER4` | `OPP_SWIMMER` 7 | Horsea 30, Horsea 30 |
| `ROUTE19_SWIMMER5` | `OPP_BEAUTY` 12 | Poliwag 27, Goldeen 27, Seaking 27, Goldeen 27, Poliwag 27 |
| `ROUTE19_SWIMMER6` | `OPP_BEAUTY` 13 | Goldeen 30, Seaking 30 |
| `ROUTE19_SWIMMER7` | `OPP_SWIMMER` 8 | Tentacool 27, Tentacool 27, Staryu 27, Horsea 27, Tentacruel 27 |
| `ROUTE19_SWIMMER8` | `OPP_BEAUTY` 14 | Staryu 29, Staryu 29, Staryu 29 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `ROUTE19_COOLTRAINER_M1` | 4 | `EVENT_BEAT_ROUTE_19_TRAINER_0` | [`Route19CooltrainerM1BattleText`](Route19.md#route19cooltrainerm1battletext) | [`Route19CooltrainerM1EndBattleText`](Route19.md#route19cooltrainerm1endbattletext) | [`Route19CooltrainerM1AfterBattleText`](Route19.md#route19cooltrainerm1afterbattletext) |
| `ROUTE19_COOLTRAINER_M2` | 3 | `EVENT_BEAT_ROUTE_19_TRAINER_1` | [`Route19CooltrainerM2BattleText`](Route19.md#route19cooltrainerm2battletext) | [`Route19CooltrainerM2EndBattleText`](Route19.md#route19cooltrainerm2endbattletext) | [`Route19CooltrainerM2AfterBattleText`](Route19.md#route19cooltrainerm2afterbattletext) |
| `ROUTE19_SWIMMER1` | 3 | `EVENT_BEAT_ROUTE_19_TRAINER_2` | [`Route19Swimmer1BattleText`](Route19.md#route19swimmer1battletext) | [`Route19Swimmer1EndBattleText`](Route19.md#route19swimmer1endbattletext) | [`Route19Swimmer1AfterBattleText`](Route19.md#route19swimmer1afterbattletext) |
| `ROUTE19_SWIMMER2` | 4 | `EVENT_BEAT_ROUTE_19_TRAINER_3` | [`Route19Swimmer2BattleText`](Route19.md#route19swimmer2battletext) | [`Route19Swimmer2EndBattleText`](Route19.md#route19swimmer2endbattletext) | [`Route19Swimmer2AfterBattleText`](Route19.md#route19swimmer2afterbattletext) |
| `ROUTE19_SWIMMER3` | 4 | `EVENT_BEAT_ROUTE_19_TRAINER_4` | [`Route19Swimmer3BattleText`](Route19.md#route19swimmer3battletext) | [`Route19Swimmer3EndBattleText`](Route19.md#route19swimmer3endbattletext) | [`Route19Swimmer3AfterBattleText`](Route19.md#route19swimmer3afterbattletext) |
| `ROUTE19_SWIMMER4` | 4 | `EVENT_BEAT_ROUTE_19_TRAINER_5` | [`Route19Swimmer4BattleText`](Route19.md#route19swimmer4battletext) | [`Route19Swimmer4EndBattleText`](Route19.md#route19swimmer4endbattletext) | [`Route19Swimmer4AfterBattleText`](Route19.md#route19swimmer4afterbattletext) |
| `ROUTE19_SWIMMER5` | 3 | `EVENT_BEAT_ROUTE_19_TRAINER_6` | [`Route19Swimmer5BattleText`](Route19.md#route19swimmer5battletext) | [`Route19Swimmer5EndBattleText`](Route19.md#route19swimmer5endbattletext) | [`Route19Swimmer5AfterBattleText`](Route19.md#route19swimmer5afterbattletext) |
| `ROUTE19_SWIMMER6` | 4 | `EVENT_BEAT_ROUTE_19_TRAINER_7` | [`Route19Swimmer6BattleText`](Route19.md#route19swimmer6battletext) | [`Route19Swimmer6EndBattleText`](Route19.md#route19swimmer6endbattletext) | [`Route19Swimmer6AfterBattleText`](Route19.md#route19swimmer6afterbattletext) |
| `ROUTE19_SWIMMER7` | 4 | `EVENT_BEAT_ROUTE_19_TRAINER_8` | [`Route19Swimmer7BattleText`](Route19.md#route19swimmer7battletext) | [`Route19Swimmer7EndBattleText`](Route19.md#route19swimmer7endbattletext) | [`Route19Swimmer7AfterBattleText`](Route19.md#route19swimmer7afterbattletext) |
| `ROUTE19_SWIMMER8` | 4 | `EVENT_BEAT_ROUTE_19_TRAINER_9` | [`Route19Swimmer8BattleText`](Route19.md#route19swimmer8battletext) | [`Route19Swimmer8EndBattleText`](Route19.md#route19swimmer8endbattletext) | [`Route19Swimmer8AfterBattleText`](Route19.md#route19swimmer8afterbattletext) |

## Conditions and sequence

### `scripts/Route19.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `Route19TrainerHeader0` | 33 | `EVENT_BEAT_ROUTE_19_TRAINER_0` · range 4 · opening, defeat, after battle → [`_Route19CooltrainerM1BattleText`](Route19.md#route19cooltrainerm1battletext) / [`_Route19CooltrainerM1EndBattleText`](Route19.md#route19cooltrainerm1endbattletext) / [`_Route19CooltrainerM1AfterBattleText`](Route19.md#route19cooltrainerm1afterbattletext) |
| `Route19TrainerHeader1` | 35 | `EVENT_BEAT_ROUTE_19_TRAINER_1` · range 3 · opening, defeat, after battle → [`_Route19CooltrainerM2BattleText`](Route19.md#route19cooltrainerm2battletext) / [`_Route19CooltrainerM2EndBattleText`](Route19.md#route19cooltrainerm2endbattletext) / [`_Route19CooltrainerM2AfterBattleText`](Route19.md#route19cooltrainerm2afterbattletext) |
| `Route19TrainerHeader2` | 37 | `EVENT_BEAT_ROUTE_19_TRAINER_2` · range 3 · opening, defeat, after battle → [`_Route19Swimmer1BattleText`](Route19.md#route19swimmer1battletext) / [`_Route19Swimmer1EndBattleText`](Route19.md#route19swimmer1endbattletext) / [`_Route19Swimmer1AfterBattleText`](Route19.md#route19swimmer1afterbattletext) |
| `Route19TrainerHeader3` | 39 | `EVENT_BEAT_ROUTE_19_TRAINER_3` · range 4 · opening, defeat, after battle → [`_Route19Swimmer2BattleText`](Route19.md#route19swimmer2battletext) / [`_Route19Swimmer2EndBattleText`](Route19.md#route19swimmer2endbattletext) / [`_Route19Swimmer2AfterBattleText`](Route19.md#route19swimmer2afterbattletext) |
| `Route19TrainerHeader4` | 41 | `EVENT_BEAT_ROUTE_19_TRAINER_4` · range 4 · opening, defeat, after battle → [`_Route19Swimmer3BattleText`](Route19.md#route19swimmer3battletext) / [`_Route19Swimmer3EndBattleText`](Route19.md#route19swimmer3endbattletext) / [`_Route19Swimmer3AfterBattleText`](Route19.md#route19swimmer3afterbattletext) |
| `Route19TrainerHeader5` | 43 | `EVENT_BEAT_ROUTE_19_TRAINER_5` · range 4 · opening, defeat, after battle → [`_Route19Swimmer4BattleText`](Route19.md#route19swimmer4battletext) / [`_Route19Swimmer4EndBattleText`](Route19.md#route19swimmer4endbattletext) / [`_Route19Swimmer4AfterBattleText`](Route19.md#route19swimmer4afterbattletext) |
| `Route19TrainerHeader6` | 45 | `EVENT_BEAT_ROUTE_19_TRAINER_6` · range 3 · opening, defeat, after battle → [`_Route19Swimmer5BattleText`](Route19.md#route19swimmer5battletext) / [`_Route19Swimmer5EndBattleText`](Route19.md#route19swimmer5endbattletext) / [`_Route19Swimmer5AfterBattleText`](Route19.md#route19swimmer5afterbattletext) |
| `Route19TrainerHeader7` | 47 | `EVENT_BEAT_ROUTE_19_TRAINER_7` · range 4 · opening, defeat, after battle → [`_Route19Swimmer6BattleText`](Route19.md#route19swimmer6battletext) / [`_Route19Swimmer6EndBattleText`](Route19.md#route19swimmer6endbattletext) / [`_Route19Swimmer6AfterBattleText`](Route19.md#route19swimmer6afterbattletext) |
| `Route19TrainerHeader8` | 49 | `EVENT_BEAT_ROUTE_19_TRAINER_8` · range 4 · opening, defeat, after battle → [`_Route19Swimmer7BattleText`](Route19.md#route19swimmer7battletext) / [`_Route19Swimmer7EndBattleText`](Route19.md#route19swimmer7endbattletext) / [`_Route19Swimmer7AfterBattleText`](Route19.md#route19swimmer7afterbattletext) |
| `Route19TrainerHeader9` | 51–52 | `EVENT_BEAT_ROUTE_19_TRAINER_9` · range 4 · opening, defeat, after battle → [`_Route19Swimmer8BattleText`](Route19.md#route19swimmer8battletext) / [`_Route19Swimmer8EndBattleText`](Route19.md#route19swimmer8endbattletext) / [`_Route19Swimmer8AfterBattleText`](Route19.md#route19swimmer8afterbattletext) |

## English dialogue

### Route19CooltrainerM1BattleText

`_Route19CooltrainerM1BattleText` · [text/Route19.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route19.asm#L1) · `Route19CooltrainerM1BattleText`

~~~text
Have to warm up
before my swim!
~~~

### Route19CooltrainerM1EndBattleText

`_Route19CooltrainerM1EndBattleText` · [text/Route19.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route19.asm#L6) · `Route19CooltrainerM1EndBattleText`

~~~text
All
warmed up!
~~~

### Route19CooltrainerM1AfterBattleText

`_Route19CooltrainerM1AfterBattleText` · [text/Route19.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route19.asm#L11) · `Route19CooltrainerM1AfterBattleText`

~~~text
Thanks, kid! I'm
ready for a swim!
~~~

### Route19CooltrainerM2BattleText

`_Route19CooltrainerM2BattleText` · [text/Route19.asm:16](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route19.asm#L16) · `Route19CooltrainerM2BattleText`

~~~text
Wait! You'll have
a heart attack!
~~~

### Route19CooltrainerM2EndBattleText

`_Route19CooltrainerM2EndBattleText` · [text/Route19.asm:21](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route19.asm#L21) · `Route19CooltrainerM2EndBattleText`

~~~text
Ooh!
That's chilly!
~~~

### Route19CooltrainerM2AfterBattleText

`_Route19CooltrainerM2AfterBattleText` · [text/Route19.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route19.asm#L26) · `Route19CooltrainerM2AfterBattleText`

~~~text
Watch out for
TENTACOOL!
~~~

### Route19Swimmer1BattleText

`_Route19Swimmer1BattleText` · [text/Route19.asm:31](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route19.asm#L31) · `Route19Swimmer1BattleText`

~~~text
I love swimming!
What about you?
~~~

### Route19Swimmer1EndBattleText

`_Route19Swimmer1EndBattleText` · [text/Route19.asm:36](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route19.asm#L36) · `Route19Swimmer1EndBattleText`

~~~text
Belly
flop!
~~~

### Route19Swimmer1AfterBattleText

`_Route19Swimmer1AfterBattleText` · [text/Route19.asm:41](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route19.asm#L41) · `Route19Swimmer1AfterBattleText`

~~~text
I can beat POKéMON
at swimming!
~~~

### Route19Swimmer2BattleText

`_Route19Swimmer2BattleText` · [text/Route19.asm:46](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route19.asm#L46) · `Route19Swimmer2BattleText`

~~~text
What's beyond the
horizon?
~~~

### Route19Swimmer2EndBattleText

`_Route19Swimmer2EndBattleText` · [text/Route19.asm:51](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route19.asm#L51) · `Route19Swimmer2EndBattleText`

~~~text
Glub!
~~~

### Route19Swimmer2AfterBattleText

`_Route19Swimmer2AfterBattleText` · [text/Route19.asm:55](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route19.asm#L55) · `Route19Swimmer2AfterBattleText`

~~~text
I see a couple of
islands!
~~~

### Route19Swimmer3BattleText

`_Route19Swimmer3BattleText` · [text/Route19.asm:60](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route19.asm#L60) · `Route19Swimmer3BattleText`

~~~text
I tried diving
for POKéMON, but
it was a no go!
~~~

### Route19Swimmer3EndBattleText

`_Route19Swimmer3EndBattleText` · [text/Route19.asm:66](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route19.asm#L66) · `Route19Swimmer3EndBattleText`

~~~text
Help!
~~~

### Route19Swimmer3AfterBattleText

`_Route19Swimmer3AfterBattleText` · [text/Route19.asm:70](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route19.asm#L70) · `Route19Swimmer3AfterBattleText`

~~~text
You have to fish
for sea POKéMON!
~~~

### Route19Swimmer4BattleText

`_Route19Swimmer4BattleText` · [text/Route19.asm:75](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route19.asm#L75) · `Route19Swimmer4BattleText`

~~~text
I look at the
sea to forget!
~~~

### Route19Swimmer4EndBattleText

`_Route19Swimmer4EndBattleText` · [text/Route19.asm:80](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route19.asm#L80) · `Route19Swimmer4EndBattleText`

~~~text
Ooh!
Traumatic!
~~~

### Route19Swimmer4AfterBattleText

`_Route19Swimmer4AfterBattleText` · [text/Route19.asm:85](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route19.asm#L85) · `Route19Swimmer4AfterBattleText`

~~~text
I'm looking at the
sea to forget!
~~~

### Route19Swimmer5BattleText

`_Route19Swimmer5BattleText` · [text/Route19.asm:90](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route19.asm#L90) · `Route19Swimmer5BattleText`

~~~text
Oh, I just love
your ride! Can I
have it if I win?
~~~

### Route19Swimmer5EndBattleText

`_Route19Swimmer5EndBattleText` · [text/Route19.asm:96](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route19.asm#L96) · `Route19Swimmer5EndBattleText`

~~~text
Oh!
I lost!
~~~

### Route19Swimmer5AfterBattleText

`_Route19Swimmer5AfterBattleText` · [text/Route19.asm:101](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route19.asm#L101) · `Route19Swimmer5AfterBattleText`

~~~text
It's still a long
way to go to
SEAFOAM ISLANDS.
~~~

### Route19Swimmer6BattleText

`_Route19Swimmer6BattleText` · [text/Route19.asm:107](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route19.asm#L107) · `Route19Swimmer6BattleText`

~~~text
Swimming's great!
Sunburns aren't!
~~~

### Route19Swimmer6EndBattleText

`_Route19Swimmer6EndBattleText` · [text/Route19.asm:112](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route19.asm#L112) · `Route19Swimmer6EndBattleText`

~~~text
Shocker!
~~~

### Route19Swimmer6AfterBattleText

`_Route19Swimmer6AfterBattleText` · [text/Route19.asm:116](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route19.asm#L116) · `Route19Swimmer6AfterBattleText`

~~~text
My boy friend
wanted to swim to
SEAFOAM ISLANDS.
~~~

### Route19Swimmer7BattleText

`_Route19Swimmer7BattleText` · [text/Route19.asm:122](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route19.asm#L122) · `Route19Swimmer7BattleText`

~~~text
These waters are
treacherous!
~~~

### Route19Swimmer7EndBattleText

`_Route19Swimmer7EndBattleText` · [text/Route19.asm:127](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route19.asm#L127) · `Route19Swimmer7EndBattleText`

~~~text
Ooh!
Dangerous!
~~~

### Route19Swimmer7AfterBattleText

`_Route19Swimmer7AfterBattleText` · [text/Route19.asm:132](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route19.asm#L132) · `Route19Swimmer7AfterBattleText`

~~~text
I got a cramp!
Glub, glub...
~~~

### Route19Swimmer8BattleText

`_Route19Swimmer8BattleText` · [text/Route19.asm:137](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route19.asm#L137) · `Route19Swimmer8BattleText`

~~~text
I swam here, but
I'm tired.
~~~

### Route19Swimmer8EndBattleText

`_Route19Swimmer8EndBattleText` · [text/Route19.asm:142](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route19.asm#L142) · `Route19Swimmer8EndBattleText`

~~~text
I'm
exhausted...
~~~

### Route19Swimmer8AfterBattleText

`_Route19Swimmer8AfterBattleText` · [text/Route19.asm:147](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route19.asm#L147) · `Route19Swimmer8AfterBattleText`

~~~text
LAPRAS is so big,
it must keep you
dry on water.
~~~

### Route19SignText

`_Route19SignText` · [text/Route19.asm:153](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route19.asm#L153) · `Route19SignText`

~~~text
SEA ROUTE 19
FUCHSIA CITY -
SEAFOAM ISLANDS
~~~

## Exits and connections

Sources · `data/maps/objects/Route19.asm` and `data/maps/headers/Route19.asm`

North → [FuchsiaCity](FuchsiaCity.md) · West → [Route20](Route20.md)

# Route8

[Routes 5 to 8](../passages.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 17, 3 | Scenery | — | `TEXT_ROUTE8_UNDERGROUND_SIGN` | [`Route8UndergroundSignText`](Route8.md#route8undergroundsigntext) |
| 8, 5 | `ROUTE8_SUPER_NERD1` | Stationary, facing east | `TEXT_ROUTE8_SUPER_NERD1` | `Route8SuperNerd1Text` |
| 13, 9 | `ROUTE8_GAMBLER1` | Stationary, facing north | `TEXT_ROUTE8_GAMBLER1` | `Route8Gambler1Text` |
| 42, 6 | `ROUTE8_SUPER_NERD2` | Stationary, facing north | `TEXT_ROUTE8_SUPER_NERD2` | `Route8SuperNerd2Text` |
| 26, 3 | `ROUTE8_COOLTRAINER_F1` | Stationary, facing west | `TEXT_ROUTE8_COOLTRAINER_F1` | `Route8CooltrainerF1Text` |
| 26, 4 | `ROUTE8_SUPER_NERD3` | Stationary, facing east | `TEXT_ROUTE8_SUPER_NERD3` | `Route8SuperNerd3Text` |
| 26, 5 | `ROUTE8_COOLTRAINER_F2` | Stationary, facing west | `TEXT_ROUTE8_COOLTRAINER_F2` | `Route8CooltrainerF2Text` |
| 26, 6 | `ROUTE8_COOLTRAINER_F3` | Stationary, facing east | `TEXT_ROUTE8_COOLTRAINER_F3` | `Route8CooltrainerF3Text` |
| 46, 13 | `ROUTE8_GAMBLER2` | Stationary, facing south | `TEXT_ROUTE8_GAMBLER2` | `Route8Gambler2Text` |
| 51, 12 | `ROUTE8_COOLTRAINER_F4` | Stationary, facing west | `TEXT_ROUTE8_COOLTRAINER_F4` | `Route8CooltrainerF4Text` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `ROUTE8_SUPER_NERD1` | `OPP_SUPER_NERD` 3 | Voltorb 20, Koffing 20, Voltorb 20, Magnemite 20 |
| `ROUTE8_GAMBLER1` | `OPP_GAMBLER` 5 | Poliwag 22, Poliwag 22, Poliwhirl 22 |
| `ROUTE8_SUPER_NERD2` | `OPP_SUPER_NERD` 4 | Grimer 22, Muk 22, Grimer 22 |
| `ROUTE8_COOLTRAINER_F1` | `OPP_LASS` 13 | Nidoran F 23, Nidorina 23 |
| `ROUTE8_SUPER_NERD3` | `OPP_SUPER_NERD` 5 | Koffing 26 |
| `ROUTE8_COOLTRAINER_F2` | `OPP_LASS` 14 | Meowth 24, Meowth 24, Meowth 24 |
| `ROUTE8_COOLTRAINER_F3` | `OPP_LASS` 15 | Pidgey 19, Rattata 19, Nidoran M 19, Meowth 19, Pikachu 19 |
| `ROUTE8_GAMBLER2` | `OPP_GAMBLER` 7 | Growlithe 24, Vulpix 24 |
| `ROUTE8_COOLTRAINER_F4` | `OPP_LASS` 16 | Clefairy 22, Clefairy 22 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `ROUTE8_SUPER_NERD1` | 4 | `EVENT_BEAT_ROUTE_8_TRAINER_0` | [`Route8SuperNerd1BattleText`](Route8.md#route8supernerd1battletext) | [`Route8SuperNerd1EndBattleText`](Route8.md#route8supernerd1endbattletext) | [`Route8SuperNerd1AfterBattleText`](Route8.md#route8supernerd1afterbattletext) |
| `ROUTE8_GAMBLER1` | 4 | `EVENT_BEAT_ROUTE_8_TRAINER_1` | [`Route8Gambler1BattleText`](Route8.md#route8gambler1battletext) | [`Route8Gambler1EndBattleText`](Route8.md#route8gambler1endbattletext) | [`Route8Gambler1AfterBattleText`](Route8.md#route8gambler1afterbattletext) |
| `ROUTE8_SUPER_NERD2` | 4 | `EVENT_BEAT_ROUTE_8_TRAINER_2` | [`Route8SuperNerd2BattleText`](Route8.md#route8supernerd2battletext) | [`Route8SuperNerd2EndBattleText`](Route8.md#route8supernerd2endbattletext) | [`Route8SuperNerd2AfterBattleText`](Route8.md#route8supernerd2afterbattletext) |
| `ROUTE8_COOLTRAINER_F1` | 2 | `EVENT_BEAT_ROUTE_8_TRAINER_3` | [`Route8CooltrainerF1BattleText`](Route8.md#route8cooltrainerf1battletext) | [`Route8CooltrainerF1EndBattleText`](Route8.md#route8cooltrainerf1endbattletext) | [`Route8CooltrainerF1AfterBattleText`](Route8.md#route8cooltrainerf1afterbattletext) |
| `ROUTE8_SUPER_NERD3` | 3 | `EVENT_BEAT_ROUTE_8_TRAINER_4` | [`Route8SuperNerd3BattleText`](Route8.md#route8supernerd3battletext) | [`Route8SuperNerd3EndBattleText`](Route8.md#route8supernerd3endbattletext) | [`Route8SuperNerd3AfterBattleText`](Route8.md#route8supernerd3afterbattletext) |
| `ROUTE8_COOLTRAINER_F2` | 3 | `EVENT_BEAT_ROUTE_8_TRAINER_5` | [`Route8CooltrainerF2BattleText`](Route8.md#route8cooltrainerf2battletext) | [`Route8CooltrainerF2EndBattleText`](Route8.md#route8cooltrainerf2endbattletext) | [`Route8CooltrainerF2AfterBattleText`](Route8.md#route8cooltrainerf2afterbattletext) |
| `ROUTE8_COOLTRAINER_F3` | 2 | `EVENT_BEAT_ROUTE_8_TRAINER_6` | [`Route8CooltrainerF3BattleText`](Route8.md#route8cooltrainerf3battletext) | [`Route8CooltrainerF3EndBattleText`](Route8.md#route8cooltrainerf3endbattletext) | [`Route8CooltrainerF3AfterBattleText`](Route8.md#route8cooltrainerf3afterbattletext) |
| `ROUTE8_GAMBLER2` | 2 | `EVENT_BEAT_ROUTE_8_TRAINER_7` | [`Route8Gambler2BattleText`](Route8.md#route8gambler2battletext) | [`Route8Gambler2EndBattleText`](Route8.md#route8gambler2endbattletext) | [`Route8Gambler2AfterBattleText`](Route8.md#route8gambler2afterbattletext) |
| `ROUTE8_COOLTRAINER_F4` | 4 | `EVENT_BEAT_ROUTE_8_TRAINER_8` | [`Route8CooltrainerF4BattleText`](Route8.md#route8cooltrainerf4battletext) | [`Route8CooltrainerF4EndBattleText`](Route8.md#route8cooltrainerf4endbattletext) | [`Route8CooltrainerF4AfterBattleText`](Route8.md#route8cooltrainerf4afterbattletext) |

## Conditions and sequence

### `scripts/Route8.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `Route8TrainerHeader0` | 32 | `EVENT_BEAT_ROUTE_8_TRAINER_0` · range 4 · opening, defeat, after battle → [`_Route8SuperNerd1BattleText`](Route8.md#route8supernerd1battletext) / [`_Route8SuperNerd1EndBattleText`](Route8.md#route8supernerd1endbattletext) / [`_Route8SuperNerd1AfterBattleText`](Route8.md#route8supernerd1afterbattletext) |
| `Route8TrainerHeader1` | 34 | `EVENT_BEAT_ROUTE_8_TRAINER_1` · range 4 · opening, defeat, after battle → [`_Route8Gambler1BattleText`](Route8.md#route8gambler1battletext) / [`_Route8Gambler1EndBattleText`](Route8.md#route8gambler1endbattletext) / [`_Route8Gambler1AfterBattleText`](Route8.md#route8gambler1afterbattletext) |
| `Route8TrainerHeader2` | 36 | `EVENT_BEAT_ROUTE_8_TRAINER_2` · range 4 · opening, defeat, after battle → [`_Route8SuperNerd2BattleText`](Route8.md#route8supernerd2battletext) / [`_Route8SuperNerd2EndBattleText`](Route8.md#route8supernerd2endbattletext) / [`_Route8SuperNerd2AfterBattleText`](Route8.md#route8supernerd2afterbattletext) |
| `Route8TrainerHeader3` | 38 | `EVENT_BEAT_ROUTE_8_TRAINER_3` · range 2 · opening, defeat, after battle → [`_Route8CooltrainerF1BattleText`](Route8.md#route8cooltrainerf1battletext) / [`_Route8CooltrainerF1EndBattleText`](Route8.md#route8cooltrainerf1endbattletext) / [`_Route8CooltrainerF1AfterBattleText`](Route8.md#route8cooltrainerf1afterbattletext) |
| `Route8TrainerHeader4` | 40 | `EVENT_BEAT_ROUTE_8_TRAINER_4` · range 3 · opening, defeat, after battle → [`_Route8SuperNerd3BattleText`](Route8.md#route8supernerd3battletext) / [`_Route8SuperNerd3EndBattleText`](Route8.md#route8supernerd3endbattletext) / [`_Route8SuperNerd3AfterBattleText`](Route8.md#route8supernerd3afterbattletext) |
| `Route8TrainerHeader5` | 42 | `EVENT_BEAT_ROUTE_8_TRAINER_5` · range 3 · opening, defeat, after battle → [`_Route8CooltrainerF2BattleText`](Route8.md#route8cooltrainerf2battletext) / [`_Route8CooltrainerF2EndBattleText`](Route8.md#route8cooltrainerf2endbattletext) / [`_Route8CooltrainerF2AfterBattleText`](Route8.md#route8cooltrainerf2afterbattletext) |
| `Route8TrainerHeader6` | 44 | `EVENT_BEAT_ROUTE_8_TRAINER_6` · range 2 · opening, defeat, after battle → [`_Route8CooltrainerF3BattleText`](Route8.md#route8cooltrainerf3battletext) / [`_Route8CooltrainerF3EndBattleText`](Route8.md#route8cooltrainerf3endbattletext) / [`_Route8CooltrainerF3AfterBattleText`](Route8.md#route8cooltrainerf3afterbattletext) |
| `Route8TrainerHeader7` | 46 | `EVENT_BEAT_ROUTE_8_TRAINER_7` · range 2 · opening, defeat, after battle → [`_Route8Gambler2BattleText`](Route8.md#route8gambler2battletext) / [`_Route8Gambler2EndBattleText`](Route8.md#route8gambler2endbattletext) / [`_Route8Gambler2AfterBattleText`](Route8.md#route8gambler2afterbattletext) |
| `Route8TrainerHeader8` | 48–49 | `EVENT_BEAT_ROUTE_8_TRAINER_8` · range 4 · opening, defeat, after battle → [`_Route8CooltrainerF4BattleText`](Route8.md#route8cooltrainerf4battletext) / [`_Route8CooltrainerF4EndBattleText`](Route8.md#route8cooltrainerf4endbattletext) / [`_Route8CooltrainerF4AfterBattleText`](Route8.md#route8cooltrainerf4afterbattletext) |

## English dialogue

### Route8SuperNerd1BattleText

`_Route8SuperNerd1BattleText` · [text/Route8.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route8.asm#L1) · `Route8SuperNerd1BattleText`

~~~text
You look good at
POKéMON, but
how's your chem?
~~~

### Route8SuperNerd1EndBattleText

`_Route8SuperNerd1EndBattleText` · [text/Route8.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route8.asm#L7) · `Route8SuperNerd1EndBattleText`

~~~text
Ow!
Meltdown!
~~~

### Route8SuperNerd1AfterBattleText

`_Route8SuperNerd1AfterBattleText` · [text/Route8.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route8.asm#L12) · `Route8SuperNerd1AfterBattleText`

~~~text
I am better at
school than this!
~~~

### Route8Gambler1BattleText

`_Route8Gambler1BattleText` · [text/Route8.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route8.asm#L17) · `Route8Gambler1BattleText`

~~~text
All right! Let's
roll the dice!
~~~

### Route8Gambler1EndBattleText

`_Route8Gambler1EndBattleText` · [text/Route8.asm:22](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route8.asm#L22) · `Route8Gambler1EndBattleText`

~~~text
Drat!
Came up short!
~~~

### Route8Gambler1AfterBattleText

`_Route8Gambler1AfterBattleText` · [text/Route8.asm:27](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route8.asm#L27) · `Route8Gambler1AfterBattleText`

~~~text
Lady Luck's not
with me today!
~~~

### Route8SuperNerd2BattleText

`_Route8SuperNerd2BattleText` · [text/Route8.asm:32](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route8.asm#L32) · `Route8SuperNerd2BattleText`

~~~text
You need strategy
to win at this!
~~~

### Route8SuperNerd2EndBattleText

`_Route8SuperNerd2EndBattleText` · [text/Route8.asm:37](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route8.asm#L37) · `Route8SuperNerd2EndBattleText`

~~~text
It's
not logical!
~~~

### Route8SuperNerd2AfterBattleText

`_Route8SuperNerd2AfterBattleText` · [text/Route8.asm:42](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route8.asm#L42) · `Route8SuperNerd2AfterBattleText`

~~~text
Go with GRIMER
first...and...
...and...then...
~~~

### Route8CooltrainerF1BattleText

`_Route8CooltrainerF1BattleText` · [text/Route8.asm:48](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route8.asm#L48) · `Route8CooltrainerF1BattleText`

~~~text
I like NIDORAN, so
I collect them!
~~~

### Route8CooltrainerF1EndBattleText

`_Route8CooltrainerF1EndBattleText` · [text/Route8.asm:53](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route8.asm#L53) · `Route8CooltrainerF1EndBattleText`

~~~text
Why? Why??
~~~

### Route8CooltrainerF1AfterBattleText

`_Route8CooltrainerF1AfterBattleText` · [text/Route8.asm:57](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route8.asm#L57) · `Route8CooltrainerF1AfterBattleText`

~~~text
When POKéMON grow
up they get ugly!
They shouldn't
evolve!
~~~

### Route8SuperNerd3BattleText

`_Route8SuperNerd3BattleText` · [text/Route8.asm:64](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route8.asm#L64) · `Route8SuperNerd3BattleText`

~~~text
School is fun, but
so are POKéMON.
~~~

### Route8SuperNerd3EndBattleText

`_Route8SuperNerd3EndBattleText` · [text/Route8.asm:69](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route8.asm#L69) · `Route8SuperNerd3EndBattleText`

~~~text
I'll
stay with school.
~~~

### Route8SuperNerd3AfterBattleText

`_Route8SuperNerd3AfterBattleText` · [text/Route8.asm:74](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route8.asm#L74) · `Route8SuperNerd3AfterBattleText`

~~~text
We're stuck here
because of the
gates at SAFFRON.
~~~

### Route8CooltrainerF2BattleText

`_Route8CooltrainerF2BattleText` · [text/Route8.asm:80](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route8.asm#L80) · `Route8CooltrainerF2BattleText`

~~~text
MEOWTH is so cute,
meow, meow, meow!
~~~

### Route8CooltrainerF2EndBattleText

`_Route8CooltrainerF2EndBattleText` · [text/Route8.asm:85](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route8.asm#L85) · `Route8CooltrainerF2EndBattleText`

~~~text
Meow!
~~~

### Route8CooltrainerF2AfterBattleText

`_Route8CooltrainerF2AfterBattleText` · [text/Route8.asm:89](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route8.asm#L89) · `Route8CooltrainerF2AfterBattleText`

~~~text
I think PIDGEY
and RATTATA
are cute too!
~~~

### Route8CooltrainerF3BattleText

`_Route8CooltrainerF3BattleText` · [text/Route8.asm:95](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route8.asm#L95) · `Route8CooltrainerF3BattleText`

~~~text
We must look
silly standing
here like this!
~~~

### Route8CooltrainerF3EndBattleText

`_Route8CooltrainerF3EndBattleText` · [text/Route8.asm:101](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route8.asm#L101) · `Route8CooltrainerF3EndBattleText`

~~~text
Look what
you did!
~~~

### Route8CooltrainerF3AfterBattleText

`_Route8CooltrainerF3AfterBattleText` · [text/Route8.asm:106](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route8.asm#L106) · `Route8CooltrainerF3AfterBattleText`

~~~text
SAFFRON's gate
keeper won't let
us through.
He's so mean!
~~~

### Route8Gambler2BattleText

`_Route8Gambler2BattleText` · [text/Route8.asm:113](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route8.asm#L113) · `Route8Gambler2BattleText`

~~~text
I'm a rambling,
gambling dude!
~~~

### Route8Gambler2EndBattleText

`_Route8Gambler2EndBattleText` · [text/Route8.asm:118](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route8.asm#L118) · `Route8Gambler2EndBattleText`

~~~text
Missed
the big score!
~~~

### Route8Gambler2AfterBattleText

`_Route8Gambler2AfterBattleText` · [text/Route8.asm:123](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route8.asm#L123) · `Route8Gambler2AfterBattleText`

~~~text
Gambling and
POKéMON are like
eating peanuts!
Just can't stop!
~~~

### Route8CooltrainerF4BattleText

`_Route8CooltrainerF4BattleText` · [text/Route8.asm:130](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route8.asm#L130) · `Route8CooltrainerF4BattleText`

~~~text
What's a cute,
round and fluffy
POKéMON?
~~~

### Route8CooltrainerF4EndBattleText

`_Route8CooltrainerF4EndBattleText` · [text/Route8.asm:136](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route8.asm#L136) · `Route8CooltrainerF4EndBattleText`

~~~text
Stop!

Don't be so mean
to my CLEFAIRY!
~~~

### Route8CooltrainerF4AfterBattleText

`_Route8CooltrainerF4AfterBattleText` · [text/Route8.asm:143](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route8.asm#L143) · `Route8CooltrainerF4AfterBattleText`

~~~text
I heard that
CLEFAIRY evolves
when it's exposed
to a MOON STONE.
~~~

### Route8UndergroundSignText

`_Route8UndergroundSignText` · [text/Route8.asm:150](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route8.asm#L150) · `Route8UndergroundSignText`

~~~text
UNDERGROUND PATH
CELADON CITY -
LAVENDER TOWN
~~~

## Exits and connections

Sources · `data/maps/objects/Route8.asm` and `data/maps/headers/Route8.asm`

West → [SaffronCity](SaffronCity.md) · East → [LavenderTown](LavenderTown.md)

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 1, 9 | [Route8Gate](Route8Gate.md) | 1 |
| 2 | 1, 10 | [Route8Gate](Route8Gate.md) | 2 |
| 3 | 8, 9 | [Route8Gate](Route8Gate.md) | 3 |
| 4 | 8, 10 | [Route8Gate](Route8Gate.md) | 4 |
| 5 | 13, 3 | [UndergroundPathRoute8](UndergroundPathRoute8.md) | 1 |

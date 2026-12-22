# Route9

[Route 11, Diglett's Cave and the Rock Tunnel](../rock-tunnel.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 25, 7 | Scenery | — | `TEXT_ROUTE9_SIGN` | [`Route9SignText`](Route9.md#route9signtext) |
| 13, 10 | `ROUTE9_COOLTRAINER_F1` | Stationary, facing west | `TEXT_ROUTE9_COOLTRAINER_F1` | `Route9CooltrainerF1Text` |
| 24, 7 | `ROUTE9_COOLTRAINER_M1` | Stationary, facing west | `TEXT_ROUTE9_COOLTRAINER_M1` | `Route9CooltrainerM1Text` |
| 31, 7 | `ROUTE9_COOLTRAINER_M2` | Stationary, facing east | `TEXT_ROUTE9_COOLTRAINER_M2` | `Route9CooltrainerM2Text` |
| 48, 8 | `ROUTE9_COOLTRAINER_F2` | Stationary, facing east | `TEXT_ROUTE9_COOLTRAINER_F2` | `Route9CooltrainerF2Text` |
| 16, 15 | `ROUTE9_HIKER1` | Stationary, facing west | `TEXT_ROUTE9_HIKER1` | `Route9Hiker1Text` |
| 43, 3 | `ROUTE9_HIKER2` | Stationary, facing west | `TEXT_ROUTE9_HIKER2` | `Route9Hiker2Text` |
| 22, 2 | `ROUTE9_YOUNGSTER1` | Stationary, facing south | `TEXT_ROUTE9_YOUNGSTER1` | `Route9Youngster1Text` |
| 45, 15 | `ROUTE9_HIKER3` | Stationary, facing east | `TEXT_ROUTE9_HIKER3` | `Route9Hiker3Text` |
| 40, 8 | `ROUTE9_YOUNGSTER2` | Stationary, facing east | `TEXT_ROUTE9_YOUNGSTER2` | `Route9Youngster2Text` |
| 10, 15 | `ROUTE9_TM_TELEPORT` · initially visible (`TOGGLE_ROUTE_9_ITEM`) · item `TM_TELEPORT` | Stationary, any direction | `TEXT_ROUTE9_TM_TELEPORT` | `PickUpItemText` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `ROUTE9_COOLTRAINER_F1` | `OPP_JR_TRAINER_F` 5 | Oddish 18, Bellsprout 18, Oddish 18, Bellsprout 18 |
| `ROUTE9_COOLTRAINER_M1` | `OPP_JR_TRAINER_M` 7 | Growlithe 21, Charmander 21 |
| `ROUTE9_COOLTRAINER_M2` | `OPP_JR_TRAINER_M` 8 | Rattata 19, Diglett 19, Ekans 19, Sandshrew 19 |
| `ROUTE9_COOLTRAINER_F2` | `OPP_JR_TRAINER_F` 6 | Meowth 23 |
| `ROUTE9_HIKER1` | `OPP_HIKER` 11 | Machop 20, Onix 20 |
| `ROUTE9_HIKER2` | `OPP_HIKER` 6 | Geodude 20, Machop 20, Geodude 20 |
| `ROUTE9_YOUNGSTER1` | `OPP_BUG_CATCHER` 13 | Beedrill 19, Beedrill 19 |
| `ROUTE9_HIKER3` | `OPP_HIKER` 5 | Geodude 21, Onix 21 |
| `ROUTE9_YOUNGSTER2` | `OPP_BUG_CATCHER` 14 | Caterpie 20, Weedle 20, Venonat 20 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `ROUTE9_COOLTRAINER_F1` | 3 | `EVENT_BEAT_ROUTE_9_TRAINER_0` | [`Route9CooltrainerF1BattleText`](Route9.md#route9cooltrainerf1battletext) | [`Route9CooltrainerF1EndBattleText`](Route9.md#route9cooltrainerf1endbattletext) | [`Route9CooltrainerF1AfterBattleText`](Route9.md#route9cooltrainerf1afterbattletext) |
| `ROUTE9_COOLTRAINER_M1` | 2 | `EVENT_BEAT_ROUTE_9_TRAINER_1` | [`Route9CooltrainerM1BattleText`](Route9.md#route9cooltrainerm1battletext) | [`Route9CooltrainerM1EndBattleText`](Route9.md#route9cooltrainerm1endbattletext) | [`Route9CooltrainerM1AfterBattleText`](Route9.md#route9cooltrainerm1afterbattletext) |
| `ROUTE9_COOLTRAINER_M2` | 4 | `EVENT_BEAT_ROUTE_9_TRAINER_2` | [`Route9CooltrainerM2BattleText`](Route9.md#route9cooltrainerm2battletext) | [`Route9CooltrainerM2EndBattleText`](Route9.md#route9cooltrainerm2endbattletext) | [`Route9CooltrainerM2AfterBattleText`](Route9.md#route9cooltrainerm2afterbattletext) |
| `ROUTE9_COOLTRAINER_F2` | 2 | `EVENT_BEAT_ROUTE_9_TRAINER_3` | [`Route9CooltrainerF2BattleText`](Route9.md#route9cooltrainerf2battletext) | [`Route9CooltrainerF2EndBattleText`](Route9.md#route9cooltrainerf2endbattletext) | [`Route9CooltrainerF2AfterBattleText`](Route9.md#route9cooltrainerf2afterbattletext) |
| `ROUTE9_HIKER1` | 2 | `EVENT_BEAT_ROUTE_9_TRAINER_4` | [`Route9Hiker1BattleText`](Route9.md#route9hiker1battletext) | [`Route9Hiker1EndBattleText`](Route9.md#route9hiker1endbattletext) | [`Route9Hiker1AfterBattleText`](Route9.md#route9hiker1afterbattletext) |
| `ROUTE9_HIKER2` | 3 | `EVENT_BEAT_ROUTE_9_TRAINER_5` | [`Route9Hiker2BattleText`](Route9.md#route9hiker2battletext) | [`Route9Hiker2EndBattleText`](Route9.md#route9hiker2endbattletext) | [`Route9Hiker2AfterBattleText`](Route9.md#route9hiker2afterbattletext) |
| `ROUTE9_YOUNGSTER1` | 4 | `EVENT_BEAT_ROUTE_9_TRAINER_6` | [`Route9Youngster1BattleText`](Route9.md#route9youngster1battletext) | [`Route9Youngster1EndBattleText`](Route9.md#route9youngster1endbattletext) | [`Route9Youngster1AfterBattleText`](Route9.md#route9youngster1afterbattletext) |
| `ROUTE9_HIKER3` | 2 | `EVENT_BEAT_ROUTE_9_TRAINER_7` | [`Route9Hiker3BattleText`](Route9.md#route9hiker3battletext) | [`Route9Hiker3EndBattleText`](Route9.md#route9hiker3endbattletext) | [`Route9Hiker3AfterBattleText`](Route9.md#route9hiker3afterbattletext) |
| `ROUTE9_YOUNGSTER2` | 2 | `EVENT_BEAT_ROUTE_9_TRAINER_8` | [`Route9Youngster2BattleText`](Route9.md#route9youngster2battletext) | [`Route9Youngster2EndBattleText`](Route9.md#route9youngster2endbattletext) | [`Route9Youngster2AfterBattleText`](Route9.md#route9youngster2afterbattletext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 14, 7 | `HiddenItems` | `ETHER` |

## Conditions and sequence

### `scripts/Route9.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `Route9TrainerHeader0` | 33 | `EVENT_BEAT_ROUTE_9_TRAINER_0` · range 3 · opening, defeat, after battle → [`_Route9CooltrainerF1BattleText`](Route9.md#route9cooltrainerf1battletext) / [`_Route9CooltrainerF1EndBattleText`](Route9.md#route9cooltrainerf1endbattletext) / [`_Route9CooltrainerF1AfterBattleText`](Route9.md#route9cooltrainerf1afterbattletext) |
| `Route9TrainerHeader1` | 35 | `EVENT_BEAT_ROUTE_9_TRAINER_1` · range 2 · opening, defeat, after battle → [`_Route9CooltrainerM1BattleText`](Route9.md#route9cooltrainerm1battletext) / [`_Route9CooltrainerM1EndBattleText`](Route9.md#route9cooltrainerm1endbattletext) / [`_Route9CooltrainerM1AfterBattleText`](Route9.md#route9cooltrainerm1afterbattletext) |
| `Route9TrainerHeader2` | 37 | `EVENT_BEAT_ROUTE_9_TRAINER_2` · range 4 · opening, defeat, after battle → [`_Route9CooltrainerM2BattleText`](Route9.md#route9cooltrainerm2battletext) / [`_Route9CooltrainerM2EndBattleText`](Route9.md#route9cooltrainerm2endbattletext) / [`_Route9CooltrainerM2AfterBattleText`](Route9.md#route9cooltrainerm2afterbattletext) |
| `Route9TrainerHeader3` | 39 | `EVENT_BEAT_ROUTE_9_TRAINER_3` · range 2 · opening, defeat, after battle → [`_Route9CooltrainerF2BattleText`](Route9.md#route9cooltrainerf2battletext) / [`_Route9CooltrainerF2EndBattleText`](Route9.md#route9cooltrainerf2endbattletext) / [`_Route9CooltrainerF2AfterBattleText`](Route9.md#route9cooltrainerf2afterbattletext) |
| `Route9TrainerHeader4` | 41 | `EVENT_BEAT_ROUTE_9_TRAINER_4` · range 2 · opening, defeat, after battle → [`_Route9Hiker1BattleText`](Route9.md#route9hiker1battletext) / [`_Route9Hiker1EndBattleText`](Route9.md#route9hiker1endbattletext) / [`_Route9Hiker1AfterBattleText`](Route9.md#route9hiker1afterbattletext) |
| `Route9TrainerHeader5` | 43 | `EVENT_BEAT_ROUTE_9_TRAINER_5` · range 3 · opening, defeat, after battle → [`_Route9Hiker2BattleText`](Route9.md#route9hiker2battletext) / [`_Route9Hiker2EndBattleText`](Route9.md#route9hiker2endbattletext) / [`_Route9Hiker2AfterBattleText`](Route9.md#route9hiker2afterbattletext) |
| `Route9TrainerHeader6` | 45 | `EVENT_BEAT_ROUTE_9_TRAINER_6` · range 4 · opening, defeat, after battle → [`_Route9Youngster1BattleText`](Route9.md#route9youngster1battletext) / [`_Route9Youngster1EndBattleText`](Route9.md#route9youngster1endbattletext) / [`_Route9Youngster1AfterBattleText`](Route9.md#route9youngster1afterbattletext) |
| `Route9TrainerHeader7` | 47 | `EVENT_BEAT_ROUTE_9_TRAINER_7` · range 2 · opening, defeat, after battle → [`_Route9Hiker3BattleText`](Route9.md#route9hiker3battletext) / [`_Route9Hiker3EndBattleText`](Route9.md#route9hiker3endbattletext) / [`_Route9Hiker3AfterBattleText`](Route9.md#route9hiker3afterbattletext) |
| `Route9TrainerHeader8` | 49–50 | `EVENT_BEAT_ROUTE_9_TRAINER_8` · range 2 · opening, defeat, after battle → [`_Route9Youngster2BattleText`](Route9.md#route9youngster2battletext) / [`_Route9Youngster2EndBattleText`](Route9.md#route9youngster2endbattletext) / [`_Route9Youngster2AfterBattleText`](Route9.md#route9youngster2afterbattletext) |

## English dialogue

### Route9CooltrainerF1BattleText

`_Route9CooltrainerF1BattleText` · [text/Route9.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route9.asm#L1) · `Route9CooltrainerF1BattleText`

~~~text
You have POKéMON
with you!
You're mine!
~~~

### Route9CooltrainerF1EndBattleText

`_Route9CooltrainerF1EndBattleText` · [text/Route9.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route9.asm#L7) · `Route9CooltrainerF1EndBattleText`

~~~text
You
deceived me!
~~~

### Route9CooltrainerF1AfterBattleText

`_Route9CooltrainerF1AfterBattleText` · [text/Route9.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route9.asm#L12) · `Route9CooltrainerF1AfterBattleText`

~~~text
You need light to
get through that
dark tunnel ahead.
~~~

### Route9CooltrainerM1BattleText

`_Route9CooltrainerM1BattleText` · [text/Route9.asm:18](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route9.asm#L18) · `Route9CooltrainerM1BattleText`

~~~text
Who's that walking
with those good
looking POKéMON?
~~~

### Route9CooltrainerM1EndBattleText

`_Route9CooltrainerM1EndBattleText` · [text/Route9.asm:24](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route9.asm#L24) · `Route9CooltrainerM1EndBattleText`

~~~text
Out
like a light!
~~~

### Route9CooltrainerM1AfterBattleText

`_Route9CooltrainerM1AfterBattleText` · [text/Route9.asm:29](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route9.asm#L29) · `Route9CooltrainerM1AfterBattleText`

~~~text
Keep walking!
~~~

### Route9CooltrainerM2BattleText

`_Route9CooltrainerM2BattleText` · [text/Route9.asm:33](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route9.asm#L33) · `Route9CooltrainerM2BattleText`

~~~text
I'm taking ROCK
TUNNEL to go to
LAVENDER...
~~~

### Route9CooltrainerM2EndBattleText

`_Route9CooltrainerM2EndBattleText` · [text/Route9.asm:39](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route9.asm#L39) · `Route9CooltrainerM2EndBattleText`

~~~text
Can't
measure up!
~~~

### Route9CooltrainerM2AfterBattleText

`_Route9CooltrainerM2AfterBattleText` · [text/Route9.asm:44](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route9.asm#L44) · `Route9CooltrainerM2AfterBattleText`

~~~text
Are you off to
ROCK TUNNEL too?
~~~

### Route9CooltrainerF2BattleText

`_Route9CooltrainerF2BattleText` · [text/Route9.asm:49](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route9.asm#L49) · `Route9CooltrainerF2BattleText`

~~~text
Don't you dare
condescend me!
~~~

### Route9CooltrainerF2EndBattleText

`_Route9CooltrainerF2EndBattleText` · [text/Route9.asm:54](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route9.asm#L54) · `Route9CooltrainerF2EndBattleText`

~~~text
No!
You're too much!
~~~

### Route9CooltrainerF2AfterBattleText

`_Route9CooltrainerF2AfterBattleText` · [text/Route9.asm:59](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route9.asm#L59) · `Route9CooltrainerF2AfterBattleText`

~~~text
You're obviously
talented! Good
luck to you!
~~~

### Route9Hiker1BattleText

`_Route9Hiker1BattleText` · [text/Route9.asm:65](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route9.asm#L65) · `Route9Hiker1BattleText`

~~~text
Bwahaha!
Great! I was
bored, eh!
~~~

### Route9Hiker1EndBattleText

`_Route9Hiker1EndBattleText` · [text/Route9.asm:71](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route9.asm#L71) · `Route9Hiker1EndBattleText`

~~~text
Keep it
coming, eh!

Oh wait. I'm out
of POKéMON!
~~~

### Route9Hiker1AfterBattleText

`_Route9Hiker1AfterBattleText` · [text/Route9.asm:79](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route9.asm#L79) · `Route9Hiker1AfterBattleText`

~~~text
You sure had guts
standing up to me
there, eh?
~~~

### Route9Hiker2BattleText

`_Route9Hiker2BattleText` · [text/Route9.asm:85](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route9.asm#L85) · `Route9Hiker2BattleText`

~~~text
Hahaha!
Aren't you a
little toughie!
~~~

### Route9Hiker2EndBattleText

`_Route9Hiker2EndBattleText` · [text/Route9.asm:91](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route9.asm#L91) · `Route9Hiker2EndBattleText`

~~~text
What's
that?
~~~

### Route9Hiker2AfterBattleText

`_Route9Hiker2AfterBattleText` · [text/Route9.asm:96](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route9.asm#L96) · `Route9Hiker2AfterBattleText`

~~~text
Hahaha! Kids
should be tough!
~~~

### Route9Youngster1BattleText

`_Route9Youngster1BattleText` · [text/Route9.asm:101](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route9.asm#L101) · `Route9Youngster1BattleText`

~~~text
I got up early
every day to
raise my POKéMON
from cocoons!
~~~

### Route9Youngster1EndBattleText

`_Route9Youngster1EndBattleText` · [text/Route9.asm:108](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route9.asm#L108) · `Route9Youngster1EndBattleText`

~~~text
WHAT?

What a total
waste of time!
~~~

### Route9Youngster1AfterBattleText

`_Route9Youngster1AfterBattleText` · [text/Route9.asm:115](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route9.asm#L115) · `Route9Youngster1AfterBattleText`

~~~text
I have to collect
more than bugs to
get stronger...
~~~

### Route9Hiker3BattleText

`_Route9Hiker3BattleText` · [text/Route9.asm:121](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route9.asm#L121) · `Route9Hiker3BattleText`

~~~text
Hahahaha!
Come on, dude!
~~~

### Route9Hiker3EndBattleText

`_Route9Hiker3EndBattleText` · [text/Route9.asm:126](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route9.asm#L126) · `Route9Hiker3EndBattleText`

~~~text
Hahahaha!
You beat me fair!
~~~

### Route9Hiker3AfterBattleText

`_Route9Hiker3AfterBattleText` · [text/Route9.asm:131](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route9.asm#L131) · `Route9Hiker3AfterBattleText`

~~~text
Hahahaha!
Us hearty guys
always laugh!
~~~

### Route9Youngster2BattleText

`_Route9Youngster2BattleText` · [text/Route9.asm:137](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route9.asm#L137) · `Route9Youngster2BattleText`

~~~text
Go, my super bug
POKéMON!
~~~

### Route9Youngster2EndBattleText

`_Route9Youngster2EndBattleText` · [text/Route9.asm:142](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route9.asm#L142) · `Route9Youngster2EndBattleText`

~~~text
My
bugs...
~~~

### Route9Youngster2AfterBattleText

`_Route9Youngster2AfterBattleText` · [text/Route9.asm:147](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route9.asm#L147) · `Route9Youngster2AfterBattleText`

~~~text
If you don't like
bug POKéMON, you
bug me!
~~~

### Route9SignText

`_Route9SignText` · [text/Route9.asm:153](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route9.asm#L153) · `Route9SignText`

~~~text
ROUTE 9
CERULEAN CITY-
ROCK TUNNEL
~~~

## Exits and connections

Sources · `data/maps/objects/Route9.asm` and `data/maps/headers/Route9.asm`

West → [CeruleanCity](CeruleanCity.md) · East → [Route10](Route10.md)

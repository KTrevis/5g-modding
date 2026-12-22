# Route17

[To Fuchsia City](../routes-12-18.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 9, 51 | Scenery | — | `TEXT_ROUTE17_NOTICE_SIGN1` | [`Route17NoticeSign1Text`](Route17.md#route17noticesign1text) |
| 9, 63 | Scenery | — | `TEXT_ROUTE17_TRAINER_TIPS1` | [`Route17TrainerTips1Text`](Route17.md#route17trainertips1text) |
| 9, 75 | Scenery | — | `TEXT_ROUTE17_TRAINER_TIPS2` | [`Route17TrainerTips2Text`](Route17.md#route17trainertips2text) |
| 9, 87 | Scenery | — | `TEXT_ROUTE17_SIGN` | [`Route17SignText`](Route17.md#route17signtext) |
| 9, 111 | Scenery | — | `TEXT_ROUTE17_NOTICE_SIGN2` | [`Route17NoticeSign2Text`](Route17.md#route17noticesign2text) |
| 9, 141 | Scenery | — | `TEXT_ROUTE17_CYCLING_ROAD_ENDS_SIGN` | [`Route17CyclingRoadEndsSignText`](Route17.md#route17cyclingroadendssigntext) |
| 12, 19 | `ROUTE17_BIKER1` | Stationary, facing west | `TEXT_ROUTE17_BIKER1` | `Route17Biker1Text` |
| 11, 16 | `ROUTE17_BIKER2` | Stationary, facing east | `TEXT_ROUTE17_BIKER2` | `Route17Biker2Text` |
| 4, 18 | `ROUTE17_BIKER3` | Stationary, facing north | `TEXT_ROUTE17_BIKER3` | `Route17Biker3Text` |
| 7, 32 | `ROUTE17_BIKER4` | Stationary, facing west | `TEXT_ROUTE17_BIKER4` | `Route17Biker4Text` |
| 14, 34 | `ROUTE17_BIKER5` | Stationary, facing east | `TEXT_ROUTE17_BIKER5` | `Route17Biker5Text` |
| 17, 58 | `ROUTE17_BIKER6` | Stationary, facing west | `TEXT_ROUTE17_BIKER6` | `Route17Biker6Text` |
| 2, 68 | `ROUTE17_BIKER7` | Stationary, facing east | `TEXT_ROUTE17_BIKER7` | `Route17Biker7Text` |
| 14, 98 | `ROUTE17_BIKER8` | Stationary, facing east | `TEXT_ROUTE17_BIKER8` | `Route17Biker8Text` |
| 5, 98 | `ROUTE17_BIKER9` | Stationary, facing west | `TEXT_ROUTE17_BIKER9` | `Route17Biker9Text` |
| 10, 118 | `ROUTE17_BIKER10` | Stationary, facing south | `TEXT_ROUTE17_BIKER10` | `Route17Biker10Text` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `ROUTE17_BIKER1` | `OPP_CUE_BALL` 4 | Mankey 29, Primeape 29 |
| `ROUTE17_BIKER2` | `OPP_CUE_BALL` 5 | Machop 29, Machoke 29 |
| `ROUTE17_BIKER3` | `OPP_BIKER` 8 | Weezing 28, Koffing 28, Weezing 28 |
| `ROUTE17_BIKER4` | `OPP_BIKER` 9 | Muk 33 |
| `ROUTE17_BIKER5` | `OPP_BIKER` 10 | Voltorb 29, Voltorb 29 |
| `ROUTE17_BIKER6` | `OPP_CUE_BALL` 6 | Machoke 33 |
| `ROUTE17_BIKER7` | `OPP_CUE_BALL` 7 | Mankey 26, Mankey 26, Machoke 26, Machop 26 |
| `ROUTE17_BIKER8` | `OPP_CUE_BALL` 8 | Primeape 29, Machoke 29 |
| `ROUTE17_BIKER9` | `OPP_BIKER` 11 | Weezing 29, Muk 29 |
| `ROUTE17_BIKER10` | `OPP_BIKER` 12 | Koffing 25, Weezing 25, Koffing 25, Koffing 25, Weezing 25 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `ROUTE17_BIKER1` | 3 | `EVENT_BEAT_ROUTE_17_TRAINER_0` | [`Route17Biker1BattleText`](Route17.md#route17biker1battletext) | [`Route17Biker1EndBattleText`](Route17.md#route17biker1endbattletext) | [`Route17Biker1AfterBattleText`](Route17.md#route17biker1afterbattletext) |
| `ROUTE17_BIKER2` | 4 | `EVENT_BEAT_ROUTE_17_TRAINER_1` | [`Route17Biker2BattleText`](Route17.md#route17biker2battletext) | [`Route17Biker2EndBattleText`](Route17.md#route17biker2endbattletext) | [`Route17Biker2AfterBattleText`](Route17.md#route17biker2afterbattletext) |
| `ROUTE17_BIKER3` | 4 | `EVENT_BEAT_ROUTE_17_TRAINER_2` | [`Route17Biker3BattleText`](Route17.md#route17biker3battletext) | [`Route17Biker3EndBattleText`](Route17.md#route17biker3endbattletext) | [`Route17Biker3AfterBattleText`](Route17.md#route17biker3afterbattletext) |
| `ROUTE17_BIKER4` | 4 | `EVENT_BEAT_ROUTE_17_TRAINER_3` | [`Route17Biker4BattleText`](Route17.md#route17biker4battletext) | [`Route17Biker4EndBattleText`](Route17.md#route17biker4endbattletext) | [`Route17Biker4AfterBattleText`](Route17.md#route17biker4afterbattletext) |
| `ROUTE17_BIKER5` | 3 | `EVENT_BEAT_ROUTE_17_TRAINER_4` | [`Route17Biker5BattleText`](Route17.md#route17biker5battletext) | [`Route17Biker5EndBattleText`](Route17.md#route17biker5endbattletext) | [`Route17Biker5AfterBattleText`](Route17.md#route17biker5afterbattletext) |
| `ROUTE17_BIKER6` | 2 | `EVENT_BEAT_ROUTE_17_TRAINER_5` | [`Route17Biker6BattleText`](Route17.md#route17biker6battletext) | [`Route17Biker6EndBattleText`](Route17.md#route17biker6endbattletext) | [`Route17Biker6AfterBattleText`](Route17.md#route17biker6afterbattletext) |
| `ROUTE17_BIKER7` | 4 | `EVENT_BEAT_ROUTE_17_TRAINER_6` | [`Route17Biker7BattleText`](Route17.md#route17biker7battletext) | [`Route17Biker7EndBattleText`](Route17.md#route17biker7endbattletext) | [`Route17Biker7AfterBattleText`](Route17.md#route17biker7afterbattletext) |
| `ROUTE17_BIKER8` | 2 | `EVENT_BEAT_ROUTE_17_TRAINER_7` | [`Route17Biker8BattleText`](Route17.md#route17biker8battletext) | [`Route17Biker8EndBattleText`](Route17.md#route17biker8endbattletext) | [`Route17Biker8AfterBattleText`](Route17.md#route17biker8afterbattletext) |
| `ROUTE17_BIKER9` | 3 | `EVENT_BEAT_ROUTE_17_TRAINER_8` | [`Route17Biker9BattleText`](Route17.md#route17biker9battletext) | [`Route17Biker9EndBattleText`](Route17.md#route17biker9endbattletext) | [`Route17Biker9AfterBattleText`](Route17.md#route17biker9afterbattletext) |
| `ROUTE17_BIKER10` | 4 | `EVENT_BEAT_ROUTE_17_TRAINER_9` | [`Route17Biker10BattleText`](Route17.md#route17biker10battletext) | [`Route17Biker10EndBattleText`](Route17.md#route17biker10endbattletext) | [`Route17Biker10AfterBattleText`](Route17.md#route17biker10afterbattletext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 15, 14 | `HiddenItems` | `RARE_CANDY` |
| 8, 45 | `HiddenItems` | `FULL_RESTORE` |
| 17, 72 | `HiddenItems` | `PP_UP` |
| 4, 91 | `HiddenItems` | `MAX_REVIVE` |
| 8, 121 | `HiddenItems` | `MAX_ELIXER` |

## Conditions and sequence

### `scripts/Route17.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `Route17TrainerHeader0` | 38 | `EVENT_BEAT_ROUTE_17_TRAINER_0` · range 3 · opening, defeat, after battle → [`_Route17Biker1BattleText`](Route17.md#route17biker1battletext) / [`_Route17Biker1EndBattleText`](Route17.md#route17biker1endbattletext) / [`_Route17Biker1AfterBattleText`](Route17.md#route17biker1afterbattletext) |
| `Route17TrainerHeader1` | 40 | `EVENT_BEAT_ROUTE_17_TRAINER_1` · range 4 · opening, defeat, after battle → [`_Route17Biker2BattleText`](Route17.md#route17biker2battletext) / [`_Route17Biker2EndBattleText`](Route17.md#route17biker2endbattletext) / [`_Route17Biker2AfterBattleText`](Route17.md#route17biker2afterbattletext) |
| `Route17TrainerHeader2` | 42 | `EVENT_BEAT_ROUTE_17_TRAINER_2` · range 4 · opening, defeat, after battle → [`_Route17Biker3BattleText`](Route17.md#route17biker3battletext) / [`_Route17Biker3EndBattleText`](Route17.md#route17biker3endbattletext) / [`_Route17Biker3AfterBattleText`](Route17.md#route17biker3afterbattletext) |
| `Route17TrainerHeader3` | 44 | `EVENT_BEAT_ROUTE_17_TRAINER_3` · range 4 · opening, defeat, after battle → [`_Route17Biker4BattleText`](Route17.md#route17biker4battletext) / [`_Route17Biker4EndBattleText`](Route17.md#route17biker4endbattletext) / [`_Route17Biker4AfterBattleText`](Route17.md#route17biker4afterbattletext) |
| `Route17TrainerHeader4` | 46 | `EVENT_BEAT_ROUTE_17_TRAINER_4` · range 3 · opening, defeat, after battle → [`_Route17Biker5BattleText`](Route17.md#route17biker5battletext) / [`_Route17Biker5EndBattleText`](Route17.md#route17biker5endbattletext) / [`_Route17Biker5AfterBattleText`](Route17.md#route17biker5afterbattletext) |
| `Route17TrainerHeader5` | 48 | `EVENT_BEAT_ROUTE_17_TRAINER_5` · range 2 · opening, defeat, after battle → [`_Route17Biker6BattleText`](Route17.md#route17biker6battletext) / [`_Route17Biker6EndBattleText`](Route17.md#route17biker6endbattletext) / [`_Route17Biker6AfterBattleText`](Route17.md#route17biker6afterbattletext) |
| `Route17TrainerHeader6` | 50 | `EVENT_BEAT_ROUTE_17_TRAINER_6` · range 4 · opening, defeat, after battle → [`_Route17Biker7BattleText`](Route17.md#route17biker7battletext) / [`_Route17Biker7EndBattleText`](Route17.md#route17biker7endbattletext) / [`_Route17Biker7AfterBattleText`](Route17.md#route17biker7afterbattletext) |
| `Route17TrainerHeader7` | 52 | `EVENT_BEAT_ROUTE_17_TRAINER_7` · range 2 · opening, defeat, after battle → [`_Route17Biker8BattleText`](Route17.md#route17biker8battletext) / [`_Route17Biker8EndBattleText`](Route17.md#route17biker8endbattletext) / [`_Route17Biker8AfterBattleText`](Route17.md#route17biker8afterbattletext) |
| `Route17TrainerHeader8` | 54 | `EVENT_BEAT_ROUTE_17_TRAINER_8` · range 3 · opening, defeat, after battle → [`_Route17Biker9BattleText`](Route17.md#route17biker9battletext) / [`_Route17Biker9EndBattleText`](Route17.md#route17biker9endbattletext) / [`_Route17Biker9AfterBattleText`](Route17.md#route17biker9afterbattletext) |
| `Route17TrainerHeader9` | 56–57 | `EVENT_BEAT_ROUTE_17_TRAINER_9` · range 4 · opening, defeat, after battle → [`_Route17Biker10BattleText`](Route17.md#route17biker10battletext) / [`_Route17Biker10EndBattleText`](Route17.md#route17biker10endbattletext) / [`_Route17Biker10AfterBattleText`](Route17.md#route17biker10afterbattletext) |

## English dialogue

### Route17Biker1BattleText

`_Route17Biker1BattleText` · [text/Route17.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L1) · `Route17Biker1BattleText`

~~~text
There's no money
in fighting kids!
~~~

### Route17Biker1EndBattleText

`_Route17Biker1EndBattleText` · [text/Route17.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L6) · `Route17Biker1EndBattleText`

~~~text
Burned
out!
~~~

### Route17Biker1AfterBattleText

`_Route17Biker1AfterBattleText` · [text/Route17.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L11) · `Route17Biker1AfterBattleText`

~~~text
Good stuff is
lying around on
CYCLING ROAD!
~~~

### Route17Biker2BattleText

`_Route17Biker2BattleText` · [text/Route17.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L17) · `Route17Biker2BattleText`

~~~text
What do you want,
kiddo?
~~~

### Route17Biker2EndBattleText

`_Route17Biker2EndBattleText` · [text/Route17.asm:22](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L22) · `Route17Biker2EndBattleText`

~~~text
Whoo!
~~~

### Route17Biker2AfterBattleText

`_Route17Biker2AfterBattleText` · [text/Route17.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L26) · `Route17Biker2AfterBattleText`

~~~text
I could belly-
bump you outta
here!
~~~

### Route17Biker3BattleText

`_Route17Biker3BattleText` · [text/Route17.asm:32](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L32) · `Route17Biker3BattleText`

~~~text
You heading to
FUCHSIA?
~~~

### Route17Biker3EndBattleText

`_Route17Biker3EndBattleText` · [text/Route17.asm:37](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L37) · `Route17Biker3EndBattleText`

~~~text
Crash and
burn!
~~~

### Route17Biker3AfterBattleText

`_Route17Biker3AfterBattleText` · [text/Route17.asm:42](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L42) · `Route17Biker3AfterBattleText`

~~~text
I love racing
downhill!
~~~

### Route17Biker4BattleText

`_Route17Biker4BattleText` · [text/Route17.asm:47](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L47) · `Route17Biker4BattleText`

~~~text
We're BIKERs!
Highway stars!
~~~

### Route17Biker4EndBattleText

`_Route17Biker4EndBattleText` · [text/Route17.asm:52](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L52) · `Route17Biker4EndBattleText`

~~~text
Smoked!
~~~

### Route17Biker4AfterBattleText

`_Route17Biker4AfterBattleText` · [text/Route17.asm:56](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L56) · `Route17Biker4AfterBattleText`

~~~text
Are you looking
for adventure?
~~~

### Route17Biker5BattleText

`_Route17Biker5BattleText` · [text/Route17.asm:61](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L61) · `Route17Biker5BattleText`

~~~text
Let VOLTORB
electrify you!
~~~

### Route17Biker5EndBattleText

`_Route17Biker5EndBattleText` · [text/Route17.asm:66](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L66) · `Route17Biker5EndBattleText`

~~~text
Grounded
out!
~~~

### Route17Biker5AfterBattleText

`_Route17Biker5AfterBattleText` · [text/Route17.asm:71](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L71) · `Route17Biker5AfterBattleText`

~~~text
I got my VOLTORB
at the abandoned
POWER PLANT.
~~~

### Route17Biker6BattleText

`_Route17Biker6BattleText` · [text/Route17.asm:77](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L77) · `Route17Biker6BattleText`

~~~text
My POKéMON won't
evolve! Why?
~~~

### Route17Biker6EndBattleText

`_Route17Biker6EndBattleText` · [text/Route17.asm:82](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L82) · `Route17Biker6EndBattleText`

~~~text
Why,
you!
~~~

### Route17Biker6AfterBattleText

`_Route17Biker6AfterBattleText` · [text/Route17.asm:87](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L87) · `Route17Biker6AfterBattleText`

~~~text
Maybe some POKéMON
need element
STONEs to evolve.
~~~

### Route17Biker7BattleText

`_Route17Biker7BattleText` · [text/Route17.asm:93](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L93) · `Route17Biker7BattleText`

~~~text
I need a little
exercise!
~~~

### Route17Biker7EndBattleText

`_Route17Biker7EndBattleText` · [text/Route17.asm:98](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L98) · `Route17Biker7EndBattleText`

~~~text
Whew!
Good workout!
~~~

### Route17Biker7AfterBattleText

`_Route17Biker7AfterBattleText` · [text/Route17.asm:103](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L103) · `Route17Biker7AfterBattleText`

~~~text
I'm sure I lost
weight there!
~~~

### Route17Biker8BattleText

`_Route17Biker8BattleText` · [text/Route17.asm:108](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L108) · `Route17Biker8BattleText`

~~~text
Be a rebel!
~~~

### Route17Biker8EndBattleText

`_Route17Biker8EndBattleText` · [text/Route17.asm:112](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L112) · `Route17Biker8EndBattleText`

~~~text
Aaaargh!
~~~

### Route17Biker8AfterBattleText

`_Route17Biker8AfterBattleText` · [text/Route17.asm:116](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L116) · `Route17Biker8AfterBattleText`

~~~text
Be ready to fight
for your beliefs!
~~~

### Route17Biker9BattleText

`_Route17Biker9BattleText` · [text/Route17.asm:121](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L121) · `Route17Biker9BattleText`

~~~text
Nice BIKE!
How's it handle?
~~~

### Route17Biker9EndBattleText

`_Route17Biker9EndBattleText` · [text/Route17.asm:126](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L126) · `Route17Biker9EndBattleText`

~~~text
Shoot!
~~~

### Route17Biker9AfterBattleText

`_Route17Biker9AfterBattleText` · [text/Route17.asm:130](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L130) · `Route17Biker9AfterBattleText`

~~~text
The slope makes
it hard to steer!
~~~

### Route17Biker10BattleText

`_Route17Biker10BattleText` · [text/Route17.asm:135](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L135) · `Route17Biker10BattleText`

~~~text
Get lost kid!
I'm bushed!
~~~

### Route17Biker10EndBattleText

`_Route17Biker10EndBattleText` · [text/Route17.asm:140](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L140) · `Route17Biker10EndBattleText`

~~~text
Are you
satisfied?
~~~

### Route17Biker10AfterBattleText

`_Route17Biker10AfterBattleText` · [text/Route17.asm:145](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L145) · `Route17Biker10AfterBattleText`

~~~text
I need to catch
a few Zs!
~~~

### Route17NoticeSign1Text

`_Route17NoticeSign1Text` · [text/Route17.asm:150](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L150) · `Route17NoticeSign1Text`

~~~text
It's a notice!

Watch out for
discarded items!
~~~

### Route17TrainerTips1Text

`_Route17TrainerTips1Text` · [text/Route17.asm:157](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L157) · `Route17TrainerTips1Text`

~~~text
TRAINER TIPS

All POKéMON are
unique.

Even POKéMON of
the same type and
level grow at
different rates.
~~~

### Route17TrainerTips2Text

`_Route17TrainerTips2Text` · [text/Route17.asm:169](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L169) · `Route17TrainerTips2Text`

~~~text
TRAINER TIPS

Press the A or B
Button to stay in
place while on a
slope.
~~~

### Route17SignText

`_Route17SignText` · [text/Route17.asm:178](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L178) · `Route17SignText`

~~~text
ROUTE 17
CELADON CITY -
FUCHSIA CITY
~~~

### Route17NoticeSign2Text

`_Route17NoticeSign2Text` · [text/Route17.asm:184](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L184) · `Route17NoticeSign2Text`

~~~text
It's a notice!

Don't throw the
game, throw POKé
BALLs instead!
~~~

### Route17CyclingRoadEndsSignText

`_Route17CyclingRoadEndsSignText` · [text/Route17.asm:192](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route17.asm#L192) · `Route17CyclingRoadEndsSignText`

~~~text
CYCLING ROAD
Slope ends here!
~~~

## Exits and connections

Sources · `data/maps/objects/Route17.asm` and `data/maps/headers/Route17.asm`

North → [Route16](Route16.md) · South → [Route18](Route18.md)

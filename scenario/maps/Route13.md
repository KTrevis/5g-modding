# Route13

[To Fuchsia City](../routes-12-18.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 15, 13 | Scenery | — | `TEXT_ROUTE13_TRAINER_TIPS1` | [`Route13TrainerTips1Text`](Route13.md#route13trainertips1text) |
| 33, 5 | Scenery | — | `TEXT_ROUTE13_TRAINER_TIPS2` | [`Route13TrainerTips2Text`](Route13.md#route13trainertips2text) |
| 31, 11 | Scenery | — | `TEXT_ROUTE13_SIGN` | [`Route13SignText`](Route13.md#route13signtext) |
| 49, 10 | `ROUTE13_COOLTRAINER_M1` | Stationary, facing east | `TEXT_ROUTE13_COOLTRAINER_M1` | `Route13CooltrainerM1Text` |
| 48, 10 | `ROUTE13_COOLTRAINER_F1` | Stationary, facing south | `TEXT_ROUTE13_COOLTRAINER_F1` | `Route13CooltrainerF1Text` |
| 27, 9 | `ROUTE13_COOLTRAINER_F2` | Stationary, facing south | `TEXT_ROUTE13_COOLTRAINER_F2` | `Route13CooltrainerF2Text` |
| 23, 10 | `ROUTE13_COOLTRAINER_F3` | Stationary, facing west | `TEXT_ROUTE13_COOLTRAINER_F3` | `Route13CooltrainerF3Text` |
| 50, 5 | `ROUTE13_COOLTRAINER_F4` | Stationary, facing south | `TEXT_ROUTE13_COOLTRAINER_F4` | `Route13CooltrainerF4Text` |
| 12, 4 | `ROUTE13_COOLTRAINER_M2` | Stationary, facing east | `TEXT_ROUTE13_COOLTRAINER_M2` | `Route13CooltrainerM2Text` |
| 33, 6 | `ROUTE13_BEAUTY1` | Stationary, facing south | `TEXT_ROUTE13_BEAUTY1` | `Route13Beauty1Text` |
| 32, 6 | `ROUTE13_BEAUTY2` | Stationary, facing south | `TEXT_ROUTE13_BEAUTY2` | `Route13Beauty2Text` |
| 10, 7 | `ROUTE13_BIKER` | Stationary, facing north | `TEXT_ROUTE13_BIKER` | `Route13BikerText` |
| 7, 13 | `ROUTE13_COOLTRAINER_M3` | Stationary, facing north | `TEXT_ROUTE13_COOLTRAINER_M3` | `Route13CooltrainerM3Text` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `ROUTE13_COOLTRAINER_M1` | `OPP_BIRD_KEEPER` 1 | Pidgey 29, Pidgeotto 29 |
| `ROUTE13_COOLTRAINER_F1` | `OPP_JR_TRAINER_F` 12 | Pidgey 24, Meowth 24, Rattata 24, Pikachu 24, Meowth 24 |
| `ROUTE13_COOLTRAINER_F2` | `OPP_JR_TRAINER_F` 13 | Poliwag 30, Poliwag 30 |
| `ROUTE13_COOLTRAINER_F3` | `OPP_JR_TRAINER_F` 14 | Pidgey 27, Meowth 27, Pidgey 27, Pidgeotto 27 |
| `ROUTE13_COOLTRAINER_F4` | `OPP_JR_TRAINER_F` 15 | Goldeen 28, Poliwag 28, Horsea 28 |
| `ROUTE13_COOLTRAINER_M2` | `OPP_BIRD_KEEPER` 2 | Spearow 25, Pidgey 25, Pidgey 25, Spearow 25, Spearow 25 |
| `ROUTE13_BEAUTY1` | `OPP_BEAUTY` 4 | Rattata 27, Pikachu 27, Rattata 27 |
| `ROUTE13_BEAUTY2` | `OPP_BEAUTY` 5 | Clefairy 29, Meowth 29 |
| `ROUTE13_BIKER` | `OPP_BIKER` 1 | Koffing 28, Koffing 28, Koffing 28 |
| `ROUTE13_COOLTRAINER_M3` | `OPP_BIRD_KEEPER` 3 | Pidgey 26, Pidgeotto 26, Spearow 26, Fearow 26 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `ROUTE13_COOLTRAINER_M1` | 2 | `EVENT_BEAT_ROUTE_13_TRAINER_0` | [`Route13CooltrainerM1BattleText`](Route13.md#route13cooltrainerm1battletext) | [`Route13CooltrainerM1EndBattleText`](Route13.md#route13cooltrainerm1endbattletext) | [`Route13CooltrainerM1AfterBattleText`](Route13.md#route13cooltrainerm1afterbattletext) |
| `ROUTE13_COOLTRAINER_F1` | 2 | `EVENT_BEAT_ROUTE_13_TRAINER_1` | [`Route13CooltrainerF1BattleText`](Route13.md#route13cooltrainerf1battletext) | [`Route13CooltrainerF1EndBattleText`](Route13.md#route13cooltrainerf1endbattletext) | [`Route13CooltrainerF1AfterBattleText`](Route13.md#route13cooltrainerf1afterbattletext) |
| `ROUTE13_COOLTRAINER_F2` | 2 | `EVENT_BEAT_ROUTE_13_TRAINER_2` | [`Route13CooltrainerF2BattleText`](Route13.md#route13cooltrainerf2battletext) | [`Route13CooltrainerF2EndBattleText`](Route13.md#route13cooltrainerf2endbattletext) | [`Route13CooltrainerF2AfterBattleText`](Route13.md#route13cooltrainerf2afterbattletext) |
| `ROUTE13_COOLTRAINER_F3` | 2 | `EVENT_BEAT_ROUTE_13_TRAINER_3` | [`Route13CooltrainerF3BattleText`](Route13.md#route13cooltrainerf3battletext) | [`Route13CooltrainerF3EndBattleText`](Route13.md#route13cooltrainerf3endbattletext) | [`Route13CooltrainerF3AfterBattleText`](Route13.md#route13cooltrainerf3afterbattletext) |
| `ROUTE13_COOLTRAINER_F4` | 4 | `EVENT_BEAT_ROUTE_13_TRAINER_4` | [`Route13CooltrainerF4BattleText`](Route13.md#route13cooltrainerf4battletext) | [`Route13CooltrainerF4EndBattleText`](Route13.md#route13cooltrainerf4endbattletext) | [`Route13CooltrainerF4AfterBattleText`](Route13.md#route13cooltrainerf4afterbattletext) |
| `ROUTE13_COOLTRAINER_M2` | 2 | `EVENT_BEAT_ROUTE_13_TRAINER_5` | [`Route13CooltrainerM2BattleText`](Route13.md#route13cooltrainerm2battletext) | [`Route13CooltrainerM2EndBattleText`](Route13.md#route13cooltrainerm2endbattletext) | [`Route13CooltrainerM2AfterBattleText`](Route13.md#route13cooltrainerm2afterbattletext) |
| `ROUTE13_BEAUTY1` | 4 | `EVENT_BEAT_ROUTE_13_TRAINER_6` | [`Route13Beauty1BattleText`](Route13.md#route13beauty1battletext) | [`Route13Beauty1EndBattleText`](Route13.md#route13beauty1endbattletext) | [`Route13Beauty1AfterBattleText`](Route13.md#route13beauty1afterbattletext) |
| `ROUTE13_BEAUTY2` | 2 | `EVENT_BEAT_ROUTE_13_TRAINER_7` | [`Route13Beauty2BattleText`](Route13.md#route13beauty2battletext) | [`Route13Beauty2EndBattleText`](Route13.md#route13beauty2endbattletext) | [`Route13Beauty2AfterBattleText`](Route13.md#route13beauty2afterbattletext) |
| `ROUTE13_BIKER` | 2 | `EVENT_BEAT_ROUTE_13_TRAINER_8` | [`Route13BikerBattleText`](Route13.md#route13bikerbattletext) | [`Route13BikerEndBattleText`](Route13.md#route13bikerendbattletext) | [`Route13BikerAfterBattleText`](Route13.md#route13bikerafterbattletext) |
| `ROUTE13_COOLTRAINER_M3` | 4 | `EVENT_BEAT_ROUTE_13_TRAINER_9` | [`Route13CooltrainerM3BattleText`](Route13.md#route13cooltrainerm3battletext) | [`Route13CooltrainerM3EndBattleText`](Route13.md#route13cooltrainerm3endbattletext) | [`Route13CooltrainerM3AfterBattleText`](Route13.md#route13cooltrainerm3afterbattletext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 1, 14 | `HiddenItems` | `PP_UP` |
| 16, 13 | `HiddenItems` | `CALCIUM` |

## Conditions and sequence

### `scripts/Route13.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `Route13TrainerHeader0` | 35 | `EVENT_BEAT_ROUTE_13_TRAINER_0` · range 2 · opening, defeat, after battle → [`_Route13CooltrainerM1BattleText`](Route13.md#route13cooltrainerm1battletext) / [`_Route13CooltrainerM1EndBattleText`](Route13.md#route13cooltrainerm1endbattletext) / [`_Route13CooltrainerM1AfterBattleText`](Route13.md#route13cooltrainerm1afterbattletext) |
| `Route13TrainerHeader1` | 37 | `EVENT_BEAT_ROUTE_13_TRAINER_1` · range 2 · opening, defeat, after battle → [`_Route13CooltrainerF1BattleText`](Route13.md#route13cooltrainerf1battletext) / [`_Route13CooltrainerF1EndBattleText`](Route13.md#route13cooltrainerf1endbattletext) / [`_Route13CooltrainerF1AfterBattleText`](Route13.md#route13cooltrainerf1afterbattletext) |
| `Route13TrainerHeader2` | 39 | `EVENT_BEAT_ROUTE_13_TRAINER_2` · range 2 · opening, defeat, after battle → [`_Route13CooltrainerF2BattleText`](Route13.md#route13cooltrainerf2battletext) / [`_Route13CooltrainerF2EndBattleText`](Route13.md#route13cooltrainerf2endbattletext) / [`_Route13CooltrainerF2AfterBattleText`](Route13.md#route13cooltrainerf2afterbattletext) |
| `Route13TrainerHeader3` | 41 | `EVENT_BEAT_ROUTE_13_TRAINER_3` · range 2 · opening, defeat, after battle → [`_Route13CooltrainerF3BattleText`](Route13.md#route13cooltrainerf3battletext) / [`_Route13CooltrainerF3EndBattleText`](Route13.md#route13cooltrainerf3endbattletext) / [`_Route13CooltrainerF3AfterBattleText`](Route13.md#route13cooltrainerf3afterbattletext) |
| `Route13TrainerHeader4` | 43 | `EVENT_BEAT_ROUTE_13_TRAINER_4` · range 4 · opening, defeat, after battle → [`_Route13CooltrainerF4BattleText`](Route13.md#route13cooltrainerf4battletext) / [`_Route13CooltrainerF4EndBattleText`](Route13.md#route13cooltrainerf4endbattletext) / [`_Route13CooltrainerF4AfterBattleText`](Route13.md#route13cooltrainerf4afterbattletext) |
| `Route13TrainerHeader5` | 45 | `EVENT_BEAT_ROUTE_13_TRAINER_5` · range 2 · opening, defeat, after battle → [`_Route13CooltrainerM2BattleText`](Route13.md#route13cooltrainerm2battletext) / [`_Route13CooltrainerM2EndBattleText`](Route13.md#route13cooltrainerm2endbattletext) / [`_Route13CooltrainerM2AfterBattleText`](Route13.md#route13cooltrainerm2afterbattletext) |
| `Route13TrainerHeader6` | 47 | `EVENT_BEAT_ROUTE_13_TRAINER_6` · range 4 · opening, defeat, after battle → [`_Route13Beauty1BattleText`](Route13.md#route13beauty1battletext) / [`_Route13Beauty1EndBattleText`](Route13.md#route13beauty1endbattletext) / [`_Route13Beauty1AfterBattleText`](Route13.md#route13beauty1afterbattletext) |
| `Route13TrainerHeader7` | 49 | `EVENT_BEAT_ROUTE_13_TRAINER_7` · range 2 · opening, defeat, after battle → [`_Route13Beauty2BattleText`](Route13.md#route13beauty2battletext) / [`_Route13Beauty2EndBattleText`](Route13.md#route13beauty2endbattletext) / [`_Route13Beauty2AfterBattleText`](Route13.md#route13beauty2afterbattletext) |
| `Route13TrainerHeader8` | 51 | `EVENT_BEAT_ROUTE_13_TRAINER_8` · range 2 · opening, defeat, after battle → [`_Route13BikerBattleText`](Route13.md#route13bikerbattletext) / [`_Route13BikerEndBattleText`](Route13.md#route13bikerendbattletext) / [`_Route13BikerAfterBattleText`](Route13.md#route13bikerafterbattletext) |
| `Route13TrainerHeader9` | 53–54 | `EVENT_BEAT_ROUTE_13_TRAINER_9` · range 4 · opening, defeat, after battle → [`_Route13CooltrainerM3BattleText`](Route13.md#route13cooltrainerm3battletext) / [`_Route13CooltrainerM3EndBattleText`](Route13.md#route13cooltrainerm3endbattletext) / [`_Route13CooltrainerM3AfterBattleText`](Route13.md#route13cooltrainerm3afterbattletext) |

## English dialogue

### Route13CooltrainerM1BattleText

`_Route13CooltrainerM1BattleText` · [text/Route13.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route13.asm#L1) · `Route13CooltrainerM1BattleText`

~~~text
My bird POKéMON
want to scrap!
~~~

### Route13CooltrainerM1EndBattleText

`_Route13CooltrainerM1EndBattleText` · [text/Route13.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route13.asm#L6) · `Route13CooltrainerM1EndBattleText`

~~~text
My
bird combo lost?
~~~

### Route13CooltrainerM1AfterBattleText

`_Route13CooltrainerM1AfterBattleText` · [text/Route13.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route13.asm#L11) · `Route13CooltrainerM1AfterBattleText`

~~~text
My POKéMON look
happy even though
they lost.
~~~

### Route13CooltrainerF1BattleText

`_Route13CooltrainerF1BattleText` · [text/Route13.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route13.asm#L17) · `Route13CooltrainerF1BattleText`

~~~text
I'm told I'm good
for a kid!
~~~

### Route13CooltrainerF1EndBattleText

`_Route13CooltrainerF1EndBattleText` · [text/Route13.asm:22](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route13.asm#L22) · `Route13CooltrainerF1EndBattleText`

~~~text
Ohh!
I lost!
~~~

### Route13CooltrainerF1AfterBattleText

`_Route13CooltrainerF1AfterBattleText` · [text/Route13.asm:27](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route13.asm#L27) · `Route13CooltrainerF1AfterBattleText`

~~~text
I want to become
a good trainer.
I'll train hard.
~~~

### Route13CooltrainerF2BattleText

`_Route13CooltrainerF2BattleText` · [text/Route13.asm:33](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route13.asm#L33) · `Route13CooltrainerF2BattleText`

~~~text
Wow! Your BADGEs
are too cool!
~~~

### Route13CooltrainerF2EndBattleText

`_Route13CooltrainerF2EndBattleText` · [text/Route13.asm:38](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route13.asm#L38) · `Route13CooltrainerF2EndBattleText`

~~~text
Not
enough!
~~~

### Route13CooltrainerF2AfterBattleText

`_Route13CooltrainerF2AfterBattleText` · [text/Route13.asm:43](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route13.asm#L43) · `Route13CooltrainerF2AfterBattleText`

~~~text
You got those
BADGEs from GYM
LEADERs. I know!
~~~

### Route13CooltrainerF3BattleText

`_Route13CooltrainerF3BattleText` · [text/Route13.asm:49](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route13.asm#L49) · `Route13CooltrainerF3BattleText`

~~~text
My cute POKéMON
wish to make your
acquaintance.
~~~

### Route13CooltrainerF3EndBattleText

`_Route13CooltrainerF3EndBattleText` · [text/Route13.asm:55](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route13.asm#L55) · `Route13CooltrainerF3EndBattleText`

~~~text
Wow!
You totally won!
~~~

### Route13CooltrainerF3AfterBattleText

`_Route13CooltrainerF3AfterBattleText` · [text/Route13.asm:60](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route13.asm#L60) · `Route13CooltrainerF3AfterBattleText`

~~~text
You have to make
POKéMON fight to
toughen them up!
~~~

### Route13CooltrainerF4BattleText

`_Route13CooltrainerF4BattleText` · [text/Route13.asm:66](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route13.asm#L66) · `Route13CooltrainerF4BattleText`

~~~text
I found CARBOS in
a cave once.
~~~

### Route13CooltrainerF4EndBattleText

`_Route13CooltrainerF4EndBattleText` · [text/Route13.asm:71](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route13.asm#L71) · `Route13CooltrainerF4EndBattleText`

~~~text
Just
messed up!
~~~

### Route13CooltrainerF4AfterBattleText

`_Route13CooltrainerF4AfterBattleText` · [text/Route13.asm:76](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route13.asm#L76) · `Route13CooltrainerF4AfterBattleText`

~~~text
CARBOS boosted
the SPEED of my
POKéMON.
~~~

### Route13CooltrainerM2BattleText

`_Route13CooltrainerM2BattleText` · [text/Route13.asm:82](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route13.asm#L82) · `Route13CooltrainerM2BattleText`

~~~text
The wind's blowing
my way!
~~~

### Route13CooltrainerM2EndBattleText

`_Route13CooltrainerM2EndBattleText` · [text/Route13.asm:87](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route13.asm#L87) · `Route13CooltrainerM2EndBattleText`

~~~text
The
wind turned!
~~~

### Route13CooltrainerM2AfterBattleText

`_Route13CooltrainerM2AfterBattleText` · [text/Route13.asm:92](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route13.asm#L92) · `Route13CooltrainerM2AfterBattleText`

~~~text
I'm beat. I guess
I'll FLY home.
~~~

### Route13Beauty1BattleText

`_Route13Beauty1BattleText` · [text/Route13.asm:97](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route13.asm#L97) · `Route13Beauty1BattleText`

~~~text
Sure, I'll play
with you!
~~~

### Route13Beauty1EndBattleText

`_Route13Beauty1EndBattleText` · [text/Route13.asm:102](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route13.asm#L102) · `Route13Beauty1EndBattleText`

~~~text
Oh!
You little brute!
~~~

### Route13Beauty1AfterBattleText

`_Route13Beauty1AfterBattleText` · [text/Route13.asm:107](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route13.asm#L107) · `Route13Beauty1AfterBattleText`

~~~text
I wonder which is
stronger, male or
female POKéMON?
~~~

### Route13Beauty2BattleText

`_Route13Beauty2BattleText` · [text/Route13.asm:113](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route13.asm#L113) · `Route13Beauty2BattleText`

~~~text
Do you want to
POKéMON with me?
~~~

### Route13Beauty2EndBattleText

`_Route13Beauty2EndBattleText` · [text/Route13.asm:118](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route13.asm#L118) · `Route13Beauty2EndBattleText`

~~~text
It's over
already?
~~~

### Route13Beauty2AfterBattleText

`_Route13Beauty2AfterBattleText` · [text/Route13.asm:123](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route13.asm#L123) · `Route13Beauty2AfterBattleText`

~~~text
I don't know
anything about
POKéMON. I just
like cool ones!
~~~

### Route13BikerBattleText

`_Route13BikerBattleText` · [text/Route13.asm:130](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route13.asm#L130) · `Route13BikerBattleText`

~~~text
What're you
lookin' at?
~~~

### Route13BikerEndBattleText

`_Route13BikerEndBattleText` · [text/Route13.asm:135](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route13.asm#L135) · `Route13BikerEndBattleText`

~~~text
Dang!
Stripped gears!
~~~

### Route13BikerAfterBattleText

`_Route13BikerAfterBattleText` · [text/Route13.asm:140](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route13.asm#L140) · `Route13BikerAfterBattleText`

~~~text
Get lost!
~~~

### Route13CooltrainerM3BattleText

`_Route13CooltrainerM3BattleText` · [text/Route13.asm:144](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route13.asm#L144) · `Route13CooltrainerM3BattleText`

~~~text
I always go with
bird POKéMON!
~~~

### Route13CooltrainerM3EndBattleText

`_Route13CooltrainerM3EndBattleText` · [text/Route13.asm:149](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route13.asm#L149) · `Route13CooltrainerM3EndBattleText`

~~~text
Out
of power!
~~~

### Route13CooltrainerM3AfterBattleText

`_Route13CooltrainerM3AfterBattleText` · [text/Route13.asm:154](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route13.asm#L154) · `Route13CooltrainerM3AfterBattleText`

~~~text
I wish I could
fly like PIDGEY
and PIDGEOTTO...
~~~

### Route13TrainerTips1Text

`_Route13TrainerTips1Text` · [text/Route13.asm:160](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route13.asm#L160) · `Route13TrainerTips1Text`

~~~text
TRAINER TIPS

Look to the left
of that post!
~~~

### Route13TrainerTips2Text

`_Route13TrainerTips2Text` · [text/Route13.asm:167](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route13.asm#L167) · `Route13TrainerTips2Text`

~~~text
TRAINER TIPS

Use SELECT to
switch items in
the ITEM window!
~~~

### Route13SignText

`_Route13SignText` · [text/Route13.asm:175](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route13.asm#L175) · `Route13SignText`

~~~text
ROUTE 13
North to SILENCE
BRIDGE
~~~

## Exits and connections

Sources · `data/maps/objects/Route13.asm` and `data/maps/headers/Route13.asm`

North → [Route12](Route12.md) · West → [Route14](Route14.md)

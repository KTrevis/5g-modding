# Route6

[Routes 5 to 8](../passages.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 19, 15 | Scenery | — | `TEXT_ROUTE6_UNDERGROUND_PATH_SIGN` | [`Route6UndergroundPathSignText`](Route6.md#route6undergroundpathsigntext) |
| 10, 21 | `ROUTE6_COOLTRAINER_M1` | Stationary, facing east | `TEXT_ROUTE6_COOLTRAINER_M1` | `Route6CooltrainerM1Text` |
| 11, 21 | `ROUTE6_COOLTRAINER_F1` | Stationary, facing west | `TEXT_ROUTE6_COOLTRAINER_F1` | `Route6CooltrainerF1Text` |
| 0, 15 | `ROUTE6_YOUNGSTER1` | Stationary, facing east | `TEXT_ROUTE6_YOUNGSTER1` | `Route6Youngster1Text` |
| 11, 31 | `ROUTE6_COOLTRAINER_M2` | Stationary, facing west | `TEXT_ROUTE6_COOLTRAINER_M2` | `Route6CooltrainerM2Text` |
| 11, 30 | `ROUTE6_COOLTRAINER_F2` | Stationary, facing west | `TEXT_ROUTE6_COOLTRAINER_F2` | `Route6CooltrainerF2Text` |
| 19, 26 | `ROUTE6_YOUNGSTER2` | Stationary, facing west | `TEXT_ROUTE6_YOUNGSTER2` | `Route6Youngster2Text` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `ROUTE6_COOLTRAINER_M1` | `OPP_JR_TRAINER_M` 4 | Squirtle 20 |
| `ROUTE6_COOLTRAINER_F1` | `OPP_JR_TRAINER_F` 2 | Rattata 16, Pikachu 16 |
| `ROUTE6_YOUNGSTER1` | `OPP_BUG_CATCHER` 10 | Weedle 16, Caterpie 16, Weedle 16 |
| `ROUTE6_COOLTRAINER_M2` | `OPP_JR_TRAINER_M` 5 | Spearow 16, Raticate 16 |
| `ROUTE6_COOLTRAINER_F2` | `OPP_JR_TRAINER_F` 3 | Pidgey 16, Pidgey 16, Pidgey 16 |
| `ROUTE6_YOUNGSTER2` | `OPP_BUG_CATCHER` 11 | Butterfree 20 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `ROUTE6_COOLTRAINER_M1` | 0 | `EVENT_BEAT_ROUTE_6_TRAINER_0` | [`Route6CooltrainerM1BattleText`](Route6.md#route6cooltrainerm1battletext) | [`Route6CooltrainerM1EndBattleText`](Route6.md#route6cooltrainerm1endbattletext) | [`Route6CooltrainerAfterBattleText`](Route6.md#route6cooltrainerafterbattletext) |
| `ROUTE6_COOLTRAINER_F1` | 0 | `EVENT_BEAT_ROUTE_6_TRAINER_1` | [`Route6CooltrainerF1BattleText`](Route6.md#route6cooltrainerf1battletext) | [`Route6CooltrainerF1EndBattleText`](Route6.md#route6cooltrainerf1endbattletext) | [`Route6CooltrainerAfterBattleText`](Route6.md#route6cooltrainerafterbattletext) |
| `ROUTE6_YOUNGSTER1` | 4 | `EVENT_BEAT_ROUTE_6_TRAINER_2` | [`Route6Youngster1BattleText`](Route6.md#route6youngster1battletext) | [`Route6Youngster1EndBattleText`](Route6.md#route6youngster1endbattletext) | [`Route6Youngster1AfterBattleText`](Route6.md#route6youngster1afterbattletext) |
| `ROUTE6_COOLTRAINER_M2` | 3 | `EVENT_BEAT_ROUTE_6_TRAINER_3` | [`Route6CooltrainerM2BattleText`](Route6.md#route6cooltrainerm2battletext) | [`Route6CooltrainerM2EndBattleText`](Route6.md#route6cooltrainerm2endbattletext) | [`Route6CooltrainerM2AfterBattleText`](Route6.md#route6cooltrainerm2afterbattletext) |
| `ROUTE6_COOLTRAINER_F2` | 3 | `EVENT_BEAT_ROUTE_6_TRAINER_4` | [`Route6CooltrainerF2BattleText`](Route6.md#route6cooltrainerf2battletext) | [`Route6CooltrainerF2EndBattleText`](Route6.md#route6cooltrainerf2endbattletext) | [`Route6CooltrainerF2AfterBattleText`](Route6.md#route6cooltrainerf2afterbattletext) |
| `ROUTE6_YOUNGSTER2` | 3 | `EVENT_BEAT_ROUTE_6_TRAINER_5` | [`Route6Youngster2BattleText`](Route6.md#route6youngster2battletext) | [`Route6Youngster2EndBattleText`](Route6.md#route6youngster2endbattletext) | [`Route6Youngster2AfterBattleText`](Route6.md#route6youngster2afterbattletext) |

## Conditions and sequence

### `scripts/Route6.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `Route6TrainerHeader0` | 29 | `EVENT_BEAT_ROUTE_6_TRAINER_0` · range 0 · opening, defeat, after battle → [`_Route6CooltrainerM1BattleText`](Route6.md#route6cooltrainerm1battletext) / [`_Route6CooltrainerM1EndBattleText`](Route6.md#route6cooltrainerm1endbattletext) / [`_Route6CooltrainerAfterBattleText`](Route6.md#route6cooltrainerafterbattletext) |
| `Route6TrainerHeader1` | 31 | `EVENT_BEAT_ROUTE_6_TRAINER_1` · range 0 · opening, defeat, after battle → [`_Route6CooltrainerF1BattleText`](Route6.md#route6cooltrainerf1battletext) / [`_Route6CooltrainerF1EndBattleText`](Route6.md#route6cooltrainerf1endbattletext) / [`_Route6CooltrainerAfterBattleText`](Route6.md#route6cooltrainerafterbattletext) |
| `Route6TrainerHeader2` | 33 | `EVENT_BEAT_ROUTE_6_TRAINER_2` · range 4 · opening, defeat, after battle → [`_Route6Youngster1BattleText`](Route6.md#route6youngster1battletext) / [`_Route6Youngster1EndBattleText`](Route6.md#route6youngster1endbattletext) / [`_Route6Youngster1AfterBattleText`](Route6.md#route6youngster1afterbattletext) |
| `Route6TrainerHeader3` | 35 | `EVENT_BEAT_ROUTE_6_TRAINER_3` · range 3 · opening, defeat, after battle → [`_Route6CooltrainerM2BattleText`](Route6.md#route6cooltrainerm2battletext) / [`_Route6CooltrainerM2EndBattleText`](Route6.md#route6cooltrainerm2endbattletext) / [`_Route6CooltrainerM2AfterBattleText`](Route6.md#route6cooltrainerm2afterbattletext) |
| `Route6TrainerHeader4` | 37 | `EVENT_BEAT_ROUTE_6_TRAINER_4` · range 3 · opening, defeat, after battle → [`_Route6CooltrainerF2BattleText`](Route6.md#route6cooltrainerf2battletext) / [`_Route6CooltrainerF2EndBattleText`](Route6.md#route6cooltrainerf2endbattletext) / [`_Route6CooltrainerF2AfterBattleText`](Route6.md#route6cooltrainerf2afterbattletext) |
| `Route6TrainerHeader5` | 39–40 | `EVENT_BEAT_ROUTE_6_TRAINER_5` · range 3 · opening, defeat, after battle → [`_Route6Youngster2BattleText`](Route6.md#route6youngster2battletext) / [`_Route6Youngster2EndBattleText`](Route6.md#route6youngster2endbattletext) / [`_Route6Youngster2AfterBattleText`](Route6.md#route6youngster2afterbattletext) |

## English dialogue

### Route6CooltrainerM1BattleText

`_Route6CooltrainerM1BattleText` · [text/Route6.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route6.asm#L1) · `Route6CooltrainerM1BattleText`

~~~text
Who's there?
Quit listening in
on us!
~~~

### Route6CooltrainerM1EndBattleText

`_Route6CooltrainerM1EndBattleText` · [text/Route6.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route6.asm#L7) · `Route6CooltrainerM1EndBattleText`

~~~text
I
just can't win!
~~~

### Route6CooltrainerAfterBattleText

`_Route6CooltrainerAfterBattleText` · [text/Route6.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route6.asm#L12) · `Route6CooltrainerAfterBattleText`

~~~text
Whisper...
whisper...
~~~

### Route6CooltrainerF1BattleText

`_Route6CooltrainerF1BattleText` · [text/Route6.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route6.asm#L17) · `Route6CooltrainerF1BattleText`

~~~text
Excuse me! This
is a private
conversation!
~~~

### Route6CooltrainerF1EndBattleText

`_Route6CooltrainerF1EndBattleText` · [text/Route6.asm:23](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route6.asm#L23) · `Route6CooltrainerF1EndBattleText`

~~~text
Ugh!
I hate losing!
~~~

### Route6Youngster1BattleText

`_Route6Youngster1BattleText` · [text/Route6.asm:28](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route6.asm#L28) · `Route6Youngster1BattleText`

~~~text
There aren't many
bugs out here.
~~~

### Route6Youngster1EndBattleText

`_Route6Youngster1EndBattleText` · [text/Route6.asm:33](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route6.asm#L33) · `Route6Youngster1EndBattleText`

~~~text
No!
You're kidding!
~~~

### Route6Youngster1AfterBattleText

`_Route6Youngster1AfterBattleText` · [text/Route6.asm:38](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route6.asm#L38) · `Route6Youngster1AfterBattleText`

~~~text
I like bugs, so
I'm going back to
VIRIDIAN FOREST.
~~~

### Route6CooltrainerM2BattleText

`_Route6CooltrainerM2BattleText` · [text/Route6.asm:44](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route6.asm#L44) · `Route6CooltrainerM2BattleText`

~~~text
Huh? You want
to talk to me?
~~~

### Route6CooltrainerM2EndBattleText

`_Route6CooltrainerM2EndBattleText` · [text/Route6.asm:49](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route6.asm#L49) · `Route6CooltrainerM2EndBattleText`

~~~text
I
didn't start it!
~~~

### Route6CooltrainerM2AfterBattleText

`_Route6CooltrainerM2AfterBattleText` · [text/Route6.asm:54](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route6.asm#L54) · `Route6CooltrainerM2AfterBattleText`

~~~text
I should carry
more POKéMON with
me for safety.
~~~

### Route6CooltrainerF2BattleText

`_Route6CooltrainerF2BattleText` · [text/Route6.asm:60](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route6.asm#L60) · `Route6CooltrainerF2BattleText`

~~~text
Me? Well, OK.
I'll play!
~~~

### Route6CooltrainerF2EndBattleText

`_Route6CooltrainerF2EndBattleText` · [text/Route6.asm:65](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route6.asm#L65) · `Route6CooltrainerF2EndBattleText`

~~~text
Just
didn't work!
~~~

### Route6CooltrainerF2AfterBattleText

`_Route6CooltrainerF2AfterBattleText` · [text/Route6.asm:70](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route6.asm#L70) · `Route6CooltrainerF2AfterBattleText`

~~~text
I want to get
stronger! What's
your secret?
~~~

### Route6Youngster2BattleText

`_Route6Youngster2BattleText` · [text/Route6.asm:76](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route6.asm#L76) · `Route6Youngster2BattleText`

~~~text
I've never seen
you around!
Are you good?
~~~

### Route6Youngster2EndBattleText

`_Route6Youngster2EndBattleText` · [text/Route6.asm:82](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route6.asm#L82) · `Route6Youngster2EndBattleText`

~~~text
You
are too good!
~~~

### Route6Youngster2AfterBattleText

`_Route6Youngster2AfterBattleText` · [text/Route6.asm:87](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route6.asm#L87) · `Route6Youngster2AfterBattleText`

~~~text
Are my POKéMON
weak? Or, am I
just bad?
~~~

### Route6UndergroundPathSignText

`_Route6UndergroundPathSignText` · [text/Route6.asm:93](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route6.asm#L93) · `Route6UndergroundPathSignText`

~~~text
UNDERGROUND PATH
CERULEAN CITY -
VERMILION CITY
~~~

## Exits and connections

Sources · `data/maps/objects/Route6.asm` and `data/maps/headers/Route6.asm`

North → [SaffronCity](SaffronCity.md) · South → [VermilionCity](VermilionCity.md)

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 9, 1 | [Route6Gate](Route6Gate.md) | 3 |
| 2 | 10, 1 | [Route6Gate](Route6Gate.md) | 3 |
| 3 | 10, 7 | [Route6Gate](Route6Gate.md) | 1 |
| 4 | 17, 13 | [UndergroundPathRoute6](UndergroundPathRoute6.md) | 1 |

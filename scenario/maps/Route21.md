# Route21

[Cinnabar Island](../cinnabar-island.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 4, 24 | `ROUTE21_FISHER1` | Stationary, facing west | `TEXT_ROUTE21_FISHER1` | `Route21Fisher1Text` |
| 6, 25 | `ROUTE21_FISHER2` | Stationary, facing south | `TEXT_ROUTE21_FISHER2` | `Route21Fisher2Text` |
| 10, 31 | `ROUTE21_SWIMMER1` | Stationary, facing north | `TEXT_ROUTE21_SWIMMER1` | `Route21Swimmer1Text` |
| 12, 30 | `ROUTE21_SWIMMER2` | Stationary, facing east | `TEXT_ROUTE21_SWIMMER2` | `Route21Swimmer2Text` |
| 16, 63 | `ROUTE21_SWIMMER3` | Stationary, facing south | `TEXT_ROUTE21_SWIMMER3` | `Route21Swimmer3Text` |
| 5, 71 | `ROUTE21_SWIMMER4` | Stationary, facing east | `TEXT_ROUTE21_SWIMMER4` | `Route21Swimmer4Text` |
| 15, 71 | `ROUTE21_SWIMMER5` | Stationary, facing west | `TEXT_ROUTE21_SWIMMER5` | `Route21Swimmer5Text` |
| 14, 56 | `ROUTE21_FISHER3` | Stationary, facing west | `TEXT_ROUTE21_FISHER3` | `Route21Fisher3Text` |
| 17, 57 | `ROUTE21_FISHER4` | Stationary, facing east | `TEXT_ROUTE21_FISHER4` | `Route21Fisher4Text` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `ROUTE21_FISHER1` | `OPP_FISHER` 7 | Seaking 28, Goldeen 28, Seaking 28, Seaking 28 |
| `ROUTE21_FISHER2` | `OPP_FISHER` 9 | Magikarp 27, Magikarp 27, Magikarp 27, Magikarp 27, Magikarp 27, Magikarp 27 |
| `ROUTE21_SWIMMER1` | `OPP_SWIMMER` 12 | Seadra 33, Tentacruel 33 |
| `ROUTE21_SWIMMER2` | `OPP_CUE_BALL` 9 | Tentacool 31, Tentacool 31, Tentacruel 31 |
| `ROUTE21_SWIMMER3` | `OPP_SWIMMER` 13 | Starmie 37 |
| `ROUTE21_SWIMMER4` | `OPP_SWIMMER` 14 | Staryu 33, Wartortle 33 |
| `ROUTE21_SWIMMER5` | `OPP_SWIMMER` 15 | Poliwhirl 32, Tentacool 32, Seadra 32 |
| `ROUTE21_FISHER3` | `OPP_FISHER` 8 | Shellder 31, Cloyster 31 |
| `ROUTE21_FISHER4` | `OPP_FISHER` 10 | Seaking 33, Goldeen 33 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `ROUTE21_FISHER1` | 0 | `EVENT_BEAT_ROUTE_21_TRAINER_0` | [`Route21Fisher1BattleText`](Route21.md#route21fisher1battletext) | [`Route21Fisher1EndBattleText`](Route21.md#route21fisher1endbattletext) | [`Route21Fisher1AfterBattleText`](Route21.md#route21fisher1afterbattletext) |
| `ROUTE21_FISHER2` | 0 | `EVENT_BEAT_ROUTE_21_TRAINER_1` | [`Route21Fisher2BattleText`](Route21.md#route21fisher2battletext) | [`Route21Fisher2EndBattleText`](Route21.md#route21fisher2endbattletext) | [`Route21Fisher2AfterBattleText`](Route21.md#route21fisher2afterbattletext) |
| `ROUTE21_SWIMMER1` | 4 | `EVENT_BEAT_ROUTE_21_TRAINER_2` | [`Route21Swimmer1BattleText`](Route21.md#route21swimmer1battletext) | [`Route21Swimmer1EndBattleText`](Route21.md#route21swimmer1endbattletext) | [`Route21Swimmer1AfterBattleText`](Route21.md#route21swimmer1afterbattletext) |
| `ROUTE21_SWIMMER2` | 4 | `EVENT_BEAT_ROUTE_21_TRAINER_3` | [`Route21Swimmer2BattleText`](Route21.md#route21swimmer2battletext) | [`Route21Swimmer2EndBattleText`](Route21.md#route21swimmer2endbattletext) | [`Route21Swimmer2AfterBattleText`](Route21.md#route21swimmer2afterbattletext) |
| `ROUTE21_SWIMMER3` | 4 | `EVENT_BEAT_ROUTE_21_TRAINER_4` | [`Route21Swimmer3BattleText`](Route21.md#route21swimmer3battletext) | [`Route21Swimmer3EndBattleText`](Route21.md#route21swimmer3endbattletext) | [`Route21Swimmer3AfterBattleText`](Route21.md#route21swimmer3afterbattletext) |
| `ROUTE21_SWIMMER4` | 4 | `EVENT_BEAT_ROUTE_21_TRAINER_5` | [`Route21Swimmer4BattleText`](Route21.md#route21swimmer4battletext) | [`Route21Swimmer4EndBattleText`](Route21.md#route21swimmer4endbattletext) | [`Route21Swimmer4AfterBattleText`](Route21.md#route21swimmer4afterbattletext) |
| `ROUTE21_SWIMMER5` | 3 | `EVENT_BEAT_ROUTE_21_TRAINER_6` | [`Route21Swimmer5BattleText`](Route21.md#route21swimmer5battletext) | [`Route21Swimmer5EndBattleText`](Route21.md#route21swimmer5endbattletext) | [`Route21Swimmer5AfterBattleText`](Route21.md#route21swimmer5afterbattletext) |
| `ROUTE21_FISHER3` | 0 | `EVENT_BEAT_ROUTE_21_TRAINER_7` | [`Route21Fisher3BattleText`](Route21.md#route21fisher3battletext) | [`Route21Fisher3EndBattleText`](Route21.md#route21fisher3endbattletext) | [`Route21Fisher3AfterBattleText`](Route21.md#route21fisher3afterbattletext) |
| `ROUTE21_FISHER4` | 0 | `EVENT_BEAT_ROUTE_21_TRAINER_8` | [`Route21Fisher4BattleText`](Route21.md#route21fisher4battletext) | [`Route21Fisher4EndBattleText`](Route21.md#route21fisher4endbattletext) | [`Route21Fisher4AfterBattleText`](Route21.md#route21fisher4afterbattletext) |

## Conditions and sequence

### `scripts/Route21.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `Route21TrainerHeader0` | 31 | `EVENT_BEAT_ROUTE_21_TRAINER_0` · range 0 · opening, defeat, after battle → [`_Route21Fisher1BattleText`](Route21.md#route21fisher1battletext) / [`_Route21Fisher1EndBattleText`](Route21.md#route21fisher1endbattletext) / [`_Route21Fisher1AfterBattleText`](Route21.md#route21fisher1afterbattletext) |
| `Route21TrainerHeader1` | 33 | `EVENT_BEAT_ROUTE_21_TRAINER_1` · range 0 · opening, defeat, after battle → [`_Route21Fisher2BattleText`](Route21.md#route21fisher2battletext) / [`_Route21Fisher2EndBattleText`](Route21.md#route21fisher2endbattletext) / [`_Route21Fisher2AfterBattleText`](Route21.md#route21fisher2afterbattletext) |
| `Route21TrainerHeader2` | 35 | `EVENT_BEAT_ROUTE_21_TRAINER_2` · range 4 · opening, defeat, after battle → [`_Route21Swimmer1BattleText`](Route21.md#route21swimmer1battletext) / [`_Route21Swimmer1EndBattleText`](Route21.md#route21swimmer1endbattletext) / [`_Route21Swimmer1AfterBattleText`](Route21.md#route21swimmer1afterbattletext) |
| `Route21TrainerHeader3` | 37 | `EVENT_BEAT_ROUTE_21_TRAINER_3` · range 4 · opening, defeat, after battle → [`_Route21Swimmer2BattleText`](Route21.md#route21swimmer2battletext) / [`_Route21Swimmer2EndBattleText`](Route21.md#route21swimmer2endbattletext) / [`_Route21Swimmer2AfterBattleText`](Route21.md#route21swimmer2afterbattletext) |
| `Route21TrainerHeader4` | 39 | `EVENT_BEAT_ROUTE_21_TRAINER_4` · range 4 · opening, defeat, after battle → [`_Route21Swimmer3BattleText`](Route21.md#route21swimmer3battletext) / [`_Route21Swimmer3EndBattleText`](Route21.md#route21swimmer3endbattletext) / [`_Route21Swimmer3AfterBattleText`](Route21.md#route21swimmer3afterbattletext) |
| `Route21TrainerHeader5` | 41 | `EVENT_BEAT_ROUTE_21_TRAINER_5` · range 4 · opening, defeat, after battle → [`_Route21Swimmer4BattleText`](Route21.md#route21swimmer4battletext) / [`_Route21Swimmer4EndBattleText`](Route21.md#route21swimmer4endbattletext) / [`_Route21Swimmer4AfterBattleText`](Route21.md#route21swimmer4afterbattletext) |
| `Route21TrainerHeader6` | 43 | `EVENT_BEAT_ROUTE_21_TRAINER_6` · range 3 · opening, defeat, after battle → [`_Route21Swimmer5BattleText`](Route21.md#route21swimmer5battletext) / [`_Route21Swimmer5EndBattleText`](Route21.md#route21swimmer5endbattletext) / [`_Route21Swimmer5AfterBattleText`](Route21.md#route21swimmer5afterbattletext) |
| `Route21TrainerHeader7` | 45 | `EVENT_BEAT_ROUTE_21_TRAINER_7` · range 0 · opening, defeat, after battle → [`_Route21Fisher3BattleText`](Route21.md#route21fisher3battletext) / [`_Route21Fisher3EndBattleText`](Route21.md#route21fisher3endbattletext) / [`_Route21Fisher3AfterBattleText`](Route21.md#route21fisher3afterbattletext) |
| `Route21TrainerHeader8` | 47–48 | `EVENT_BEAT_ROUTE_21_TRAINER_8` · range 0 · opening, defeat, after battle → [`_Route21Fisher4BattleText`](Route21.md#route21fisher4battletext) / [`_Route21Fisher4EndBattleText`](Route21.md#route21fisher4endbattletext) / [`_Route21Fisher4AfterBattleText`](Route21.md#route21fisher4afterbattletext) |

## English dialogue

### Route21Fisher1BattleText

`_Route21Fisher1BattleText` · [text/Route21.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route21.asm#L1) · `Route21Fisher1BattleText`

~~~text
You want to know
if the fish are
biting?
~~~

### Route21Fisher1EndBattleText

`_Route21Fisher1EndBattleText` · [text/Route21.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route21.asm#L7) · `Route21Fisher1EndBattleText`

~~~text
Dang!
~~~

### Route21Fisher1AfterBattleText

`_Route21Fisher1AfterBattleText` · [text/Route21.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route21.asm#L11) · `Route21Fisher1AfterBattleText`

~~~text
I can't catch
anything good!
~~~

### Route21Fisher2BattleText

`_Route21Fisher2BattleText` · [text/Route21.asm:16](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route21.asm#L16) · `Route21Fisher2BattleText`

~~~text
I got a big haul!
Wanna go for it?
~~~

### Route21Fisher2EndBattleText

`_Route21Fisher2EndBattleText` · [text/Route21.asm:21](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route21.asm#L21) · `Route21Fisher2EndBattleText`

~~~text
Darn
MAGIKARP!
~~~

### Route21Fisher2AfterBattleText

`_Route21Fisher2AfterBattleText` · [text/Route21.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route21.asm#L26) · `Route21Fisher2AfterBattleText`

~~~text
I seem to only
catch MAGIKARP!
~~~

### Route21Swimmer1BattleText

`_Route21Swimmer1BattleText` · [text/Route21.asm:31](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route21.asm#L31) · `Route21Swimmer1BattleText`

~~~text
The sea cleanses
my body and soul!
~~~

### Route21Swimmer1EndBattleText

`_Route21Swimmer1EndBattleText` · [text/Route21.asm:36](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route21.asm#L36) · `Route21Swimmer1EndBattleText`

~~~text
Ayah!
~~~

### Route21Swimmer1AfterBattleText

`_Route21Swimmer1AfterBattleText` · [text/Route21.asm:40](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route21.asm#L40) · `Route21Swimmer1AfterBattleText`

~~~text
I like the
mountains too!
~~~

### Route21Swimmer2BattleText

`_Route21Swimmer2BattleText` · [text/Route21.asm:45](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route21.asm#L45) · `Route21Swimmer2BattleText`

~~~text
What's wrong with
me swimming?
~~~

### Route21Swimmer2EndBattleText

`_Route21Swimmer2EndBattleText` · [text/Route21.asm:50](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route21.asm#L50) · `Route21Swimmer2EndBattleText`

~~~text
Cheap
shot!
~~~

### Route21Swimmer2AfterBattleText

`_Route21Swimmer2AfterBattleText` · [text/Route21.asm:55](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route21.asm#L55) · `Route21Swimmer2AfterBattleText`

~~~text
I look like what?
A studded inner
tube? Get lost!
~~~

### Route21Swimmer3BattleText

`_Route21Swimmer3BattleText` · [text/Route21.asm:61](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route21.asm#L61) · `Route21Swimmer3BattleText`

~~~text
I caught all my
POKéMON at sea!
~~~

### Route21Swimmer3EndBattleText

`_Route21Swimmer3EndBattleText` · [text/Route21.asm:66](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route21.asm#L66) · `Route21Swimmer3EndBattleText`

~~~text
Diver!!
Down!!
~~~

### Route21Swimmer3AfterBattleText

`_Route21Swimmer3AfterBattleText` · [text/Route21.asm:71](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route21.asm#L71) · `Route21Swimmer3AfterBattleText`

~~~text
Where'd you catch
your POKéMON?
~~~

### Route21Swimmer4BattleText

`_Route21Swimmer4BattleText` · [text/Route21.asm:76](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route21.asm#L76) · `Route21Swimmer4BattleText`

~~~text
Right now, I'm in
a triathlon meet!
~~~

### Route21Swimmer4EndBattleText

`_Route21Swimmer4EndBattleText` · [text/Route21.asm:81](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route21.asm#L81) · `Route21Swimmer4EndBattleText`

~~~text
Pant...
pant...pant...
~~~

### Route21Swimmer4AfterBattleText

`_Route21Swimmer4AfterBattleText` · [text/Route21.asm:86](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route21.asm#L86) · `Route21Swimmer4AfterBattleText`

~~~text
I'm beat!
But, I still have
the bike race and
marathon left!
~~~

### Route21Swimmer5BattleText

`_Route21Swimmer5BattleText` · [text/Route21.asm:93](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route21.asm#L93) · `Route21Swimmer5BattleText`

~~~text
Ahh! Feel the sun
and the wind!
~~~

### Route21Swimmer5EndBattleText

`_Route21Swimmer5EndBattleText` · [text/Route21.asm:98](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route21.asm#L98) · `Route21Swimmer5EndBattleText`

~~~text
Yow!
I lost!
~~~

### Route21Swimmer5AfterBattleText

`_Route21Swimmer5AfterBattleText` · [text/Route21.asm:103](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route21.asm#L103) · `Route21Swimmer5AfterBattleText`

~~~text
I'm sunburnt to a
crisp!
~~~

### Route21Fisher3BattleText

`_Route21Fisher3BattleText` · [text/Route21.asm:108](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route21.asm#L108) · `Route21Fisher3BattleText`

~~~text
Hey, don't scare
away the fish!
~~~

### Route21Fisher3EndBattleText

`_Route21Fisher3EndBattleText` · [text/Route21.asm:113](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route21.asm#L113) · `Route21Fisher3EndBattleText`

~~~text
Sorry!
I didn't mean it!
~~~

### Route21Fisher3AfterBattleText

`_Route21Fisher3AfterBattleText` · [text/Route21.asm:118](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route21.asm#L118) · `Route21Fisher3AfterBattleText`

~~~text
I was just angry
that I couldn't
catch anything.
~~~

### Route21Fisher4BattleText

`_Route21Fisher4BattleText` · [text/Route21.asm:124](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route21.asm#L124) · `Route21Fisher4BattleText`

~~~text
Keep me company
'til I get a hit!
~~~

### Route21Fisher4EndBattleText

`_Route21Fisher4EndBattleText` · [text/Route21.asm:129](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route21.asm#L129) · `Route21Fisher4EndBattleText`

~~~text
That
burned some time.
~~~

### Route21Fisher4AfterBattleText

`_Route21Fisher4AfterBattleText` · [text/Route21.asm:134](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route21.asm#L134) · `Route21Fisher4AfterBattleText`

~~~text
Oh wait! I got a
bite! Yeah!
~~~

## Exits and connections

Sources · `data/maps/objects/Route21.asm` and `data/maps/headers/Route21.asm`

North → [PalletTown](PalletTown.md) · South → [CinnabarIsland](CinnabarIsland.md)

# Route16

[To Fuchsia City](../routes-12-18.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 27, 11 | Scenery | — | `TEXT_ROUTE16_CYCLING_ROAD_SIGN` | [`Route16CyclingRoadSignText`](Route16.md#route16cyclingroadsigntext) |
| 5, 17 | Scenery | — | `TEXT_ROUTE16_SIGN` | [`Route16SignText`](Route16.md#route16signtext) |
| 17, 12 | `ROUTE16_BIKER1` | Stationary, facing west | `TEXT_ROUTE16_BIKER1` | `Route16Biker1Text` |
| 14, 13 | `ROUTE16_BIKER2` | Stationary, facing east | `TEXT_ROUTE16_BIKER2` | `Route16Biker2Text` |
| 11, 12 | `ROUTE16_BIKER3` | Stationary, facing north | `TEXT_ROUTE16_BIKER3` | `Route16Biker3Text` |
| 9, 11 | `ROUTE16_BIKER4` | Stationary, facing west | `TEXT_ROUTE16_BIKER4` | `Route16Biker4Text` |
| 6, 10 | `ROUTE16_BIKER5` | Stationary, facing east | `TEXT_ROUTE16_BIKER5` | `Route16Biker5Text` |
| 3, 12 | `ROUTE16_BIKER6` | Stationary, facing east | `TEXT_ROUTE16_BIKER6` | `Route16Biker6Text` |
| 26, 10 | `ROUTE16_SNORLAX` · initially visible (`TOGGLE_ROUTE_16_SNORLAX`) | Stationary, facing south | `TEXT_ROUTE16_SNORLAX` | [`Route16SnorlaxText`](Route16.md#route16text7) |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `ROUTE16_BIKER1` | `OPP_BIKER` 5 | Grimer 29, Koffing 29 |
| `ROUTE16_BIKER2` | `OPP_CUE_BALL` 1 | Machop 28, Mankey 28, Machop 28 |
| `ROUTE16_BIKER3` | `OPP_CUE_BALL` 2 | Mankey 29, Machop 29 |
| `ROUTE16_BIKER4` | `OPP_BIKER` 6 | Weezing 33 |
| `ROUTE16_BIKER5` | `OPP_CUE_BALL` 3 | Machop 33 |
| `ROUTE16_BIKER6` | `OPP_BIKER` 7 | Grimer 26, Grimer 26, Grimer 26, Grimer 26 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `ROUTE16_BIKER1` | 3 | `EVENT_BEAT_ROUTE_16_TRAINER_0` | [`Route16Biker1BattleText`](Route16.md#route16biker1battletext) | [`Route16Biker1EndBattleText`](Route16.md#route16biker1endbattletext) | [`Route16Biker1AfterBattleText`](Route16.md#route16biker1afterbattletext) |
| `ROUTE16_BIKER2` | 2 | `EVENT_BEAT_ROUTE_16_TRAINER_1` | [`Route16Biker2BattleText`](Route16.md#route16biker2battletext) | [`Route16Biker2EndBattleText`](Route16.md#route16biker2endbattletext) | [`Route16Biker2AfterBattleText`](Route16.md#route16biker2afterbattletext) |
| `ROUTE16_BIKER3` | 2 | `EVENT_BEAT_ROUTE_16_TRAINER_2` | [`Route16Biker3BattleText`](Route16.md#route16biker3battletext) | [`Route16Biker3EndBattleText`](Route16.md#route16biker3endbattletext) | [`Route16Biker3AfterBattleText`](Route16.md#route16biker3afterbattletext) |
| `ROUTE16_BIKER4` | 2 | `EVENT_BEAT_ROUTE_16_TRAINER_3` | [`Route16biker4BattleText`](Route16.md#route16biker4battletext) | [`Route16Biker4EndBattleText`](Route16.md#route16biker4endbattletext) | [`Route16Biker4AfterBattleText`](Route16.md#route16biker4afterbattletext) |
| `ROUTE16_BIKER5` | 2 | `EVENT_BEAT_ROUTE_16_TRAINER_4` | [`Route16Biker5BattleText`](Route16.md#route16biker5battletext) | [`Route16Biker5EndBattleText`](Route16.md#route16biker5endbattletext) | [`Route16Biker5AfterBattleText`](Route16.md#route16biker5afterbattletext) |
| `ROUTE16_BIKER6` | 4 | `EVENT_BEAT_ROUTE_16_TRAINER_5` | [`Route16Biker6BattleText`](Route16.md#route16biker6battletext) | [`Route16Biker6EndBattleText`](Route16.md#route16biker6endbattletext) | [`Route16Biker6AfterBattleText`](Route16.md#route16biker6afterbattletext) |

## Conditions and sequence

### `scripts/Route16.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `Route16DefaultScript` | 25–44 | Check `EVENT_BEAT_ROUTE16_SNORLAX` → initially set: `CheckFightingMapTrainers` · Check `EVENT_FIGHT_ROUTE16_SNORLAX` · Clear `EVENT_FIGHT_ROUTE16_SNORLAX` · Text [`_Route16SnorlaxWokeUpText`](Route16.md#route16snorlaxwokeuptext) · Hide `TOGGLE_ROUTE_16_SNORLAX` · Next → `Route16SnorlaxPostBattleScript` |
| `Route16SnorlaxPostBattleScript` | 47–56 | Compare `wIsInBattle` to `LOST_BATTLE` → equal: `Route16ResetScripts` · Compare `wBattleResult` to `$2` → equal: `.caught` · Text [`_Route16SnorlaxReturnedToMountainsText`](Route16.md#route16snorlaxreturnedtomountainstext) |
| `Route16SnorlaxPostBattleScript.caught` | 58–63 | Set `EVENT_BEAT_ROUTE16_SNORLAX` · Next → `Route16DefaultScript` |
| `Route16TrainerHeader0` | 82 | `EVENT_BEAT_ROUTE_16_TRAINER_0` · range 3 · opening, defeat, after battle → [`_Route16Biker1BattleText`](Route16.md#route16biker1battletext) / [`_Route16Biker1EndBattleText`](Route16.md#route16biker1endbattletext) / [`_Route16Biker1AfterBattleText`](Route16.md#route16biker1afterbattletext) |
| `Route16TrainerHeader1` | 84 | `EVENT_BEAT_ROUTE_16_TRAINER_1` · range 2 · opening, defeat, after battle → [`_Route16Biker2BattleText`](Route16.md#route16biker2battletext) / [`_Route16Biker2EndBattleText`](Route16.md#route16biker2endbattletext) / [`_Route16Biker2AfterBattleText`](Route16.md#route16biker2afterbattletext) |
| `Route16TrainerHeader2` | 86 | `EVENT_BEAT_ROUTE_16_TRAINER_2` · range 2 · opening, defeat, after battle → [`_Route16Biker3BattleText`](Route16.md#route16biker3battletext) / [`_Route16Biker3EndBattleText`](Route16.md#route16biker3endbattletext) / [`_Route16Biker3AfterBattleText`](Route16.md#route16biker3afterbattletext) |
| `Route16TrainerHeader3` | 88 | `EVENT_BEAT_ROUTE_16_TRAINER_3` · range 2 · opening, defeat, after battle → [`_Route16biker4BattleText`](Route16.md#route16biker4battletext) / [`_Route16Biker4EndBattleText`](Route16.md#route16biker4endbattletext) / [`_Route16Biker4AfterBattleText`](Route16.md#route16biker4afterbattletext) |
| `Route16TrainerHeader4` | 90 | `EVENT_BEAT_ROUTE_16_TRAINER_4` · range 2 · opening, defeat, after battle → [`_Route16Biker5BattleText`](Route16.md#route16biker5battletext) / [`_Route16Biker5EndBattleText`](Route16.md#route16biker5endbattletext) / [`_Route16Biker5AfterBattleText`](Route16.md#route16biker5afterbattletext) |
| `Route16TrainerHeader5` | 92–93 | `EVENT_BEAT_ROUTE_16_TRAINER_5` · range 4 · opening, defeat, after battle → [`_Route16Biker6BattleText`](Route16.md#route16biker6battletext) / [`_Route16Biker6EndBattleText`](Route16.md#route16biker6endbattletext) / [`_Route16Biker6AfterBattleText`](Route16.md#route16biker6afterbattletext) |

## English dialogue

### Route16Biker1BattleText

`_Route16Biker1BattleText` · [text/Route16.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16.asm#L1) · `Route16Biker1BattleText`

~~~text
What do you want?
~~~

### Route16Biker1EndBattleText

`_Route16Biker1EndBattleText` · [text/Route16.asm:5](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16.asm#L5) · `Route16Biker1EndBattleText`

~~~text
Don't you
dare laugh!
~~~

### Route16Biker1AfterBattleText

`_Route16Biker1AfterBattleText` · [text/Route16.asm:10](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16.asm#L10) · `Route16Biker1AfterBattleText`

~~~text
We like just
hanging here,
what's it to you?
~~~

### Route16Biker2BattleText

`_Route16Biker2BattleText` · [text/Route16.asm:16](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16.asm#L16) · `Route16Biker2BattleText`

~~~text
Nice BIKE!
Hand it over!
~~~

### Route16Biker2EndBattleText

`_Route16Biker2EndBattleText` · [text/Route16.asm:21](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16.asm#L21) · `Route16Biker2EndBattleText`

~~~text
Knock
out!
~~~

### Route16Biker2AfterBattleText

`_Route16Biker2AfterBattleText` · [text/Route16.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16.asm#L26) · `Route16Biker2AfterBattleText`

~~~text
Forget it, who
needs your BIKE!
~~~

### Route16Biker3BattleText

`_Route16Biker3BattleText` · [text/Route16.asm:31](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16.asm#L31) · `Route16Biker3BattleText`

~~~text
Come out and play,
little mouse!
~~~

### Route16Biker3EndBattleText

`_Route16Biker3EndBattleText` · [text/Route16.asm:36](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16.asm#L36) · `Route16Biker3EndBattleText`

~~~text
You
little rat!
~~~

### Route16Biker3AfterBattleText

`_Route16Biker3AfterBattleText` · [text/Route16.asm:41](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16.asm#L41) · `Route16Biker3AfterBattleText`

~~~text
I hate losing!
Get away from me!
~~~

### Route16biker4BattleText

`_Route16biker4BattleText` · [text/Route16.asm:46](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16.asm#L46) · `Route16biker4BattleText`

~~~text
Hey, you just
bumped me!
~~~

### Route16Biker4EndBattleText

`_Route16Biker4EndBattleText` · [text/Route16.asm:51](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16.asm#L51) · `Route16Biker4EndBattleText`

~~~text
Kaboom!
~~~

### Route16Biker4AfterBattleText

`_Route16Biker4AfterBattleText` · [text/Route16.asm:55](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16.asm#L55) · `Route16Biker4AfterBattleText`

~~~text
You can also get
to FUCHSIA from
VERMILION using a
coastal road.
~~~

### Route16Biker5BattleText

`_Route16Biker5BattleText` · [text/Route16.asm:62](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16.asm#L62) · `Route16Biker5BattleText`

~~~text
I'm feeling
hungry and mean!
~~~

### Route16Biker5EndBattleText

`_Route16Biker5EndBattleText` · [text/Route16.asm:67](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16.asm#L67) · `Route16Biker5EndBattleText`

~~~text
Bad,
bad, bad!
~~~

### Route16Biker5AfterBattleText

`_Route16Biker5AfterBattleText` · [text/Route16.asm:72](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16.asm#L72) · `Route16Biker5AfterBattleText`

~~~text
I like my POKéMON
ferocious! They
tear up enemies!
~~~

### Route16Biker6BattleText

`_Route16Biker6BattleText` · [text/Route16.asm:78](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16.asm#L78) · `Route16Biker6BattleText`

~~~text
Sure, I'll go!
~~~

### Route16Biker6EndBattleText

`_Route16Biker6EndBattleText` · [text/Route16.asm:82](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16.asm#L82) · `Route16Biker6EndBattleText`

~~~text
Don't make
me mad!
~~~

### Route16Biker6AfterBattleText

`_Route16Biker6AfterBattleText` · [text/Route16.asm:87](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16.asm#L87) · `Route16Biker6AfterBattleText`

~~~text
I like harassing
people with my
vicious POKéMON!
~~~

### Route16Text7

`_Route16Text7` · [text/Route16.asm:93](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16.asm#L93) · `Route16SnorlaxText`

~~~text
A sleeping POKéMON
blocks the way!
~~~

### Route16SnorlaxWokeUpText

`_Route16SnorlaxWokeUpText` · [text/Route16.asm:98](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16.asm#L98) · `Route16SnorlaxWokeUpText`

~~~text
SNORLAX woke up!

It attacked in a
grumpy rage!
~~~

### Route16SnorlaxReturnedToMountainsText

`_Route16SnorlaxReturnedToMountainsText` · [text/Route16.asm:105](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16.asm#L105) · `Route16SnorlaxReturnedToMountainsText`

~~~text
With a big yawn,
SNORLAX returned
to the mountains!
~~~

### Route16CyclingRoadSignText

`_Route16CyclingRoadSignText` · [text/Route16.asm:111](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16.asm#L111) · `Route16CyclingRoadSignText`

~~~text
Enjoy the slope!
CYCLING ROAD
~~~

### Route16SignText

`_Route16SignText` · [text/Route16.asm:116](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16.asm#L116) · `Route16SignText`

~~~text
ROUTE 16
CELADON CITY -
FUCHSIA CITY
~~~

## Exits and connections

Sources · `data/maps/objects/Route16.asm` and `data/maps/headers/Route16.asm`

South → [Route17](Route17.md) · East → [CeladonCity](CeladonCity.md)

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 17, 10 | [Route16Gate1F](Route16Gate1F.md) | 1 |
| 2 | 17, 11 | [Route16Gate1F](Route16Gate1F.md) | 2 |
| 3 | 24, 10 | [Route16Gate1F](Route16Gate1F.md) | 3 |
| 4 | 24, 11 | [Route16Gate1F](Route16Gate1F.md) | 4 |
| 5 | 17, 4 | [Route16Gate1F](Route16Gate1F.md) | 5 |
| 6 | 17, 5 | [Route16Gate1F](Route16Gate1F.md) | 6 |
| 7 | 24, 4 | [Route16Gate1F](Route16Gate1F.md) | 7 |
| 8 | 24, 5 | [Route16Gate1F](Route16Gate1F.md) | 8 |
| 9 | 7, 5 | [Route16FlyHouse](Route16FlyHouse.md) | 1 |

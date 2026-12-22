# Route4

[Routes 3 and 4](../mt-moon.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 12, 5 | Scenery | — | `TEXT_ROUTE4_POKECENTER_SIGN` | `PokeCenterSignText` |
| 17, 7 | Scenery | — | `TEXT_ROUTE4_MT_MOON_SIGN` | [`Route4MtMoonSignText`](Route4.md#route4mtmoonsigntext) |
| 27, 7 | Scenery | — | `TEXT_ROUTE4_SIGN` | [`Route4SignText`](Route4.md#route4signtext) |
| 9, 8 | `ROUTE4_COOLTRAINER_F1` | Walk, all directions | `TEXT_ROUTE4_COOLTRAINER_F1` | [`Route4CooltrainerF1Text`](Route4.md#route4cooltrainerf1text) |
| 63, 3 | `ROUTE4_COOLTRAINER_F2` | Stationary, facing east | `TEXT_ROUTE4_COOLTRAINER_F2` | `Route4CooltrainerF2Text` |
| 57, 3 | `ROUTE4_TM_WHIRLWIND` · initially visible (`TOGGLE_ROUTE_4_ITEM`) · item `TM_WHIRLWIND` | Stationary, any direction | `TEXT_ROUTE4_TM_WHIRLWIND` | `PickUpItemText` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `ROUTE4_COOLTRAINER_F2` | `OPP_LASS` 4 | Paras 31, Paras 31, Parasect 31 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `ROUTE4_COOLTRAINER_F2` | 3 | `EVENT_BEAT_ROUTE_4_TRAINER_0` | [`Route4CooltrainerF2BattleText`](Route4.md#route4cooltrainerf2battletext) | [`Route4CooltrainerF2EndBattleText`](Route4.md#route4cooltrainerf2endbattletext) | [`Route4CooltrainerF2AfterBattleText`](Route4.md#route4cooltrainerf2afterbattletext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 40, 3 | `HiddenItems` | `GREAT_BALL` |

## Conditions and sequence

### `scripts/Route4.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `Route4TrainerHeader0` | 28–29 | `EVENT_BEAT_ROUTE_4_TRAINER_0` · range 3 · opening, defeat, after battle → [`_Route4CooltrainerF2BattleText`](Route4.md#route4cooltrainerf2battletext) / [`_Route4CooltrainerF2EndBattleText`](Route4.md#route4cooltrainerf2endbattletext) / [`_Route4CooltrainerF2AfterBattleText`](Route4.md#route4cooltrainerf2afterbattletext) |

## English dialogue

### Route4CooltrainerF1Text

`_Route4CooltrainerF1Text` · [text/Route4.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route4.asm#L1) · `Route4CooltrainerF1Text`

~~~text
Ouch! I tripped
over a rocky
POKéMON, GEODUDE!
~~~

### Route4CooltrainerF2BattleText

`_Route4CooltrainerF2BattleText` · [text/Route4.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route4.asm#L7) · `Route4CooltrainerF2BattleText`

~~~text
I came to get my
mushroom POKéMON!
~~~

### Route4CooltrainerF2EndBattleText

`_Route4CooltrainerF2EndBattleText` · [text/Route4.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route4.asm#L12) · `Route4CooltrainerF2EndBattleText`

~~~text
Oh! My cute
mushroom POKéMON!
~~~

### Route4CooltrainerF2AfterBattleText

`_Route4CooltrainerF2AfterBattleText` · [text/Route4.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route4.asm#L17) · `Route4CooltrainerF2AfterBattleText`

~~~text
There might not
be any more
mushrooms here.

I think I got
them all.
~~~

### Route4MtMoonSignText

`_Route4MtMoonSignText` · [text/Route4.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route4.asm#L26) · `Route4MtMoonSignText`

~~~text
MT.MOON
Tunnel Entrance
~~~

### Route4SignText

`_Route4SignText` · [text/Route4.asm:31](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route4.asm#L31) · `Route4SignText`

~~~text
ROUTE 4
MT.MOON -
CERULEAN CITY
~~~

## Exits and connections

Sources · `data/maps/objects/Route4.asm` and `data/maps/headers/Route4.asm`

South → [Route3](Route3.md) · East → [CeruleanCity](CeruleanCity.md)

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 11, 5 | [MtMoonPokecenter](MtMoonPokecenter.md) | 1 |
| 2 | 18, 5 | [MtMoon1F](MtMoon1F.md) | 1 |
| 3 | 24, 5 | [MtMoonB1F](MtMoonB1F.md) | 8 |

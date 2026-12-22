# Route25

[Cap of Cerulean City](../cerulean-cape.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 43, 3 | Scenery | — | `TEXT_ROUTE25_BILL_SIGN` | [`Route25BillSignText`](Route25.md#route25billsigntext) |
| 14, 2 | `ROUTE25_YOUNGSTER1` | Stationary, facing south | `TEXT_ROUTE25_YOUNGSTER1` | `Route25Youngster1Text` |
| 18, 5 | `ROUTE25_YOUNGSTER2` | Stationary, facing north | `TEXT_ROUTE25_YOUNGSTER2` | `Route25Youngster2Text` |
| 24, 4 | `ROUTE25_COOLTRAINER_M` | Stationary, facing south | `TEXT_ROUTE25_COOLTRAINER_M` | `Route25CooltrainerMText` |
| 18, 8 | `ROUTE25_COOLTRAINER_F1` | Stationary, facing east | `TEXT_ROUTE25_COOLTRAINER_F1` | `Route25CooltrainerF1Text` |
| 32, 3 | `ROUTE25_YOUNGSTER3` | Stationary, facing west | `TEXT_ROUTE25_YOUNGSTER3` | `Route25Youngster3Text` |
| 37, 4 | `ROUTE25_COOLTRAINER_F2` | Stationary, facing south | `TEXT_ROUTE25_COOLTRAINER_F2` | `Route25CooltrainerF2Text` |
| 8, 4 | `ROUTE25_HIKER1` | Stationary, facing east | `TEXT_ROUTE25_HIKER1` | `Route25Hiker1Text` |
| 23, 9 | `ROUTE25_HIKER2` | Stationary, facing north | `TEXT_ROUTE25_HIKER2` | `Route25Hiker2Text` |
| 13, 7 | `ROUTE25_HIKER3` | Stationary, facing east | `TEXT_ROUTE25_HIKER3` | `Route25Hiker3Text` |
| 22, 2 | `ROUTE25_TM_SEISMIC_TOSS` · initially visible (`TOGGLE_ROUTE_25_ITEM`) · item `TM_SEISMIC_TOSS` | Stationary, any direction | `TEXT_ROUTE25_TM_SEISMIC_TOSS` | `PickUpItemText` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `ROUTE25_YOUNGSTER1` | `OPP_YOUNGSTER` 5 | Rattata 15, Spearow 15 |
| `ROUTE25_YOUNGSTER2` | `OPP_YOUNGSTER` 6 | Slowpoke 17 |
| `ROUTE25_COOLTRAINER_M` | `OPP_JR_TRAINER_M` 2 | Rattata 14, Ekans 14 |
| `ROUTE25_COOLTRAINER_F1` | `OPP_LASS` 9 | Nidoran M 15, Nidoran F 15 |
| `ROUTE25_YOUNGSTER3` | `OPP_YOUNGSTER` 7 | Ekans 14, Sandshrew 14 |
| `ROUTE25_COOLTRAINER_F2` | `OPP_LASS` 10 | Oddish 13, Pidgey 13, Oddish 13 |
| `ROUTE25_HIKER1` | `OPP_HIKER` 2 | Machop 15, Geodude 15 |
| `ROUTE25_HIKER2` | `OPP_HIKER` 3 | Geodude 13, Geodude 13, Machop 13, Geodude 13 |
| `ROUTE25_HIKER3` | `OPP_HIKER` 4 | Onix 17 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `ROUTE25_YOUNGSTER1` | 2 | `EVENT_BEAT_ROUTE_25_TRAINER_0` | [`Route25Youngster1BattleText`](Route25.md#route25youngster1battletext) | [`Route25Youngster1EndBattleText`](Route25.md#route25youngster1endbattletext) | [`Route25Youngster1AfterBattleText`](Route25.md#route25youngster1afterbattletext) |
| `ROUTE25_YOUNGSTER2` | 3 | `EVENT_BEAT_ROUTE_25_TRAINER_1` | [`Route25Youngster2BattleText`](Route25.md#route25youngster2battletext) | [`Route25Youngster2EndBattleText`](Route25.md#route25youngster2endbattletext) | [`Route25Youngster2AfterBattleText`](Route25.md#route25youngster2afterbattletext) |
| `ROUTE25_COOLTRAINER_M` | 3 | `EVENT_BEAT_ROUTE_25_TRAINER_2` | [`Route25CooltrainerMBattleText`](Route25.md#route25cooltrainermbattletext) | [`Route25CooltrainerMEndBattleText`](Route25.md#route25cooltrainermendbattletext) | [`Route25CooltrainerMAfterBattleText`](Route25.md#route25cooltrainermafterbattletext) |
| `ROUTE25_COOLTRAINER_F1` | 2 | `EVENT_BEAT_ROUTE_25_TRAINER_3` | [`Route25CooltrainerF1BattleText`](Route25.md#route25cooltrainerf1battletext) | [`Route25CooltrainerF1EndBattleText`](Route25.md#route25cooltrainerf1endbattletext) | [`Route25CooltrainerF1AfterBattleText`](Route25.md#route25cooltrainerf1afterbattletext) |
| `ROUTE25_YOUNGSTER3` | 4 | `EVENT_BEAT_ROUTE_25_TRAINER_4` | [`Route25Youngster3BattleText`](Route25.md#route25youngster3battletext) | [`Route25Youngster3EndBattleText`](Route25.md#route25youngster3endbattletext) | [`Route25Youngster3AfterBattleText`](Route25.md#route25youngster3afterbattletext) |
| `ROUTE25_COOLTRAINER_F2` | 4 | `EVENT_BEAT_ROUTE_25_TRAINER_5` | [`Route25CooltrainerF2BattleText`](Route25.md#route25cooltrainerf2battletext) | [`Route25CooltrainerF2EndBattleText`](Route25.md#route25cooltrainerf2endbattletext) | [`Route25CooltrainerF2AfterBattleText`](Route25.md#route25cooltrainerf2afterbattletext) |
| `ROUTE25_HIKER1` | 3 | `EVENT_BEAT_ROUTE_25_TRAINER_6` | [`Route25Hiker1BattleText`](Route25.md#route25hiker1battletext) | [`Route25Hiker1EndBattleText`](Route25.md#route25hiker1endbattletext) | [`Route25Hiker1AfterBattleText`](Route25.md#route25hiker1afterbattletext) |
| `ROUTE25_HIKER2` | 2 | `EVENT_BEAT_ROUTE_25_TRAINER_7` | [`Route25Hiker2BattleText`](Route25.md#route25hiker2battletext) | [`Route25Hiker2EndBattleText`](Route25.md#route25hiker2endbattletext) | [`Route25Hiker2AfterBattleText`](Route25.md#route25hiker2afterbattletext) |
| `ROUTE25_HIKER3` | 2 | `EVENT_BEAT_ROUTE_25_TRAINER_8` | [`Route25Hiker3BattleText`](Route25.md#route25hiker3battletext) | [`Route25Hiker3EndBattleText`](Route25.md#route25hiker3endbattletext) | [`Route25Hiker3AfterBattleText`](Route25.md#route25hiker3afterbattletext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 38, 3 | `HiddenItems` | `ETHER` |
| 10, 1 | `HiddenItems` | `ELIXER` |

## Conditions and sequence

### `scripts/Route25.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `Route25_Script` | 2–9 | To `Route25ToggleBillsScript` |
| `Route25ToggleBillsScript` | 12–23 | Check `EVENT_LEFT_BILLS_HOUSE_AFTER_HELPING` → active at the start: return · Check `EVENT_MET_BILL_2` → initially set: `.met_bill` · Clear `EVENT_BILL_SAID_USE_CELL_SEPARATOR` · Show `TOGGLE_BILL_POKEMON` |
| `Route25ToggleBillsScript.met_bill` | 25–36 | Check `EVENT_GOT_SS_TICKET` → inactive at departure: return · Set `EVENT_LEFT_BILLS_HOUSE_AFTER_HELPING` · Hide `TOGGLE_NUGGET_BRIDGE_GUY` · Hide `TOGGLE_BILL_1` · Show `TOGGLE_BILL_2` |
| `Route25TrainerHeader0` | 61 | `EVENT_BEAT_ROUTE_25_TRAINER_0` · range 2 · opening, defeat, after battle → [`_Route25Youngster1BattleText`](Route25.md#route25youngster1battletext) / [`_Route25Youngster1EndBattleText`](Route25.md#route25youngster1endbattletext) / [`_Route25Youngster1AfterBattleText`](Route25.md#route25youngster1afterbattletext) |
| `Route25TrainerHeader1` | 63 | `EVENT_BEAT_ROUTE_25_TRAINER_1` · range 3 · opening, defeat, after battle → [`_Route25Youngster2BattleText`](Route25.md#route25youngster2battletext) / [`_Route25Youngster2EndBattleText`](Route25.md#route25youngster2endbattletext) / [`_Route25Youngster2AfterBattleText`](Route25.md#route25youngster2afterbattletext) |
| `Route25TrainerHeader2` | 65 | `EVENT_BEAT_ROUTE_25_TRAINER_2` · range 3 · opening, defeat, after battle → [`_Route25CooltrainerMBattleText`](Route25.md#route25cooltrainermbattletext) / [`_Route25CooltrainerMEndBattleText`](Route25.md#route25cooltrainermendbattletext) / [`_Route25CooltrainerMAfterBattleText`](Route25.md#route25cooltrainermafterbattletext) |
| `Route25TrainerHeader3` | 67 | `EVENT_BEAT_ROUTE_25_TRAINER_3` · range 2 · opening, defeat, after battle → [`_Route25CooltrainerF1BattleText`](Route25.md#route25cooltrainerf1battletext) / [`_Route25CooltrainerF1EndBattleText`](Route25.md#route25cooltrainerf1endbattletext) / [`_Route25CooltrainerF1AfterBattleText`](Route25.md#route25cooltrainerf1afterbattletext) |
| `Route25TrainerHeader4` | 69 | `EVENT_BEAT_ROUTE_25_TRAINER_4` · range 4 · opening, defeat, after battle → [`_Route25Youngster3BattleText`](Route25.md#route25youngster3battletext) / [`_Route25Youngster3EndBattleText`](Route25.md#route25youngster3endbattletext) / [`_Route25Youngster3AfterBattleText`](Route25.md#route25youngster3afterbattletext) |
| `Route25TrainerHeader5` | 71 | `EVENT_BEAT_ROUTE_25_TRAINER_5` · range 4 · opening, defeat, after battle → [`_Route25CooltrainerF2BattleText`](Route25.md#route25cooltrainerf2battletext) / [`_Route25CooltrainerF2EndBattleText`](Route25.md#route25cooltrainerf2endbattletext) / [`_Route25CooltrainerF2AfterBattleText`](Route25.md#route25cooltrainerf2afterbattletext) |
| `Route25TrainerHeader6` | 73 | `EVENT_BEAT_ROUTE_25_TRAINER_6` · range 3 · opening, defeat, after battle → [`_Route25Hiker1BattleText`](Route25.md#route25hiker1battletext) / [`_Route25Hiker1EndBattleText`](Route25.md#route25hiker1endbattletext) / [`_Route25Hiker1AfterBattleText`](Route25.md#route25hiker1afterbattletext) |
| `Route25TrainerHeader7` | 75 | `EVENT_BEAT_ROUTE_25_TRAINER_7` · range 2 · opening, defeat, after battle → [`_Route25Hiker2BattleText`](Route25.md#route25hiker2battletext) / [`_Route25Hiker2EndBattleText`](Route25.md#route25hiker2endbattletext) / [`_Route25Hiker2AfterBattleText`](Route25.md#route25hiker2afterbattletext) |
| `Route25TrainerHeader8` | 77–78 | `EVENT_BEAT_ROUTE_25_TRAINER_8` · range 2 · opening, defeat, after battle → [`_Route25Hiker3BattleText`](Route25.md#route25hiker3battletext) / [`_Route25Hiker3EndBattleText`](Route25.md#route25hiker3endbattletext) / [`_Route25Hiker3AfterBattleText`](Route25.md#route25hiker3afterbattletext) |

## English dialogue

### Route25Youngster1BattleText

`_Route25Youngster1BattleText` · [text/Route25.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route25.asm#L1) · `Route25Youngster1BattleText`

~~~text
Local trainers
come here to
practice!
~~~

### Route25Youngster1EndBattleText

`_Route25Youngster1EndBattleText` · [text/Route25.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route25.asm#L7) · `Route25Youngster1EndBattleText`

~~~text
You're
decent.
~~~

### Route25Youngster1AfterBattleText

`_Route25Youngster1AfterBattleText` · [text/Route25.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route25.asm#L12) · `Route25Youngster1AfterBattleText`

~~~text
All POKéMON have
weaknesses. It's
best to raise
different kinds.
~~~

### Route25Youngster2BattleText

`_Route25Youngster2BattleText` · [text/Route25.asm:19](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route25.asm#L19) · `Route25Youngster2BattleText`

~~~text
Dad took me to a
great party on
S.S.ANNE at
VERMILION CITY!
~~~

### Route25Youngster2EndBattleText

`_Route25Youngster2EndBattleText` · [text/Route25.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route25.asm#L26) · `Route25Youngster2EndBattleText`

~~~text
I'm
not mad!
~~~

### Route25Youngster2AfterBattleText

`_Route25Youngster2AfterBattleText` · [text/Route25.asm:31](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route25.asm#L31) · `Route25Youngster2AfterBattleText`

~~~text
On S.S.ANNE, I
saw trainers from
around the world.
~~~

### Route25CooltrainerMBattleText

`_Route25CooltrainerMBattleText` · [text/Route25.asm:37](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route25.asm#L37) · `Route25CooltrainerMBattleText`

~~~text
I'm a cool guy.
I've got a girl
friend!
~~~

### Route25CooltrainerMEndBattleText

`_Route25CooltrainerMEndBattleText` · [text/Route25.asm:43](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route25.asm#L43) · `Route25CooltrainerMEndBattleText`

~~~text
Aww,
darn...
~~~

### Route25CooltrainerMAfterBattleText

`_Route25CooltrainerMAfterBattleText` · [text/Route25.asm:48](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route25.asm#L48) · `Route25CooltrainerMAfterBattleText`

~~~text
Oh well. My girl
will cheer me up.
~~~

### Route25CooltrainerF1BattleText

`_Route25CooltrainerF1BattleText` · [text/Route25.asm:53](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route25.asm#L53) · `Route25CooltrainerF1BattleText`

~~~text
Hi! My boy
friend is cool!
~~~

### Route25CooltrainerF1EndBattleText

`_Route25CooltrainerF1EndBattleText` · [text/Route25.asm:58](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route25.asm#L58) · `Route25CooltrainerF1EndBattleText`

~~~text
I was in
bad condition!
~~~

### Route25CooltrainerF1AfterBattleText

`_Route25CooltrainerF1AfterBattleText` · [text/Route25.asm:63](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route25.asm#L63) · `Route25CooltrainerF1AfterBattleText`

~~~text
I wish my guy was
as good as you!
~~~

### Route25Youngster3BattleText

`_Route25Youngster3BattleText` · [text/Route25.asm:68](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route25.asm#L68) · `Route25Youngster3BattleText`

~~~text
I knew I had to
fight you!
~~~

### Route25Youngster3EndBattleText

`_Route25Youngster3EndBattleText` · [text/Route25.asm:73](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route25.asm#L73) · `Route25Youngster3EndBattleText`

~~~text
I knew
I'd lose too!
~~~

### Route25Youngster3AfterBattleText

`_Route25Youngster3AfterBattleText` · [text/Route25.asm:78](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route25.asm#L78) · `Route25Youngster3AfterBattleText`

~~~text
If your POKéMON
gets confused or
falls asleep,
switch it!
~~~

### Route25CooltrainerF2BattleText

`_Route25CooltrainerF2BattleText` · [text/Route25.asm:85](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route25.asm#L85) · `Route25CooltrainerF2BattleText`

~~~text
My friend has a
cute POKéMON.
I'm so jealous!
~~~

### Route25CooltrainerF2EndBattleText

`_Route25CooltrainerF2EndBattleText` · [text/Route25.asm:91](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route25.asm#L91) · `Route25CooltrainerF2EndBattleText`

~~~text
I'm
not so jealous!
~~~

### Route25CooltrainerF2AfterBattleText

`_Route25CooltrainerF2AfterBattleText` · [text/Route25.asm:96](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route25.asm#L96) · `Route25CooltrainerF2AfterBattleText`

~~~text
You came from MT.
MOON? May I have
a CLEFAIRY?
~~~

### Route25Hiker1BattleText

`_Route25Hiker1BattleText` · [text/Route25.asm:102](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route25.asm#L102) · `Route25Hiker1BattleText`

~~~text
I just got down
from MT.MOON,
but I'm ready!
~~~

### Route25Hiker1EndBattleText

`_Route25Hiker1EndBattleText` · [text/Route25.asm:108](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route25.asm#L108) · `Route25Hiker1EndBattleText`

~~~text
You
worked hard!
~~~

### Route25Hiker1AfterBattleText

`_Route25Hiker1AfterBattleText` · [text/Route25.asm:113](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route25.asm#L113) · `Route25Hiker1AfterBattleText`

~~~text
Drat!
A ZUBAT bit me
back in there.
~~~

### Route25Hiker2BattleText

`_Route25Hiker2BattleText` · [text/Route25.asm:119](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route25.asm#L119) · `Route25Hiker2BattleText`

~~~text
I'm off to see a
POKéMON collector
at the cape!
~~~

### Route25Hiker2EndBattleText

`_Route25Hiker2EndBattleText` · [text/Route25.asm:125](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route25.asm#L125) · `Route25Hiker2EndBattleText`

~~~text
You
got me.
~~~

### Route25Hiker2AfterBattleText

`_Route25Hiker2AfterBattleText` · [text/Route25.asm:130](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route25.asm#L130) · `Route25Hiker2AfterBattleText`

~~~text
The collector has
many rare kinds
of POKéMON.
~~~

### Route25Hiker3BattleText

`_Route25Hiker3BattleText` · [text/Route25.asm:136](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route25.asm#L136) · `Route25Hiker3BattleText`

~~~text
You're going to
see BILL? First,
let's fight!
~~~

### Route25Hiker3EndBattleText

`_Route25Hiker3EndBattleText` · [text/Route25.asm:142](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route25.asm#L142) · `Route25Hiker3EndBattleText`

~~~text
You're
something.
~~~

### Route25Hiker3AfterBattleText

`_Route25Hiker3AfterBattleText` · [text/Route25.asm:147](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route25.asm#L147) · `Route25Hiker3AfterBattleText`

~~~text
The trail below
is a shortcut to
CERULEAN CITY.
~~~

### Route25BillSignText

`_Route25BillSignText` · [text/Route25.asm:153](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route25.asm#L153) · `Route25BillSignText`

~~~text
SEA COTTAGE
BILL lives here!
~~~

## Exits and connections

Sources · `data/maps/objects/Route25.asm` and `data/maps/headers/Route25.asm`

West → [Route24](Route24.md)

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 45, 3 | [BillsHouse](BillsHouse.md) | 1 |

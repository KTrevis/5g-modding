# Route20

[Seafoam Islands](../seafoam-islands.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 51, 7 | Scenery | — | `TEXT_ROUTE20_SEAFOAM_ISLANDS_WEST_SIGN` | [`Route20SeafoamIslandsSignText`](Route20.md#route20seafoamislandssigntext) |
| 57, 11 | Scenery | — | `TEXT_ROUTE20_SEAFOAM_ISLANDS_EAST_SIGN` | [`Route20SeafoamIslandsSignText`](Route20.md#route20seafoamislandssigntext) |
| 87, 8 | `ROUTE20_SWIMMER1` | Stationary, facing north | `TEXT_ROUTE20_SWIMMER1` | `Route20Swimmer1Text` |
| 68, 11 | `ROUTE20_SWIMMER2` | Stationary, facing north | `TEXT_ROUTE20_SWIMMER2` | `Route20Swimmer2Text` |
| 45, 10 | `ROUTE20_SWIMMER3` | Stationary, facing south | `TEXT_ROUTE20_SWIMMER3` | `Route20Swimmer3Text` |
| 55, 14 | `ROUTE20_SWIMMER4` | Stationary, facing east | `TEXT_ROUTE20_SWIMMER4` | `Route20Swimmer4Text` |
| 38, 13 | `ROUTE20_SWIMMER5` | Stationary, facing south | `TEXT_ROUTE20_SWIMMER5` | `Route20Swimmer5Text` |
| 87, 13 | `ROUTE20_SWIMMER6` | Stationary, facing north | `TEXT_ROUTE20_SWIMMER6` | `Route20Swimmer6Text` |
| 34, 9 | `ROUTE20_COOLTRAINER_M` | Stationary, facing north | `TEXT_ROUTE20_COOLTRAINER_M` | `Route20CooltrainerMText` |
| 25, 7 | `ROUTE20_SWIMMER7` | Stationary, facing north | `TEXT_ROUTE20_SWIMMER7` | `Route20Swimmer7Text` |
| 24, 12 | `ROUTE20_SWIMMER8` | Stationary, facing south | `TEXT_ROUTE20_SWIMMER8` | `Route20Swimmer8Text` |
| 15, 8 | `ROUTE20_SWIMMER9` | Stationary, facing north | `TEXT_ROUTE20_SWIMMER9` | `Route20Swimmer9Text` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `ROUTE20_SWIMMER1` | `OPP_SWIMMER` 9 | Shellder 31, Cloyster 31 |
| `ROUTE20_SWIMMER2` | `OPP_BEAUTY` 15 | Seadra 30, Horsea 30, Seadra 30 |
| `ROUTE20_SWIMMER3` | `OPP_BEAUTY` 6 | Seaking 35 |
| `ROUTE20_SWIMMER4` | `OPP_JR_TRAINER_F` 24 | Tentacool 30, Horsea 30, Seel 30 |
| `ROUTE20_SWIMMER5` | `OPP_SWIMMER` 10 | Staryu 35 |
| `ROUTE20_SWIMMER6` | `OPP_SWIMMER` 11 | Horsea 28, Horsea 28, Seadra 28, Horsea 28 |
| `ROUTE20_COOLTRAINER_M` | `OPP_BIRD_KEEPER` 11 | Fearow 30, Fearow 30, Pidgeotto 30 |
| `ROUTE20_SWIMMER7` | `OPP_BEAUTY` 7 | Shellder 30, Shellder 30, Cloyster 30 |
| `ROUTE20_SWIMMER8` | `OPP_JR_TRAINER_F` 16 | Goldeen 31, Seaking 31 |
| `ROUTE20_SWIMMER9` | `OPP_BEAUTY` 8 | Poliwag 31, Seaking 31 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `ROUTE20_SWIMMER1` | 4 | `EVENT_BEAT_ROUTE_20_TRAINER_0` | [`Route20Swimmer1BattleText`](Route20.md#route20swimmer1battletext) | [`Route20Swimmer1EndBattleText`](Route20.md#route20swimmer1endbattletext) | [`Route20Swimmer1AfterBattleText`](Route20.md#route20swimmer1afterbattletext) |
| `ROUTE20_SWIMMER2` | 4 | `EVENT_BEAT_ROUTE_20_TRAINER_1` | [`Route20Swimmer2BattleText`](Route20.md#route20swimmer2battletext) | [`Route20Swimmer2EndBattleText`](Route20.md#route20swimmer2endbattletext) | [`Route20Swimmer2AfterBattleText`](Route20.md#route20swimmer2afterbattletext) |
| `ROUTE20_SWIMMER3` | 2 | `EVENT_BEAT_ROUTE_20_TRAINER_2` | [`Route20Swimmer3BattleText`](Route20.md#route20swimmer3battletext) | [`Route20Swimmer3EndBattleText`](Route20.md#route20swimmer3endbattletext) | [`Route20Swimmer3AfterBattleText`](Route20.md#route20swimmer3afterbattletext) |
| `ROUTE20_SWIMMER4` | 4 | `EVENT_BEAT_ROUTE_20_TRAINER_3` | [`Route20Swimmer4BattleText`](Route20.md#route20swimmer4battletext) | [`Route20Swimmer4EndBattleText`](Route20.md#route20swimmer4endbattletext) | [`Route20Swimmer4AfterBattleText`](Route20.md#route20swimmer4afterbattletext) |
| `ROUTE20_SWIMMER5` | 3 | `EVENT_BEAT_ROUTE_20_TRAINER_4` | [`Route20Swimmer5BattleText`](Route20.md#route20swimmer5battletext) | [`Route20Swimmer5EndBattleText`](Route20.md#route20swimmer5endbattletext) | [`Route20Swimmer5AfterBattleText`](Route20.md#route20swimmer5afterbattletext) |
| `ROUTE20_SWIMMER6` | 4 | `EVENT_BEAT_ROUTE_20_TRAINER_5` | [`Route20Swimmer6BattleText`](Route20.md#route20swimmer6battletext) | [`Route20Swimmer6EndBattleText`](Route20.md#route20swimmer6endbattletext) | [`Route20Swimmer6AfterBattleText`](Route20.md#route20swimmer6afterbattletext) |
| `ROUTE20_COOLTRAINER_M` | 2 | `EVENT_BEAT_ROUTE_20_TRAINER_6` | [`Route20CooltrainerMBattleText`](Route20.md#route20cooltrainermbattletext) | [`Route20CooltrainerMEndBattleText`](Route20.md#route20cooltrainermendbattletext) | [`Route20CooltrainerMAfterBattleText`](Route20.md#route20cooltrainermafterbattletext) |
| `ROUTE20_SWIMMER7` | 4 | `EVENT_BEAT_ROUTE_20_TRAINER_7` | [`Route20Swimmer7BattleText`](Route20.md#route20swimmer7battletext) | [`Route20Swimmer7EndBattleText`](Route20.md#route20swimmer7endbattletext) | [`Route20Swimmer7AfterBattleText`](Route20.md#route20swimmer7afterbattletext) |
| `ROUTE20_SWIMMER8` | 3 | `EVENT_BEAT_ROUTE_20_TRAINER_8` | [`Route20Swimmer8BattleText`](Route20.md#route20swimmer8battletext) | [`Route20Swimmer8EndBattleText`](Route20.md#route20swimmer8endbattletext) | [`Route20Swimmer8AfterBattleText`](Route20.md#route20swimmer8afterbattletext) |
| `ROUTE20_SWIMMER9` | 4 | `EVENT_BEAT_ROUTE_20_TRAINER_9` | [`Route20Swimmer9BattleText`](Route20.md#route20swimmer9battletext) | [`Route20Swimmer9EndBattleText`](Route20.md#route20swimmer9endbattletext) | [`Route20Swimmer9AfterBattleText`](Route20.md#route20swimmer9afterbattletext) |

## Conditions and sequence

### `scripts/Route20.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `Route20_Script` | 2–10 | Test and erase `EVENT_IN_SEAFOAM_ISLANDS` → active at the start: call `Route20BoulderScript` |
| `Route20BoulderScript` | 13–19 | Check `EVENT_SEAFOAM3_BOULDER1_DOWN_HOLE` and `EVENT_SEAFOAM3_BOULDER2_DOWN_HOLE` → both: `.next_boulder_check` · Presence of `TOGGLE_SEAFOAM_ISLANDS_1F_BOULDER_1` · To `Route20ShowObjectScript` · Presence of `TOGGLE_SEAFOAM_ISLANDS_1F_BOULDER_2` · To `Route20ShowObjectScript` |
| `Route20BoulderScript.hide_toggleable_objects` | 21–27 | Compare `hli` to `$ff` → equal: `.next_boulder_check` · To `Route20HideObjectScript` · To `.hide_toggleable_objects` |
| `Route20BoulderScript.next_boulder_check` | 39–49 | Check `EVENT_SEAFOAM4_BOULDER1_DOWN_HOLE` and `EVENT_SEAFOAM4_BOULDER2_DOWN_HOLE` → both: back · Presence of `TOGGLE_SEAFOAM_ISLANDS_B3F_BOULDER_1` · To `Route20ShowObjectScript` · Presence of `TOGGLE_SEAFOAM_ISLANDS_B3F_BOULDER_2` · To `Route20ShowObjectScript` · Presence of `TOGGLE_SEAFOAM_ISLANDS_B4F_BOULDER_1` |
| `Route20BoulderScript.next_boulder_check` | 39–49 | To `Route20HideObjectScript` · Presence of `TOGGLE_SEAFOAM_ISLANDS_B4F_BOULDER_2` · To `Route20HideObjectScript` |
| `Route20TrainerHeader0` | 83 | `EVENT_BEAT_ROUTE_20_TRAINER_0` · range 4 · opening, defeat, after battle → [`_Route20Swimmer1BattleText`](Route20.md#route20swimmer1battletext) / [`_Route20Swimmer1EndBattleText`](Route20.md#route20swimmer1endbattletext) / [`_Route20Swimmer1AfterBattleText`](Route20.md#route20swimmer1afterbattletext) |
| `Route20TrainerHeader1` | 85 | `EVENT_BEAT_ROUTE_20_TRAINER_1` · range 4 · opening, defeat, after battle → [`_Route20Swimmer2BattleText`](Route20.md#route20swimmer2battletext) / [`_Route20Swimmer2EndBattleText`](Route20.md#route20swimmer2endbattletext) / [`_Route20Swimmer2AfterBattleText`](Route20.md#route20swimmer2afterbattletext) |
| `Route20TrainerHeader2` | 87 | `EVENT_BEAT_ROUTE_20_TRAINER_2` · range 2 · opening, defeat, after battle → [`_Route20Swimmer3BattleText`](Route20.md#route20swimmer3battletext) / [`_Route20Swimmer3EndBattleText`](Route20.md#route20swimmer3endbattletext) / [`_Route20Swimmer3AfterBattleText`](Route20.md#route20swimmer3afterbattletext) |
| `Route20TrainerHeader3` | 89 | `EVENT_BEAT_ROUTE_20_TRAINER_3` · range 4 · opening, defeat, after battle → [`_Route20Swimmer4BattleText`](Route20.md#route20swimmer4battletext) / [`_Route20Swimmer4EndBattleText`](Route20.md#route20swimmer4endbattletext) / [`_Route20Swimmer4AfterBattleText`](Route20.md#route20swimmer4afterbattletext) |
| `Route20TrainerHeader4` | 91 | `EVENT_BEAT_ROUTE_20_TRAINER_4` · range 3 · opening, defeat, after battle → [`_Route20Swimmer5BattleText`](Route20.md#route20swimmer5battletext) / [`_Route20Swimmer5EndBattleText`](Route20.md#route20swimmer5endbattletext) / [`_Route20Swimmer5AfterBattleText`](Route20.md#route20swimmer5afterbattletext) |
| `Route20TrainerHeader5` | 93 | `EVENT_BEAT_ROUTE_20_TRAINER_5` · range 4 · opening, defeat, after battle → [`_Route20Swimmer6BattleText`](Route20.md#route20swimmer6battletext) / [`_Route20Swimmer6EndBattleText`](Route20.md#route20swimmer6endbattletext) / [`_Route20Swimmer6AfterBattleText`](Route20.md#route20swimmer6afterbattletext) |
| `Route20TrainerHeader6` | 95 | `EVENT_BEAT_ROUTE_20_TRAINER_6` · range 2 · opening, defeat, after battle → [`_Route20CooltrainerMBattleText`](Route20.md#route20cooltrainermbattletext) / [`_Route20CooltrainerMEndBattleText`](Route20.md#route20cooltrainermendbattletext) / [`_Route20CooltrainerMAfterBattleText`](Route20.md#route20cooltrainermafterbattletext) |
| `Route20TrainerHeader7` | 97 | `EVENT_BEAT_ROUTE_20_TRAINER_7` · range 4 · opening, defeat, after battle → [`_Route20Swimmer7BattleText`](Route20.md#route20swimmer7battletext) / [`_Route20Swimmer7EndBattleText`](Route20.md#route20swimmer7endbattletext) / [`_Route20Swimmer7AfterBattleText`](Route20.md#route20swimmer7afterbattletext) |
| `Route20TrainerHeader8` | 99 | `EVENT_BEAT_ROUTE_20_TRAINER_8` · range 3 · opening, defeat, after battle → [`_Route20Swimmer8BattleText`](Route20.md#route20swimmer8battletext) / [`_Route20Swimmer8EndBattleText`](Route20.md#route20swimmer8endbattletext) / [`_Route20Swimmer8AfterBattleText`](Route20.md#route20swimmer8afterbattletext) |
| `Route20TrainerHeader9` | 101–102 | `EVENT_BEAT_ROUTE_20_TRAINER_9` · range 4 · opening, defeat, after battle → [`_Route20Swimmer9BattleText`](Route20.md#route20swimmer9battletext) / [`_Route20Swimmer9EndBattleText`](Route20.md#route20swimmer9endbattletext) / [`_Route20Swimmer9AfterBattleText`](Route20.md#route20swimmer9afterbattletext) |

## English dialogue

### Route20Swimmer1BattleText

`_Route20Swimmer1BattleText` · [text/Route20.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route20.asm#L1) · `Route20Swimmer1BattleText`

~~~text
The water is
shallow here.
~~~

### Route20Swimmer1EndBattleText

`_Route20Swimmer1EndBattleText` · [text/Route20.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route20.asm#L6) · `Route20Swimmer1EndBattleText`

~~~text
Splash!
~~~

### Route20Swimmer1AfterBattleText

`_Route20Swimmer1AfterBattleText` · [text/Route20.asm:10](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route20.asm#L10) · `Route20Swimmer1AfterBattleText`

~~~text
I wish I could
ride my POKéMON.
~~~

### Route20Swimmer2BattleText

`_Route20Swimmer2BattleText` · [text/Route20.asm:15](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route20.asm#L15) · `Route20Swimmer2BattleText`

~~~text
SEAFOAM is a
quiet getaway!
~~~

### Route20Swimmer2EndBattleText

`_Route20Swimmer2EndBattleText` · [text/Route20.asm:20](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route20.asm#L20) · `Route20Swimmer2EndBattleText`

~~~text
Quit it!
~~~

### Route20Swimmer2AfterBattleText

`_Route20Swimmer2AfterBattleText` · [text/Route20.asm:24](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route20.asm#L24) · `Route20Swimmer2AfterBattleText`

~~~text
There's a huge
cavern underneath
this island.
~~~

### Route20Swimmer3BattleText

`_Route20Swimmer3BattleText` · [text/Route20.asm:30](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route20.asm#L30) · `Route20Swimmer3BattleText`

~~~text
I love floating
with the fishes!
~~~

### Route20Swimmer3EndBattleText

`_Route20Swimmer3EndBattleText` · [text/Route20.asm:35](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route20.asm#L35) · `Route20Swimmer3EndBattleText`

~~~text
Yowch!
~~~

### Route20Swimmer3AfterBattleText

`_Route20Swimmer3AfterBattleText` · [text/Route20.asm:39](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route20.asm#L39) · `Route20Swimmer3AfterBattleText`

~~~text
Want to float
with me?
~~~

### Route20Swimmer4BattleText

`_Route20Swimmer4BattleText` · [text/Route20.asm:44](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route20.asm#L44) · `Route20Swimmer4BattleText`

~~~text
Are you on
vacation too?
~~~

### Route20Swimmer4EndBattleText

`_Route20Swimmer4EndBattleText` · [text/Route20.asm:49](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route20.asm#L49) · `Route20Swimmer4EndBattleText`

~~~text
No
mercy at all!
~~~

### Route20Swimmer4AfterBattleText

`_Route20Swimmer4AfterBattleText` · [text/Route20.asm:54](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route20.asm#L54) · `Route20Swimmer4AfterBattleText`

~~~text
SEAFOAM used to
be one island!
~~~

### Route20Swimmer5BattleText

`_Route20Swimmer5BattleText` · [text/Route20.asm:59](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route20.asm#L59) · `Route20Swimmer5BattleText`

~~~text
Check out my buff
physique!
~~~

### Route20Swimmer5EndBattleText

`_Route20Swimmer5EndBattleText` · [text/Route20.asm:64](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route20.asm#L64) · `Route20Swimmer5EndBattleText`

~~~text
Wimpy!
~~~

### Route20Swimmer5AfterBattleText

`_Route20Swimmer5AfterBattleText` · [text/Route20.asm:68](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route20.asm#L68) · `Route20Swimmer5AfterBattleText`

~~~text
I should've been
buffing up my
POKéMON, not me!
~~~

### Route20Swimmer6BattleText

`_Route20Swimmer6BattleText` · [text/Route20.asm:74](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route20.asm#L74) · `Route20Swimmer6BattleText`

~~~text
Why are you
riding a POKéMON?
Can't you swim?
~~~

### Route20Swimmer6EndBattleText

`_Route20Swimmer6EndBattleText` · [text/Route20.asm:80](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route20.asm#L80) · `Route20Swimmer6EndBattleText`

~~~text
Ouch!
Torpedoed!
~~~

### Route20Swimmer6AfterBattleText

`_Route20Swimmer6AfterBattleText` · [text/Route20.asm:85](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route20.asm#L85) · `Route20Swimmer6AfterBattleText`

~~~text
Riding a POKéMON
sure looks fun!
~~~

### Route20CooltrainerMBattleText

`_Route20CooltrainerMBattleText` · [text/Route20.asm:90](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route20.asm#L90) · `Route20CooltrainerMBattleText`

~~~text
I rode my bird
POKéMON here!
~~~

### Route20CooltrainerMEndBattleText

`_Route20CooltrainerMEndBattleText` · [text/Route20.asm:95](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route20.asm#L95) · `Route20CooltrainerMEndBattleText`

~~~text
Oh
no!
~~~

### Route20CooltrainerMAfterBattleText

`_Route20CooltrainerMAfterBattleText` · [text/Route20.asm:100](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route20.asm#L100) · `Route20CooltrainerMAfterBattleText`

~~~text
My birds can't
FLY me back!
~~~

### Route20Swimmer7BattleText

`_Route20Swimmer7BattleText` · [text/Route20.asm:105](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route20.asm#L105) · `Route20Swimmer7BattleText`

~~~text
My boy friend gave
me big pearls!
~~~

### Route20Swimmer7EndBattleText

`_Route20Swimmer7EndBattleText` · [text/Route20.asm:110](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route20.asm#L110) · `Route20Swimmer7EndBattleText`

~~~text
Don't
touch my pearls!
~~~

### Route20Swimmer7AfterBattleText

`_Route20Swimmer7AfterBattleText` · [text/Route20.asm:115](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route20.asm#L115) · `Route20Swimmer7AfterBattleText`

~~~text
Will my pearls
grow bigger
inside CLOYSTER?
~~~

### Route20Swimmer8BattleText

`_Route20Swimmer8BattleText` · [text/Route20.asm:121](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route20.asm#L121) · `Route20Swimmer8BattleText`

~~~text
I swam here from
CINNABAR ISLAND!
~~~

### Route20Swimmer8EndBattleText

`_Route20Swimmer8EndBattleText` · [text/Route20.asm:126](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route20.asm#L126) · `Route20Swimmer8EndBattleText`

~~~text
I'm
so disappointed!
~~~

### Route20Swimmer8AfterBattleText

`_Route20Swimmer8AfterBattleText` · [text/Route20.asm:131](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route20.asm#L131) · `Route20Swimmer8AfterBattleText`

~~~text
POKéMON have
taken over an
abandoned mansion
on CINNABAR!
~~~

### Route20Swimmer9BattleText

`_Route20Swimmer9BattleText` · [text/Route20.asm:138](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route20.asm#L138) · `Route20Swimmer9BattleText`

~~~text
CINNABAR, in the
west, has a LAB
for POKéMON.
~~~

### Route20Swimmer9EndBattleText

`_Route20Swimmer9EndBattleText` · [text/Route20.asm:144](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route20.asm#L144) · `Route20Swimmer9EndBattleText`

~~~text
Wait!
~~~

### Route20Swimmer9AfterBattleText

`_Route20Swimmer9AfterBattleText` · [text/Route20.asm:148](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route20.asm#L148) · `Route20Swimmer9AfterBattleText`

~~~text
CINNABAR is a
volcanic island!
~~~

### Route20SeafoamIslandsSignText

`_Route20SeafoamIslandsSignText` · [text/Route20.asm:153](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route20.asm#L153) · `Route20SeafoamIslandsSignText`

~~~text
SEAFOAM ISLANDS
~~~

## Exits and connections

Sources · `data/maps/objects/Route20.asm` and `data/maps/headers/Route20.asm`

West → [CinnabarIsland](CinnabarIsland.md) · East → [Route19](Route19.md)

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 48, 5 | [SeafoamIslands1F](SeafoamIslands1F.md) | 1 |
| 2 | 58, 9 | [SeafoamIslands1F](SeafoamIslands1F.md) | 3 |

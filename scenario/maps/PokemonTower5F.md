# PokemonTower5F

[Lavender Town](../lavender.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 12, 8 | `POKEMONTOWER5F_CHANNELER1` | Stationary, any direction | `TEXT_POKEMONTOWER5F_CHANNELER1` | [`PokemonTower5FChanneler1Text`](PokemonTower5F.md#pokemontower5fchanneler1text) |
| 17, 7 | `POKEMONTOWER5F_CHANNELER2` | Stationary, facing west | `TEXT_POKEMONTOWER5F_CHANNELER2` | `PokemonTower5FChanneler2Text` |
| 14, 3 | `POKEMONTOWER5F_CHANNELER3` | Stationary, facing west | `TEXT_POKEMONTOWER5F_CHANNELER3` | `PokemonTower5FChanneler3Text` |
| 6, 10 | `POKEMONTOWER5F_CHANNELER4` | Stationary, facing east | `TEXT_POKEMONTOWER5F_CHANNELER4` | `PokemonTower5FChanneler4Text` |
| 9, 16 | `POKEMONTOWER5F_CHANNELER5` | Stationary, facing east | `TEXT_POKEMONTOWER5F_CHANNELER5` | `PokemonTower5FChanneler5Text` |
| 6, 14 | `POKEMONTOWER5F_NUGGET` · initially visible (`TOGGLE_POKEMON_TOWER_5F_ITEM`) · item `NUGGET` | Stationary, any direction | `TEXT_POKEMONTOWER5F_NUGGET` | `PickUpItemText` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `POKEMONTOWER5F_CHANNELER2` | `OPP_CHANNELER` 14 | Haunter 23 |
| `POKEMONTOWER5F_CHANNELER3` | `OPP_CHANNELER` 16 | Gastly 22 |
| `POKEMONTOWER5F_CHANNELER4` | `OPP_CHANNELER` 17 | Gastly 24 |
| `POKEMONTOWER5F_CHANNELER5` | `OPP_CHANNELER` 18 | Haunter 22 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `POKEMONTOWER5F_CHANNELER2` | 2 | `EVENT_BEAT_POKEMONTOWER_5_TRAINER_0` | [`PokemonTower5FChanneler2BattleText`](PokemonTower5F.md#pokemontower5fchanneler2battletext) | [`PokemonTower5FChanneler2EndBattleText`](PokemonTower5F.md#pokemontower5fchanneler2endbattletext) | [`PokemonTower5FChanneler2AfterBattleText`](PokemonTower5F.md#pokemontower5fchanneler2afterbattletext) |
| `POKEMONTOWER5F_CHANNELER3` | 3 | `EVENT_BEAT_POKEMONTOWER_5_TRAINER_1` | [`PokemonTower5FChanneler3BattleText`](PokemonTower5F.md#pokemontower5fchanneler3battletext) | [`PokemonTower5FChanneler3EndBattleText`](PokemonTower5F.md#pokemontower5fchanneler3endbattletext) | [`PokemonTower5FChanneler3AfterBattleText`](PokemonTower5F.md#pokemontower5fchanneler3afterbattletext) |
| `POKEMONTOWER5F_CHANNELER4` | 2 | `EVENT_BEAT_POKEMONTOWER_5_TRAINER_2` | [`PokemonTower5FChanneler4BattleText`](PokemonTower5F.md#pokemontower5fchanneler4battletext) | [`PokemonTower5FChanneler4EndBattleText`](PokemonTower5F.md#pokemontower5fchanneler4endbattletext) | [`PokemonTower5FChanneler4AfterBattleText`](PokemonTower5F.md#pokemontower5fchanneler4afterbattletext) |
| `POKEMONTOWER5F_CHANNELER5` | 2 | `EVENT_BEAT_POKEMONTOWER_5_TRAINER_3` | [`PokemonTower5FChanneler5BattleText`](PokemonTower5F.md#pokemontower5fchanneler5battletext) | [`PokemonTower5FChanneler5EndBattleText`](PokemonTower5F.md#pokemontower5fchanneler5endbattletext) | [`PokemonTower5FChanneler5AfterBattleText`](PokemonTower5F.md#pokemontower5fchanneler5afterbattletext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 4, 12 | `HiddenItems` | `ELIXER` |

## Conditions and sequence

### `scripts/PokemonTower5F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `PokemonTower5FDefaultScript` | 17–23 | See `PokemonTower5FPurifiedZoneCoords` · Test Position → on the area: `.in_purified_zone` · Clear `BIT_NO_BATTLES` · Clear `EVENT_IN_PURIFIED_ZONE` |
| `PokemonTower5FDefaultScript.in_purified_zone` | 25–43 | Check, then set `EVENT_IN_PURIFIED_ZONE` → active at the start: return · Set `BIT_NO_BATTLES` · Care Team · Text [`_PokemonTower5FPurifiedZoneText`](PokemonTower5F.md#pokemontower5fpurifiedzonetext) |
| `PokemonTower5FPurifiedZoneCoords` | 46–50 | Boxes (10, 8), (11, 8), (10, 9), (11, 9) |
| `PokemonTower5TrainerHeader0` | 65 | `EVENT_BEAT_POKEMONTOWER_5_TRAINER_0` · range 2 · opening, defeat, after battle → [`_PokemonTower5FChanneler2BattleText`](PokemonTower5F.md#pokemontower5fchanneler2battletext) / [`_PokemonTower5FChanneler2EndBattleText`](PokemonTower5F.md#pokemontower5fchanneler2endbattletext) / [`_PokemonTower5FChanneler2AfterBattleText`](PokemonTower5F.md#pokemontower5fchanneler2afterbattletext) |
| `PokemonTower5TrainerHeader1` | 67 | `EVENT_BEAT_POKEMONTOWER_5_TRAINER_1` · range 3 · opening, defeat, after battle → [`_PokemonTower5FChanneler3BattleText`](PokemonTower5F.md#pokemontower5fchanneler3battletext) / [`_PokemonTower5FChanneler3EndBattleText`](PokemonTower5F.md#pokemontower5fchanneler3endbattletext) / [`_PokemonTower5FChanneler3AfterBattleText`](PokemonTower5F.md#pokemontower5fchanneler3afterbattletext) |
| `PokemonTower5TrainerHeader2` | 69 | `EVENT_BEAT_POKEMONTOWER_5_TRAINER_2` · range 2 · opening, defeat, after battle → [`_PokemonTower5FChanneler4BattleText`](PokemonTower5F.md#pokemontower5fchanneler4battletext) / [`_PokemonTower5FChanneler4EndBattleText`](PokemonTower5F.md#pokemontower5fchanneler4endbattletext) / [`_PokemonTower5FChanneler4AfterBattleText`](PokemonTower5F.md#pokemontower5fchanneler4afterbattletext) |
| `PokemonTower5TrainerHeader3` | 71–72 | `EVENT_BEAT_POKEMONTOWER_5_TRAINER_3` · range 2 · opening, defeat, after battle → [`_PokemonTower5FChanneler5BattleText`](PokemonTower5F.md#pokemontower5fchanneler5battletext) / [`_PokemonTower5FChanneler5EndBattleText`](PokemonTower5F.md#pokemontower5fchanneler5endbattletext) / [`_PokemonTower5FChanneler5AfterBattleText`](PokemonTower5F.md#pokemontower5fchanneler5afterbattletext) |

## English dialogue

### PokemonTower5FChanneler1Text

`_PokemonTower5FChanneler1Text` · [text/PokemonTower5F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower5F.asm#L1) · `PokemonTower5FChanneler1Text`

~~~text
Come, child! I
sealed this space
with white magic!

You can rest here!
~~~

### PokemonTower5FChanneler2BattleText

`_PokemonTower5FChanneler2BattleText` · [text/PokemonTower5F.asm:9](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower5F.asm#L9) · `PokemonTower5FChanneler2BattleText`

~~~text
Give...me...
your...soul...
~~~

### PokemonTower5FChanneler2EndBattleText

`_PokemonTower5FChanneler2EndBattleText` · [text/PokemonTower5F.asm:14](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower5F.asm#L14) · `PokemonTower5FChanneler2EndBattleText`

~~~text
Gasp!
~~~

### PokemonTower5FChanneler2AfterBattleText

`_PokemonTower5FChanneler2AfterBattleText` · [text/PokemonTower5F.asm:18](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower5F.asm#L18) · `PokemonTower5FChanneler2AfterBattleText`

~~~text
I was under
possession!
~~~

### PokemonTower5FChanneler3BattleText

`_PokemonTower5FChanneler3BattleText` · [text/PokemonTower5F.asm:23](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower5F.asm#L23) · `PokemonTower5FChanneler3BattleText`

~~~text
You...shall...
join...us...
~~~

### PokemonTower5FChanneler3EndBattleText

`_PokemonTower5FChanneler3EndBattleText` · [text/PokemonTower5F.asm:28](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower5F.asm#L28) · `PokemonTower5FChanneler3EndBattleText`

~~~text
What
a nightmare!
~~~

### PokemonTower5FChanneler3AfterBattleText

`_PokemonTower5FChanneler3AfterBattleText` · [text/PokemonTower5F.asm:33](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower5F.asm#L33) · `PokemonTower5FChanneler3AfterBattleText`

~~~text
I was possessed!
~~~

### PokemonTower5FChanneler4BattleText

`_PokemonTower5FChanneler4BattleText` · [text/PokemonTower5F.asm:37](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower5F.asm#L37) · `PokemonTower5FChanneler4BattleText`

~~~text
Zombies!
~~~

### PokemonTower5FChanneler4EndBattleText

`_PokemonTower5FChanneler4EndBattleText` · [text/PokemonTower5F.asm:41](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower5F.asm#L41) · `PokemonTower5FChanneler4EndBattleText`

~~~text
Ha?
~~~

### PokemonTower5FChanneler4AfterBattleText

`_PokemonTower5FChanneler4AfterBattleText` · [text/PokemonTower5F.asm:45](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower5F.asm#L45) · `PokemonTower5FChanneler4AfterBattleText`

~~~text
I regained my
senses!
~~~

### PokemonTower5FChanneler5BattleText

`_PokemonTower5FChanneler5BattleText` · [text/PokemonTower5F.asm:50](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower5F.asm#L50) · `PokemonTower5FChanneler5BattleText`

~~~text
Urgah...
Urff....
~~~

### PokemonTower5FChanneler5EndBattleText

`_PokemonTower5FChanneler5EndBattleText` · [text/PokemonTower5F.asm:55](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower5F.asm#L55) · `PokemonTower5FChanneler5EndBattleText`

~~~text
Whoo!
~~~

### PokemonTower5FChanneler5AfterBattleText

`_PokemonTower5FChanneler5AfterBattleText` · [text/PokemonTower5F.asm:59](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower5F.asm#L59) · `PokemonTower5FChanneler5AfterBattleText`

~~~text
I fell to evil
spirits despite
my training!
~~~

### PokemonTower5FPurifiedZoneText

`_PokemonTower5FPurifiedZoneText` · [text/PokemonTower5F.asm:65](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower5F.asm#L65) · `PokemonTower5FPurifiedZoneText`

~~~text
Entered purified,
protected zone!

<PLAYER>'s POKéMON
are fully healed!
~~~

## Exits and connections

Sources · `data/maps/objects/PokemonTower5F.asm` and `data/maps/headers/PokemonTower5F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 3, 9 | [PokemonTower4F](PokemonTower4F.md) | 1 |
| 2 | 18, 9 | [PokemonTower6F](PokemonTower6F.md) | 1 |

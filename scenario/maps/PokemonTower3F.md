# PokemonTower3F

[Lavender Town](../lavender.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 12, 3 | `POKEMONTOWER3F_CHANNELER1` | Stationary, facing west | `TEXT_POKEMONTOWER3F_CHANNELER1` | `PokemonTower3FChanneler1Text` |
| 9, 8 | `POKEMONTOWER3F_CHANNELER2` | Stationary, facing south | `TEXT_POKEMONTOWER3F_CHANNELER2` | `PokemonTower3FChanneler2Text` |
| 10, 13 | `POKEMONTOWER3F_CHANNELER3` | Stationary, facing south | `TEXT_POKEMONTOWER3F_CHANNELER3` | `PokemonTower3FChanneler3Text` |
| 12, 1 | `POKEMONTOWER3F_ESCAPE_ROPE` · initially visible (`TOGGLE_POKEMON_TOWER_3F_ITEM`) · item `ESCAPE_ROPE` | Stationary, any direction | `TEXT_POKEMONTOWER3F_ESCAPE_ROPE` | `PickUpItemText` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `POKEMONTOWER3F_CHANNELER1` | `OPP_CHANNELER` 5 | Gastly 23 |
| `POKEMONTOWER3F_CHANNELER2` | `OPP_CHANNELER` 6 | Gastly 24 |
| `POKEMONTOWER3F_CHANNELER3` | `OPP_CHANNELER` 8 | Gastly 22 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `POKEMONTOWER3F_CHANNELER1` | 2 | `EVENT_BEAT_POKEMONTOWER_3_TRAINER_0` | [`PokemonTower3FChanneler1BattleText`](PokemonTower3F.md#pokemontower3fchanneler1battletext) | [`PokemonTower3FChanneler1EndBattleText`](PokemonTower3F.md#pokemontower3fchanneler1endbattletext) | [`PokemonTower3FChanneler1AfterBattleText`](PokemonTower3F.md#pokemontower3fchanneler1afterbattletext) |
| `POKEMONTOWER3F_CHANNELER2` | 3 | `EVENT_BEAT_POKEMONTOWER_3_TRAINER_1` | [`PokemonTower3FChanneler2BattleText`](PokemonTower3F.md#pokemontower3fchanneler2battletext) | [`PokemonTower3FChanneler2EndBattleText`](PokemonTower3F.md#pokemontower3fchanneler2endbattletext) | [`PokemonTower3FChanneler2AfterBattleText`](PokemonTower3F.md#pokemontower3fchanneler2afterbattletext) |
| `POKEMONTOWER3F_CHANNELER3` | 2 | `EVENT_BEAT_POKEMONTOWER_3_TRAINER_2` | [`PokemonTower3FChanneler3BattleText`](PokemonTower3F.md#pokemontower3fchanneler3battletext) | [`PokemonTower3FChanneler3EndBattleText`](PokemonTower3F.md#pokemontower3fchanneler3endbattletext) | [`PokemonTower3FChanneler3AfterBattleText`](PokemonTower3F.md#pokemontower3fchanneler3afterbattletext) |

## Conditions and sequence

### `scripts/PokemonTower3F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `PokemonTower3TrainerHeader0` | 26 | `EVENT_BEAT_POKEMONTOWER_3_TRAINER_0` · range 2 · opening, defeat, after battle → [`_PokemonTower3FChanneler1BattleText`](PokemonTower3F.md#pokemontower3fchanneler1battletext) / [`_PokemonTower3FChanneler1EndBattleText`](PokemonTower3F.md#pokemontower3fchanneler1endbattletext) / [`_PokemonTower3FChanneler1AfterBattleText`](PokemonTower3F.md#pokemontower3fchanneler1afterbattletext) |
| `PokemonTower3TrainerHeader1` | 28 | `EVENT_BEAT_POKEMONTOWER_3_TRAINER_1` · range 3 · opening, defeat, after battle → [`_PokemonTower3FChanneler2BattleText`](PokemonTower3F.md#pokemontower3fchanneler2battletext) / [`_PokemonTower3FChanneler2EndBattleText`](PokemonTower3F.md#pokemontower3fchanneler2endbattletext) / [`_PokemonTower3FChanneler2AfterBattleText`](PokemonTower3F.md#pokemontower3fchanneler2afterbattletext) |
| `PokemonTower3TrainerHeader2` | 30–31 | `EVENT_BEAT_POKEMONTOWER_3_TRAINER_2` · range 2 · opening, defeat, after battle → [`_PokemonTower3FChanneler3BattleText`](PokemonTower3F.md#pokemontower3fchanneler3battletext) / [`_PokemonTower3FChanneler3EndBattleText`](PokemonTower3F.md#pokemontower3fchanneler3endbattletext) / [`_PokemonTower3FChanneler3AfterBattleText`](PokemonTower3F.md#pokemontower3fchanneler3afterbattletext) |

## English dialogue

### PokemonTower3FChanneler1BattleText

`_PokemonTower3FChanneler1BattleText` · [text/PokemonTower3F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower3F.asm#L1) · `PokemonTower3FChanneler1BattleText`

~~~text
Urrg...Awaa...
Huhu...graa..
~~~

### PokemonTower3FChanneler1EndBattleText

`_PokemonTower3FChanneler1EndBattleText` · [text/PokemonTower3F.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower3F.asm#L6) · `PokemonTower3FChanneler1EndBattleText`

~~~text
Hwa!
I'm saved!
~~~

### PokemonTower3FChanneler1AfterBattleText

`_PokemonTower3FChanneler1AfterBattleText` · [text/PokemonTower3F.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower3F.asm#L11) · `PokemonTower3FChanneler1AfterBattleText`

~~~text
The GHOSTs can be
identified by the
SILPH SCOPE.
~~~

### PokemonTower3FChanneler2BattleText

`_PokemonTower3FChanneler2BattleText` · [text/PokemonTower3F.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower3F.asm#L17) · `PokemonTower3FChanneler2BattleText`

~~~text
Kekeke....
Kwaaah!
~~~

### PokemonTower3FChanneler2EndBattleText

`_PokemonTower3FChanneler2EndBattleText` · [text/PokemonTower3F.asm:22](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower3F.asm#L22) · `PokemonTower3FChanneler2EndBattleText`

~~~text
Hmm?
What am I doing?
~~~

### PokemonTower3FChanneler2AfterBattleText

`_PokemonTower3FChanneler2AfterBattleText` · [text/PokemonTower3F.asm:27](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower3F.asm#L27) · `PokemonTower3FChanneler2AfterBattleText`

~~~text
Sorry! I was
possessed!
~~~

### PokemonTower3FChanneler3BattleText

`_PokemonTower3FChanneler3BattleText` · [text/PokemonTower3F.asm:32](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower3F.asm#L32) · `PokemonTower3FChanneler3BattleText`

~~~text
Be gone!
Evil spirit!
~~~

### PokemonTower3FChanneler3EndBattleText

`_PokemonTower3FChanneler3EndBattleText` · [text/PokemonTower3F.asm:37](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower3F.asm#L37) · `PokemonTower3FChanneler3EndBattleText`

~~~text
Whew!
The spirit left!
~~~

### PokemonTower3FChanneler3AfterBattleText

`_PokemonTower3FChanneler3AfterBattleText` · [text/PokemonTower3F.asm:42](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower3F.asm#L42) · `PokemonTower3FChanneler3AfterBattleText`

~~~text
My friends were
possessed too!
~~~

## Exits and connections

Sources · `data/maps/objects/PokemonTower3F.asm` and `data/maps/headers/PokemonTower3F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 3, 9 | [PokemonTower2F](PokemonTower2F.md) | 1 |
| 2 | 18, 9 | [PokemonTower4F](PokemonTower4F.md) | 2 |

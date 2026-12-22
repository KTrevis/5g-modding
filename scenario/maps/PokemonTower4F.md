# PokemonTower4F

[Lavender Town](../lavender.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 5, 10 | `POKEMONTOWER4F_CHANNELER1` | Stationary, facing east | `TEXT_POKEMONTOWER4F_CHANNELER1` | `PokemonTower4FChanneler1Text` |
| 15, 7 | `POKEMONTOWER4F_CHANNELER2` | Stationary, facing south | `TEXT_POKEMONTOWER4F_CHANNELER2` | `PokemonTower4FChanneler2Text` |
| 14, 12 | `POKEMONTOWER4F_CHANNELER3` | Stationary, facing west | `TEXT_POKEMONTOWER4F_CHANNELER3` | `PokemonTower4FChanneler3Text` |
| 12, 10 | `POKEMONTOWER4F_ELIXER` · initially visible (`TOGGLE_POKEMON_TOWER_4F_ITEM_1`) · item `ELIXER` | Stationary, any direction | `TEXT_POKEMONTOWER4F_ELIXER` | `PickUpItemText` |
| 9, 10 | `POKEMONTOWER4F_AWAKENING` · initially visible (`TOGGLE_POKEMON_TOWER_4F_ITEM_2`) · item `AWAKENING` | Stationary, any direction | `TEXT_POKEMONTOWER4F_AWAKENING` | `PickUpItemText` |
| 12, 16 | `POKEMONTOWER4F_HP_UP` · initially visible (`TOGGLE_POKEMON_TOWER_4F_ITEM_3`) · item `HP_UP` | Stationary, any direction | `TEXT_POKEMONTOWER4F_HP_UP` | `PickUpItemText` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `POKEMONTOWER4F_CHANNELER1` | `OPP_CHANNELER` 9 | Gastly 24 |
| `POKEMONTOWER4F_CHANNELER2` | `OPP_CHANNELER` 10 | Gastly 23, Gastly 23 |
| `POKEMONTOWER4F_CHANNELER3` | `OPP_CHANNELER` 12 | Gastly 22 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `POKEMONTOWER4F_CHANNELER1` | 2 | `EVENT_BEAT_POKEMONTOWER_4_TRAINER_0` | [`PokemonTower4FChanneler1BattleText`](PokemonTower4F.md#pokemontower4fchanneler1battletext) | [`PokemonTower4FChanneler1EndBattleText`](PokemonTower4F.md#pokemontower4fchanneler1endbattletext) | [`PokemonTower4FChanneler1AfterBattleText`](PokemonTower4F.md#pokemontower4fchanneler1afterbattletext) |
| `POKEMONTOWER4F_CHANNELER2` | 2 | `EVENT_BEAT_POKEMONTOWER_4_TRAINER_1` | [`PokemonTower4FChanneler2BattleText`](PokemonTower4F.md#pokemontower4fchanneler2battletext) | [`PokemonTower4FChanneler2EndBattleText`](PokemonTower4F.md#pokemontower4fchanneler2endbattletext) | [`PokemonTower4FChanneler2AfterBattleText`](PokemonTower4F.md#pokemontower4fchanneler2afterbattletext) |
| `POKEMONTOWER4F_CHANNELER3` | 2 | `EVENT_BEAT_POKEMONTOWER_4_TRAINER_2` | [`PokemonTower4FChanneler3BattleText`](PokemonTower4F.md#pokemontower4fchanneler3battletext) | [`PokemonTower4FChanneler3EndBattleText`](PokemonTower4F.md#pokemontower4fchanneler3endbattletext) | [`PokemonTower4FChanneler3AfterBattleText`](PokemonTower4F.md#pokemontower4fchanneler3afterbattletext) |

## Conditions and sequence

### `scripts/PokemonTower4F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `PokemonTower4TrainerHeader0` | 28 | `EVENT_BEAT_POKEMONTOWER_4_TRAINER_0` · range 2 · opening, defeat, after battle → [`_PokemonTower4FChanneler1BattleText`](PokemonTower4F.md#pokemontower4fchanneler1battletext) / [`_PokemonTower4FChanneler1EndBattleText`](PokemonTower4F.md#pokemontower4fchanneler1endbattletext) / [`_PokemonTower4FChanneler1AfterBattleText`](PokemonTower4F.md#pokemontower4fchanneler1afterbattletext) |
| `PokemonTower4TrainerHeader1` | 30 | `EVENT_BEAT_POKEMONTOWER_4_TRAINER_1` · range 2 · opening, defeat, after battle → [`_PokemonTower4FChanneler2BattleText`](PokemonTower4F.md#pokemontower4fchanneler2battletext) / [`_PokemonTower4FChanneler2EndBattleText`](PokemonTower4F.md#pokemontower4fchanneler2endbattletext) / [`_PokemonTower4FChanneler2AfterBattleText`](PokemonTower4F.md#pokemontower4fchanneler2afterbattletext) |
| `PokemonTower4TrainerHeader2` | 32–33 | `EVENT_BEAT_POKEMONTOWER_4_TRAINER_2` · range 2 · opening, defeat, after battle → [`_PokemonTower4FChanneler3BattleText`](PokemonTower4F.md#pokemontower4fchanneler3battletext) / [`_PokemonTower4FChanneler3EndBattleText`](PokemonTower4F.md#pokemontower4fchanneler3endbattletext) / [`_PokemonTower4FChanneler3AfterBattleText`](PokemonTower4F.md#pokemontower4fchanneler3afterbattletext) |

## English dialogue

### PokemonTower4FChanneler1BattleText

`_PokemonTower4FChanneler1BattleText` · [text/PokemonTower4F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower4F.asm#L1) · `PokemonTower4FChanneler1BattleText`

~~~text
GHOST! No!
Kwaaah!
~~~

### PokemonTower4FChanneler1EndBattleText

`_PokemonTower4FChanneler1EndBattleText` · [text/PokemonTower4F.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower4F.asm#L6) · `PokemonTower4FChanneler1EndBattleText`

~~~text
Where
is the GHOST?
~~~

### PokemonTower4FChanneler1AfterBattleText

`_PokemonTower4FChanneler1AfterBattleText` · [text/PokemonTower4F.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower4F.asm#L11) · `PokemonTower4FChanneler1AfterBattleText`

~~~text
I must have been
dreaming...
~~~

### PokemonTower4FChanneler2BattleText

`_PokemonTower4FChanneler2BattleText` · [text/PokemonTower4F.asm:16](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower4F.asm#L16) · `PokemonTower4FChanneler2BattleText`

~~~text
Be cursed with
me! Kwaaah!
~~~

### PokemonTower4FChanneler2EndBattleText

`_PokemonTower4FChanneler2EndBattleText` · [text/PokemonTower4F.asm:21](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower4F.asm#L21) · `PokemonTower4FChanneler2EndBattleText`

~~~text
What!
~~~

### PokemonTower4FChanneler2AfterBattleText

`_PokemonTower4FChanneler2AfterBattleText` · [text/PokemonTower4F.asm:25](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower4F.asm#L25) · `PokemonTower4FChanneler2AfterBattleText`

~~~text
We can't crack
the identity of
the GHOSTs.
~~~

### PokemonTower4FChanneler3BattleText

`_PokemonTower4FChanneler3BattleText` · [text/PokemonTower4F.asm:31](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower4F.asm#L31) · `PokemonTower4FChanneler3BattleText`

~~~text
Huhuhu...
Beat me not!
~~~

### PokemonTower4FChanneler3EndBattleText

`_PokemonTower4FChanneler3EndBattleText` · [text/PokemonTower4F.asm:36](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower4F.asm#L36) · `PokemonTower4FChanneler3EndBattleText`

~~~text
Huh?
Who? What?
~~~

### PokemonTower4FChanneler3AfterBattleText

`_PokemonTower4FChanneler3AfterBattleText` · [text/PokemonTower4F.asm:41](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower4F.asm#L41) · `PokemonTower4FChanneler3AfterBattleText`

~~~text
May the departed
souls of POKéMON
rest in peace...
~~~

## Exits and connections

Sources · `data/maps/objects/PokemonTower4F.asm` and `data/maps/headers/PokemonTower4F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 3, 9 | [PokemonTower5F](PokemonTower5F.md) | 1 |
| 2 | 18, 9 | [PokemonTower3F](PokemonTower3F.md) | 2 |

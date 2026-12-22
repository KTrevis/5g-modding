# PokemonMansionB1F

[Cinnabar Island](../cinnabar-island.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 16, 23 | `POKEMONMANSIONB1F_BURGLAR` | Stationary, any direction | `TEXT_POKEMONMANSIONB1F_BURGLAR` | `PokemonMansionB1FBurglarText` |
| 27, 11 | `POKEMONMANSIONB1F_SCIENTIST` | Stationary, facing south | `TEXT_POKEMONMANSIONB1F_SCIENTIST` | `PokemonMansionB1FScientistText` |
| 10, 2 | `POKEMONMANSIONB1F_RARE_CANDY` · initially visible (`TOGGLE_POKEMON_MANSION_B1F_ITEM_1`) · item `RARE_CANDY` | Stationary, any direction | `TEXT_POKEMONMANSIONB1F_RARE_CANDY` | `PickUpItemText` |
| 1, 22 | `POKEMONMANSIONB1F_FULL_RESTORE` · initially visible (`TOGGLE_POKEMON_MANSION_B1F_ITEM_2`) · item `FULL_RESTORE` | Stationary, any direction | `TEXT_POKEMONMANSIONB1F_FULL_RESTORE` | `PickUpItemText` |
| 19, 25 | `POKEMONMANSIONB1F_TM_BLIZZARD` · initially visible (`TOGGLE_POKEMON_MANSION_B1F_ITEM_3`) · item `TM_BLIZZARD` | Stationary, any direction | `TEXT_POKEMONMANSIONB1F_TM_BLIZZARD` | `PickUpItemText` |
| 5, 4 | `POKEMONMANSIONB1F_TM_SOLARBEAM` · initially visible (`TOGGLE_POKEMON_MANSION_B1F_ITEM_4`) · item `TM_SOLARBEAM` | Stationary, any direction | `TEXT_POKEMONMANSIONB1F_TM_SOLARBEAM` | `PickUpItemText` |
| 16, 20 | `POKEMONMANSIONB1F_DIARY` | Stationary, any direction | `TEXT_POKEMONMANSIONB1F_DIARY` | [`PokemonMansionB1FDiaryText`](PokemonMansionB1F.md#pokemonmansionb1fdiarytext) |
| 5, 13 | `POKEMONMANSIONB1F_SECRET_KEY` · initially visible (`TOGGLE_POKEMON_MANSION_B1F_ITEM_5`) · item `SECRET_KEY` | Stationary, any direction | `TEXT_POKEMONMANSIONB1F_SECRET_KEY` | `PickUpItemText` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `POKEMONMANSIONB1F_BURGLAR` | `OPP_BURGLAR` 9 | Growlithe 34, Ponyta 34 |
| `POKEMONMANSIONB1F_SCIENTIST` | `OPP_SCIENTIST` 13 | Magnemite 34, Electrode 34 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `POKEMONMANSIONB1F_BURGLAR` | 0 | `EVENT_BEAT_MANSION_4_TRAINER_0` | [`PokemonMansionB1FBurglarBattleText`](PokemonMansionB1F.md#pokemonmansionb1fburglarbattletext) | [`PokemonMansionB1FBurglarEndBattleText`](PokemonMansionB1F.md#pokemonmansionb1fburglarendbattletext) | [`PokemonMansionB1FBurglarAfterBattleText`](PokemonMansionB1F.md#pokemonmansionb1fburglarafterbattletext) |
| `POKEMONMANSIONB1F_SCIENTIST` | 3 | `EVENT_BEAT_MANSION_4_TRAINER_1` | [`PokemonMansionB1FScientistBattleText`](PokemonMansionB1F.md#pokemonmansionb1fscientistbattletext) | [`PokemonMansionB1FScientistEndBattleText`](PokemonMansionB1F.md#pokemonmansionb1fscientistendbattletext) | [`PokemonMansionB1FScientistAfterBattleText`](PokemonMansionB1F.md#pokemonmansionb1fscientistafterbattletext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 1, 9 | `HiddenItems` | `RARE_CANDY` |
| 20, 3 | `Mansion4Script_Switches` | `SPRITE_FACING_UP` |
| 18, 25 | `Mansion4Script_Switches` | `SPRITE_FACING_UP` |

## Conditions and sequence

### `scripts/PokemonMansionB1F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `MansionB1FCheckReplaceSwitchDoorBlocks` | 12–30 | Check `EVENT_MANSION_SWITCH_ON` → initially set: `.switchTurnedOn` |
| `Mansion4Script_Switches` | 47–54 | Compare `wSpritePlayerStateData1FacingDirection` to `SPRITE_FACING_UP` → different: back · Text `PokemonMansion2FSwitchText` |
| `Mansion4TrainerHeader0` | 77 | `EVENT_BEAT_MANSION_4_TRAINER_0` · range 0 · opening, defeat, after battle → [`_PokemonMansionB1FBurglarBattleText`](PokemonMansionB1F.md#pokemonmansionb1fburglarbattletext) / [`_PokemonMansionB1FBurglarEndBattleText`](PokemonMansionB1F.md#pokemonmansionb1fburglarendbattletext) / [`_PokemonMansionB1FBurglarAfterBattleText`](PokemonMansionB1F.md#pokemonmansionb1fburglarafterbattletext) |
| `Mansion4TrainerHeader1` | 79–80 | `EVENT_BEAT_MANSION_4_TRAINER_1` · range 3 · opening, defeat, after battle → [`_PokemonMansionB1FScientistBattleText`](PokemonMansionB1F.md#pokemonmansionb1fscientistbattletext) / [`_PokemonMansionB1FScientistEndBattleText`](PokemonMansionB1F.md#pokemonmansionb1fscientistendbattletext) / [`_PokemonMansionB1FScientistAfterBattleText`](PokemonMansionB1F.md#pokemonmansionb1fscientistafterbattletext) |

## English dialogue

### PokemonMansionB1FBurglarBattleText

`_PokemonMansionB1FBurglarBattleText` · [text/PokemonMansionB1F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonMansionB1F.asm#L1) · `PokemonMansionB1FBurglarBattleText`

~~~text
Uh-oh. Where am
I now?
~~~

### PokemonMansionB1FBurglarEndBattleText

`_PokemonMansionB1FBurglarEndBattleText` · [text/PokemonMansionB1F.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonMansionB1F.asm#L6) · `PokemonMansionB1FBurglarEndBattleText`

~~~text
Awooh!
~~~

### PokemonMansionB1FBurglarAfterBattleText

`_PokemonMansionB1FBurglarAfterBattleText` · [text/PokemonMansionB1F.asm:10](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonMansionB1F.asm#L10) · `PokemonMansionB1FBurglarAfterBattleText`

~~~text
You can find stuff
lying around.
~~~

### PokemonMansionB1FScientistBattleText

`_PokemonMansionB1FScientistBattleText` · [text/PokemonMansionB1F.asm:15](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonMansionB1F.asm#L15) · `PokemonMansionB1FScientistBattleText`

~~~text
This place is
ideal for a lab.
~~~

### PokemonMansionB1FScientistEndBattleText

`_PokemonMansionB1FScientistEndBattleText` · [text/PokemonMansionB1F.asm:20](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonMansionB1F.asm#L20) · `PokemonMansionB1FScientistEndBattleText`

~~~text
What
was that for?
~~~

### PokemonMansionB1FScientistAfterBattleText

`_PokemonMansionB1FScientistAfterBattleText` · [text/PokemonMansionB1F.asm:25](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonMansionB1F.asm#L25) · `PokemonMansionB1FScientistAfterBattleText`

~~~text
I like it here!
It's conducive to
my studies!
~~~

### PokemonMansionB1FDiaryText

`_PokemonMansionB1FDiaryText` · [text/PokemonMansionB1F.asm:31](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonMansionB1F.asm#L31) · `PokemonMansionB1FDiaryText`

~~~text
Diary; Sept. 1
MEWTWO is far too
powerful.

We have failed to
curb its vicious
tendencies...
~~~

## Exits and connections

Sources · `data/maps/objects/PokemonMansionB1F.asm` and `data/maps/headers/PokemonMansionB1F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 23, 22 | [PokemonMansion1F](PokemonMansion1F.md) | 6 |

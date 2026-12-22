# PokemonMansion3F

[Cinnabar Island](../cinnabar-island.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 5, 11 | `POKEMONMANSION3F_SUPER_NERD` | Walks east–west | `TEXT_POKEMONMANSION3F_SUPER_NERD` | `PokemonMansion3FSuperNerdText` |
| 20, 11 | `POKEMONMANSION3F_SCIENTIST` | Stationary, facing west | `TEXT_POKEMONMANSION3F_SCIENTIST` | `PokemonMansion3FScientistText` |
| 1, 16 | `POKEMONMANSION3F_MAX_POTION` · initially visible (`TOGGLE_POKEMON_MANSION_3F_ITEM_1`) · item `MAX_POTION` | Stationary, any direction | `TEXT_POKEMONMANSION3F_MAX_POTION` | `PickUpItemText` |
| 25, 5 | `POKEMONMANSION3F_IRON` · initially visible (`TOGGLE_POKEMON_MANSION_3F_ITEM_2`) · item `IRON` | Stationary, any direction | `TEXT_POKEMONMANSION3F_IRON` | `PickUpItemText` |
| 6, 12 | `POKEMONMANSION3F_DIARY` | Stationary, any direction | `TEXT_POKEMONMANSION3F_DIARY` | [`PokemonMansion3FDiaryText`](PokemonMansion3F.md#pokemonmansion3fdiarytext) |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `POKEMONMANSION3F_SUPER_NERD` | `OPP_BURGLAR` 8 | Ninetales 38 |
| `POKEMONMANSION3F_SCIENTIST` | `OPP_SCIENTIST` 12 | Magnemite 33, Magneton 33, Voltorb 33 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `POKEMONMANSION3F_SUPER_NERD` | 0 | `EVENT_BEAT_MANSION_3_TRAINER_0` | [`PokemonMansion3FSuperNerdBattleText`](PokemonMansion3F.md#pokemonmansion3fsupernerdbattletext) | [`PokemonMansion3FSuperNerdEndBattleText`](PokemonMansion3F.md#pokemonmansion3fsupernerdendbattletext) | [`PokemonMansion3FSuperNerdAfterBattleText`](PokemonMansion3F.md#pokemonmansion3fsupernerdafterbattletext) |
| `POKEMONMANSION3F_SCIENTIST` | 2 | `EVENT_BEAT_MANSION_3_TRAINER_1` | [`PokemonMansion3FScientistBattleText`](PokemonMansion3F.md#pokemonmansion3fscientistbattletext) | [`PokemonMansion3FScientistEndBattleText`](PokemonMansion3F.md#pokemonmansion3fscientistendbattletext) | [`PokemonMansion3FScientistAfterBattleText`](PokemonMansion3F.md#pokemonmansion3fscientistafterbattletext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 1, 9 | `HiddenItems` | `MAX_REVIVE` |
| 10, 5 | `Mansion3Script_Switches` | `SPRITE_FACING_UP` |

## Conditions and sequence

### `scripts/PokemonMansion3F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `Mansion3CheckReplaceSwitchDoorBlocks` | 12–24 | Check `EVENT_MANSION_SWITCH_ON` → initially set: `.switchTurnedOn` |
| `PokemonMansion3FDefaultScript` | 41–49 | See `.holeCoords` · If zero → `CheckFightingMapTrainers` |
| `PokemonMansion3FDefaultScript.holeCoords` | 55–58 | Boxes (16, 14), (17, 14), (19, 14) |
| `PokemonMansion3FDefaultScript.isPlayerFallingDownHole` | 61–74 | Check `BIT_ON_DUNGEON_WARP` → active: return · Test Position → off zone: back · Set `BIT_ON_DUNGEON_WARP` · Set `BIT_DUNGEON_WARP` |
| `Mansion3Script_Switches` | 77–84 | Compare `wSpritePlayerStateData1FacingDirection` to `SPRITE_FACING_UP` → different: back · Text `PokemonMansion2FSwitchText` |
| `Mansion3TrainerHeader0` | 98 | `EVENT_BEAT_MANSION_3_TRAINER_0` · range 0 · opening, defeat, after battle → [`_PokemonMansion3FSuperNerdBattleText`](PokemonMansion3F.md#pokemonmansion3fsupernerdbattletext) / [`_PokemonMansion3FSuperNerdEndBattleText`](PokemonMansion3F.md#pokemonmansion3fsupernerdendbattletext) / [`_PokemonMansion3FSuperNerdAfterBattleText`](PokemonMansion3F.md#pokemonmansion3fsupernerdafterbattletext) |
| `Mansion3TrainerHeader1` | 100–101 | `EVENT_BEAT_MANSION_3_TRAINER_1` · range 2 · opening, defeat, after battle → [`_PokemonMansion3FScientistBattleText`](PokemonMansion3F.md#pokemonmansion3fscientistbattletext) / [`_PokemonMansion3FScientistEndBattleText`](PokemonMansion3F.md#pokemonmansion3fscientistendbattletext) / [`_PokemonMansion3FScientistAfterBattleText`](PokemonMansion3F.md#pokemonmansion3fscientistafterbattletext) |

## English dialogue

### PokemonMansion3FSuperNerdBattleText

`_PokemonMansion3FSuperNerdBattleText` · [text/PokemonMansion3F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonMansion3F.asm#L1) · `PokemonMansion3FSuperNerdBattleText`

~~~text
This place is
like, huge!
~~~

### PokemonMansion3FSuperNerdEndBattleText

`_PokemonMansion3FSuperNerdEndBattleText` · [text/PokemonMansion3F.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonMansion3F.asm#L6) · `PokemonMansion3FSuperNerdEndBattleText`

~~~text
Ayah!
~~~

### PokemonMansion3FSuperNerdAfterBattleText

`_PokemonMansion3FSuperNerdAfterBattleText` · [text/PokemonMansion3F.asm:10](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonMansion3F.asm#L10) · `PokemonMansion3FSuperNerdAfterBattleText`

~~~text
I wonder where
my partner went.
~~~

### PokemonMansion3FScientistBattleText

`_PokemonMansion3FScientistBattleText` · [text/PokemonMansion3F.asm:15](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonMansion3F.asm#L15) · `PokemonMansion3FScientistBattleText`

~~~text
My mentor once
lived here.
~~~

### PokemonMansion3FScientistEndBattleText

`_PokemonMansion3FScientistEndBattleText` · [text/PokemonMansion3F.asm:20](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonMansion3F.asm#L20) · `PokemonMansion3FScientistEndBattleText`

~~~text
Whew!
Overwhelming!
~~~

### PokemonMansion3FScientistAfterBattleText

`_PokemonMansion3FScientistAfterBattleText` · [text/PokemonMansion3F.asm:25](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonMansion3F.asm#L25) · `PokemonMansion3FScientistAfterBattleText`

~~~text
So, you're stuck?
Try jumping off
over there!
~~~

### PokemonMansion3FDiaryText

`_PokemonMansion3FDiaryText` · [text/PokemonMansion3F.asm:31](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonMansion3F.asm#L31) · `PokemonMansion3FDiaryText`

~~~text
Diary: Feb. 6
MEW gave birth.

We named the
newborn MEWTWO.
~~~

## Exits and connections

Sources · `data/maps/objects/PokemonMansion3F.asm` and `data/maps/headers/PokemonMansion3F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 7, 10 | [PokemonMansion2F](PokemonMansion2F.md) | 2 |
| 2 | 6, 1 | [PokemonMansion2F](PokemonMansion2F.md) | 4 |
| 3 | 25, 14 | [PokemonMansion2F](PokemonMansion2F.md) | 3 |

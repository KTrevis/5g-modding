# PokemonMansion1F

[Cinnabar Island](../cinnabar-island.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext) · [YES / NO](choices.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 17, 17 | `POKEMONMANSION1F_SCIENTIST` | Stationary, facing west | `TEXT_POKEMONMANSION1F_SCIENTIST` | `PokemonMansion1FScientistText` |
| 14, 3 | `POKEMONMANSION1F_ESCAPE_ROPE` · initially visible (`TOGGLE_POKEMON_MANSION_1F_ITEM_1`) · item `ESCAPE_ROPE` | Stationary, any direction | `TEXT_POKEMONMANSION1F_ESCAPE_ROPE` | `PickUpItemText` |
| 18, 21 | `POKEMONMANSION1F_CARBOS` · initially visible (`TOGGLE_POKEMON_MANSION_1F_ITEM_2`) · item `CARBOS` | Stationary, any direction | `TEXT_POKEMONMANSION1F_CARBOS` | `PickUpItemText` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `POKEMONMANSION1F_SCIENTIST` | `OPP_SCIENTIST` 4 | Electrode 29, Weezing 29 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `POKEMONMANSION1F_SCIENTIST` | 3 | `EVENT_BEAT_MANSION_1_TRAINER_0` | [`PokemonMansion1FScientistBattleText`](PokemonMansion1F.md#pokemonmansion1fscientistbattletext) | [`PokemonMansion1FScientistEndBattleText`](PokemonMansion1F.md#pokemonmansion1fscientistendbattletext) | [`PokemonMansion1FScientistAfterBattleText`](PokemonMansion1F.md#pokemonmansion1fscientistafterbattletext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 8, 16 | `HiddenItems` | `MOON_STONE` |
| 2, 5 | `Mansion1Script_Switches` | `SPRITE_FACING_UP` |

## Conditions and sequence

### `scripts/PokemonMansion1F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `Mansion1CheckReplaceSwitchDoorBlocks` | 12–25 | Check `EVENT_MANSION_SWITCH_ON` → initially set: `.switchTurnedOn` |
| `Mansion1ReplaceBlock` | 45–46 | Edit decor |
| `Mansion1Script_Switches` | 49–56 | Compare `wSpritePlayerStateData1FacingDirection` to `SPRITE_FACING_UP` → different: back · Text [`PokemonMansion1FSwitchText`](PokemonMansion1F.md#pokemonmansion1fswitchtext) |
| `Mansion1TrainerHeader0` | 74–75 | `EVENT_BEAT_MANSION_1_TRAINER_0` · range 3 · opening, defeat, after battle → [`_PokemonMansion1FScientistBattleText`](PokemonMansion1F.md#pokemonmansion1fscientistbattletext) / [`_PokemonMansion1FScientistEndBattleText`](PokemonMansion1F.md#pokemonmansion1fscientistendbattletext) / [`_PokemonMansion1FScientistAfterBattleText`](PokemonMansion1F.md#pokemonmansion1fscientistafterbattletext) |
| [`PokemonMansion1FSwitchText`](PokemonMansion1F.md#pokemonmansion1fswitchtext) | 96–114 | Text [`_PokemonMansion1FSwitchText`](PokemonMansion1F.md#pokemonmansion1fswitchtext) · Choice yes/no · Read `wCurrentMenuItem` · If not zero → `.not_pressed` · Text [`_PokemonMansion1FSwitchPressedText`](PokemonMansion1F.md#pokemonmansion1fswitchpressedtext) · Check, then set `EVENT_MANSION_SWITCH_ON` → initially clear: `.done` |
| [`PokemonMansion1FSwitchText`](PokemonMansion1F.md#pokemonmansion1fswitchtext) | 96–114 | Clear `EVENT_MANSION_SWITCH_ON` |
| `PokemonMansion1FSwitchText.not_pressed` | 116–117 | Text [`_PokemonMansion1FSwitchNotPressedText`](PokemonMansion1F.md#pokemonmansion1fswitchnotpressedtext) |

## English dialogue

### PokemonMansion1FScientistBattleText

`_PokemonMansion1FScientistBattleText` · [text/PokemonMansion1F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonMansion1F.asm#L1) · `PokemonMansion1FScientistBattleText`

~~~text
Who are you? There
shouldn't be
anyone here.
~~~

### PokemonMansion1FScientistEndBattleText

`_PokemonMansion1FScientistEndBattleText` · [text/PokemonMansion1F.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonMansion1F.asm#L7) · `PokemonMansion1FScientistEndBattleText`

~~~text
Ouch!
~~~

### PokemonMansion1FScientistAfterBattleText

`_PokemonMansion1FScientistAfterBattleText` · [text/PokemonMansion1F.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonMansion1F.asm#L11) · `PokemonMansion1FScientistAfterBattleText`

~~~text
A key? I don't
know what you're
talking about.
~~~

### PokemonMansion1FSwitchText

`_PokemonMansion1FSwitchText` · [text/PokemonMansion1F.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonMansion1F.asm#L17) · `PokemonMansion1FSwitchText.Text`

~~~text
A secret switch!

Press it?
~~~

### PokemonMansion1FSwitchPressedText

`_PokemonMansion1FSwitchPressedText` · [text/PokemonMansion1F.asm:23](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonMansion1F.asm#L23) · `PokemonMansion1FSwitchText.PressedText`

~~~text
Who wouldn't?
~~~

### PokemonMansion1FSwitchNotPressedText

`_PokemonMansion1FSwitchNotPressedText` · [text/PokemonMansion1F.asm:27](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonMansion1F.asm#L27) · `PokemonMansion1FSwitchText.NotPressedText`

~~~text
Not quite yet!
~~~

## Exits and connections

Sources · `data/maps/objects/PokemonMansion1F.asm` and `data/maps/headers/PokemonMansion1F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 4, 27 | Dynamic return (`LAST_MAP`) | 1 |
| 2 | 5, 27 | Dynamic return (`LAST_MAP`) | 1 |
| 3 | 6, 27 | Dynamic return (`LAST_MAP`) | 1 |
| 4 | 7, 27 | Dynamic return (`LAST_MAP`) | 1 |
| 5 | 5, 10 | [PokemonMansion2F](PokemonMansion2F.md) | 1 |
| 6 | 21, 23 | [PokemonMansionB1F](PokemonMansionB1F.md) | 1 |
| 7 | 26, 27 | Dynamic return (`LAST_MAP`) | 1 |
| 8 | 27, 27 | Dynamic return (`LAST_MAP`) | 1 |

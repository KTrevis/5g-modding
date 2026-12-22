# PokemonMansion2F

[Cinnabar Island](../cinnabar-island.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext) · [YES / NO](choices.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 3, 17 | `POKEMONMANSION2F_SUPER_NERD` | Walks east–west | `TEXT_POKEMONMANSION2F_SUPER_NERD` | `PokemonMansion2FSuperNerdText` |
| 28, 7 | `POKEMONMANSION2F_CALCIUM` · initially visible (`TOGGLE_POKEMON_MANSION_2F_ITEM`) · item `CALCIUM` | Stationary, any direction | `TEXT_POKEMONMANSION2F_CALCIUM` | `PickUpItemText` |
| 18, 2 | `POKEMONMANSION2F_DIARY1` | Stationary, any direction | `TEXT_POKEMONMANSION2F_DIARY1` | [`PokemonMansion2FDiary1Text`](PokemonMansion2F.md#pokemonmansion2fdiary1text) |
| 3, 22 | `POKEMONMANSION2F_DIARY2` | Stationary, any direction | `TEXT_POKEMONMANSION2F_DIARY2` | [`PokemonMansion2FDiary2Text`](PokemonMansion2F.md#pokemonmansion2fdiary2text) |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `POKEMONMANSION2F_SUPER_NERD` | `OPP_BURGLAR` 7 | Charmander 34, Charmeleon 34 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `POKEMONMANSION2F_SUPER_NERD` | 0 | `EVENT_BEAT_MANSION_2_TRAINER_0` | [`PokemonMansion2FSuperNerdBattleText`](PokemonMansion2F.md#pokemonmansion2fsupernerdbattletext) | [`PokemonMansion2FSuperNerdEndBattleText`](PokemonMansion2F.md#pokemonmansion2fsupernerdendbattletext) | [`PokemonMansion2FSuperNerdAfterBattleText`](PokemonMansion2F.md#pokemonmansion2fsupernerdafterbattletext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 2, 11 | `Mansion2Script_Switches` | `SPRITE_FACING_UP` |

## Conditions and sequence

### `scripts/PokemonMansion2F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `Mansion2CheckReplaceSwitchDoorBlocks` | 12–27 | Check `EVENT_MANSION_SWITCH_ON` → initially set: `.switchTurnedOn` |
| `Mansion2ReplaceBlock` | 41–42 | Edit decor |
| `Mansion2Script_Switches` | 45–52 | Compare `wSpritePlayerStateData1FacingDirection` to `SPRITE_FACING_UP` → different: back · Text [`PokemonMansion2FSwitchText`](PokemonMansion2F.md#pokemonmansion2fswitchtext) |
| `Mansion2TrainerHeader0` | 71–72 | `EVENT_BEAT_MANSION_2_TRAINER_0` · range 0 · opening, defeat, after battle → [`_PokemonMansion2FSuperNerdBattleText`](PokemonMansion2F.md#pokemonmansion2fsupernerdbattletext) / [`_PokemonMansion2FSuperNerdEndBattleText`](PokemonMansion2F.md#pokemonmansion2fsupernerdendbattletext) / [`_PokemonMansion2FSuperNerdAfterBattleText`](PokemonMansion2F.md#pokemonmansion2fsupernerdafterbattletext) |
| [`PokemonMansion2FSwitchText`](PokemonMansion2F.md#pokemonmansion2fswitchtext) | 101–119 | Text [`_PokemonMansion2FSwitchText`](PokemonMansion2F.md#pokemonmansion2fswitchtext) · Choice yes/no · Read `wCurrentMenuItem` · If not zero → `.not_pressed` · Text [`_PokemonMansion2FSwitchPressedText`](PokemonMansion2F.md#pokemonmansion2fswitchpressedtext) · Check, then set `EVENT_MANSION_SWITCH_ON` → initially clear: `.done` |
| [`PokemonMansion2FSwitchText`](PokemonMansion2F.md#pokemonmansion2fswitchtext) | 101–119 | Clear `EVENT_MANSION_SWITCH_ON` |
| `PokemonMansion2FSwitchText.not_pressed` | 121–122 | Text [`_PokemonMansion2FSwitchNotPressedText`](PokemonMansion2F.md#pokemonmansion2fswitchnotpressedtext) |

## English dialogue

### PokemonMansion2FSuperNerdBattleText

`_PokemonMansion2FSuperNerdBattleText` · [text/PokemonMansion2F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonMansion2F.asm#L1) · `PokemonMansion2FSuperNerdBattleText`

~~~text
I can't get out!
This old place is
one big puzzle!
~~~

### PokemonMansion2FSuperNerdEndBattleText

`_PokemonMansion2FSuperNerdEndBattleText` · [text/PokemonMansion2F.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonMansion2F.asm#L7) · `PokemonMansion2FSuperNerdEndBattleText`

~~~text
Oh no!
My bag of loot!
~~~

### PokemonMansion2FSuperNerdAfterBattleText

`_PokemonMansion2FSuperNerdAfterBattleText` · [text/PokemonMansion2F.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonMansion2F.asm#L12) · `PokemonMansion2FSuperNerdAfterBattleText`

~~~text
Switches open and
close alternating
sets of doors!
~~~

### PokemonMansion2FDiary1Text

`_PokemonMansion2FDiary1Text` · [text/PokemonMansion2F.asm:18](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonMansion2F.asm#L18) · `PokemonMansion2FDiary1Text`

~~~text
Diary: July 5
Guyana,
South America

A new POKéMON was
discovered deep
in the jungle.
~~~

### PokemonMansion2FDiary2Text

`_PokemonMansion2FDiary2Text` · [text/PokemonMansion2F.asm:28](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonMansion2F.asm#L28) · `PokemonMansion2FDiary2Text`

~~~text
Diary: July 10
We christened the
newly discovered
POKéMON, MEW.
~~~

### PokemonMansion2FSwitchText

`_PokemonMansion2FSwitchText` · [text/PokemonMansion2F.asm:35](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonMansion2F.asm#L35) · `PokemonMansion2FSwitchText.Text`

~~~text
A secret switch!

Press it?
~~~

### PokemonMansion2FSwitchPressedText

`_PokemonMansion2FSwitchPressedText` · [text/PokemonMansion2F.asm:41](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonMansion2F.asm#L41) · `PokemonMansion2FSwitchText.PressedText`

~~~text
Who wouldn't?
~~~

### PokemonMansion2FSwitchNotPressedText

`_PokemonMansion2FSwitchNotPressedText` · [text/PokemonMansion2F.asm:45](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonMansion2F.asm#L45) · `PokemonMansion2FSwitchText.NotPressed`

~~~text
Not quite yet!
~~~

## Exits and connections

Sources · `data/maps/objects/PokemonMansion2F.asm` and `data/maps/headers/PokemonMansion2F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 5, 10 | [PokemonMansion1F](PokemonMansion1F.md) | 5 |
| 2 | 7, 10 | [PokemonMansion3F](PokemonMansion3F.md) | 1 |
| 3 | 25, 14 | [PokemonMansion3F](PokemonMansion3F.md) | 3 |
| 4 | 6, 1 | [PokemonMansion3F](PokemonMansion3F.md) | 2 |

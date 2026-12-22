# PokemonTower2F

[Lavender Town](../lavender.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 14, 5 | `POKEMONTOWER2F_RIVAL` · initially visible (`TOGGLE_POKEMON_TOWER_2F_RIVAL`) | Stationary, any direction | `TEXT_POKEMONTOWER2F_RIVAL` | [`PokemonTower2FRivalText`](PokemonTower2F.md#pokemontower2frivalwhatbringsyouheretext) |
| 3, 7 | `POKEMONTOWER2F_CHANNELER` | Stationary, facing east | `TEXT_POKEMONTOWER2F_CHANNELER` | [`PokemonTower2FChannelerText`](PokemonTower2F.md#pokemontower2fchannelertext) |

### Teams

Levels and numbers in `data/trainers/parties.asm`.
The three variants of each duel follow the initial choice of the rival, in the order Squirtle, Bulbasaur, Charmander.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `POKEMONTOWER2F_RIVAL` | `OPP_RIVAL2` 4 | Pidgeotto 25, Growlithe 23, Exeggcute 22, Kadabra 20, Wartortle 25 |
| `POKEMONTOWER2F_RIVAL` | `OPP_RIVAL2` 5 | Pidgeotto 25, Gyarados 23, Growlithe 22, Kadabra 20, Ivysaur 25 |
| `POKEMONTOWER2F_RIVAL` | `OPP_RIVAL2` 6 | Pidgeotto 25, Exeggcute 23, Gyarados 22, Kadabra 20, Charmeleon 25 |

## Conditions and sequence

### `scripts/PokemonTower2F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `PokemonTower2FDefaultScript` | 21–45 | Check `EVENT_BEAT_POKEMON_TOWER_RIVAL` → active at the start: return · See `PokemonTower2FRivalEncounterEventCoords` · Test Position → off zone: back · Clear `EVENT_POKEMON_TOWER_RIVAL_ON_LEFT` · Facing `PLAYER_DIR_UP` · Facing `SPRITE_FACING_DOWN` |
| `PokemonTower2FDefaultScript` | 21–45 | Set `EVENT_POKEMON_TOWER_RIVAL_ON_LEFT` · Facing `PLAYER_DIR_LEFT` · Facing `SPRITE_FACING_RIGHT` |
| `PokemonTower2FDefaultScript.player_below_rival` | 47–59 | Text [`PokemonTower2FRivalText`](PokemonTower2F.md#pokemontower2frivalwhatbringsyouheretext) |
| `PokemonTower2FRivalEncounterEventCoords` | 62–64 | Boxes (15, 5), (14, 6) |
| `PokemonTower2FDefeatedRivalScript` | 67–79 | Compare `wIsInBattle` to `LOST_BATTLE` → equal: `PokemonTower2FResetRivalEncounter` · Set `EVENT_BEAT_POKEMON_TOWER_RIVAL` · Text [`PokemonTower2FRivalText`](PokemonTower2F.md#pokemontower2frivalwhatbringsyouheretext) · See `PokemonTower2FRivalDownThenRightMovement` · Check `EVENT_POKEMON_TOWER_RIVAL_ON_LEFT` → initially set: `.got_movement` · See `PokemonTower2FRivalRightThenDownMovement` |
| `PokemonTower2FDefeatedRivalScript.got_movement` | 81–91 | Move NPC · Next → `PokemonTower2FRivalExitsScript` |
| `PokemonTower2FRivalRightThenDownMovement` | 94–102 | PNJ → ↓×2 → ↓×2 →×2 |
| `PokemonTower2FRivalDownThenRightMovement` | 105–113 | PNJ ↓×2 →×4 ↓×2 |
| `PokemonTower2FRivalExitsScript` | 116–128 | Hide `TOGGLE_POKEMON_TOWER_2F_RIVAL` · Next → `PokemonTower2FDefaultScript` |
| [`PokemonTower2FRivalText`](PokemonTower2F.md#pokemontower2frivalwhatbringsyouheretext) | 136–141 | Check `EVENT_BEAT_POKEMON_TOWER_RIVAL` → initially clear: `.do_battle` · Text [`_PokemonTower2FRivalHowsYourDexText`](PokemonTower2F.md#pokemontower2frivalhowsyourdextext) |
| `PokemonTower2FRivalText.do_battle` | 143–159 | Text [`_PokemonTower2FRivalWhatBringsYouHereText`](PokemonTower2F.md#pokemontower2frivalwhatbringsyouheretext) · Text [`_PokemonTower2FRivalDefeatedText`](PokemonTower2F.md#pokemontower2frivaldefeatedtext) · Text [`_PokemonTower2FRivalVictoryText`](PokemonTower2F.md#pokemontower2frivalvictorytext) · Duel `OPP_RIVAL2` · Compare `wRivalStarter` to `STARTER2` → different: `.NotSquirtle` |
| `PokemonTower2FRivalText.NotSquirtle` | 161–164 | Compare to `STARTER3` → different: `.Charmander` |
| `PokemonTower2FRivalText.done` | 168–172 | Next → `PokemonTower2FDefeatedRivalScript` |

## English dialogue

### PokemonTower2FRivalWhatBringsYouHereText

`_PokemonTower2FRivalWhatBringsYouHereText` · [text/PokemonTower2F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower2F.asm#L1) · `PokemonTower2FRivalText.WhatBringsYouHereText`

~~~text
<RIVAL>: Hey,
<PLAYER>! What
brings you here?
Your POKéMON
don't look dead!

I can at least
make them faint!
Let's go, pal!
~~~

### PokemonTower2FRivalDefeatedText

`_PokemonTower2FRivalDefeatedText` · [text/PokemonTower2F.asm:13](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower2F.asm#L13) · `PokemonTower2FRivalText.DefeatedText`

~~~text
What?
You stinker!

I took it easy on
you too!
~~~

### PokemonTower2FRivalVictoryText

`_PokemonTower2FRivalVictoryText` · [text/PokemonTower2F.asm:21](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower2F.asm#L21) · `PokemonTower2FRivalText.VictoryText`

~~~text
<RIVAL>: Well,
look at all your
wimpy POKéMON!

Toughen them up a
bit more!
~~~

### PokemonTower2FRivalHowsYourDexText

`_PokemonTower2FRivalHowsYourDexText` · [text/PokemonTower2F.asm:30](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower2F.asm#L30) · `PokemonTower2FRivalText.HowsYourDexText`

~~~text
How's your POKéDEX
coming, pal?
I just caught a
CUBONE!

I can't find the
grown-up MAROWAK
yet!

I doubt there are
any left! Well, I
better get going!
I've got a lot to
accomplish, pal!

Smell ya later!
~~~

### PokemonTower2FChannelerText

`_PokemonTower2FChannelerText` · [text/PokemonTower2F.asm:49](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower2F.asm#L49) · `PokemonTower2FChannelerText`

~~~text
Even we could not
identify the
wayward GHOSTs!

A SILPH SCOPE
might be able to
unmask them.
~~~

## Exits and connections

Sources · `data/maps/objects/PokemonTower2F.asm` and `data/maps/headers/PokemonTower2F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 3, 9 | [PokemonTower3F](PokemonTower3F.md) | 1 |
| 2 | 18, 9 | [PokemonTower1F](PokemonTower1F.md) | 3 |

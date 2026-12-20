# PokemonTower2F

[Lavanville](../lavanville.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 14, 5 | `POKEMONTOWER2F_RIVAL` · visible au départ (`TOGGLE_POKEMON_TOWER_2F_RIVAL`) | Fixe, sans direction imposée | `TEXT_POKEMONTOWER2F_RIVAL` | [`PokemonTower2FRivalText`](PokemonTower2F.md#pokemontower2frivalwhatbringsyouheretext) |
| 3, 7 | `POKEMONTOWER2F_CHANNELER` | Fixe, est | `TEXT_POKEMONTOWER2F_CHANNELER` | [`PokemonTower2FChannelerText`](PokemonTower2F.md#pokemontower2fchannelertext) |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.
Les trois variantes de chaque duel suivent le choix initial du rival, dans l’ordre Squirtle, Bulbasaur, Charmander.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `POKEMONTOWER2F_RIVAL` | `OPP_RIVAL2` 4 | Pidgeotto 25, Growlithe 23, Exeggcute 22, Kadabra 20, Wartortle 25 |
| `POKEMONTOWER2F_RIVAL` | `OPP_RIVAL2` 5 | Pidgeotto 25, Gyarados 23, Growlithe 22, Kadabra 20, Ivysaur 25 |
| `POKEMONTOWER2F_RIVAL` | `OPP_RIVAL2` 6 | Pidgeotto 25, Exeggcute 23, Gyarados 22, Kadabra 20, Charmeleon 25 |

## Conditions et déroulement

### `scripts/PokemonTower2F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `PokemonTower2FDefaultScript` | 21–45 | Tester `EVENT_BEAT_POKEMON_TOWER_RIVAL` → actif au départ : retour · Voir `PokemonTower2FRivalEncounterEventCoords` · Tester la position → hors zone : retour · Effacer `EVENT_POKEMON_TOWER_RIVAL_ON_LEFT` · Orientation `PLAYER_DIR_UP` · Orientation `SPRITE_FACING_DOWN` |
| `PokemonTower2FDefaultScript` | 21–45 | Activer `EVENT_POKEMON_TOWER_RIVAL_ON_LEFT` · Orientation `PLAYER_DIR_LEFT` · Orientation `SPRITE_FACING_RIGHT` |
| `PokemonTower2FDefaultScript.player_below_rival` | 47–59 | Texte [`PokemonTower2FRivalText`](PokemonTower2F.md#pokemontower2frivalwhatbringsyouheretext) |
| `PokemonTower2FRivalEncounterEventCoords` | 62–64 | Cases (15, 5), (14, 6) |
| `PokemonTower2FDefeatedRivalScript` | 67–79 | Comparer `wIsInBattle` à `LOST_BATTLE` → égal : `PokemonTower2FResetRivalEncounter` · Activer `EVENT_BEAT_POKEMON_TOWER_RIVAL` · Texte [`PokemonTower2FRivalText`](PokemonTower2F.md#pokemontower2frivalwhatbringsyouheretext) · Voir `PokemonTower2FRivalDownThenRightMovement` · Tester `EVENT_POKEMON_TOWER_RIVAL_ON_LEFT` → actif au départ : `.got_movement` · Voir `PokemonTower2FRivalRightThenDownMovement` |
| `PokemonTower2FDefeatedRivalScript.got_movement` | 81–91 | Déplacer le PNJ · Suite → `PokemonTower2FRivalExitsScript` |
| `PokemonTower2FRivalRightThenDownMovement` | 94–102 | PNJ → ↓×2 → ↓×2 →×2 |
| `PokemonTower2FRivalDownThenRightMovement` | 105–113 | PNJ ↓×2 →×4 ↓×2 |
| `PokemonTower2FRivalExitsScript` | 116–128 | Masquer `TOGGLE_POKEMON_TOWER_2F_RIVAL` · Suite → `PokemonTower2FDefaultScript` |
| [`PokemonTower2FRivalText`](PokemonTower2F.md#pokemontower2frivalwhatbringsyouheretext) | 136–141 | Tester `EVENT_BEAT_POKEMON_TOWER_RIVAL` → inactif au départ : `.do_battle` · Texte [`_PokemonTower2FRivalHowsYourDexText`](PokemonTower2F.md#pokemontower2frivalhowsyourdextext) |
| `PokemonTower2FRivalText.do_battle` | 143–159 | Texte [`_PokemonTower2FRivalWhatBringsYouHereText`](PokemonTower2F.md#pokemontower2frivalwhatbringsyouheretext) · Texte [`_PokemonTower2FRivalDefeatedText`](PokemonTower2F.md#pokemontower2frivaldefeatedtext) · Texte [`_PokemonTower2FRivalVictoryText`](PokemonTower2F.md#pokemontower2frivalvictorytext) · Duel `OPP_RIVAL2` · Comparer `wRivalStarter` à `STARTER2` → différent : `.NotSquirtle` |
| `PokemonTower2FRivalText.NotSquirtle` | 161–164 | Comparer à `STARTER3` → différent : `.Charmander` |
| `PokemonTower2FRivalText.done` | 168–172 | Suite → `PokemonTower2FDefeatedRivalScript` |

## Dialogues anglais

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

## Accès et passages

Sources · `data/maps/objects/PokemonTower2F.asm` et `data/maps/headers/PokemonTower2F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 9 | [PokemonTower3F](PokemonTower3F.md) | 1 |
| 2 | 18, 9 | [PokemonTower1F](PokemonTower1F.md) | 3 |

# PokemonMansion2F

[Cramois'Île](../cramois-ile.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext) · [YES / NO](choix.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 17 | `POKEMONMANSION2F_SUPER_NERD` | Marche, axe est–ouest | `TEXT_POKEMONMANSION2F_SUPER_NERD` | `PokemonMansion2FSuperNerdText` |
| 28, 7 | `POKEMONMANSION2F_CALCIUM` · visible au départ (`TOGGLE_POKEMON_MANSION_2F_ITEM`) · objet `CALCIUM` | Fixe, sans direction imposée | `TEXT_POKEMONMANSION2F_CALCIUM` | `PickUpItemText` |
| 18, 2 | `POKEMONMANSION2F_DIARY1` | Fixe, sans direction imposée | `TEXT_POKEMONMANSION2F_DIARY1` | [`PokemonMansion2FDiary1Text`](PokemonMansion2F.md#pokemonmansion2fdiary1text) |
| 3, 22 | `POKEMONMANSION2F_DIARY2` | Fixe, sans direction imposée | `TEXT_POKEMONMANSION2F_DIARY2` | [`PokemonMansion2FDiary2Text`](PokemonMansion2F.md#pokemonmansion2fdiary2text) |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `POKEMONMANSION2F_SUPER_NERD` | `OPP_BURGLAR` 7 | Charmander 34, Charmeleon 34 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `POKEMONMANSION2F_SUPER_NERD` | 0 | `EVENT_BEAT_MANSION_2_TRAINER_0` | [`PokemonMansion2FSuperNerdBattleText`](PokemonMansion2F.md#pokemonmansion2fsupernerdbattletext) | [`PokemonMansion2FSuperNerdEndBattleText`](PokemonMansion2F.md#pokemonmansion2fsupernerdendbattletext) | [`PokemonMansion2FSuperNerdAfterBattleText`](PokemonMansion2F.md#pokemonmansion2fsupernerdafterbattletext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 2, 11 | `Mansion2Script_Switches` | `SPRITE_FACING_UP` |

## Conditions et déroulement

### `scripts/PokemonMansion2F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `Mansion2CheckReplaceSwitchDoorBlocks` | 12–27 | Tester `EVENT_MANSION_SWITCH_ON` → actif au départ : `.switchTurnedOn` |
| `Mansion2ReplaceBlock` | 41–42 | Modifier le décor |
| `Mansion2Script_Switches` | 45–52 | Comparer `wSpritePlayerStateData1FacingDirection` à `SPRITE_FACING_UP` → différent : retour · Texte [`PokemonMansion2FSwitchText`](PokemonMansion2F.md#pokemonmansion2fswitchtext) |
| `Mansion2TrainerHeader0` | 71–72 | `EVENT_BEAT_MANSION_2_TRAINER_0` · portée 0 · ouverture, fin, après combat → [`_PokemonMansion2FSuperNerdBattleText`](PokemonMansion2F.md#pokemonmansion2fsupernerdbattletext) / [`_PokemonMansion2FSuperNerdEndBattleText`](PokemonMansion2F.md#pokemonmansion2fsupernerdendbattletext) / [`_PokemonMansion2FSuperNerdAfterBattleText`](PokemonMansion2F.md#pokemonmansion2fsupernerdafterbattletext) |
| [`PokemonMansion2FSwitchText`](PokemonMansion2F.md#pokemonmansion2fswitchtext) | 101–119 | Texte [`_PokemonMansion2FSwitchText`](PokemonMansion2F.md#pokemonmansion2fswitchtext) · Choix oui/non · Lire `wCurrentMenuItem` · Si non nul → `.not_pressed` · Texte [`_PokemonMansion2FSwitchPressedText`](PokemonMansion2F.md#pokemonmansion2fswitchpressedtext) · Tester puis activer `EVENT_MANSION_SWITCH_ON` → inactif au départ : `.done` |
| [`PokemonMansion2FSwitchText`](PokemonMansion2F.md#pokemonmansion2fswitchtext) | 101–119 | Effacer `EVENT_MANSION_SWITCH_ON` |
| `PokemonMansion2FSwitchText.not_pressed` | 121–122 | Texte [`_PokemonMansion2FSwitchNotPressedText`](PokemonMansion2F.md#pokemonmansion2fswitchnotpressedtext) |

## Dialogues anglais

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

## Accès et passages

Sources · `data/maps/objects/PokemonMansion2F.asm` et `data/maps/headers/PokemonMansion2F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 5, 10 | [PokemonMansion1F](PokemonMansion1F.md) | 5 |
| 2 | 7, 10 | [PokemonMansion3F](PokemonMansion3F.md) | 1 |
| 3 | 25, 14 | [PokemonMansion3F](PokemonMansion3F.md) | 3 |
| 4 | 6, 1 | [PokemonMansion3F](PokemonMansion3F.md) | 2 |

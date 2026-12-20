# PokemonMansion1F

[Cramois'Île](../cramois-ile.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext) · [YES / NO](choix.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 17, 17 | `POKEMONMANSION1F_SCIENTIST` | Fixe, ouest | `TEXT_POKEMONMANSION1F_SCIENTIST` | `PokemonMansion1FScientistText` |
| 14, 3 | `POKEMONMANSION1F_ESCAPE_ROPE` · visible au départ (`TOGGLE_POKEMON_MANSION_1F_ITEM_1`) · objet `ESCAPE_ROPE` | Fixe, sans direction imposée | `TEXT_POKEMONMANSION1F_ESCAPE_ROPE` | `PickUpItemText` |
| 18, 21 | `POKEMONMANSION1F_CARBOS` · visible au départ (`TOGGLE_POKEMON_MANSION_1F_ITEM_2`) · objet `CARBOS` | Fixe, sans direction imposée | `TEXT_POKEMONMANSION1F_CARBOS` | `PickUpItemText` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `POKEMONMANSION1F_SCIENTIST` | `OPP_SCIENTIST` 4 | Electrode 29, Weezing 29 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `POKEMONMANSION1F_SCIENTIST` | 3 | `EVENT_BEAT_MANSION_1_TRAINER_0` | [`PokemonMansion1FScientistBattleText`](PokemonMansion1F.md#pokemonmansion1fscientistbattletext) | [`PokemonMansion1FScientistEndBattleText`](PokemonMansion1F.md#pokemonmansion1fscientistendbattletext) | [`PokemonMansion1FScientistAfterBattleText`](PokemonMansion1F.md#pokemonmansion1fscientistafterbattletext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 8, 16 | `HiddenItems` | `MOON_STONE` |
| 2, 5 | `Mansion1Script_Switches` | `SPRITE_FACING_UP` |

## Conditions et déroulement

### `scripts/PokemonMansion1F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `Mansion1CheckReplaceSwitchDoorBlocks` | 12–25 | Tester `EVENT_MANSION_SWITCH_ON` → actif au départ : `.switchTurnedOn` |
| `Mansion1ReplaceBlock` | 45–46 | Modifier le décor |
| `Mansion1Script_Switches` | 49–56 | Comparer `wSpritePlayerStateData1FacingDirection` à `SPRITE_FACING_UP` → différent : retour · Texte [`PokemonMansion1FSwitchText`](PokemonMansion1F.md#pokemonmansion1fswitchtext) |
| `Mansion1TrainerHeader0` | 74–75 | `EVENT_BEAT_MANSION_1_TRAINER_0` · portée 3 · ouverture, fin, après combat → [`_PokemonMansion1FScientistBattleText`](PokemonMansion1F.md#pokemonmansion1fscientistbattletext) / [`_PokemonMansion1FScientistEndBattleText`](PokemonMansion1F.md#pokemonmansion1fscientistendbattletext) / [`_PokemonMansion1FScientistAfterBattleText`](PokemonMansion1F.md#pokemonmansion1fscientistafterbattletext) |
| [`PokemonMansion1FSwitchText`](PokemonMansion1F.md#pokemonmansion1fswitchtext) | 96–114 | Texte [`_PokemonMansion1FSwitchText`](PokemonMansion1F.md#pokemonmansion1fswitchtext) · Choix oui/non · Lire `wCurrentMenuItem` · Si non nul → `.not_pressed` · Texte [`_PokemonMansion1FSwitchPressedText`](PokemonMansion1F.md#pokemonmansion1fswitchpressedtext) · Tester puis activer `EVENT_MANSION_SWITCH_ON` → inactif au départ : `.done` |
| [`PokemonMansion1FSwitchText`](PokemonMansion1F.md#pokemonmansion1fswitchtext) | 96–114 | Effacer `EVENT_MANSION_SWITCH_ON` |
| `PokemonMansion1FSwitchText.not_pressed` | 116–117 | Texte [`_PokemonMansion1FSwitchNotPressedText`](PokemonMansion1F.md#pokemonmansion1fswitchnotpressedtext) |

## Dialogues anglais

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

## Accès et passages

Sources · `data/maps/objects/PokemonMansion1F.asm` et `data/maps/headers/PokemonMansion1F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 4, 27 | Retour dynamique (`LAST_MAP`) | 1 |
| 2 | 5, 27 | Retour dynamique (`LAST_MAP`) | 1 |
| 3 | 6, 27 | Retour dynamique (`LAST_MAP`) | 1 |
| 4 | 7, 27 | Retour dynamique (`LAST_MAP`) | 1 |
| 5 | 5, 10 | [PokemonMansion2F](PokemonMansion2F.md) | 1 |
| 6 | 21, 23 | [PokemonMansionB1F](PokemonMansionB1F.md) | 1 |
| 7 | 26, 27 | Retour dynamique (`LAST_MAP`) | 1 |
| 8 | 27, 27 | Retour dynamique (`LAST_MAP`) | 1 |

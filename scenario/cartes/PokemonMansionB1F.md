# PokemonMansionB1F

[Cramois'Île](../cramois-ile.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 16, 23 | `POKEMONMANSIONB1F_BURGLAR` | Fixe, sans direction imposée | `TEXT_POKEMONMANSIONB1F_BURGLAR` | `PokemonMansionB1FBurglarText` |
| 27, 11 | `POKEMONMANSIONB1F_SCIENTIST` | Fixe, sud | `TEXT_POKEMONMANSIONB1F_SCIENTIST` | `PokemonMansionB1FScientistText` |
| 10, 2 | `POKEMONMANSIONB1F_RARE_CANDY` · visible au départ (`TOGGLE_POKEMON_MANSION_B1F_ITEM_1`) · objet `RARE_CANDY` | Fixe, sans direction imposée | `TEXT_POKEMONMANSIONB1F_RARE_CANDY` | `PickUpItemText` |
| 1, 22 | `POKEMONMANSIONB1F_FULL_RESTORE` · visible au départ (`TOGGLE_POKEMON_MANSION_B1F_ITEM_2`) · objet `FULL_RESTORE` | Fixe, sans direction imposée | `TEXT_POKEMONMANSIONB1F_FULL_RESTORE` | `PickUpItemText` |
| 19, 25 | `POKEMONMANSIONB1F_TM_BLIZZARD` · visible au départ (`TOGGLE_POKEMON_MANSION_B1F_ITEM_3`) · objet `TM_BLIZZARD` | Fixe, sans direction imposée | `TEXT_POKEMONMANSIONB1F_TM_BLIZZARD` | `PickUpItemText` |
| 5, 4 | `POKEMONMANSIONB1F_TM_SOLARBEAM` · visible au départ (`TOGGLE_POKEMON_MANSION_B1F_ITEM_4`) · objet `TM_SOLARBEAM` | Fixe, sans direction imposée | `TEXT_POKEMONMANSIONB1F_TM_SOLARBEAM` | `PickUpItemText` |
| 16, 20 | `POKEMONMANSIONB1F_DIARY` | Fixe, sans direction imposée | `TEXT_POKEMONMANSIONB1F_DIARY` | [`PokemonMansionB1FDiaryText`](PokemonMansionB1F.md#pokemonmansionb1fdiarytext) |
| 5, 13 | `POKEMONMANSIONB1F_SECRET_KEY` · visible au départ (`TOGGLE_POKEMON_MANSION_B1F_ITEM_5`) · objet `SECRET_KEY` | Fixe, sans direction imposée | `TEXT_POKEMONMANSIONB1F_SECRET_KEY` | `PickUpItemText` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `POKEMONMANSIONB1F_BURGLAR` | `OPP_BURGLAR` 9 | Growlithe 34, Ponyta 34 |
| `POKEMONMANSIONB1F_SCIENTIST` | `OPP_SCIENTIST` 13 | Magnemite 34, Electrode 34 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `POKEMONMANSIONB1F_BURGLAR` | 0 | `EVENT_BEAT_MANSION_4_TRAINER_0` | [`PokemonMansionB1FBurglarBattleText`](PokemonMansionB1F.md#pokemonmansionb1fburglarbattletext) | [`PokemonMansionB1FBurglarEndBattleText`](PokemonMansionB1F.md#pokemonmansionb1fburglarendbattletext) | [`PokemonMansionB1FBurglarAfterBattleText`](PokemonMansionB1F.md#pokemonmansionb1fburglarafterbattletext) |
| `POKEMONMANSIONB1F_SCIENTIST` | 3 | `EVENT_BEAT_MANSION_4_TRAINER_1` | [`PokemonMansionB1FScientistBattleText`](PokemonMansionB1F.md#pokemonmansionb1fscientistbattletext) | [`PokemonMansionB1FScientistEndBattleText`](PokemonMansionB1F.md#pokemonmansionb1fscientistendbattletext) | [`PokemonMansionB1FScientistAfterBattleText`](PokemonMansionB1F.md#pokemonmansionb1fscientistafterbattletext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 1, 9 | `HiddenItems` | `RARE_CANDY` |
| 20, 3 | `Mansion4Script_Switches` | `SPRITE_FACING_UP` |
| 18, 25 | `Mansion4Script_Switches` | `SPRITE_FACING_UP` |

## Conditions et déroulement

### `scripts/PokemonMansionB1F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `MansionB1FCheckReplaceSwitchDoorBlocks` | 12–30 | Tester `EVENT_MANSION_SWITCH_ON` → actif au départ : `.switchTurnedOn` |
| `Mansion4Script_Switches` | 47–54 | Comparer `wSpritePlayerStateData1FacingDirection` à `SPRITE_FACING_UP` → différent : retour · Texte `PokemonMansion2FSwitchText` |
| `Mansion4TrainerHeader0` | 77 | `EVENT_BEAT_MANSION_4_TRAINER_0` · portée 0 · ouverture, fin, après combat → [`_PokemonMansionB1FBurglarBattleText`](PokemonMansionB1F.md#pokemonmansionb1fburglarbattletext) / [`_PokemonMansionB1FBurglarEndBattleText`](PokemonMansionB1F.md#pokemonmansionb1fburglarendbattletext) / [`_PokemonMansionB1FBurglarAfterBattleText`](PokemonMansionB1F.md#pokemonmansionb1fburglarafterbattletext) |
| `Mansion4TrainerHeader1` | 79–80 | `EVENT_BEAT_MANSION_4_TRAINER_1` · portée 3 · ouverture, fin, après combat → [`_PokemonMansionB1FScientistBattleText`](PokemonMansionB1F.md#pokemonmansionb1fscientistbattletext) / [`_PokemonMansionB1FScientistEndBattleText`](PokemonMansionB1F.md#pokemonmansionb1fscientistendbattletext) / [`_PokemonMansionB1FScientistAfterBattleText`](PokemonMansionB1F.md#pokemonmansionb1fscientistafterbattletext) |

## Dialogues anglais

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

## Accès et passages

Sources · `data/maps/objects/PokemonMansionB1F.asm` et `data/maps/headers/PokemonMansionB1F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 23, 22 | [PokemonMansion1F](PokemonMansion1F.md) | 6 |

# PokemonMansion3F

[Cramois'Île](../cramois-ile.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 5, 11 | `POKEMONMANSION3F_SUPER_NERD` | Marche, axe est–ouest | `TEXT_POKEMONMANSION3F_SUPER_NERD` | `PokemonMansion3FSuperNerdText` |
| 20, 11 | `POKEMONMANSION3F_SCIENTIST` | Fixe, ouest | `TEXT_POKEMONMANSION3F_SCIENTIST` | `PokemonMansion3FScientistText` |
| 1, 16 | `POKEMONMANSION3F_MAX_POTION` · visible au départ (`TOGGLE_POKEMON_MANSION_3F_ITEM_1`) · objet `MAX_POTION` | Fixe, sans direction imposée | `TEXT_POKEMONMANSION3F_MAX_POTION` | `PickUpItemText` |
| 25, 5 | `POKEMONMANSION3F_IRON` · visible au départ (`TOGGLE_POKEMON_MANSION_3F_ITEM_2`) · objet `IRON` | Fixe, sans direction imposée | `TEXT_POKEMONMANSION3F_IRON` | `PickUpItemText` |
| 6, 12 | `POKEMONMANSION3F_DIARY` | Fixe, sans direction imposée | `TEXT_POKEMONMANSION3F_DIARY` | [`PokemonMansion3FDiaryText`](PokemonMansion3F.md#pokemonmansion3fdiarytext) |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `POKEMONMANSION3F_SUPER_NERD` | `OPP_BURGLAR` 8 | Ninetales 38 |
| `POKEMONMANSION3F_SCIENTIST` | `OPP_SCIENTIST` 12 | Magnemite 33, Magneton 33, Voltorb 33 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `POKEMONMANSION3F_SUPER_NERD` | 0 | `EVENT_BEAT_MANSION_3_TRAINER_0` | [`PokemonMansion3FSuperNerdBattleText`](PokemonMansion3F.md#pokemonmansion3fsupernerdbattletext) | [`PokemonMansion3FSuperNerdEndBattleText`](PokemonMansion3F.md#pokemonmansion3fsupernerdendbattletext) | [`PokemonMansion3FSuperNerdAfterBattleText`](PokemonMansion3F.md#pokemonmansion3fsupernerdafterbattletext) |
| `POKEMONMANSION3F_SCIENTIST` | 2 | `EVENT_BEAT_MANSION_3_TRAINER_1` | [`PokemonMansion3FScientistBattleText`](PokemonMansion3F.md#pokemonmansion3fscientistbattletext) | [`PokemonMansion3FScientistEndBattleText`](PokemonMansion3F.md#pokemonmansion3fscientistendbattletext) | [`PokemonMansion3FScientistAfterBattleText`](PokemonMansion3F.md#pokemonmansion3fscientistafterbattletext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 1, 9 | `HiddenItems` | `MAX_REVIVE` |
| 10, 5 | `Mansion3Script_Switches` | `SPRITE_FACING_UP` |

## Conditions et déroulement

### `scripts/PokemonMansion3F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `Mansion3CheckReplaceSwitchDoorBlocks` | 12–24 | Tester `EVENT_MANSION_SWITCH_ON` → actif au départ : `.switchTurnedOn` |
| `PokemonMansion3FDefaultScript` | 41–49 | Voir `.holeCoords` · Si zéro → `CheckFightingMapTrainers` |
| `PokemonMansion3FDefaultScript.holeCoords` | 55–58 | Cases (16, 14), (17, 14), (19, 14) |
| `PokemonMansion3FDefaultScript.isPlayerFallingDownHole` | 61–74 | Tester `BIT_ON_DUNGEON_WARP` → actif : retour · Tester la position → hors zone : retour · Activer `BIT_ON_DUNGEON_WARP` · Activer `BIT_DUNGEON_WARP` |
| `Mansion3Script_Switches` | 77–84 | Comparer `wSpritePlayerStateData1FacingDirection` à `SPRITE_FACING_UP` → différent : retour · Texte `PokemonMansion2FSwitchText` |
| `Mansion3TrainerHeader0` | 98 | `EVENT_BEAT_MANSION_3_TRAINER_0` · portée 0 · ouverture, fin, après combat → [`_PokemonMansion3FSuperNerdBattleText`](PokemonMansion3F.md#pokemonmansion3fsupernerdbattletext) / [`_PokemonMansion3FSuperNerdEndBattleText`](PokemonMansion3F.md#pokemonmansion3fsupernerdendbattletext) / [`_PokemonMansion3FSuperNerdAfterBattleText`](PokemonMansion3F.md#pokemonmansion3fsupernerdafterbattletext) |
| `Mansion3TrainerHeader1` | 100–101 | `EVENT_BEAT_MANSION_3_TRAINER_1` · portée 2 · ouverture, fin, après combat → [`_PokemonMansion3FScientistBattleText`](PokemonMansion3F.md#pokemonmansion3fscientistbattletext) / [`_PokemonMansion3FScientistEndBattleText`](PokemonMansion3F.md#pokemonmansion3fscientistendbattletext) / [`_PokemonMansion3FScientistAfterBattleText`](PokemonMansion3F.md#pokemonmansion3fscientistafterbattletext) |

## Dialogues anglais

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

## Accès et passages

Sources · `data/maps/objects/PokemonMansion3F.asm` et `data/maps/headers/PokemonMansion3F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 7, 10 | [PokemonMansion2F](PokemonMansion2F.md) | 2 |
| 2 | 6, 1 | [PokemonMansion2F](PokemonMansion2F.md) | 4 |
| 3 | 25, 14 | [PokemonMansion2F](PokemonMansion2F.md) | 3 |

# PokemonTower6F

[Lavanville](../lavanville.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 12, 10 | `POKEMONTOWER6F_CHANNELER1` | Fixe, est | `TEXT_POKEMONTOWER6F_CHANNELER1` | `PokemonTower6FChanneler1Text` |
| 9, 5 | `POKEMONTOWER6F_CHANNELER2` | Fixe, sud | `TEXT_POKEMONTOWER6F_CHANNELER2` | `PokemonTower6FChanneler2Text` |
| 16, 5 | `POKEMONTOWER6F_CHANNELER3` | Fixe, ouest | `TEXT_POKEMONTOWER6F_CHANNELER3` | `PokemonTower6FChanneler3Text` |
| 6, 8 | `POKEMONTOWER6F_RARE_CANDY` · visible au départ (`TOGGLE_POKEMON_TOWER_6F_ITEM_1`) · objet `RARE_CANDY` | Fixe, sans direction imposée | `TEXT_POKEMONTOWER6F_RARE_CANDY` | `PickUpItemText` |
| 14, 14 | `POKEMONTOWER6F_X_ACCURACY` · visible au départ (`TOGGLE_POKEMON_TOWER_6F_ITEM_2`) · objet `X_ACCURACY` | Fixe, sans direction imposée | `TEXT_POKEMONTOWER6F_X_ACCURACY` | `PickUpItemText` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `POKEMONTOWER6F_CHANNELER1` | `OPP_CHANNELER` 19 | Gastly 22, Gastly 22, Gastly 22 |
| `POKEMONTOWER6F_CHANNELER2` | `OPP_CHANNELER` 20 | Gastly 24 |
| `POKEMONTOWER6F_CHANNELER3` | `OPP_CHANNELER` 21 | Gastly 24 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `POKEMONTOWER6F_CHANNELER1` | 3 | `EVENT_BEAT_POKEMONTOWER_6_TRAINER_0` | [`PokemonTower6FChanneler1BattleText`](PokemonTower6F.md#pokemontower6fchanneler1battletext) | [`PokemonTower6FChanneler1EndBattleText`](PokemonTower6F.md#pokemontower6fchanneler1endbattletext) | [`PokemonTower6FChanneler1AfterBattleText`](PokemonTower6F.md#pokemontower6fchanneler1afterbattletext) |
| `POKEMONTOWER6F_CHANNELER2` | 3 | `EVENT_BEAT_POKEMONTOWER_6_TRAINER_1` | [`PokemonTower6FChanneler2BattleText`](PokemonTower6F.md#pokemontower6fchanneler2battletext) | [`PokemonTower6FChanneler2EndBattleText`](PokemonTower6F.md#pokemontower6fchanneler2endbattletext) | [`PokemonTower6FChanneler2AfterBattleText`](PokemonTower6F.md#pokemontower6fchanneler2afterbattletext) |
| `POKEMONTOWER6F_CHANNELER3` | 2 | `EVENT_BEAT_POKEMONTOWER_6_TRAINER_2` | [`PokemonTower6FChanneler3BattleText`](PokemonTower6F.md#pokemontower6fchanneler3battletext) | [`PokemonTower6FChanneler3EndBattleText`](PokemonTower6F.md#pokemontower6fchanneler3endbattletext) | [`PokemonTower6FChanneler3AfterBattleText`](PokemonTower6F.md#pokemontower6fchanneler3afterbattletext) |

## Conditions et déroulement

### `scripts/PokemonTower6F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `PokemonTower6FDefaultScript` | 26–43 | Tester `EVENT_BEAT_GHOST_MAROWAK` → actif au départ : `CheckFightingMapTrainers` · Voir `PokemonTower6FMarowakCoords` · Tester la position → hors zone : `CheckFightingMapTrainers` · Texte [`_PokemonTower6FBeGoneText`](PokemonTower6F.md#pokemontower6fbegonetext) · Suite → `PokemonTower6FMarowakBattleScript` |
| `PokemonTower6FMarowakCoords` | 46–47 | Cases (10, 16) |
| `PokemonTower6FMarowakBattleScript` | 50–73 | Comparer `wIsInBattle` à `LOST_BATTLE` → égal : `PokemonTower6FSetDefaultScript` · Si non nul → `.did_not_defeat` · Activer `EVENT_BEAT_GHOST_MAROWAK` · Texte `PokemonTower6FMarowakDepartedText` · Suite → `PokemonTower6FDefaultScript` |
| `PokemonTower6FMarowakBattleScript.did_not_defeat` | 75–87 | Direction `PAD_RIGHT` · Activer `BIT_SCRIPTED_MOVEMENT_STATE` · Suite → `PokemonTower6FPlayerMovingScript` |
| `PokemonTower6TrainerHeader0` | 112 | `EVENT_BEAT_POKEMONTOWER_6_TRAINER_0` · portée 3 · ouverture, fin, après combat → [`_PokemonTower6FChanneler1BattleText`](PokemonTower6F.md#pokemontower6fchanneler1battletext) / [`_PokemonTower6FChanneler1EndBattleText`](PokemonTower6F.md#pokemontower6fchanneler1endbattletext) / [`_PokemonTower6FChanneler1AfterBattleText`](PokemonTower6F.md#pokemontower6fchanneler1afterbattletext) |
| `PokemonTower6TrainerHeader1` | 114 | `EVENT_BEAT_POKEMONTOWER_6_TRAINER_1` · portée 3 · ouverture, fin, après combat → [`_PokemonTower6FChanneler2BattleText`](PokemonTower6F.md#pokemontower6fchanneler2battletext) / [`_PokemonTower6FChanneler2EndBattleText`](PokemonTower6F.md#pokemontower6fchanneler2endbattletext) / [`_PokemonTower6FChanneler2AfterBattleText`](PokemonTower6F.md#pokemontower6fchanneler2afterbattletext) |
| `PokemonTower6TrainerHeader2` | 116–117 | `EVENT_BEAT_POKEMONTOWER_6_TRAINER_2` · portée 2 · ouverture, fin, après combat → [`_PokemonTower6FChanneler3BattleText`](PokemonTower6F.md#pokemontower6fchanneler3battletext) / [`_PokemonTower6FChanneler3EndBattleText`](PokemonTower6F.md#pokemontower6fchanneler3endbattletext) / [`_PokemonTower6FChanneler3AfterBattleText`](PokemonTower6F.md#pokemontower6fchanneler3afterbattletext) |
| `PokemonTower6FMarowakDepartedText` | 138–148 | Texte [`_PokemonTower6FGhostWasCubonesMotherText`](PokemonTower6F.md#pokemontower6fghostwascubonesmothertext) · Texte [`_PokemonTower6FSoulWasCalmedText`](PokemonTower6F.md#pokemontower6fsoulwascalmedtext) |

## Dialogues anglais

### PokemonTower6FGhostWasCubonesMotherText

`_PokemonTower6FGhostWasCubonesMotherText` · [text/PokemonTower6F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower6F.asm#L1) · `PokemonTower6FGhostWasCubonesMotherText`

~~~text
The GHOST was the
restless soul of
CUBONE's mother!
~~~

### PokemonTower6FSoulWasCalmedText

`_PokemonTower6FSoulWasCalmedText` · [text/PokemonTower6F.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower6F.asm#L7) · `PokemonTower6FSoulWasCalmedText`

~~~text
The mother's soul
was calmed.

It departed to
the afterlife!
~~~

### PokemonTower6FChanneler1BattleText

`_PokemonTower6FChanneler1BattleText` · [text/PokemonTower6F.asm:15](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower6F.asm#L15) · `PokemonTower6FChanneler1BattleText`

~~~text
Give...me...
blood...
~~~

### PokemonTower6FChanneler1EndBattleText

`_PokemonTower6FChanneler1EndBattleText` · [text/PokemonTower6F.asm:20](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower6F.asm#L20) · `PokemonTower6FChanneler1EndBattleText`

~~~text
Groan!
~~~

### PokemonTower6FChanneler1AfterBattleText

`_PokemonTower6FChanneler1AfterBattleText` · [text/PokemonTower6F.asm:24](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower6F.asm#L24) · `PokemonTower6FChanneler1AfterBattleText`

~~~text
I feel anemic and
weak...
~~~

### PokemonTower6FChanneler2BattleText

`_PokemonTower6FChanneler2BattleText` · [text/PokemonTower6F.asm:29](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower6F.asm#L29) · `PokemonTower6FChanneler2BattleText`

~~~text
Urff... Kwaah!
~~~

### PokemonTower6FChanneler2EndBattleText

`_PokemonTower6FChanneler2EndBattleText` · [text/PokemonTower6F.asm:33](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower6F.asm#L33) · `PokemonTower6FChanneler2EndBattleText`

~~~text
Some-
thing fell out!
~~~

### PokemonTower6FChanneler2AfterBattleText

`_PokemonTower6FChanneler2AfterBattleText` · [text/PokemonTower6F.asm:38](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower6F.asm#L38) · `PokemonTower6FChanneler2AfterBattleText`

~~~text
Hair didn't fall
out! It was an
evil spirit!
~~~

### PokemonTower6FChanneler3BattleText

`_PokemonTower6FChanneler3BattleText` · [text/PokemonTower6F.asm:44](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower6F.asm#L44) · `PokemonTower6FChanneler3BattleText`

~~~text
Ke..ke...ke...
ke..ke...ke!!
~~~

### PokemonTower6FChanneler3EndBattleText

`_PokemonTower6FChanneler3EndBattleText` · [text/PokemonTower6F.asm:49](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower6F.asm#L49) · `PokemonTower6FChanneler3EndBattleText`

~~~text
Keee!
~~~

### PokemonTower6FChanneler3AfterBattleText

`_PokemonTower6FChanneler3AfterBattleText` · [text/PokemonTower6F.asm:53](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower6F.asm#L53) · `PokemonTower6FChanneler3AfterBattleText`

~~~text
What's going on
here?
~~~

### PokemonTower6FBeGoneText

`_PokemonTower6FBeGoneText` · [text/PokemonTower6F.asm:58](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower6F.asm#L58) · `PokemonTower6FBeGoneText`

~~~text
Be gone...
Intruders...
~~~

## Accès et passages

Sources · `data/maps/objects/PokemonTower6F.asm` et `data/maps/headers/PokemonTower6F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 18, 9 | [PokemonTower5F](PokemonTower5F.md) | 2 |
| 2 | 9, 16 | [PokemonTower7F](PokemonTower7F.md) | 1 |

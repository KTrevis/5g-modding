# PokemonTower3F

[Lavanville](../lavanville.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 12, 3 | `POKEMONTOWER3F_CHANNELER1` | Fixe, ouest | `TEXT_POKEMONTOWER3F_CHANNELER1` | `PokemonTower3FChanneler1Text` |
| 9, 8 | `POKEMONTOWER3F_CHANNELER2` | Fixe, sud | `TEXT_POKEMONTOWER3F_CHANNELER2` | `PokemonTower3FChanneler2Text` |
| 10, 13 | `POKEMONTOWER3F_CHANNELER3` | Fixe, sud | `TEXT_POKEMONTOWER3F_CHANNELER3` | `PokemonTower3FChanneler3Text` |
| 12, 1 | `POKEMONTOWER3F_ESCAPE_ROPE` · visible au départ (`TOGGLE_POKEMON_TOWER_3F_ITEM`) · objet `ESCAPE_ROPE` | Fixe, sans direction imposée | `TEXT_POKEMONTOWER3F_ESCAPE_ROPE` | `PickUpItemText` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `POKEMONTOWER3F_CHANNELER1` | `OPP_CHANNELER` 5 | Gastly 23 |
| `POKEMONTOWER3F_CHANNELER2` | `OPP_CHANNELER` 6 | Gastly 24 |
| `POKEMONTOWER3F_CHANNELER3` | `OPP_CHANNELER` 8 | Gastly 22 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `POKEMONTOWER3F_CHANNELER1` | 2 | `EVENT_BEAT_POKEMONTOWER_3_TRAINER_0` | [`PokemonTower3FChanneler1BattleText`](PokemonTower3F.md#pokemontower3fchanneler1battletext) | [`PokemonTower3FChanneler1EndBattleText`](PokemonTower3F.md#pokemontower3fchanneler1endbattletext) | [`PokemonTower3FChanneler1AfterBattleText`](PokemonTower3F.md#pokemontower3fchanneler1afterbattletext) |
| `POKEMONTOWER3F_CHANNELER2` | 3 | `EVENT_BEAT_POKEMONTOWER_3_TRAINER_1` | [`PokemonTower3FChanneler2BattleText`](PokemonTower3F.md#pokemontower3fchanneler2battletext) | [`PokemonTower3FChanneler2EndBattleText`](PokemonTower3F.md#pokemontower3fchanneler2endbattletext) | [`PokemonTower3FChanneler2AfterBattleText`](PokemonTower3F.md#pokemontower3fchanneler2afterbattletext) |
| `POKEMONTOWER3F_CHANNELER3` | 2 | `EVENT_BEAT_POKEMONTOWER_3_TRAINER_2` | [`PokemonTower3FChanneler3BattleText`](PokemonTower3F.md#pokemontower3fchanneler3battletext) | [`PokemonTower3FChanneler3EndBattleText`](PokemonTower3F.md#pokemontower3fchanneler3endbattletext) | [`PokemonTower3FChanneler3AfterBattleText`](PokemonTower3F.md#pokemontower3fchanneler3afterbattletext) |

## Conditions et déroulement

### `scripts/PokemonTower3F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `PokemonTower3TrainerHeader0` | 26 | `EVENT_BEAT_POKEMONTOWER_3_TRAINER_0` · portée 2 · ouverture, fin, après combat → [`_PokemonTower3FChanneler1BattleText`](PokemonTower3F.md#pokemontower3fchanneler1battletext) / [`_PokemonTower3FChanneler1EndBattleText`](PokemonTower3F.md#pokemontower3fchanneler1endbattletext) / [`_PokemonTower3FChanneler1AfterBattleText`](PokemonTower3F.md#pokemontower3fchanneler1afterbattletext) |
| `PokemonTower3TrainerHeader1` | 28 | `EVENT_BEAT_POKEMONTOWER_3_TRAINER_1` · portée 3 · ouverture, fin, après combat → [`_PokemonTower3FChanneler2BattleText`](PokemonTower3F.md#pokemontower3fchanneler2battletext) / [`_PokemonTower3FChanneler2EndBattleText`](PokemonTower3F.md#pokemontower3fchanneler2endbattletext) / [`_PokemonTower3FChanneler2AfterBattleText`](PokemonTower3F.md#pokemontower3fchanneler2afterbattletext) |
| `PokemonTower3TrainerHeader2` | 30–31 | `EVENT_BEAT_POKEMONTOWER_3_TRAINER_2` · portée 2 · ouverture, fin, après combat → [`_PokemonTower3FChanneler3BattleText`](PokemonTower3F.md#pokemontower3fchanneler3battletext) / [`_PokemonTower3FChanneler3EndBattleText`](PokemonTower3F.md#pokemontower3fchanneler3endbattletext) / [`_PokemonTower3FChanneler3AfterBattleText`](PokemonTower3F.md#pokemontower3fchanneler3afterbattletext) |

## Dialogues anglais

### PokemonTower3FChanneler1BattleText

`_PokemonTower3FChanneler1BattleText` · [text/PokemonTower3F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower3F.asm#L1) · `PokemonTower3FChanneler1BattleText`

~~~text
Urrg...Awaa...
Huhu...graa..
~~~

### PokemonTower3FChanneler1EndBattleText

`_PokemonTower3FChanneler1EndBattleText` · [text/PokemonTower3F.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower3F.asm#L6) · `PokemonTower3FChanneler1EndBattleText`

~~~text
Hwa!
I'm saved!
~~~

### PokemonTower3FChanneler1AfterBattleText

`_PokemonTower3FChanneler1AfterBattleText` · [text/PokemonTower3F.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower3F.asm#L11) · `PokemonTower3FChanneler1AfterBattleText`

~~~text
The GHOSTs can be
identified by the
SILPH SCOPE.
~~~

### PokemonTower3FChanneler2BattleText

`_PokemonTower3FChanneler2BattleText` · [text/PokemonTower3F.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower3F.asm#L17) · `PokemonTower3FChanneler2BattleText`

~~~text
Kekeke....
Kwaaah!
~~~

### PokemonTower3FChanneler2EndBattleText

`_PokemonTower3FChanneler2EndBattleText` · [text/PokemonTower3F.asm:22](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower3F.asm#L22) · `PokemonTower3FChanneler2EndBattleText`

~~~text
Hmm?
What am I doing?
~~~

### PokemonTower3FChanneler2AfterBattleText

`_PokemonTower3FChanneler2AfterBattleText` · [text/PokemonTower3F.asm:27](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower3F.asm#L27) · `PokemonTower3FChanneler2AfterBattleText`

~~~text
Sorry! I was
possessed!
~~~

### PokemonTower3FChanneler3BattleText

`_PokemonTower3FChanneler3BattleText` · [text/PokemonTower3F.asm:32](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower3F.asm#L32) · `PokemonTower3FChanneler3BattleText`

~~~text
Be gone!
Evil spirit!
~~~

### PokemonTower3FChanneler3EndBattleText

`_PokemonTower3FChanneler3EndBattleText` · [text/PokemonTower3F.asm:37](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower3F.asm#L37) · `PokemonTower3FChanneler3EndBattleText`

~~~text
Whew!
The spirit left!
~~~

### PokemonTower3FChanneler3AfterBattleText

`_PokemonTower3FChanneler3AfterBattleText` · [text/PokemonTower3F.asm:42](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower3F.asm#L42) · `PokemonTower3FChanneler3AfterBattleText`

~~~text
My friends were
possessed too!
~~~

## Accès et passages

Sources · `data/maps/objects/PokemonTower3F.asm` et `data/maps/headers/PokemonTower3F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 9 | [PokemonTower2F](PokemonTower2F.md) | 1 |
| 2 | 18, 9 | [PokemonTower4F](PokemonTower4F.md) | 2 |

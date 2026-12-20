# PokemonTower5F

[Lavanville](../lavanville.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 12, 8 | `POKEMONTOWER5F_CHANNELER1` | Fixe, sans direction imposée | `TEXT_POKEMONTOWER5F_CHANNELER1` | [`PokemonTower5FChanneler1Text`](PokemonTower5F.md#pokemontower5fchanneler1text) |
| 17, 7 | `POKEMONTOWER5F_CHANNELER2` | Fixe, ouest | `TEXT_POKEMONTOWER5F_CHANNELER2` | `PokemonTower5FChanneler2Text` |
| 14, 3 | `POKEMONTOWER5F_CHANNELER3` | Fixe, ouest | `TEXT_POKEMONTOWER5F_CHANNELER3` | `PokemonTower5FChanneler3Text` |
| 6, 10 | `POKEMONTOWER5F_CHANNELER4` | Fixe, est | `TEXT_POKEMONTOWER5F_CHANNELER4` | `PokemonTower5FChanneler4Text` |
| 9, 16 | `POKEMONTOWER5F_CHANNELER5` | Fixe, est | `TEXT_POKEMONTOWER5F_CHANNELER5` | `PokemonTower5FChanneler5Text` |
| 6, 14 | `POKEMONTOWER5F_NUGGET` · visible au départ (`TOGGLE_POKEMON_TOWER_5F_ITEM`) · objet `NUGGET` | Fixe, sans direction imposée | `TEXT_POKEMONTOWER5F_NUGGET` | `PickUpItemText` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `POKEMONTOWER5F_CHANNELER2` | `OPP_CHANNELER` 14 | Haunter 23 |
| `POKEMONTOWER5F_CHANNELER3` | `OPP_CHANNELER` 16 | Gastly 22 |
| `POKEMONTOWER5F_CHANNELER4` | `OPP_CHANNELER` 17 | Gastly 24 |
| `POKEMONTOWER5F_CHANNELER5` | `OPP_CHANNELER` 18 | Haunter 22 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `POKEMONTOWER5F_CHANNELER2` | 2 | `EVENT_BEAT_POKEMONTOWER_5_TRAINER_0` | [`PokemonTower5FChanneler2BattleText`](PokemonTower5F.md#pokemontower5fchanneler2battletext) | [`PokemonTower5FChanneler2EndBattleText`](PokemonTower5F.md#pokemontower5fchanneler2endbattletext) | [`PokemonTower5FChanneler2AfterBattleText`](PokemonTower5F.md#pokemontower5fchanneler2afterbattletext) |
| `POKEMONTOWER5F_CHANNELER3` | 3 | `EVENT_BEAT_POKEMONTOWER_5_TRAINER_1` | [`PokemonTower5FChanneler3BattleText`](PokemonTower5F.md#pokemontower5fchanneler3battletext) | [`PokemonTower5FChanneler3EndBattleText`](PokemonTower5F.md#pokemontower5fchanneler3endbattletext) | [`PokemonTower5FChanneler3AfterBattleText`](PokemonTower5F.md#pokemontower5fchanneler3afterbattletext) |
| `POKEMONTOWER5F_CHANNELER4` | 2 | `EVENT_BEAT_POKEMONTOWER_5_TRAINER_2` | [`PokemonTower5FChanneler4BattleText`](PokemonTower5F.md#pokemontower5fchanneler4battletext) | [`PokemonTower5FChanneler4EndBattleText`](PokemonTower5F.md#pokemontower5fchanneler4endbattletext) | [`PokemonTower5FChanneler4AfterBattleText`](PokemonTower5F.md#pokemontower5fchanneler4afterbattletext) |
| `POKEMONTOWER5F_CHANNELER5` | 2 | `EVENT_BEAT_POKEMONTOWER_5_TRAINER_3` | [`PokemonTower5FChanneler5BattleText`](PokemonTower5F.md#pokemontower5fchanneler5battletext) | [`PokemonTower5FChanneler5EndBattleText`](PokemonTower5F.md#pokemontower5fchanneler5endbattletext) | [`PokemonTower5FChanneler5AfterBattleText`](PokemonTower5F.md#pokemontower5fchanneler5afterbattletext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 4, 12 | `HiddenItems` | `ELIXER` |

## Conditions et déroulement

### `scripts/PokemonTower5F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `PokemonTower5FDefaultScript` | 17–23 | Voir `PokemonTower5FPurifiedZoneCoords` · Tester la position → sur la zone : `.in_purified_zone` · Effacer `BIT_NO_BATTLES` · Effacer `EVENT_IN_PURIFIED_ZONE` |
| `PokemonTower5FDefaultScript.in_purified_zone` | 25–43 | Tester puis activer `EVENT_IN_PURIFIED_ZONE` → actif au départ : retour · Activer `BIT_NO_BATTLES` · Soigner l’équipe · Texte [`_PokemonTower5FPurifiedZoneText`](PokemonTower5F.md#pokemontower5fpurifiedzonetext) |
| `PokemonTower5FPurifiedZoneCoords` | 46–50 | Cases (10, 8), (11, 8), (10, 9), (11, 9) |
| `PokemonTower5TrainerHeader0` | 65 | `EVENT_BEAT_POKEMONTOWER_5_TRAINER_0` · portée 2 · ouverture, fin, après combat → [`_PokemonTower5FChanneler2BattleText`](PokemonTower5F.md#pokemontower5fchanneler2battletext) / [`_PokemonTower5FChanneler2EndBattleText`](PokemonTower5F.md#pokemontower5fchanneler2endbattletext) / [`_PokemonTower5FChanneler2AfterBattleText`](PokemonTower5F.md#pokemontower5fchanneler2afterbattletext) |
| `PokemonTower5TrainerHeader1` | 67 | `EVENT_BEAT_POKEMONTOWER_5_TRAINER_1` · portée 3 · ouverture, fin, après combat → [`_PokemonTower5FChanneler3BattleText`](PokemonTower5F.md#pokemontower5fchanneler3battletext) / [`_PokemonTower5FChanneler3EndBattleText`](PokemonTower5F.md#pokemontower5fchanneler3endbattletext) / [`_PokemonTower5FChanneler3AfterBattleText`](PokemonTower5F.md#pokemontower5fchanneler3afterbattletext) |
| `PokemonTower5TrainerHeader2` | 69 | `EVENT_BEAT_POKEMONTOWER_5_TRAINER_2` · portée 2 · ouverture, fin, après combat → [`_PokemonTower5FChanneler4BattleText`](PokemonTower5F.md#pokemontower5fchanneler4battletext) / [`_PokemonTower5FChanneler4EndBattleText`](PokemonTower5F.md#pokemontower5fchanneler4endbattletext) / [`_PokemonTower5FChanneler4AfterBattleText`](PokemonTower5F.md#pokemontower5fchanneler4afterbattletext) |
| `PokemonTower5TrainerHeader3` | 71–72 | `EVENT_BEAT_POKEMONTOWER_5_TRAINER_3` · portée 2 · ouverture, fin, après combat → [`_PokemonTower5FChanneler5BattleText`](PokemonTower5F.md#pokemontower5fchanneler5battletext) / [`_PokemonTower5FChanneler5EndBattleText`](PokemonTower5F.md#pokemontower5fchanneler5endbattletext) / [`_PokemonTower5FChanneler5AfterBattleText`](PokemonTower5F.md#pokemontower5fchanneler5afterbattletext) |

## Dialogues anglais

### PokemonTower5FChanneler1Text

`_PokemonTower5FChanneler1Text` · [text/PokemonTower5F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower5F.asm#L1) · `PokemonTower5FChanneler1Text`

~~~text
Come, child! I
sealed this space
with white magic!

You can rest here!
~~~

### PokemonTower5FChanneler2BattleText

`_PokemonTower5FChanneler2BattleText` · [text/PokemonTower5F.asm:9](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower5F.asm#L9) · `PokemonTower5FChanneler2BattleText`

~~~text
Give...me...
your...soul...
~~~

### PokemonTower5FChanneler2EndBattleText

`_PokemonTower5FChanneler2EndBattleText` · [text/PokemonTower5F.asm:14](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower5F.asm#L14) · `PokemonTower5FChanneler2EndBattleText`

~~~text
Gasp!
~~~

### PokemonTower5FChanneler2AfterBattleText

`_PokemonTower5FChanneler2AfterBattleText` · [text/PokemonTower5F.asm:18](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower5F.asm#L18) · `PokemonTower5FChanneler2AfterBattleText`

~~~text
I was under
possession!
~~~

### PokemonTower5FChanneler3BattleText

`_PokemonTower5FChanneler3BattleText` · [text/PokemonTower5F.asm:23](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower5F.asm#L23) · `PokemonTower5FChanneler3BattleText`

~~~text
You...shall...
join...us...
~~~

### PokemonTower5FChanneler3EndBattleText

`_PokemonTower5FChanneler3EndBattleText` · [text/PokemonTower5F.asm:28](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower5F.asm#L28) · `PokemonTower5FChanneler3EndBattleText`

~~~text
What
a nightmare!
~~~

### PokemonTower5FChanneler3AfterBattleText

`_PokemonTower5FChanneler3AfterBattleText` · [text/PokemonTower5F.asm:33](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower5F.asm#L33) · `PokemonTower5FChanneler3AfterBattleText`

~~~text
I was possessed!
~~~

### PokemonTower5FChanneler4BattleText

`_PokemonTower5FChanneler4BattleText` · [text/PokemonTower5F.asm:37](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower5F.asm#L37) · `PokemonTower5FChanneler4BattleText`

~~~text
Zombies!
~~~

### PokemonTower5FChanneler4EndBattleText

`_PokemonTower5FChanneler4EndBattleText` · [text/PokemonTower5F.asm:41](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower5F.asm#L41) · `PokemonTower5FChanneler4EndBattleText`

~~~text
Ha?
~~~

### PokemonTower5FChanneler4AfterBattleText

`_PokemonTower5FChanneler4AfterBattleText` · [text/PokemonTower5F.asm:45](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower5F.asm#L45) · `PokemonTower5FChanneler4AfterBattleText`

~~~text
I regained my
senses!
~~~

### PokemonTower5FChanneler5BattleText

`_PokemonTower5FChanneler5BattleText` · [text/PokemonTower5F.asm:50](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower5F.asm#L50) · `PokemonTower5FChanneler5BattleText`

~~~text
Urgah...
Urff....
~~~

### PokemonTower5FChanneler5EndBattleText

`_PokemonTower5FChanneler5EndBattleText` · [text/PokemonTower5F.asm:55](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower5F.asm#L55) · `PokemonTower5FChanneler5EndBattleText`

~~~text
Whoo!
~~~

### PokemonTower5FChanneler5AfterBattleText

`_PokemonTower5FChanneler5AfterBattleText` · [text/PokemonTower5F.asm:59](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower5F.asm#L59) · `PokemonTower5FChanneler5AfterBattleText`

~~~text
I fell to evil
spirits despite
my training!
~~~

### PokemonTower5FPurifiedZoneText

`_PokemonTower5FPurifiedZoneText` · [text/PokemonTower5F.asm:65](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower5F.asm#L65) · `PokemonTower5FPurifiedZoneText`

~~~text
Entered purified,
protected zone!

<PLAYER>'s POKéMON
are fully healed!
~~~

## Accès et passages

Sources · `data/maps/objects/PokemonTower5F.asm` et `data/maps/headers/PokemonTower5F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 9 | [PokemonTower4F](PokemonTower4F.md) | 1 |
| 2 | 18, 9 | [PokemonTower6F](PokemonTower6F.md) | 1 |

# Route18

[Vers Parmanie](../routes-12-18.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 43, 7 | Décor | — | `TEXT_ROUTE18_SIGN` | [`Route18SignText`](Route18.md#route18signtext) |
| 33, 5 | Décor | — | `TEXT_ROUTE18_CYCLING_ROAD_SIGN` | [`Route18CyclingRoadSignText`](Route18.md#route18cyclingroadsigntext) |
| 36, 11 | `ROUTE18_COOLTRAINER_M1` | Fixe, est | `TEXT_ROUTE18_COOLTRAINER_M1` | `Route18CooltrainerM1Text` |
| 40, 15 | `ROUTE18_COOLTRAINER_M2` | Fixe, ouest | `TEXT_ROUTE18_COOLTRAINER_M2` | `Route18CooltrainerM2Text` |
| 42, 13 | `ROUTE18_COOLTRAINER_M3` | Fixe, ouest | `TEXT_ROUTE18_COOLTRAINER_M3` | `Route18CooltrainerM3Text` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `ROUTE18_COOLTRAINER_M1` | `OPP_BIRD_KEEPER` 8 | Spearow 29, Fearow 29 |
| `ROUTE18_COOLTRAINER_M2` | `OPP_BIRD_KEEPER` 9 | Dodrio 34 |
| `ROUTE18_COOLTRAINER_M3` | `OPP_BIRD_KEEPER` 10 | Spearow 26, Spearow 26, Fearow 26, Spearow 26 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `ROUTE18_COOLTRAINER_M1` | 3 | `EVENT_BEAT_ROUTE_18_TRAINER_0` | [`Route18CooltrainerM1BattleText`](Route18.md#route18cooltrainerm1battletext) | [`Route18CooltrainerM1EndBattleText`](Route18.md#route18cooltrainerm1endbattletext) | [`Route18CooltrainerM1AfterBattleText`](Route18.md#route18cooltrainerm1afterbattletext) |
| `ROUTE18_COOLTRAINER_M2` | 3 | `EVENT_BEAT_ROUTE_18_TRAINER_1` | [`Route18CooltrainerM2BattleText`](Route18.md#route18cooltrainerm2battletext) | [`Route18CooltrainerM2EndBattleText`](Route18.md#route18cooltrainerm2endbattletext) | [`Route18CooltrainerM2AfterBattleText`](Route18.md#route18cooltrainerm2afterbattletext) |
| `ROUTE18_COOLTRAINER_M3` | 4 | `EVENT_BEAT_ROUTE_18_TRAINER_2` | [`Route18CooltrainerM3BattleText`](Route18.md#route18cooltrainerm3battletext) | [`Route18CooltrainerM3EndBattleText`](Route18.md#route18cooltrainerm3endbattletext) | [`Route18CooltrainerM3AfterBattleText`](Route18.md#route18cooltrainerm3afterbattletext) |

## Conditions et déroulement

### `scripts/Route18.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `Route18TrainerHeader0` | 27 | `EVENT_BEAT_ROUTE_18_TRAINER_0` · portée 3 · ouverture, fin, après combat → [`_Route18CooltrainerM1BattleText`](Route18.md#route18cooltrainerm1battletext) / [`_Route18CooltrainerM1EndBattleText`](Route18.md#route18cooltrainerm1endbattletext) / [`_Route18CooltrainerM1AfterBattleText`](Route18.md#route18cooltrainerm1afterbattletext) |
| `Route18TrainerHeader1` | 29 | `EVENT_BEAT_ROUTE_18_TRAINER_1` · portée 3 · ouverture, fin, après combat → [`_Route18CooltrainerM2BattleText`](Route18.md#route18cooltrainerm2battletext) / [`_Route18CooltrainerM2EndBattleText`](Route18.md#route18cooltrainerm2endbattletext) / [`_Route18CooltrainerM2AfterBattleText`](Route18.md#route18cooltrainerm2afterbattletext) |
| `Route18TrainerHeader2` | 31–32 | `EVENT_BEAT_ROUTE_18_TRAINER_2` · portée 4 · ouverture, fin, après combat → [`_Route18CooltrainerM3BattleText`](Route18.md#route18cooltrainerm3battletext) / [`_Route18CooltrainerM3EndBattleText`](Route18.md#route18cooltrainerm3endbattletext) / [`_Route18CooltrainerM3AfterBattleText`](Route18.md#route18cooltrainerm3afterbattletext) |

## Dialogues anglais

### Route18CooltrainerM1BattleText

`_Route18CooltrainerM1BattleText` · [text/Route18.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route18.asm#L1) · `Route18CooltrainerM1BattleText`

~~~text
I always check
every grassy area
for new POKéMON.
~~~

### Route18CooltrainerM1EndBattleText

`_Route18CooltrainerM1EndBattleText` · [text/Route18.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route18.asm#L7) · `Route18CooltrainerM1EndBattleText`

~~~text
Tch!
~~~

### Route18CooltrainerM1AfterBattleText

`_Route18CooltrainerM1AfterBattleText` · [text/Route18.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route18.asm#L11) · `Route18CooltrainerM1AfterBattleText`

~~~text
I wish I had a
BIKE!
~~~

### Route18CooltrainerM2BattleText

`_Route18CooltrainerM2BattleText` · [text/Route18.asm:16](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route18.asm#L16) · `Route18CooltrainerM2BattleText`

~~~text
Kurukkoo!
How do you like
my bird call?
~~~

### Route18CooltrainerM2EndBattleText

`_Route18CooltrainerM2EndBattleText` · [text/Route18.asm:22](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route18.asm#L22) · `Route18CooltrainerM2EndBattleText`

~~~text
I
had to bug you!
~~~

### Route18CooltrainerM2AfterBattleText

`_Route18CooltrainerM2AfterBattleText` · [text/Route18.asm:27](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route18.asm#L27) · `Route18CooltrainerM2AfterBattleText`

~~~text
I also collect sea
POKéMON on
weekends!
~~~

### Route18CooltrainerM3BattleText

`_Route18CooltrainerM3BattleText` · [text/Route18.asm:33](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route18.asm#L33) · `Route18CooltrainerM3BattleText`

~~~text
This is my turf!
Get out of here!
~~~

### Route18CooltrainerM3EndBattleText

`_Route18CooltrainerM3EndBattleText` · [text/Route18.asm:38](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route18.asm#L38) · `Route18CooltrainerM3EndBattleText`

~~~text
Darn!
~~~

### Route18CooltrainerM3AfterBattleText

`_Route18CooltrainerM3AfterBattleText` · [text/Route18.asm:42](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route18.asm#L42) · `Route18CooltrainerM3AfterBattleText`

~~~text
This is my fave
POKéMON hunting
area!
~~~

### Route18SignText

`_Route18SignText` · [text/Route18.asm:48](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route18.asm#L48) · `Route18SignText`

~~~text
ROUTE 18
CELADON CITY -
FUCHSIA CITY
~~~

### Route18CyclingRoadSignText

`_Route18CyclingRoadSignText` · [text/Route18.asm:54](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route18.asm#L54) · `Route18CyclingRoadSignText`

~~~text
CYCLING ROAD
No pedestrians
permitted!
~~~

## Accès et passages

Sources · `data/maps/objects/Route18.asm` et `data/maps/headers/Route18.asm`

Nord → [Route17](Route17.md) · Est → [FuchsiaCity](FuchsiaCity.md)

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 33, 8 | [Route18Gate1F](Route18Gate1F.md) | 1 |
| 2 | 33, 9 | [Route18Gate1F](Route18Gate1F.md) | 2 |
| 3 | 40, 8 | [Route18Gate1F](Route18Gate1F.md) | 3 |
| 4 | 40, 9 | [Route18Gate1F](Route18Gate1F.md) | 4 |

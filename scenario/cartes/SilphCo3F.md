# SilphCo3F

[Safrania](../safrania.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 24, 8 | `SILPHCO3F_SILPH_WORKER_M` | Fixe, sans direction imposée | `TEXT_SILPHCO3F_SILPH_WORKER_M` | [`SilphCo3FSilphWorkerMText`](SilphCo3F.md#silphco3fsilphworkermwhatshouldidotext) |
| 20, 7 | `SILPHCO3F_ROCKET` · visible au départ (`TOGGLE_SILPH_CO_3F_1`) | Fixe, ouest | `TEXT_SILPHCO3F_ROCKET` | `SilphCo3FRocketText` |
| 7, 9 | `SILPHCO3F_SCIENTIST` · visible au départ (`TOGGLE_SILPH_CO_3F_2`) | Fixe, sud | `TEXT_SILPHCO3F_SCIENTIST` | `SilphCo3FScientistText` |
| 8, 5 | `SILPHCO3F_HYPER_POTION` · visible au départ (`TOGGLE_SILPH_CO_3F_ITEM`) · objet `HYPER_POTION` | Fixe, sans direction imposée | `TEXT_SILPHCO3F_HYPER_POTION` | `PickUpItemText` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `SILPHCO3F_ROCKET` | `OPP_ROCKET` 25 | Raticate 28, Hypno 28, Raticate 28 |
| `SILPHCO3F_SCIENTIST` | `OPP_SCIENTIST` 4 | Electrode 29, Weezing 29 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `SILPHCO3F_ROCKET` | 2 | `EVENT_BEAT_SILPH_CO_3F_TRAINER_0` | [`SilphCo3FRocketBattleText`](SilphCo3F.md#silphco3frocketbattletext) | [`SilphCo3FRocketEndBattleText`](SilphCo3F.md#silphco3frocketendbattletext) | [`SilphCo3FRocketAfterBattleText`](SilphCo3F.md#silphco3frocketafterbattletext) |
| `SILPHCO3F_SCIENTIST` | 3 | `EVENT_BEAT_SILPH_CO_3F_TRAINER_1` | [`SilphCo3FScientistBattleText`](SilphCo3F.md#silphco3fscientistbattletext) | [`SilphCo3FScientistEndBattleText`](SilphCo3F.md#silphco3fscientistendbattletext) | [`SilphCo3FScientistAfterBattleText`](SilphCo3F.md#silphco3fscientistafterbattletext) |

## Conditions et déroulement

### `scripts/SilphCo3F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `SilphCo3F_Script` | 2–9 | Vers `SilphCo3FGateCallbackScript` |
| `SilphCo3FGateCallbackScript` | 12–26 | Voir `.GateCoordinates` · Vers `SilphCo2F_SetCardKeyDoorYScript` · Vers `SilphCo3F_UnlockedDoorEventScript` · Tester `EVENT_SILPH_CO_3_UNLOCKED_DOOR1` → actif au départ : `.unlock_door1` · Modifier le décor |
| `SilphCo3FGateCallbackScript.unlock_door1` | 28–33 | Tester `EVENT_SILPH_CO_3_UNLOCKED_DOOR2` → actif au départ : retour · Modifier le décor |
| `SilphCo3FGateCallbackScript.GateCoordinates` | 36–38 | Cases (4, 4), (8, 4) |
| `SilphCo3F_UnlockedDoorEventScript` | 41–48 | Comparer à `$1` → différent : `.unlock_door1` · Activer `EVENT_SILPH_CO_3_UNLOCKED_DOOR1` |
| `SilphCo3F_UnlockedDoorEventScript.unlock_door1` | 50–51 | Activer `EVENT_SILPH_CO_3_UNLOCKED_DOOR2` |
| `SilphCo3TrainerHeader0` | 69 | `EVENT_BEAT_SILPH_CO_3F_TRAINER_0` · portée 2 · ouverture, fin, après combat → [`_SilphCo3FRocketBattleText`](SilphCo3F.md#silphco3frocketbattletext) / [`_SilphCo3FRocketEndBattleText`](SilphCo3F.md#silphco3frocketendbattletext) / [`_SilphCo3FRocketAfterBattleText`](SilphCo3F.md#silphco3frocketafterbattletext) |
| `SilphCo3TrainerHeader1` | 71–72 | `EVENT_BEAT_SILPH_CO_3F_TRAINER_1` · portée 3 · ouverture, fin, après combat → [`_SilphCo3FScientistBattleText`](SilphCo3F.md#silphco3fscientistbattletext) / [`_SilphCo3FScientistEndBattleText`](SilphCo3F.md#silphco3fscientistendbattletext) / [`_SilphCo3FScientistAfterBattleText`](SilphCo3F.md#silphco3fscientistafterbattletext) |
| [`SilphCo3FSilphWorkerMText`](SilphCo3F.md#silphco3fsilphworkermwhatshouldidotext) | 75–79 | Tester `EVENT_BEAT_SILPH_CO_GIOVANNI` · Texte [`_SilphCo3FSilphWorkerMYouSavedUsText`](SilphCo3F.md#silphco3fsilphworkermyousavedustext) · Texte [`_SilphCo3FSilphWorkerMWhatShouldIDoText`](SilphCo3F.md#silphco3fsilphworkermwhatshouldidotext) |

## Dialogues anglais

### SilphCo3FSilphWorkerMWhatShouldIDoText

`_SilphCo3FSilphWorkerMWhatShouldIDoText` · [text/SilphCo3F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo3F.asm#L1) · `SilphCo3FSilphWorkerMText.WhatShouldIDoText`

~~~text
I work for SILPH.
What should I do?
~~~

### SilphCo3FSilphWorkerMYouSavedUsText

`_SilphCo3FSilphWorkerMYouSavedUsText` · [text/SilphCo3F.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo3F.asm#L6) · `SilphCo3FSilphWorkerMText.YouSavedUsText`

~~~text
<PLAYER>! You and
your POKéMON
saved us!
~~~

### SilphCo3FRocketBattleText

`_SilphCo3FRocketBattleText` · [text/SilphCo3F.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo3F.asm#L12) · `SilphCo3FRocketBattleText`

~~~text
Quit messing with
us, kid!
~~~

### SilphCo3FRocketEndBattleText

`_SilphCo3FRocketEndBattleText` · [text/SilphCo3F.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo3F.asm#L17) · `SilphCo3FRocketEndBattleText`

~~~text
I give
up!
~~~

### SilphCo3FRocketAfterBattleText

`_SilphCo3FRocketAfterBattleText` · [text/SilphCo3F.asm:22](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo3F.asm#L22) · `SilphCo3FRocketAfterBattleText`

~~~text
A hint? You can
open doors with a
CARD KEY!
~~~

### SilphCo3FScientistBattleText

`_SilphCo3FScientistBattleText` · [text/SilphCo3F.asm:28](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo3F.asm#L28) · `SilphCo3FScientistBattleText`

~~~text
I support TEAM
ROCKET more than
I support SILPH!
~~~

### SilphCo3FScientistEndBattleText

`_SilphCo3FScientistEndBattleText` · [text/SilphCo3F.asm:34](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo3F.asm#L34) · `SilphCo3FScientistEndBattleText`

~~~text
You
really got me!
~~~

### SilphCo3FScientistAfterBattleText

`_SilphCo3FScientistAfterBattleText` · [text/SilphCo3F.asm:39](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo3F.asm#L39) · `SilphCo3FScientistAfterBattleText`

~~~text
Humph...

TEAM ROCKET said
that if I helped
them, they'd let
me study POKéMON!
~~~

## Accès et passages

Sources · `data/maps/objects/SilphCo3F.asm` et `data/maps/headers/SilphCo3F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 26, 0 | [SilphCo2F](SilphCo2F.md) | 2 |
| 2 | 24, 0 | [SilphCo4F](SilphCo4F.md) | 1 |
| 3 | 20, 0 | [SilphCoElevator](SilphCoElevator.md) | 1 |
| 4 | 23, 11 | [SilphCo3F](SilphCo3F.md) | 10 |
| 5 | 3, 3 | [SilphCo5F](SilphCo5F.md) | 6 |
| 6 | 3, 15 | [SilphCo5F](SilphCo5F.md) | 7 |
| 7 | 27, 3 | [SilphCo2F](SilphCo2F.md) | 4 |
| 8 | 3, 11 | [SilphCo9F](SilphCo9F.md) | 4 |
| 9 | 11, 11 | [SilphCo7F](SilphCo7F.md) | 5 |
| 10 | 27, 15 | [SilphCo3F](SilphCo3F.md) | 4 |

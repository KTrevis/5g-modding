# SilphCo8F

[Safrania](../safrania.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 4, 2 | `SILPHCO8F_SILPH_WORKER_M` | Fixe, sans direction imposée | `TEXT_SILPHCO8F_SILPH_WORKER_M` | [`SilphCo8FSilphWorkerMText`](SilphCo8F.md#silphco8fsilphworkermsilphisfinishedtext) |
| 19, 2 | `SILPHCO8F_ROCKET1` · visible au départ (`TOGGLE_SILPH_CO_8F_1`) | Fixe, ouest | `TEXT_SILPHCO8F_ROCKET1` | `SilphCo8FRocket1Text` |
| 10, 2 | `SILPHCO8F_SCIENTIST` · visible au départ (`TOGGLE_SILPH_CO_8F_2`) | Fixe, sud | `TEXT_SILPHCO8F_SCIENTIST` | `SilphCo8FScientistText` |
| 12, 15 | `SILPHCO8F_ROCKET2` · visible au départ (`TOGGLE_SILPH_CO_8F_3`) | Fixe, est | `TEXT_SILPHCO8F_ROCKET2` | `SilphCo8FRocket2Text` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `SILPHCO8F_ROCKET1` | `OPP_ROCKET` 35 | Raticate 26, Zubat 26, Golbat 26, Rattata 26 |
| `SILPHCO8F_SCIENTIST` | `OPP_SCIENTIST` 9 | Grimer 29, Electrode 29 |
| `SILPHCO8F_ROCKET2` | `OPP_ROCKET` 36 | Weezing 28, Golbat 28, Koffing 28 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `SILPHCO8F_ROCKET1` | 4 | `EVENT_BEAT_SILPH_CO_8F_TRAINER_0` | [`SilphCo8FRocket1BattleText`](SilphCo8F.md#silphco8frocket1battletext) | [`SilphCo8FRocket1EndBattleText`](SilphCo8F.md#silphco8frocket1endbattletext) | [`SilphCo8FRocket1AfterBattleText`](SilphCo8F.md#silphco8frocket1afterbattletext) |
| `SILPHCO8F_SCIENTIST` | 4 | `EVENT_BEAT_SILPH_CO_8F_TRAINER_1` | [`SilphCo8FScientistBattleText`](SilphCo8F.md#silphco8fscientistbattletext) | [`SilphCo8FScientistEndBattleText`](SilphCo8F.md#silphco8fscientistendbattletext) | [`SilphCo8FScientistAfterBattleText`](SilphCo8F.md#silphco8fscientistafterbattletext) |
| `SILPHCO8F_ROCKET2` | 4 | `EVENT_BEAT_SILPH_CO_8F_TRAINER_2` | [`SilphCo8FRocket2BattleText`](SilphCo8F.md#silphco8frocket2battletext) | [`SilphCo8FRocket2EndBattleText`](SilphCo8F.md#silphco8frocket2endbattletext) | [`SilphCo8FRocket2AfterBattleText`](SilphCo8F.md#silphco8frocket2afterbattletext) |

## Conditions et déroulement

### `scripts/SilphCo8F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `SilphCo8F_Script` | 2–9 | Vers `SilphCo8FGateCallbackScript` |
| `SilphCo8FGateCallbackScript` | 12–24 | Voir `.GateCoordinates` · Vers `SilphCo8F_SetCardKeyDoorYScript` · Vers `SilphCo8F_UnlockedDoorEventScript` · Tester `EVENT_SILPH_CO_8_UNLOCKED_DOOR` → actif au départ : retour · Modifier le décor |
| `SilphCo8FGateCallbackScript.GateCoordinates` | 27–28 | Cases (3, 4) |
| `SilphCo8F_SetCardKeyDoorYScript.loop_check_doors` | 41–51 | Comparer `hli` à `$ff` → égal : `.exit_loop` · Vers `.loop_check_doors` |
| `SilphCo8F_UnlockedDoorEventScript` | 67–71 | Activer `EVENT_SILPH_CO_8_UNLOCKED_DOOR` |
| `SilphCo8TrainerHeader0` | 89 | `EVENT_BEAT_SILPH_CO_8F_TRAINER_0` · portée 4 · ouverture, fin, après combat → [`_SilphCo8FRocket1BattleText`](SilphCo8F.md#silphco8frocket1battletext) / [`_SilphCo8FRocket1EndBattleText`](SilphCo8F.md#silphco8frocket1endbattletext) / [`_SilphCo8FRocket1AfterBattleText`](SilphCo8F.md#silphco8frocket1afterbattletext) |
| `SilphCo8TrainerHeader1` | 91 | `EVENT_BEAT_SILPH_CO_8F_TRAINER_1` · portée 4 · ouverture, fin, après combat → [`_SilphCo8FScientistBattleText`](SilphCo8F.md#silphco8fscientistbattletext) / [`_SilphCo8FScientistEndBattleText`](SilphCo8F.md#silphco8fscientistendbattletext) / [`_SilphCo8FScientistAfterBattleText`](SilphCo8F.md#silphco8fscientistafterbattletext) |
| `SilphCo8TrainerHeader2` | 93–94 | `EVENT_BEAT_SILPH_CO_8F_TRAINER_2` · portée 4 · ouverture, fin, après combat → [`_SilphCo8FRocket2BattleText`](SilphCo8F.md#silphco8frocket2battletext) / [`_SilphCo8FRocket2EndBattleText`](SilphCo8F.md#silphco8frocket2endbattletext) / [`_SilphCo8FRocket2AfterBattleText`](SilphCo8F.md#silphco8frocket2afterbattletext) |
| [`SilphCo8FSilphWorkerMText`](SilphCo8F.md#silphco8fsilphworkermsilphisfinishedtext) | 97–101 | Tester `EVENT_BEAT_SILPH_CO_GIOVANNI` · Texte [`_SilphCo8FSilphWorkerMThanksForSavingUsText`](SilphCo8F.md#silphco8fsilphworkermthanksforsavingustext) · Texte [`_SilphCo8FSilphWorkerMSilphIsFinishedText`](SilphCo8F.md#silphco8fsilphworkermsilphisfinishedtext) |

## Dialogues anglais

### SilphCo8FSilphWorkerMSilphIsFinishedText

`_SilphCo8FSilphWorkerMSilphIsFinishedText` · [text/SilphCo8F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo8F.asm#L1) · `SilphCo8FSilphWorkerMText.SilphIsFinishedText`

~~~text
I wonder if SILPH
is finished...
~~~

### SilphCo8FSilphWorkerMThanksForSavingUsText

`_SilphCo8FSilphWorkerMThanksForSavingUsText` · [text/SilphCo8F.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo8F.asm#L6) · `SilphCo8FSilphWorkerMText.ThanksForSavingUsText`

~~~text
Thanks for saving
us!
~~~

### SilphCo8FRocket1BattleText

`_SilphCo8FRocket1BattleText` · [text/SilphCo8F.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo8F.asm#L11) · `SilphCo8FRocket1BattleText`

~~~text
That's as far as
you'll go!
~~~

### SilphCo8FRocket1EndBattleText

`_SilphCo8FRocket1EndBattleText` · [text/SilphCo8F.asm:16](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo8F.asm#L16) · `SilphCo8FRocket1EndBattleText`

~~~text
Not
enough grit!
~~~

### SilphCo8FRocket1AfterBattleText

`_SilphCo8FRocket1AfterBattleText` · [text/SilphCo8F.asm:21](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo8F.asm#L21) · `SilphCo8FRocket1AfterBattleText`

~~~text
If you don't turn
back, I'll call
for backup!
~~~

### SilphCo8FScientistBattleText

`_SilphCo8FScientistBattleText` · [text/SilphCo8F.asm:27](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo8F.asm#L27) · `SilphCo8FScientistBattleText`

~~~text
You're causing us
problems!
~~~

### SilphCo8FScientistEndBattleText

`_SilphCo8FScientistEndBattleText` · [text/SilphCo8F.asm:32](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo8F.asm#L32) · `SilphCo8FScientistEndBattleText`

~~~text
Huh?
I lost?
~~~

### SilphCo8FScientistAfterBattleText

`_SilphCo8FScientistAfterBattleText` · [text/SilphCo8F.asm:37](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo8F.asm#L37) · `SilphCo8FScientistAfterBattleText`

~~~text
So, what do you
think of SILPH
BUILDING's maze?
~~~

### SilphCo8FRocket2BattleText

`_SilphCo8FRocket2BattleText` · [text/SilphCo8F.asm:43](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo8F.asm#L43) · `SilphCo8FRocket2BattleText`

~~~text
I am one of the 4
ROCKET BROTHERS!
~~~

### SilphCo8FRocket2EndBattleText

`_SilphCo8FRocket2EndBattleText` · [text/SilphCo8F.asm:48](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo8F.asm#L48) · `SilphCo8FRocket2EndBattleText`

~~~text
Whoo!
Oh brothers!
~~~

### SilphCo8FRocket2AfterBattleText

`_SilphCo8FRocket2AfterBattleText` · [text/SilphCo8F.asm:53](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo8F.asm#L53) · `SilphCo8FRocket2AfterBattleText`

~~~text
I'll leave you up
to my brothers!
~~~

## Accès et passages

Sources · `data/maps/objects/SilphCo8F.asm` et `data/maps/headers/SilphCo8F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 16, 0 | [SilphCo9F](SilphCo9F.md) | 2 |
| 2 | 14, 0 | [SilphCo7F](SilphCo7F.md) | 1 |
| 3 | 18, 0 | [SilphCoElevator](SilphCoElevator.md) | 1 |
| 4 | 3, 11 | [SilphCo8F](SilphCo8F.md) | 7 |
| 5 | 3, 15 | [SilphCo2F](SilphCo2F.md) | 5 |
| 6 | 11, 5 | [SilphCo2F](SilphCo2F.md) | 6 |
| 7 | 11, 9 | [SilphCo8F](SilphCo8F.md) | 4 |

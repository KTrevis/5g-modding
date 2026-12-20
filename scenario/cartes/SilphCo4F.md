# SilphCo4F

[Safrania](../safrania.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 6, 2 | `SILPHCO4F_SILPH_WORKER_M` | Fixe, sans direction imposée | `TEXT_SILPHCO4F_SILPH_WORKER_M` | [`SilphCo4FSilphWorkerMText`](SilphCo4F.md#silphco4fsilphworkermimhidingtext) |
| 9, 14 | `SILPHCO4F_ROCKET1` · visible au départ (`TOGGLE_SILPH_CO_4F_1`) | Fixe, est | `TEXT_SILPHCO4F_ROCKET1` | `SilphCo4FRocket1Text` |
| 14, 6 | `SILPHCO4F_SCIENTIST` · visible au départ (`TOGGLE_SILPH_CO_4F_2`) | Fixe, ouest | `TEXT_SILPHCO4F_SCIENTIST` | `SilphCo4FScientistText` |
| 26, 10 | `SILPHCO4F_ROCKET2` · visible au départ (`TOGGLE_SILPH_CO_4F_3`) | Fixe, nord | `TEXT_SILPHCO4F_ROCKET2` | `SilphCo4FRocket2Text` |
| 3, 9 | `SILPHCO4F_FULL_HEAL` · visible au départ (`TOGGLE_SILPH_CO_4F_ITEM_1`) · objet `FULL_HEAL` | Fixe, sans direction imposée | `TEXT_SILPHCO4F_FULL_HEAL` | `PickUpItemText` |
| 4, 7 | `SILPHCO4F_MAX_REVIVE` · visible au départ (`TOGGLE_SILPH_CO_4F_ITEM_2`) · objet `MAX_REVIVE` | Fixe, sans direction imposée | `TEXT_SILPHCO4F_MAX_REVIVE` | `PickUpItemText` |
| 5, 8 | `SILPHCO4F_ESCAPE_ROPE` · visible au départ (`TOGGLE_SILPH_CO_4F_ITEM_3`) · objet `ESCAPE_ROPE` | Fixe, sans direction imposée | `TEXT_SILPHCO4F_ESCAPE_ROPE` | `PickUpItemText` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `SILPHCO4F_ROCKET1` | `OPP_ROCKET` 26 | Machop 29, Drowzee 29 |
| `SILPHCO4F_SCIENTIST` | `OPP_SCIENTIST` 5 | Electrode 33 |
| `SILPHCO4F_ROCKET2` | `OPP_ROCKET` 27 | Ekans 28, Zubat 28, Cubone 28 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `SILPHCO4F_ROCKET1` | 4 | `EVENT_BEAT_SILPH_CO_4F_TRAINER_0` | [`SilphCo4FRocket1BattleText`](SilphCo4F.md#silphco4frocket1battletext) | [`SilphCo4FRocket1EndBattleText`](SilphCo4F.md#silphco4frocket1endbattletext) | [`SilphCo4FRocket1AfterBattleText`](SilphCo4F.md#silphco4frocket1afterbattletext) |
| `SILPHCO4F_SCIENTIST` | 3 | `EVENT_BEAT_SILPH_CO_4F_TRAINER_1` | [`SilphCo4FScientistBattleText`](SilphCo4F.md#silphco4fscientistbattletext) | [`SilphCo4FScientistEndBattleText`](SilphCo4F.md#silphco4fscientistendbattletext) | [`SilphCo4FScientistAfterBattleText`](SilphCo4F.md#silphco4fscientistafterbattletext) |
| `SILPHCO4F_ROCKET2` | 4 | `EVENT_BEAT_SILPH_CO_4F_TRAINER_2` | [`SilphCo4FRocket2BattleText`](SilphCo4F.md#silphco4frocket2battletext) | [`SilphCo4FRocket2EndBattleText`](SilphCo4F.md#silphco4frocket2endbattletext) | [`SilphCo4FRocket2AfterBattleText`](SilphCo4F.md#silphco4frocket2afterbattletext) |

## Conditions et déroulement

### `scripts/SilphCo4F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `SilphCo4F_Script` | 2–9 | Vers `SilphCo4FGateCallbackScript` |
| `SilphCo4FGateCallbackScript` | 12–26 | Voir `.GateCoordinates` · Vers `SilphCo4F_SetCardKeyDoorYScript` · Vers `SilphCo4FUnlockedDoorEventScript` · Tester `EVENT_SILPH_CO_4_UNLOCKED_DOOR1` → actif au départ : `.unlock_door1` · Modifier le décor |
| `SilphCo4FGateCallbackScript.unlock_door1` | 28–33 | Tester `EVENT_SILPH_CO_4_UNLOCKED_DOOR2` → actif au départ : retour · Modifier le décor |
| `SilphCo4FGateCallbackScript.GateCoordinates` | 36–38 | Cases (2, 6), (6, 4) |
| `SilphCo4F_SetCardKeyDoorYScript.loop_check_doors` | 51–61 | Comparer `hli` à `$ff` → égal : `.exit_loop` · Vers `.loop_check_doors` |
| `SilphCo4FUnlockedDoorEventScript` | 77–84 | Comparer à `$1` → différent : `.unlock_door1` · Activer `EVENT_SILPH_CO_4_UNLOCKED_DOOR1` |
| `SilphCo4FUnlockedDoorEventScript.unlock_door1` | 86–87 | Activer `EVENT_SILPH_CO_4_UNLOCKED_DOOR2` |
| `SilphCo4TrainerHeader0` | 108 | `EVENT_BEAT_SILPH_CO_4F_TRAINER_0` · portée 4 · ouverture, fin, après combat → [`_SilphCo4FRocket1BattleText`](SilphCo4F.md#silphco4frocket1battletext) / [`_SilphCo4FRocket1EndBattleText`](SilphCo4F.md#silphco4frocket1endbattletext) / [`_SilphCo4FRocket1AfterBattleText`](SilphCo4F.md#silphco4frocket1afterbattletext) |
| `SilphCo4TrainerHeader1` | 110 | `EVENT_BEAT_SILPH_CO_4F_TRAINER_1` · portée 3 · ouverture, fin, après combat → [`_SilphCo4FScientistBattleText`](SilphCo4F.md#silphco4fscientistbattletext) / [`_SilphCo4FScientistEndBattleText`](SilphCo4F.md#silphco4fscientistendbattletext) / [`_SilphCo4FScientistAfterBattleText`](SilphCo4F.md#silphco4fscientistafterbattletext) |
| `SilphCo4TrainerHeader2` | 112–113 | `EVENT_BEAT_SILPH_CO_4F_TRAINER_2` · portée 4 · ouverture, fin, après combat → [`_SilphCo4FRocket2BattleText`](SilphCo4F.md#silphco4frocket2battletext) / [`_SilphCo4FRocket2EndBattleText`](SilphCo4F.md#silphco4frocket2endbattletext) / [`_SilphCo4FRocket2AfterBattleText`](SilphCo4F.md#silphco4frocket2afterbattletext) |
| [`SilphCo4FSilphWorkerMText`](SilphCo4F.md#silphco4fsilphworkermimhidingtext) | 116–120 | Texte [`_SilphCo4FSilphWorkerMImHidingText`](SilphCo4F.md#silphco4fsilphworkermimhidingtext) · Texte [`_SilphCo4FSilphWorkerMTeamRocketIsGoneText`](SilphCo4F.md#silphco4fsilphworkermteamrocketisgonetext) · Vers `SilphCo6FBeatGiovanniPrintDEOrPrintHLScript` |

## Dialogues anglais

### SilphCo4FSilphWorkerMImHidingText

`_SilphCo4FSilphWorkerMImHidingText` · [text/SilphCo4F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo4F.asm#L1) · `SilphCo4FSilphWorkerMText.ImHidingText`

~~~text
Sssh! Can't you
see I'm hiding?
~~~

### SilphCo4FSilphWorkerMTeamRocketIsGoneText

`_SilphCo4FSilphWorkerMTeamRocketIsGoneText` · [text/SilphCo4F.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo4F.asm#L6) · `SilphCo4FSilphWorkerMText.TeamRocketIsGoneText`

~~~text
Huh? TEAM ROCKET
is gone?
~~~

### SilphCo4FRocket1BattleText

`_SilphCo4FRocket1BattleText` · [text/SilphCo4F.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo4F.asm#L11) · `SilphCo4FRocket1BattleText`

~~~text
TEAM ROCKET has
taken command of
SILPH CO.!
~~~

### SilphCo4FRocket1EndBattleText

`_SilphCo4FRocket1EndBattleText` · [text/SilphCo4F.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo4F.asm#L17) · `SilphCo4FRocket1EndBattleText`

~~~text
Arrgh!
~~~

### SilphCo4FRocket1AfterBattleText

`_SilphCo4FRocket1AfterBattleText` · [text/SilphCo4F.asm:21](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo4F.asm#L21) · `SilphCo4FRocket1AfterBattleText`

~~~text
Fwahahaha!
My BOSS has been
after this place!
~~~

### SilphCo4FScientistBattleText

`_SilphCo4FScientistBattleText` · [text/SilphCo4F.asm:27](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo4F.asm#L27) · `SilphCo4FScientistBattleText`

~~~text
My POKéMON are my
loyal soldiers!
~~~

### SilphCo4FScientistEndBattleText

`_SilphCo4FScientistEndBattleText` · [text/SilphCo4F.asm:32](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo4F.asm#L32) · `SilphCo4FScientistEndBattleText`

~~~text
Darn!
You weak POKéMON!
~~~

### SilphCo4FScientistAfterBattleText

`_SilphCo4FScientistAfterBattleText` · [text/SilphCo4F.asm:37](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo4F.asm#L37) · `SilphCo4FScientistAfterBattleText`

~~~text
The doors are
electronically
locked! A CARD
KEY opens them!
~~~

### SilphCo4FRocket2BattleText

`_SilphCo4FRocket2BattleText` · [text/SilphCo4F.asm:44](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo4F.asm#L44) · `SilphCo4FRocket2BattleText`

~~~text
Intruder spotted!
~~~

### SilphCo4FRocket2EndBattleText

`_SilphCo4FRocket2EndBattleText` · [text/SilphCo4F.asm:48](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo4F.asm#L48) · `SilphCo4FRocket2EndBattleText`

~~~text
Who
are you?
~~~

### SilphCo4FRocket2AfterBattleText

`_SilphCo4FRocket2AfterBattleText` · [text/SilphCo4F.asm:53](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo4F.asm#L53) · `SilphCo4FRocket2AfterBattleText`

~~~text
I better tell the
BOSS on 11F!
~~~

## Accès et passages

Sources · `data/maps/objects/SilphCo4F.asm` et `data/maps/headers/SilphCo4F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 24, 0 | [SilphCo3F](SilphCo3F.md) | 2 |
| 2 | 26, 0 | [SilphCo5F](SilphCo5F.md) | 2 |
| 3 | 20, 0 | [SilphCoElevator](SilphCoElevator.md) | 1 |
| 4 | 11, 7 | [SilphCo10F](SilphCo10F.md) | 4 |
| 5 | 17, 3 | [SilphCo6F](SilphCo6F.md) | 4 |
| 6 | 3, 15 | [SilphCo10F](SilphCo10F.md) | 5 |
| 7 | 17, 11 | [SilphCo10F](SilphCo10F.md) | 6 |

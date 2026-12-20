# SilphCo10F

[Safrania](../safrania.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 1, 9 | `SILPHCO10F_ROCKET` · visible au départ (`TOGGLE_SILPH_CO_10F_1`) | Fixe, est | `TEXT_SILPHCO10F_ROCKET` | `SilphCo10FRocketText` |
| 10, 2 | `SILPHCO10F_SCIENTIST` · visible au départ (`TOGGLE_SILPH_CO_10F_2`) | Fixe, ouest | `TEXT_SILPHCO10F_SCIENTIST` | `SilphCo10FScientistText` |
| 9, 15 | `SILPHCO10F_SILPH_WORKER_F` · visible au départ (`TOGGLE_SILPH_CO_10F_3`) | Marche, toutes directions | `TEXT_SILPHCO10F_SILPH_WORKER_F` | [`SilphCo10FSilphWorkerFText`](SilphCo10F.md#silphco10fsilphworkerfimscaredtext) |
| 2, 12 | `SILPHCO10F_TM_EARTHQUAKE` · visible au départ (`TOGGLE_SILPH_CO_10F_ITEM_1`) · objet `TM_EARTHQUAKE` | Fixe, sans direction imposée | `TEXT_SILPHCO10F_TM_EARTHQUAKE` | `PickUpItemText` |
| 4, 14 | `SILPHCO10F_RARE_CANDY` · visible au départ (`TOGGLE_SILPH_CO_10F_ITEM_2`) · objet `RARE_CANDY` | Fixe, sans direction imposée | `TEXT_SILPHCO10F_RARE_CANDY` | `PickUpItemText` |
| 5, 11 | `SILPHCO10F_CARBOS` · visible au départ (`TOGGLE_SILPH_CO_10F_ITEM_3`) · objet `CARBOS` | Fixe, sans direction imposée | `TEXT_SILPHCO10F_CARBOS` | `PickUpItemText` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `SILPHCO10F_ROCKET` | `OPP_ROCKET` 39 | Machoke 33 |
| `SILPHCO10F_SCIENTIST` | `OPP_SCIENTIST` 11 | Magnemite 29, Koffing 29 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `SILPHCO10F_ROCKET` | 3 | `EVENT_BEAT_SILPH_CO_10F_TRAINER_0` | [`SilphCo10FRocketBattleText`](SilphCo10F.md#silphco10frocketbattletext) | [`SilphCo10FRocketEndBattleText`](SilphCo10F.md#silphco10frocketendbattletext) | [`SilphCo10FRocketAfterBattleText`](SilphCo10F.md#silphco10frocketafterbattletext) |
| `SILPHCO10F_SCIENTIST` | 4 | `EVENT_BEAT_SILPH_CO_10F_TRAINER_1` | [`SilphCo10FScientistBattleText`](SilphCo10F.md#silphco10fscientistbattletext) | [`SilphCo10FScientistEndBattleText`](SilphCo10F.md#silphco10fscientistendbattletext) | [`SilphCo10FScientistAfterBattleText`](SilphCo10F.md#silphco10fscientistafterbattletext) |

## Conditions et déroulement

### `scripts/SilphCo10F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `SilphCo10F_Script` | 2–9 | Vers `SilphCo10FGateCallbackScript` |
| `SilphCo10FGateCallbackScript` | 12–24 | Voir `.GateCoordinates` · Vers `SilphCo2F_SetCardKeyDoorYScript` · Vers `SilphCo10F_SetUnlockedSilphCoDoorsScript` · Tester `EVENT_SILPH_CO_10_UNLOCKED_DOOR` → actif au départ : retour · Modifier le décor |
| `SilphCo10FGateCallbackScript.GateCoordinates` | 27–28 | Cases (5, 4) |
| `SilphCo10F_SetUnlockedSilphCoDoorsScript` | 31–35 | Activer `EVENT_SILPH_CO_10_UNLOCKED_DOOR` |
| `SilphCo10TrainerHeader0` | 55 | `EVENT_BEAT_SILPH_CO_10F_TRAINER_0` · portée 3 · ouverture, fin, après combat → [`_SilphCo10FRocketBattleText`](SilphCo10F.md#silphco10frocketbattletext) / [`_SilphCo10FRocketEndBattleText`](SilphCo10F.md#silphco10frocketendbattletext) / [`_SilphCo10FRocketAfterBattleText`](SilphCo10F.md#silphco10frocketafterbattletext) |
| `SilphCo10TrainerHeader1` | 57–58 | `EVENT_BEAT_SILPH_CO_10F_TRAINER_1` · portée 4 · ouverture, fin, après combat → [`_SilphCo10FScientistBattleText`](SilphCo10F.md#silphco10fscientistbattletext) / [`_SilphCo10FScientistEndBattleText`](SilphCo10F.md#silphco10fscientistendbattletext) / [`_SilphCo10FScientistAfterBattleText`](SilphCo10F.md#silphco10fscientistafterbattletext) |
| [`SilphCo10FSilphWorkerFText`](SilphCo10F.md#silphco10fsilphworkerfimscaredtext) | 73–77 | Tester `EVENT_BEAT_SILPH_CO_GIOVANNI` · Texte [`_SilphCo10FSilphWorkerFQuietAboutMyCryingText`](SilphCo10F.md#silphco10fsilphworkerfquietaboutmycryingtext) · Texte [`_SilphCo10FSilphWorkerFImScaredText`](SilphCo10F.md#silphco10fsilphworkerfimscaredtext) |

## Dialogues anglais

### SilphCo10FSilphWorkerFImScaredText

`_SilphCo10FSilphWorkerFImScaredText` · [text/SilphCo10F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo10F.asm#L1) · `SilphCo10FSilphWorkerFText.ImScaredText`

~~~text
Waaaaa!
I'm scared!
~~~

### SilphCo10FSilphWorkerFQuietAboutMyCryingText

`_SilphCo10FSilphWorkerFQuietAboutMyCryingText` · [text/SilphCo10F.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo10F.asm#L6) · `SilphCo10FSilphWorkerFText.QuietAboutMyCryingText`

~~~text
Please keep quiet
about my crying!
~~~

### SilphCo10FRocketBattleText

`_SilphCo10FRocketBattleText` · [text/SilphCo10F.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo10F.asm#L11) · `SilphCo10FRocketBattleText`

~~~text
Welcome to the
10F! So good of
you to join me!
~~~

### SilphCo10FRocketEndBattleText

`_SilphCo10FRocketEndBattleText` · [text/SilphCo10F.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo10F.asm#L17) · `SilphCo10FRocketEndBattleText`

~~~text
I'm
stunned!
~~~

### SilphCo10FRocketAfterBattleText

`_SilphCo10FRocketAfterBattleText` · [text/SilphCo10F.asm:22](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo10F.asm#L22) · `SilphCo10FRocketAfterBattleText`

~~~text
Nice try, but the
boardroom is up
one more floor!
~~~

### SilphCo10FScientistBattleText

`_SilphCo10FScientistBattleText` · [text/SilphCo10F.asm:28](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo10F.asm#L28) · `SilphCo10FScientistBattleText`

~~~text
Enough of your
silly games!
~~~

### SilphCo10FScientistEndBattleText

`_SilphCo10FScientistEndBattleText` · [text/SilphCo10F.asm:33](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo10F.asm#L33) · `SilphCo10FScientistEndBattleText`

~~~text
No
continues left!
~~~

### SilphCo10FScientistAfterBattleText

`_SilphCo10FScientistAfterBattleText` · [text/SilphCo10F.asm:38](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo10F.asm#L38) · `SilphCo10FScientistAfterBattleText`

~~~text
Are you satisfied
with beating me?
Then go on home!
~~~

## Accès et passages

Sources · `data/maps/objects/SilphCo10F.asm` et `data/maps/headers/SilphCo10F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 8, 0 | [SilphCo9F](SilphCo9F.md) | 1 |
| 2 | 10, 0 | [SilphCo11F](SilphCo11F.md) | 1 |
| 3 | 12, 0 | [SilphCoElevator](SilphCoElevator.md) | 1 |
| 4 | 9, 11 | [SilphCo4F](SilphCo4F.md) | 4 |
| 5 | 13, 15 | [SilphCo4F](SilphCo4F.md) | 6 |
| 6 | 13, 7 | [SilphCo4F](SilphCo4F.md) | 7 |

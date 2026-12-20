# SilphCo6F

[Safrania](../safrania.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 10, 6 | `SILPHCO6F_SILPH_WORKER_M1` | Fixe, sans direction imposée | `TEXT_SILPHCO6F_SILPH_WORKER_M1` | [`SilphCo6FSilphWorkerM1Text`](SilphCo6F.md#silphco6fsilphworkerm1tookoverthebuildingtext) |
| 20, 6 | `SILPHCO6F_SILPH_WORKER_M2` | Fixe, sans direction imposée | `TEXT_SILPHCO6F_SILPH_WORKER_M2` | [`SilphCo6FSilphWorkerM2Text`](SilphCo6F.md#silphco6fsilphworkermhelpmepleasetext) |
| 21, 6 | `SILPHCO6F_SILPH_WORKER_F1` | Fixe, sud | `TEXT_SILPHCO6F_SILPH_WORKER_F1` | [`SilphCo6FSilphWorkerF1Text`](SilphCo6F.md#silphco6fsilphworkerf1suchacowardtext) |
| 11, 10 | `SILPHCO6F_SILPH_WORKER_F2` | Fixe, est | `TEXT_SILPHCO6F_SILPH_WORKER_F2` | [`SilphCo6FSilphWorkerF2Text`](SilphCo6F.md#silphco6fsilphworkerf2teamrocketconquerworldtext) |
| 18, 13 | `SILPHCO6F_SILPH_WORKER_M3` | Fixe, nord | `TEXT_SILPHCO6F_SILPH_WORKER_M3` | [`SilphCo6FSilphWorkerM3Text`](SilphCo6F.md#silphco6fsilphworkerm3targetedsilphtext) |
| 17, 3 | `SILPHCO6F_ROCKET1` · visible au départ (`TOGGLE_SILPH_CO_6F_1`) | Fixe, est | `TEXT_SILPHCO6F_ROCKET1` | `SilphCo6FRocket1Text` |
| 7, 8 | `SILPHCO6F_SCIENTIST` · visible au départ (`TOGGLE_SILPH_CO_6F_2`) | Fixe, sud | `TEXT_SILPHCO6F_SCIENTIST` | `SilphCo6FScientistText` |
| 14, 15 | `SILPHCO6F_ROCKET2` · visible au départ (`TOGGLE_SILPH_CO_6F_3`) | Fixe, ouest | `TEXT_SILPHCO6F_ROCKET2` | `SilphCo6FRocket2Text` |
| 3, 12 | `SILPHCO6F_HP_UP` · visible au départ (`TOGGLE_SILPH_CO_6F_ITEM_1`) · objet `HP_UP` | Fixe, sans direction imposée | `TEXT_SILPHCO6F_HP_UP` | `PickUpItemText` |
| 2, 15 | `SILPHCO6F_X_ACCURACY` · visible au départ (`TOGGLE_SILPH_CO_6F_ITEM_2`) · objet `X_ACCURACY` | Fixe, sans direction imposée | `TEXT_SILPHCO6F_X_ACCURACY` | `PickUpItemText` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `SILPHCO6F_ROCKET1` | `OPP_ROCKET` 30 | Machop 29, Machoke 29 |
| `SILPHCO6F_SCIENTIST` | `OPP_SCIENTIST` 7 | Voltorb 25, Koffing 25, Magneton 25, Magnemite 25, Koffing 25 |
| `SILPHCO6F_ROCKET2` | `OPP_ROCKET` 31 | Zubat 28, Zubat 28, Golbat 28 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `SILPHCO6F_ROCKET1` | 2 | `EVENT_BEAT_SILPH_CO_6F_TRAINER_0` | [`SilphCo6FRocket1BattleText`](SilphCo6F.md#silphco6frocket1battletext) | [`SilphCo6FRocket1EndBattleText`](SilphCo6F.md#silphco6frocket1endbattletext) | [`SilphCo6FRocket1AfterBattleText`](SilphCo6F.md#silphco6frocket1afterbattletext) |
| `SILPHCO6F_SCIENTIST` | 3 | `EVENT_BEAT_SILPH_CO_6F_TRAINER_1` | [`SilphCo6FScientistBattleText`](SilphCo6F.md#silphco6fscientistbattletext) | [`SilphCo6FScientistEndBattleText`](SilphCo6F.md#silphco6fscientistendbattletext) | [`SilphCo6FScientistAfterBattleText`](SilphCo6F.md#silphco6fscientistafterbattletext) |
| `SILPHCO6F_ROCKET2` | 2 | `EVENT_BEAT_SILPH_CO_6F_TRAINER_2` | [`SilphCo6FRocket2BattleText`](SilphCo6F.md#silphco6frocket2battletext) | [`SilphCo6FRocket2EndBattleText`](SilphCo6F.md#silphco6frocket2endbattletext) | [`SilphCo6FRocket2AfterBattleText`](SilphCo6F.md#silphco6frocket2afterbattletext) |

## Conditions et déroulement

### `scripts/SilphCo6F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `SilphCo6F_Script` | 2–9 | Vers `SilphCo6F_GateCallbackScript` |
| `SilphCo6F_GateCallbackScript` | 12–24 | Voir `.GateCoordinates` · Vers `SilphCo4F_SetCardKeyDoorYScript` · Vers `SilphCo6F_UnlockedDoorEventScript` · Tester `EVENT_SILPH_CO_6_UNLOCKED_DOOR` → actif au départ : retour · Modifier le décor |
| `SilphCo6F_GateCallbackScript.GateCoordinates` | 27–28 | Cases (2, 6) |
| `SilphCo6F_UnlockedDoorEventScript` | 31–35 | Activer `EVENT_SILPH_CO_6_UNLOCKED_DOOR` |
| `SilphCo6TrainerHeader0` | 59 | `EVENT_BEAT_SILPH_CO_6F_TRAINER_0` · portée 2 · ouverture, fin, après combat → [`_SilphCo6FRocket1BattleText`](SilphCo6F.md#silphco6frocket1battletext) / [`_SilphCo6FRocket1EndBattleText`](SilphCo6F.md#silphco6frocket1endbattletext) / [`_SilphCo6FRocket1AfterBattleText`](SilphCo6F.md#silphco6frocket1afterbattletext) |
| `SilphCo6TrainerHeader1` | 61 | `EVENT_BEAT_SILPH_CO_6F_TRAINER_1` · portée 3 · ouverture, fin, après combat → [`_SilphCo6FScientistBattleText`](SilphCo6F.md#silphco6fscientistbattletext) / [`_SilphCo6FScientistEndBattleText`](SilphCo6F.md#silphco6fscientistendbattletext) / [`_SilphCo6FScientistAfterBattleText`](SilphCo6F.md#silphco6fscientistafterbattletext) |
| `SilphCo6TrainerHeader2` | 63–64 | `EVENT_BEAT_SILPH_CO_6F_TRAINER_2` · portée 2 · ouverture, fin, après combat → [`_SilphCo6FRocket2BattleText`](SilphCo6F.md#silphco6frocket2battletext) / [`_SilphCo6FRocket2EndBattleText`](SilphCo6F.md#silphco6frocket2endbattletext) / [`_SilphCo6FRocket2AfterBattleText`](SilphCo6F.md#silphco6frocket2afterbattletext) |
| `SilphCo6FBeatGiovanniPrintDEOrPrintHLScript` | 67–69 | Tester `EVENT_BEAT_SILPH_CO_GIOVANNI` → actif au départ : `.beat_giovanni` · Vers `.print_text` |
| [`SilphCo6FSilphWorkerM1Text`](SilphCo6F.md#silphco6fsilphworkerm1tookoverthebuildingtext) | 77–81 | Texte [`_SilphCo6FSilphWorkerM1TookOverTheBuildingText`](SilphCo6F.md#silphco6fsilphworkerm1tookoverthebuildingtext) · Texte [`_SilphCo6FSilphWorkerM1BackToWorkText`](SilphCo6F.md#silphco6fsilphworkerm1backtoworktext) · Vers `SilphCo6FBeatGiovanniPrintDEOrPrintHLScript` |
| [`SilphCo6FSilphWorkerM2Text`](SilphCo6F.md#silphco6fsilphworkermhelpmepleasetext) | 92–96 | Texte [`_SilphCo6FSilphWorkerMHelpMePleaseText`](SilphCo6F.md#silphco6fsilphworkermhelpmepleasetext) · Texte [`_SilphCo6FSilphWorkerMWeGotEngagedText`](SilphCo6F.md#silphco6fsilphworkermwegotengagedtext) · Vers `SilphCo6FBeatGiovanniPrintDEOrPrintHLScript` |
| [`SilphCo6FSilphWorkerF1Text`](SilphCo6F.md#silphco6fsilphworkerf1suchacowardtext) | 107–111 | Texte [`_SilphCo6FSilphWorkerF1SuchACowardText`](SilphCo6F.md#silphco6fsilphworkerf1suchacowardtext) · Texte [`_SilphCo6FSilphWorkerF1HaveToMarryHimText`](SilphCo6F.md#silphco6fsilphworkerf1havetomarryhimtext) · Vers `SilphCo6FBeatGiovanniPrintDEOrPrintHLScript` |
| [`SilphCo6FSilphWorkerF2Text`](SilphCo6F.md#silphco6fsilphworkerf2teamrocketconquerworldtext) | 122–126 | Texte [`_SilphCo6FSilphWorkerF2TeamRocketConquerWorldText`](SilphCo6F.md#silphco6fsilphworkerf2teamrocketconquerworldtext) · Texte [`_SilphCo6FSilphWorkerF2TeamRocketRanText`](SilphCo6F.md#silphco6fsilphworkerf2teamrocketrantext) · Vers `SilphCo6FBeatGiovanniPrintDEOrPrintHLScript` |
| [`SilphCo6FSilphWorkerM3Text`](SilphCo6F.md#silphco6fsilphworkerm3targetedsilphtext) | 137–141 | Texte [`_SilphCo6FSilphWorkerM3TargetedSilphText`](SilphCo6F.md#silphco6fsilphworkerm3targetedsilphtext) · Texte [`_SilphCo6FSilphWorkerM3WorkForSilphText`](SilphCo6F.md#silphco6fsilphworkerm3workforsilphtext) · Vers `SilphCo6FBeatGiovanniPrintDEOrPrintHLScript` |

## Dialogues anglais

### SilphCo6FSilphWorkerM1TookOverTheBuildingText

`_SilphCo6FSilphWorkerM1TookOverTheBuildingText` · [text/SilphCo6F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L1) · `SilphCo6FSilphWorkerM1Text.TookOverTheBuildingText`

~~~text
The ROCKETs came
and took over the
building!
~~~

### SilphCo6FSilphWorkerM1BackToWorkText

`_SilphCo6FSilphWorkerM1BackToWorkText` · [text/SilphCo6F.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L7) · `SilphCo6FSilphWorkerM1Text.BackToWorkText`

~~~text
Well, better get
back to work!
~~~

### SilphCo6FSilphWorkerMHelpMePleaseText

`_SilphCo6FSilphWorkerMHelpMePleaseText` · [text/SilphCo6F.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L12) · `SilphCo6FSilphWorkerM2Text.HelpMePleaseText`

~~~text
Oh dear, oh dear.
Help me please!
~~~

### SilphCo6FSilphWorkerMWeGotEngagedText

`_SilphCo6FSilphWorkerMWeGotEngagedText` · [text/SilphCo6F.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L17) · `SilphCo6FSilphWorkerM2Text.WeGotEngagedText`

~~~text
We got engaged!
Heheh!
~~~

### SilphCo6FSilphWorkerF1SuchACowardText

`_SilphCo6FSilphWorkerF1SuchACowardText` · [text/SilphCo6F.asm:22](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L22) · `SilphCo6FSilphWorkerF1Text.SuchACowardText`

~~~text
Look at him! He's
such a coward!
~~~

### SilphCo6FSilphWorkerF1HaveToMarryHimText

`_SilphCo6FSilphWorkerF1HaveToMarryHimText` · [text/SilphCo6F.asm:27](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L27) · `SilphCo6FSilphWorkerF1Text.HaveToMarryHimText`

~~~text
I feel so sorry
for him, I have
to marry him!
~~~

### SilphCo6FSilphWorkerF2TeamRocketConquerWorldText

`_SilphCo6FSilphWorkerF2TeamRocketConquerWorldText` · [text/SilphCo6F.asm:33](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L33) · `SilphCo6FSilphWorkerF2Text.TeamRocketConquerWorldText`

~~~text
TEAM ROCKET is
trying to conquer
the world with
POKéMON!
~~~

### SilphCo6FSilphWorkerF2TeamRocketRanText

`_SilphCo6FSilphWorkerF2TeamRocketRanText` · [text/SilphCo6F.asm:40](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L40) · `SilphCo6FSilphWorkerF2Text.TeamRocketRanText`

~~~text
TEAM ROCKET ran
because of you!
~~~

### SilphCo6FSilphWorkerM3TargetedSilphText

`_SilphCo6FSilphWorkerM3TargetedSilphText` · [text/SilphCo6F.asm:45](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L45) · `SilphCo6FSilphWorkerM3Text.TargetedSilphText`

~~~text
They must have
targeted SILPH
for our POKéMON
products.
~~~

### SilphCo6FSilphWorkerM3WorkForSilphText

`_SilphCo6FSilphWorkerM3WorkForSilphText` · [text/SilphCo6F.asm:52](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L52) · `SilphCo6FSilphWorkerM3Text.WorkForSilphText`

~~~text
Come work for
SILPH when you
get older!
~~~

### SilphCo6FRocket1BattleText

`_SilphCo6FRocket1BattleText` · [text/SilphCo6F.asm:58](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L58) · `SilphCo6FRocket1BattleText`

~~~text
I am one of the 4
ROCKET BROTHERS!
~~~

### SilphCo6FRocket1EndBattleText

`_SilphCo6FRocket1EndBattleText` · [text/SilphCo6F.asm:63](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L63) · `SilphCo6FRocket1EndBattleText`

~~~text
Flame
out!
~~~

### SilphCo6FRocket1AfterBattleText

`_SilphCo6FRocket1AfterBattleText` · [text/SilphCo6F.asm:68](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L68) · `SilphCo6FRocket1AfterBattleText`

~~~text
No matter!
My brothers will
avenge me!
~~~

### SilphCo6FScientistBattleText

`_SilphCo6FScientistBattleText` · [text/SilphCo6F.asm:74](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L74) · `SilphCo6FScientistBattleText`

~~~text
That rotten
PRESIDENT!

He shouldn't have
sent me to the
TIKSI BRANCH!
~~~

### SilphCo6FScientistEndBattleText

`_SilphCo6FScientistEndBattleText` · [text/SilphCo6F.asm:83](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L83) · `SilphCo6FScientistEndBattleText`

~~~text
Shoot!
~~~

### SilphCo6FScientistAfterBattleText

`_SilphCo6FScientistAfterBattleText` · [text/SilphCo6F.asm:87](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L87) · `SilphCo6FScientistAfterBattleText`

~~~text
TIKSI BRANCH?
It's in Russian
no man's land!
~~~

### SilphCo6FRocket2BattleText

`_SilphCo6FRocket2BattleText` · [text/SilphCo6F.asm:93](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L93) · `SilphCo6FRocket2BattleText`

~~~text
You dare betray
TEAM ROCKET?
~~~

### SilphCo6FRocket2EndBattleText

`_SilphCo6FRocket2EndBattleText` · [text/SilphCo6F.asm:98](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L98) · `SilphCo6FRocket2EndBattleText`

~~~text
You
traitor!
~~~

### SilphCo6FRocket2AfterBattleText

`_SilphCo6FRocket2AfterBattleText` · [text/SilphCo6F.asm:103](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo6F.asm#L103) · `SilphCo6FRocket2AfterBattleText`

~~~text
If you stand for
justice, you
betray evil!
~~~

## Accès et passages

Sources · `data/maps/objects/SilphCo6F.asm` et `data/maps/headers/SilphCo6F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 16, 0 | [SilphCo7F](SilphCo7F.md) | 2 |
| 2 | 14, 0 | [SilphCo5F](SilphCo5F.md) | 1 |
| 3 | 18, 0 | [SilphCoElevator](SilphCoElevator.md) | 1 |
| 4 | 3, 3 | [SilphCo4F](SilphCo4F.md) | 5 |
| 5 | 23, 3 | [SilphCo2F](SilphCo2F.md) | 7 |

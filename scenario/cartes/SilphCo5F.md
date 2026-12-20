# SilphCo5F

[Safrania](../safrania.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 13, 9 | `SILPHCO5F_SILPH_WORKER_M` | Fixe, sans direction imposée | `TEXT_SILPHCO5F_SILPH_WORKER_M` | [`SilphCo5FSilphWorkerMText`](SilphCo5F.md#silphco5fsilphworkermthatsyourighttext) |
| 8, 16 | `SILPHCO5F_ROCKET1` · visible au départ (`TOGGLE_SILPH_CO_5F_1`) | Fixe, est | `TEXT_SILPHCO5F_ROCKET1` | `SilphCo5FRocket1Text` |
| 8, 3 | `SILPHCO5F_SCIENTIST` · visible au départ (`TOGGLE_SILPH_CO_5F_2`) | Fixe, est | `TEXT_SILPHCO5F_SCIENTIST` | `SilphCo5FScientistText` |
| 18, 10 | `SILPHCO5F_ROCKER` · visible au départ (`TOGGLE_SILPH_CO_5F_3`) | Fixe, nord | `TEXT_SILPHCO5F_ROCKER` | `SilphCo5FRockerText` |
| 28, 4 | `SILPHCO5F_ROCKET2` · visible au départ (`TOGGLE_SILPH_CO_5F_4`) | Fixe, nord | `TEXT_SILPHCO5F_ROCKET2` | `SilphCo5FRocket2Text` |
| 2, 13 | `SILPHCO5F_TM_TAKE_DOWN` · visible au départ (`TOGGLE_SILPH_CO_5F_ITEM_1`) · objet `TM_TAKE_DOWN` | Fixe, sans direction imposée | `TEXT_SILPHCO5F_TM_TAKE_DOWN` | `PickUpItemText` |
| 4, 6 | `SILPHCO5F_PROTEIN` · visible au départ (`TOGGLE_SILPH_CO_5F_ITEM_2`) · objet `PROTEIN` | Fixe, sans direction imposée | `TEXT_SILPHCO5F_PROTEIN` | `PickUpItemText` |
| 21, 16 | `SILPHCO5F_CARD_KEY` · visible au départ (`TOGGLE_SILPH_CO_5F_ITEM_3`) · objet `CARD_KEY` | Fixe, sans direction imposée | `TEXT_SILPHCO5F_CARD_KEY` | `PickUpItemText` |
| 22, 12 | `SILPHCO5F_POKEMON_REPORT1` | Fixe, sans direction imposée | `TEXT_SILPHCO5F_POKEMON_REPORT1` | [`SilphCo5FPokemonReport1Text`](SilphCo5F.md#silphco5fpokemonreport1text) |
| 25, 10 | `SILPHCO5F_POKEMON_REPORT2` | Fixe, sans direction imposée | `TEXT_SILPHCO5F_POKEMON_REPORT2` | [`SilphCo5FPokemonReport2Text`](SilphCo5F.md#silphco5fpokemonreport2text) |
| 24, 6 | `SILPHCO5F_POKEMON_REPORT3` | Fixe, sans direction imposée | `TEXT_SILPHCO5F_POKEMON_REPORT3` | [`SilphCo5FPokemonReport3Text`](SilphCo5F.md#silphco5fpokemonreport3text) |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `SILPHCO5F_ROCKET1` | `OPP_ROCKET` 28 | Arbok 33 |
| `SILPHCO5F_SCIENTIST` | `OPP_SCIENTIST` 6 | Magneton 26, Koffing 26, Weezing 26, Magnemite 26 |
| `SILPHCO5F_ROCKER` | `OPP_JUGGLER` 1 | Kadabra 29, Mr Mime 29 |
| `SILPHCO5F_ROCKET2` | `OPP_ROCKET` 29 | Hypno 33 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `SILPHCO5F_ROCKET1` | 1 | `EVENT_BEAT_SILPH_CO_5F_TRAINER_0` | [`SilphCo5FRocket1BattleText`](SilphCo5F.md#silphco5frocket1battletext) | [`SilphCo5FRocket1EndBattleText`](SilphCo5F.md#silphco5frocket1endbattletext) | [`SilphCo5FRocket1AfterBattleText`](SilphCo5F.md#silphco5frocket1afterbattletext) |
| `SILPHCO5F_SCIENTIST` | 2 | `EVENT_BEAT_SILPH_CO_5F_TRAINER_1` | [`SilphCo5FScientistBattleText`](SilphCo5F.md#silphco5fscientistbattletext) | [`SilphCo5FScientistEndBattleText`](SilphCo5F.md#silphco5fscientistendbattletext) | [`SilphCo5FScientistAfterBattleText`](SilphCo5F.md#silphco5fscientistafterbattletext) |
| `SILPHCO5F_ROCKER` | 4 | `EVENT_BEAT_SILPH_CO_5F_TRAINER_2` | [`SilphCo5FRockerBattleText`](SilphCo5F.md#silphco5frockerbattletext) | [`SilphCo5FRockerEndBattleText`](SilphCo5F.md#silphco5frockerendbattletext) | [`SilphCo5FRockerAfterBattleText`](SilphCo5F.md#silphco5frockerafterbattletext) |
| `SILPHCO5F_ROCKET2` | 3 | `EVENT_BEAT_SILPH_CO_5F_TRAINER_3` | [`SilphCo5FRocket2BattleText`](SilphCo5F.md#silphco5frocket2battletext) | [`SilphCo5FRocket2EndBattleText`](SilphCo5F.md#silphco5frocket2endbattletext) | [`SilphCo5FRocket2AfterBattleText`](SilphCo5F.md#silphco5frocket2afterbattletext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 12, 3 | `HiddenItems` | `ELIXER` |

## Conditions et déroulement

### `scripts/SilphCo5F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `SilphCo5F_Script` | 2–9 | Vers `SilphCo5FGateCallbackScript` |
| `SilphCo5FGateCallbackScript` | 12–26 | Voir `.GateCoordinates` · Vers `SilphCo4F_SetCardKeyDoorYScript` · Vers `SilphCo5F_SetUnlockedSilphCoDoorsScript` · Tester `EVENT_SILPH_CO_5_UNLOCKED_DOOR1` → actif au départ : `.unlock_door1` · Modifier le décor |
| `SilphCo5FGateCallbackScript.unlock_door1` | 28–35 | Tester `EVENT_SILPH_CO_5_UNLOCKED_DOOR2` → actif au départ : `.unlock_door2` · Modifier le décor |
| `SilphCo5FGateCallbackScript.unlock_door2` | 37–42 | Tester `EVENT_SILPH_CO_5_UNLOCKED_DOOR3` → actif au départ : retour · Modifier le décor |
| `SilphCo5FGateCallbackScript.GateCoordinates` | 45–48 | Cases (3, 2), (3, 6), (7, 5) |
| `SilphCo5F_SetUnlockedSilphCoDoorsScript` | 51–58 | Comparer à `$1` → différent : `.unlock_door1` · Activer `EVENT_SILPH_CO_5_UNLOCKED_DOOR1` |
| `SilphCo5F_SetUnlockedSilphCoDoorsScript.unlock_door1` | 60–63 | Comparer à `$2` → différent : `.unlock_door2` · Activer `EVENT_SILPH_CO_5_UNLOCKED_DOOR2` |
| `SilphCo5F_SetUnlockedSilphCoDoorsScript.unlock_door2` | 65–66 | Activer `EVENT_SILPH_CO_5_UNLOCKED_DOOR3` |
| `SilphCo5TrainerHeader0` | 91 | `EVENT_BEAT_SILPH_CO_5F_TRAINER_0` · portée 1 · ouverture, fin, après combat → [`_SilphCo5FRocket1BattleText`](SilphCo5F.md#silphco5frocket1battletext) / [`_SilphCo5FRocket1EndBattleText`](SilphCo5F.md#silphco5frocket1endbattletext) / [`_SilphCo5FRocket1AfterBattleText`](SilphCo5F.md#silphco5frocket1afterbattletext) |
| `SilphCo5TrainerHeader1` | 93 | `EVENT_BEAT_SILPH_CO_5F_TRAINER_1` · portée 2 · ouverture, fin, après combat → [`_SilphCo5FScientistBattleText`](SilphCo5F.md#silphco5fscientistbattletext) / [`_SilphCo5FScientistEndBattleText`](SilphCo5F.md#silphco5fscientistendbattletext) / [`_SilphCo5FScientistAfterBattleText`](SilphCo5F.md#silphco5fscientistafterbattletext) |
| `SilphCo5TrainerHeader2` | 95 | `EVENT_BEAT_SILPH_CO_5F_TRAINER_2` · portée 4 · ouverture, fin, après combat → [`_SilphCo5FRockerBattleText`](SilphCo5F.md#silphco5frockerbattletext) / [`_SilphCo5FRockerEndBattleText`](SilphCo5F.md#silphco5frockerendbattletext) / [`_SilphCo5FRockerAfterBattleText`](SilphCo5F.md#silphco5frockerafterbattletext) |
| `SilphCo5TrainerHeader3` | 97–98 | `EVENT_BEAT_SILPH_CO_5F_TRAINER_3` · portée 3 · ouverture, fin, après combat → [`_SilphCo5FRocket2BattleText`](SilphCo5F.md#silphco5frocket2battletext) / [`_SilphCo5FRocket2EndBattleText`](SilphCo5F.md#silphco5frocket2endbattletext) / [`_SilphCo5FRocket2AfterBattleText`](SilphCo5F.md#silphco5frocket2afterbattletext) |
| [`SilphCo5FSilphWorkerMText`](SilphCo5F.md#silphco5fsilphworkermthatsyourighttext) | 101–105 | Texte [`_SilphCo5FSilphWorkerMThatsYouRightText`](SilphCo5F.md#silphco5fsilphworkermthatsyourighttext) · Texte [`_SilphCo5FSilphWorkerMYoureOurHeroText`](SilphCo5F.md#silphco5fsilphworkermyoureourherotext) · Vers `SilphCo6FBeatGiovanniPrintDEOrPrintHLScript` |

## Dialogues anglais

### SilphCo5FSilphWorkerMThatsYouRightText

`_SilphCo5FSilphWorkerMThatsYouRightText` · [text/SilphCo5F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo5F.asm#L1) · `SilphCo5FSilphWorkerMText.ThatsYouRightText`

~~~text
TEAM ROCKET is
in an uproar over
some intruder.
That's you right?
~~~

### SilphCo5FSilphWorkerMYoureOurHeroText

`_SilphCo5FSilphWorkerMYoureOurHeroText` · [text/SilphCo5F.asm:8](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo5F.asm#L8) · `SilphCo5FSilphWorkerMText.YoureOurHeroText`

~~~text
TEAM ROCKET took
off! You're our
hero! Thank you!
~~~

### SilphCo5FRocket1BattleText

`_SilphCo5FRocket1BattleText` · [text/SilphCo5F.asm:14](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo5F.asm#L14) · `SilphCo5FRocket1BattleText`

~~~text
I heard a kid was
wandering around.
~~~

### SilphCo5FRocket1EndBattleText

`_SilphCo5FRocket1EndBattleText` · [text/SilphCo5F.asm:19](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo5F.asm#L19) · `SilphCo5FRocket1EndBattleText`

~~~text
Boom!
~~~

### SilphCo5FRocket1AfterBattleText

`_SilphCo5FRocket1AfterBattleText` · [text/SilphCo5F.asm:23](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo5F.asm#L23) · `SilphCo5FRocket1AfterBattleText`

~~~text
It's not smart
to pick a fight
with TEAM ROCKET!
~~~

### SilphCo5FScientistBattleText

`_SilphCo5FScientistBattleText` · [text/SilphCo5F.asm:29](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo5F.asm#L29) · `SilphCo5FScientistBattleText`

~~~text
We study POKé
BALL technology
on this floor!
~~~

### SilphCo5FScientistEndBattleText

`_SilphCo5FScientistEndBattleText` · [text/SilphCo5F.asm:35](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo5F.asm#L35) · `SilphCo5FScientistEndBattleText`

~~~text
Dang!
Blast it!
~~~

### SilphCo5FScientistAfterBattleText

`_SilphCo5FScientistAfterBattleText` · [text/SilphCo5F.asm:40](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo5F.asm#L40) · `SilphCo5FScientistAfterBattleText`

~~~text
We worked on the
ultimate POKé
BALL which would
catch anything!
~~~

### SilphCo5FRockerBattleText

`_SilphCo5FRockerBattleText` · [text/SilphCo5F.asm:47](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo5F.asm#L47) · `SilphCo5FRockerBattleText`

~~~text
Whaaat? There
shouldn't be any
children here?
~~~

### SilphCo5FRockerEndBattleText

`_SilphCo5FRockerEndBattleText` · [text/SilphCo5F_2.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo5F_2.asm#L1) · `SilphCo5FRockerEndBattleText`

~~~text
Oh
goodness!
~~~

### SilphCo5FRockerAfterBattleText

`_SilphCo5FRockerAfterBattleText` · [text/SilphCo5F_2.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo5F_2.asm#L6) · `SilphCo5FRockerAfterBattleText`

~~~text
You're only on 5F.
It's a long way
to my BOSS!
~~~

### SilphCo5FRocket2BattleText

`_SilphCo5FRocket2BattleText` · [text/SilphCo5F_2.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo5F_2.asm#L12) · `SilphCo5FRocket2BattleText`

~~~text
Show TEAM ROCKET
a little respect!
~~~

### SilphCo5FRocket2EndBattleText

`_SilphCo5FRocket2EndBattleText` · [text/SilphCo5F_2.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo5F_2.asm#L17) · `SilphCo5FRocket2EndBattleText`

~~~text
Cough...
Cough...
~~~

### SilphCo5FRocket2AfterBattleText

`_SilphCo5FRocket2AfterBattleText` · [text/SilphCo5F_2.asm:22](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo5F_2.asm#L22) · `SilphCo5FRocket2AfterBattleText`

~~~text
Which reminds me.

KOFFING evolves
into WEEZING!
~~~

### SilphCo5FPokemonReport1Text

`_SilphCo5FPokemonReport1Text` · [text/SilphCo5F_2.asm:29](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo5F_2.asm#L29) · `SilphCo5FPokemonReport1Text`

~~~text
It's a POKéMON
REPORT!

POKéMON LAB
created PORYGON,
the first virtual
reality POKéMON.
~~~

### SilphCo5FPokemonReport2Text

`_SilphCo5FPokemonReport2Text` · [text/SilphCo5F_2.asm:39](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo5F_2.asm#L39) · `SilphCo5FPokemonReport2Text`

~~~text
It's a POKéMON
REPORT!

Over 160 POKéMON
techniques have
been confirmed.
~~~

### SilphCo5FPokemonReport3Text

`_SilphCo5FPokemonReport3Text` · [text/SilphCo5F_2.asm:48](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo5F_2.asm#L48) · `SilphCo5FPokemonReport3Text`

~~~text
It's a POKéMON
REPORT!

4 POKéMON evolve
only when traded
by link-cable.
~~~

## Accès et passages

Sources · `data/maps/objects/SilphCo5F.asm` et `data/maps/headers/SilphCo5F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 24, 0 | [SilphCo6F](SilphCo6F.md) | 2 |
| 2 | 26, 0 | [SilphCo4F](SilphCo4F.md) | 2 |
| 3 | 20, 0 | [SilphCoElevator](SilphCoElevator.md) | 1 |
| 4 | 27, 3 | [SilphCo7F](SilphCo7F.md) | 6 |
| 5 | 9, 15 | [SilphCo9F](SilphCo9F.md) | 5 |
| 6 | 11, 5 | [SilphCo3F](SilphCo3F.md) | 5 |
| 7 | 3, 15 | [SilphCo3F](SilphCo3F.md) | 6 |

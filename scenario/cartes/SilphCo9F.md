# SilphCo9F

[Safrania](../safrania.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 14 | `SILPHCO9F_NURSE` | Fixe, sud | `TEXT_SILPHCO9F_NURSE` | [`SilphCo9FNurseText`](SilphCo9F.md#silphco9fnurseyoulooktiredtext) |
| 2, 4 | `SILPHCO9F_ROCKET1` · visible au départ (`TOGGLE_SILPH_CO_9F_1`) | Fixe, nord | `TEXT_SILPHCO9F_ROCKET1` | `SilphCo9FRocket1Text` |
| 21, 13 | `SILPHCO9F_SCIENTIST` · visible au départ (`TOGGLE_SILPH_CO_9F_2`) | Fixe, sud | `TEXT_SILPHCO9F_SCIENTIST` | `SilphCo9FScientistText` |
| 13, 16 | `SILPHCO9F_ROCKET2` · visible au départ (`TOGGLE_SILPH_CO_9F_3`) | Fixe, nord | `TEXT_SILPHCO9F_ROCKET2` | `SilphCo9FRocket2Text` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `SILPHCO9F_ROCKET1` | `OPP_ROCKET` 37 | Drowzee 28, Grimer 28, Machop 28 |
| `SILPHCO9F_SCIENTIST` | `OPP_SCIENTIST` 10 | Voltorb 28, Koffing 28, Magneton 28 |
| `SILPHCO9F_ROCKET2` | `OPP_ROCKET` 38 | Golbat 28, Drowzee 28, Hypno 28 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `SILPHCO9F_ROCKET1` | 4 | `EVENT_BEAT_SILPH_CO_9F_TRAINER_0` | [`SilphCo9FRocket1BattleText`](SilphCo9F.md#silphco9frocket1battletext) | [`SilphCo9FRocket1EndBattleText`](SilphCo9F.md#silphco9frocket1endbattletext) | [`SilphCo9FRocket1AfterBattleText`](SilphCo9F.md#silphco9frocket1afterbattletext) |
| `SILPHCO9F_SCIENTIST` | 2 | `EVENT_BEAT_SILPH_CO_9F_TRAINER_1` | [`SilphCo9FScientistBattleText`](SilphCo9F.md#silphco9fscientistbattletext) | [`SilphCo9FScientistEndBattleText`](SilphCo9F.md#silphco9fscientistendbattletext) | [`SilphCo9FScientistAfterBattleText`](SilphCo9F.md#silphco9fscientistafterbattletext) |
| `SILPHCO9F_ROCKET2` | 4 | `EVENT_BEAT_SILPH_CO_9F_TRAINER_2` | [`SilphCo9FRocket2BattleText`](SilphCo9F.md#silphco9frocket2battletext) | [`SilphCo9FRocket2EndBattleText`](SilphCo9F.md#silphco9frocket2endbattletext) | [`SilphCo9FRocket2AfterBattleText`](SilphCo9F.md#silphco9frocket2afterbattletext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 2, 15 | `HiddenItems` | `MAX_POTION` |

## Conditions et déroulement

### `scripts/SilphCo9F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `SilphCo9F_Script` | 2–9 | Vers `SilphCo9FGateCallbackScript` |
| `SilphCo9FGateCallbackScript` | 12–26 | Voir `.GateCoordinates` · Vers `SilphCo9F_SetCardKeyDoorYScript` · Vers `SilphCo9F_SetUnlockedSilphCoDoorsScript` · Tester `EVENT_SILPH_CO_9_UNLOCKED_DOOR1` → actif au départ : `.unlock_door1` · Modifier le décor |
| `SilphCo9FGateCallbackScript.unlock_door1` | 28–35 | Tester `EVENT_SILPH_CO_9_UNLOCKED_DOOR2` → actif au départ : `.unlock_door2` · Modifier le décor |
| `SilphCo9FGateCallbackScript.unlock_door2` | 37–44 | Tester `EVENT_SILPH_CO_9_UNLOCKED_DOOR3` → actif au départ : `.unlock_door3` · Modifier le décor |
| `SilphCo9FGateCallbackScript.unlock_door3` | 46–51 | Tester `EVENT_SILPH_CO_9_UNLOCKED_DOOR4` → actif au départ : retour · Modifier le décor |
| `SilphCo9FGateCallbackScript.GateCoordinates` | 54–58 | Cases (1, 4), (9, 2), (9, 5), (5, 6) |
| `SilphCo9F_SetCardKeyDoorYScript.loop_card_key_doors` | 71–81 | Comparer `hli` à `$ff` → égal : `.exit_loop` · Vers `.loop_card_key_doors` |
| `SilphCo9F_SetUnlockedSilphCoDoorsScript` | 97–104 | Comparer à `$1` → différent : `.unlock_door1` · Activer `EVENT_SILPH_CO_9_UNLOCKED_DOOR1` |
| `SilphCo9F_SetUnlockedSilphCoDoorsScript.unlock_door1` | 106–109 | Comparer à `$2` → différent : `.unlock_door2` · Activer `EVENT_SILPH_CO_9_UNLOCKED_DOOR2` |
| `SilphCo9F_SetUnlockedSilphCoDoorsScript.unlock_door2` | 111–114 | Comparer à `$3` → différent : `.unlock_door3` · Activer `EVENT_SILPH_CO_9_UNLOCKED_DOOR3` |
| `SilphCo9F_SetUnlockedSilphCoDoorsScript.unlock_door3` | 116–119 | Comparer à `$4` → différent : retour · Activer `EVENT_SILPH_CO_9_UNLOCKED_DOOR4` |
| `SilphCo9TrainerHeader0` | 137 | `EVENT_BEAT_SILPH_CO_9F_TRAINER_0` · portée 4 · ouverture, fin, après combat → [`_SilphCo9FRocket1BattleText`](SilphCo9F.md#silphco9frocket1battletext) / [`_SilphCo9FRocket1EndBattleText`](SilphCo9F.md#silphco9frocket1endbattletext) / [`_SilphCo9FRocket1AfterBattleText`](SilphCo9F.md#silphco9frocket1afterbattletext) |
| `SilphCo9TrainerHeader1` | 139 | `EVENT_BEAT_SILPH_CO_9F_TRAINER_1` · portée 2 · ouverture, fin, après combat → [`_SilphCo9FScientistBattleText`](SilphCo9F.md#silphco9fscientistbattletext) / [`_SilphCo9FScientistEndBattleText`](SilphCo9F.md#silphco9fscientistendbattletext) / [`_SilphCo9FScientistAfterBattleText`](SilphCo9F.md#silphco9fscientistafterbattletext) |
| `SilphCo9TrainerHeader2` | 141–142 | `EVENT_BEAT_SILPH_CO_9F_TRAINER_2` · portée 4 · ouverture, fin, après combat → [`_SilphCo9FRocket2BattleText`](SilphCo9F.md#silphco9frocket2battletext) / [`_SilphCo9FRocket2EndBattleText`](SilphCo9F.md#silphco9frocket2endbattletext) / [`_SilphCo9FRocket2AfterBattleText`](SilphCo9F.md#silphco9frocket2afterbattletext) |
| [`SilphCo9FNurseText`](SilphCo9F.md#silphco9fnurseyoulooktiredtext) | 145–156 | Tester `EVENT_BEAT_SILPH_CO_GIOVANNI` → actif au départ : `.beat_giovanni` · Texte [`SilphCo9FNurseYouLookTiredText`](SilphCo9F.md#silphco9fnurseyoulooktiredtext) · Soigner l’équipe · Texte [`SilphCo9FNurseDontGiveUpText`](SilphCo9F.md#silphco9fnursedontgiveuptext) |
| `SilphCo9FNurseText.beat_giovanni` | 158–159 | Texte [`SilphCo9FNurseThankYouText`](SilphCo9F.md#silphco9fnursethankyoutext) |

## Dialogues anglais

### SilphCo9FNurseYouLookTiredText

`SilphCo9FNurseYouLookTiredText` · [text/SilphCo9F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo9F.asm#L1) · `SilphCo9FNurseText.YouLookTiredText`

~~~text
You look tired!
You should take a
quick nap!
~~~

### SilphCo9FNurseDontGiveUpText

`SilphCo9FNurseDontGiveUpText` · [text/SilphCo9F.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo9F.asm#L7) · `SilphCo9FNurseText.DontGiveUpText`

~~~text
Don't give up!
~~~

### SilphCo9FNurseThankYouText

`SilphCo9FNurseThankYouText` · [text/SilphCo9F.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo9F.asm#L11) · `SilphCo9FNurseText.ThankYouText`

~~~text
Thank you so
much!
~~~

### SilphCo9FRocket1BattleText

`_SilphCo9FRocket1BattleText` · [text/SilphCo9F.asm:16](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo9F.asm#L16) · `SilphCo9FRocket1BattleText`

~~~text
Your POKéMON seem
to adore you, kid!
~~~

### SilphCo9FRocket1EndBattleText

`_SilphCo9FRocket1EndBattleText` · [text/SilphCo9F.asm:21](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo9F.asm#L21) · `SilphCo9FRocket1EndBattleText`

~~~text
Ghaaah!
~~~

### SilphCo9FRocket1AfterBattleText

`_SilphCo9FRocket1AfterBattleText` · [text/SilphCo9F.asm:25](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo9F.asm#L25) · `SilphCo9FRocket1AfterBattleText`

~~~text
If I had started
as a trainer at
your age...
~~~

### SilphCo9FScientistBattleText

`_SilphCo9FScientistBattleText` · [text/SilphCo9F.asm:31](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo9F.asm#L31) · `SilphCo9FScientistBattleText`

~~~text
Your POKéMON have
weak points! I
can nail them!
~~~

### SilphCo9FScientistEndBattleText

`_SilphCo9FScientistEndBattleText` · [text/SilphCo9F.asm:37](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo9F.asm#L37) · `SilphCo9FScientistEndBattleText`

~~~text
You
hammered me!
~~~

### SilphCo9FScientistAfterBattleText

`_SilphCo9FScientistAfterBattleText` · [text/SilphCo9F.asm:42](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo9F.asm#L42) · `SilphCo9FScientistAfterBattleText`

~~~text
Exploiting weak
spots does work!
Think about
element types!
~~~

### SilphCo9FRocket2BattleText

`_SilphCo9FRocket2BattleText` · [text/SilphCo9F.asm:49](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo9F.asm#L49) · `SilphCo9FRocket2BattleText`

~~~text
I am one of the 4
ROCKET BROTHERS!
~~~

### SilphCo9FRocket2EndBattleText

`_SilphCo9FRocket2EndBattleText` · [text/SilphCo9F.asm:54](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo9F.asm#L54) · `SilphCo9FRocket2EndBattleText`

~~~text
Warg!
Brothers, I lost!
~~~

### SilphCo9FRocket2AfterBattleText

`_SilphCo9FRocket2AfterBattleText` · [text/SilphCo9F.asm:59](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo9F.asm#L59) · `SilphCo9FRocket2AfterBattleText`

~~~text
My brothers will
avenge me!
~~~

## Accès et passages

Sources · `data/maps/objects/SilphCo9F.asm` et `data/maps/headers/SilphCo9F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 14, 0 | [SilphCo10F](SilphCo10F.md) | 1 |
| 2 | 16, 0 | [SilphCo8F](SilphCo8F.md) | 1 |
| 3 | 18, 0 | [SilphCoElevator](SilphCoElevator.md) | 1 |
| 4 | 9, 3 | [SilphCo3F](SilphCo3F.md) | 8 |
| 5 | 17, 15 | [SilphCo5F](SilphCo5F.md) | 5 |

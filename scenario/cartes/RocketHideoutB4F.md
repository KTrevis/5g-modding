# RocketHideoutB4F

[Céladopole](../celadopole.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 25, 3 | `ROCKETHIDEOUTB4F_GIOVANNI` · visible au départ (`TOGGLE_ROCKET_HIDEOUT_B4F_GIOVANNI`) | Fixe, sud | `TEXT_ROCKETHIDEOUTB4F_GIOVANNI` | [`RocketHideoutB4FGiovanniText`](RocketHideoutB4F.md#rockethideoutb4fgiovanniimpressedyougotheretext) |
| 23, 12 | `ROCKETHIDEOUTB4F_ROCKET1` | Fixe, sud | `TEXT_ROCKETHIDEOUTB4F_ROCKET1` | `RocketHideoutB4FRocket1Text` |
| 26, 12 | `ROCKETHIDEOUTB4F_ROCKET2` | Fixe, sud | `TEXT_ROCKETHIDEOUTB4F_ROCKET2` | `RocketHideoutB4FRocket2Text` |
| 11, 2 | `ROCKETHIDEOUTB4F_ROCKET3` | Fixe, sud | `TEXT_ROCKETHIDEOUTB4F_ROCKET3` | `RocketHideoutB4FRocket3Text` |
| 10, 12 | `ROCKETHIDEOUTB4F_HP_UP` · visible au départ (`TOGGLE_ROCKET_HIDEOUT_B4F_ITEM_1`) · objet `HP_UP` | Fixe, sans direction imposée | `TEXT_ROCKETHIDEOUTB4F_HP_UP` | `PickUpItemText` |
| 9, 4 | `ROCKETHIDEOUTB4F_TM_RAZOR_WIND` · visible au départ (`TOGGLE_ROCKET_HIDEOUT_B4F_ITEM_2`) · objet `TM_RAZOR_WIND` | Fixe, sans direction imposée | `TEXT_ROCKETHIDEOUTB4F_TM_RAZOR_WIND` | `PickUpItemText` |
| 12, 20 | `ROCKETHIDEOUTB4F_IRON` · visible au départ (`TOGGLE_ROCKET_HIDEOUT_B4F_ITEM_3`) · objet `IRON` | Fixe, sans direction imposée | `TEXT_ROCKETHIDEOUTB4F_IRON` | `PickUpItemText` |
| 25, 2 | `ROCKETHIDEOUTB4F_SILPH_SCOPE` · masqué au départ (`TOGGLE_ROCKET_HIDEOUT_B4F_ITEM_4`) · objet `SILPH_SCOPE` | Fixe, sans direction imposée | `TEXT_ROCKETHIDEOUTB4F_SILPH_SCOPE` | `PickUpItemText` |
| 10, 2 | `ROCKETHIDEOUTB4F_LIFT_KEY` · masqué au départ (`TOGGLE_ROCKET_HIDEOUT_B4F_ITEM_5`) · objet `LIFT_KEY` | Fixe, sans direction imposée | `TEXT_ROCKETHIDEOUTB4F_LIFT_KEY` | `PickUpItemText` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `ROCKETHIDEOUTB4F_GIOVANNI` | `OPP_GIOVANNI` 1 | Onix 25, Rhyhorn 24, Kangaskhan 29 |
| `ROCKETHIDEOUTB4F_ROCKET1` | `OPP_ROCKET` 16 | Sandshrew 23, Ekans 23, Sandslash 23 |
| `ROCKETHIDEOUTB4F_ROCKET2` | `OPP_ROCKET` 17 | Ekans 23, Sandshrew 23, Arbok 23 |
| `ROCKETHIDEOUTB4F_ROCKET3` | `OPP_ROCKET` 18 | Koffing 21, Zubat 21 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `ROCKETHIDEOUTB4F_ROCKET1` | 0 | `EVENT_BEAT_ROCKET_HIDEOUT_4_TRAINER_0` | [`RocketHideoutB4FRocket1BattleText`](RocketHideoutB4F.md#rockethideoutb4frocket1battletext) | [`RocketHideoutB4FRocket1EndBattleText`](RocketHideoutB4F.md#rockethideoutb4frocket1endbattletext) | [`RocketHideoutB4FRocket1AfterBattleText`](RocketHideoutB4F.md#rockethideoutb4frocket1afterbattletext) |
| `ROCKETHIDEOUTB4F_ROCKET2` | 0 | `EVENT_BEAT_ROCKET_HIDEOUT_4_TRAINER_1` | [`RocketHideoutB4FRocket2BattleText`](RocketHideoutB4F.md#rockethideoutb4frocket2battletext) | [`RocketHideoutB4FRocket2EndBattleText`](RocketHideoutB4F.md#rockethideoutb4frocket2endbattletext) | [`RocketHideoutB4FRocket2AfterBattleText`](RocketHideoutB4F.md#rockethideoutb4frocket2afterbattletext) |
| `ROCKETHIDEOUTB4F_ROCKET3` | 1 | `EVENT_BEAT_ROCKET_HIDEOUT_4_TRAINER_2` | [`RocketHideoutB4FRocket3BattleText`](RocketHideoutB4F.md#rockethideoutb4frocket3battletext) | [`RocketHideoutB4FRocket3EndBattleText`](RocketHideoutB4F.md#rockethideoutb4frocket3endbattletext) | [`RocketHideoutB4FRocket3AfterBattleText`](RocketHideoutB4F.md#rockethideoutb4frocket3afterbattletext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 25, 1 | `HiddenItems` | `SUPER_POTION` |

## Conditions et déroulement

### `scripts/RocketHideoutB4F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `RocketHideoutB4F_Script` | 2–9 | Vers `RocketHideoutB4FDoorCallbackScript` |
| `RocketHideoutB4FDoorCallbackScript` | 12–21 | Tester `EVENT_ROCKET_HIDEOUT_4_DOOR_UNLOCKED` → actif au départ : `.door_already_unlocked` · Tester `EVENT_BEAT_ROCKET_HIDEOUT_4_TRAINER_0` et `EVENT_BEAT_ROCKET_HIDEOUT_4_TRAINER_1` → les deux : `.unlock_door` · Vers `.set_block` |
| `RocketHideoutB4FDoorCallbackScript.unlock_door` | 23–25 | Activer `EVENT_ROCKET_HIDEOUT_4_DOOR_UNLOCKED` |
| `RocketHideoutB4FDoorCallbackScript.set_block` | 29–31 | Modifier le décor |
| `RocketHideoutB4FBeatGiovanniScript` | 48–74 | Comparer `wIsInBattle` à `LOST_BATTLE` → égal : `RocketHideoutB4FSetDefaultScript` · Activer `EVENT_BEAT_ROCKET_HIDEOUT_GIOVANNI` · Texte [`_RocketHideoutB4FGiovanniHopeWeMeetAgainText`](RocketHideoutB4F.md#rockethideoutb4fgiovannihopewemeetagaintext) · Masquer `TOGGLE_ROCKET_HIDEOUT_B4F_GIOVANNI` · Montrer `TOGGLE_ROCKET_HIDEOUT_B4F_ITEM_4` · Suite → `CheckFightingMapTrainers` |
| `RocketHideout4TrainerHeader0` | 92 | `EVENT_BEAT_ROCKET_HIDEOUT_4_TRAINER_0` · portée 0 · ouverture, fin, après combat → [`_RocketHideoutB4FRocket1BattleText`](RocketHideoutB4F.md#rockethideoutb4frocket1battletext) / [`_RocketHideoutB4FRocket1EndBattleText`](RocketHideoutB4F.md#rockethideoutb4frocket1endbattletext) / [`_RocketHideoutB4FRocket1AfterBattleText`](RocketHideoutB4F.md#rockethideoutb4frocket1afterbattletext) |
| `RocketHideout4TrainerHeader1` | 94 | `EVENT_BEAT_ROCKET_HIDEOUT_4_TRAINER_1` · portée 0 · ouverture, fin, après combat → [`_RocketHideoutB4FRocket2BattleText`](RocketHideoutB4F.md#rockethideoutb4frocket2battletext) / [`_RocketHideoutB4FRocket2EndBattleText`](RocketHideoutB4F.md#rockethideoutb4frocket2endbattletext) / [`_RocketHideoutB4FRocket2AfterBattleText`](RocketHideoutB4F.md#rockethideoutb4frocket2afterbattletext) |
| `RocketHideout4TrainerHeader2` | 96–97 | `EVENT_BEAT_ROCKET_HIDEOUT_4_TRAINER_2` · portée 1 · ouverture, fin, après combat → [`_RocketHideoutB4FRocket3BattleText`](RocketHideoutB4F.md#rockethideoutb4frocket3battletext) / [`_RocketHideoutB4FRocket3EndBattleText`](RocketHideoutB4F.md#rockethideoutb4frocket3endbattletext) / [`RocketHideoutB4FRocket3AfterBattleText`](RocketHideoutB4F.md#rockethideoutb4frocket3afterbattletext) |
| [`RocketHideoutB4FGiovanniText`](RocketHideoutB4F.md#rockethideoutb4fgiovanniimpressedyougotheretext) | 100–120 | Tester `EVENT_BEAT_ROCKET_HIDEOUT_GIOVANNI` → actif au départ : `.beat_giovanni` · Texte [`_RocketHideoutB4FGiovanniImpressedYouGotHereText`](RocketHideoutB4F.md#rockethideoutb4fgiovanniimpressedyougotheretext) · Texte [`_RocketHideoutB4FGiovanniWhatCannotBeText`](RocketHideoutB4F.md#rockethideoutb4fgiovanniwhatcannotbetext) · Engager le combat · Suite → `RocketHideoutB4FBeatGiovanniScript` |
| `RocketHideoutB4FGiovanniText.beat_giovanni` | 122–123 | Texte [`_RocketHideoutB4FGiovanniHopeWeMeetAgainText`](RocketHideoutB4F.md#rockethideoutb4fgiovannihopewemeetagaintext) |
| [`RocketHideoutB4FRocket3AfterBattleText`](RocketHideoutB4F.md#rockethideoutb4frocket3afterbattletext) | 190–197 | Texte [`_RocketHideoutB4FRocket3AfterBattleText`](RocketHideoutB4F.md#rockethideoutb4frocket3afterbattletext) · Tester puis activer `EVENT_ROCKET_DROPPED_LIFT_KEY` → actif au départ : `.done` · Montrer `TOGGLE_ROCKET_HIDEOUT_B4F_ITEM_5` |

## Dialogues anglais

### RocketHideoutB4FGiovanniImpressedYouGotHereText

`_RocketHideoutB4FGiovanniImpressedYouGotHereText` · [text/RocketHideoutB4F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB4F.asm#L1) · `RocketHideoutB4FGiovanniText.ImpressedYouGotHereText`

~~~text
So! I must say, I
am impressed you
got here!
~~~

### RocketHideoutB4FGiovanniWhatCannotBeText

`_RocketHideoutB4FGiovanniWhatCannotBeText` · [text/RocketHideoutB4F.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB4F.asm#L7) · `RocketHideoutB4FGiovanniText.WhatCannotBeText`

~~~text
WHAT!
This cannot be!
~~~

### RocketHideoutB4FGiovanniHopeWeMeetAgainText

`_RocketHideoutB4FGiovanniHopeWeMeetAgainText` · [text/RocketHideoutB4F.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB4F.asm#L12) · `RocketHideoutB4FGiovanniHopeWeMeetAgainText`

~~~text
I see that you
raise POKéMON
with utmost care.

A child like you
would never
understand what I
hope to achieve.

I shall step
aside this time!

I hope we meet
again...
~~~

### RocketHideoutB4FRocket1BattleText

`_RocketHideoutB4FRocket1BattleText` · [text/RocketHideoutB4F.asm:29](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB4F.asm#L29) · `RocketHideoutB4FRocket1BattleText`

~~~text
I know you! You
ruined our plans
at MT.MOON!
~~~

### RocketHideoutB4FRocket1EndBattleText

`_RocketHideoutB4FRocket1EndBattleText` · [text/RocketHideoutB4F.asm:35](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB4F.asm#L35) · `RocketHideoutB4FRocket1EndBattleText`

~~~text
Burned
again!
~~~

### RocketHideoutB4FRocket1AfterBattleText

`_RocketHideoutB4FRocket1AfterBattleText` · [text/RocketHideoutB4F.asm:40](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB4F.asm#L40) · `RocketHideoutB4FRocket1AfterBattleText`

~~~text
Do you have
something against
TEAM ROCKET?
~~~

### RocketHideoutB4FRocket2BattleText

`_RocketHideoutB4FRocket2BattleText` · [text/RocketHideoutB4F.asm:46](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB4F.asm#L46) · `RocketHideoutB4FRocket2BattleText`

~~~text
How can you not
see the beauty of
our evil?
~~~

### RocketHideoutB4FRocket2EndBattleText

`_RocketHideoutB4FRocket2EndBattleText` · [text/RocketHideoutB4F.asm:52](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB4F.asm#L52) · `RocketHideoutB4FRocket2EndBattleText`

~~~text
Ayaya!
~~~

### RocketHideoutB4FRocket2AfterBattleText

`_RocketHideoutB4FRocket2AfterBattleText` · [text/RocketHideoutB4F.asm:56](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB4F.asm#L56) · `RocketHideoutB4FRocket2AfterBattleText`

~~~text
BOSS! I'm sorry I
failed you!
~~~

### RocketHideoutB4FRocket3BattleText

`_RocketHideoutB4FRocket3BattleText` · [text/RocketHideoutB4F.asm:61](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB4F.asm#L61) · `RocketHideoutB4FRocket3BattleText`

~~~text
The elevator
doesn't work? Who
has the LIFT KEY?
~~~

### RocketHideoutB4FRocket3EndBattleText

`_RocketHideoutB4FRocket3EndBattleText` · [text/RocketHideoutB4F.asm:67](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB4F.asm#L67) · `RocketHideoutB4FRocket3EndBattleText`

~~~text
No!
~~~

### RocketHideoutB4FRocket3AfterBattleText

`_RocketHideoutB4FRocket3AfterBattleText` · [text/RocketHideoutB4F.asm:71](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB4F.asm#L71) · `RocketHideoutB4FRocket3AfterBattleText.Text`

~~~text
Oh no! I dropped
the LIFT KEY!
~~~

## Accès et passages

Sources · `data/maps/objects/RocketHideoutB4F.asm` et `data/maps/headers/RocketHideoutB4F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 19, 10 | [RocketHideoutB3F](RocketHideoutB3F.md) | 2 |
| 2 | 24, 15 | [RocketHideoutElevator](RocketHideoutElevator.md) | 1 |
| 3 | 25, 15 | [RocketHideoutElevator](RocketHideoutElevator.md) | 2 |

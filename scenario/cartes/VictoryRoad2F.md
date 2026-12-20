# VictoryRoad2F

[Retour à Jadielle et Route Victoire](../route-victoire.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext) · [`_BoulderText`](text_1.md#bouldertext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 12, 9 | `VICTORYROAD2F_HIKER` | Fixe, ouest | `TEXT_VICTORYROAD2F_HIKER` | `VictoryRoad2FHikerText` |
| 21, 13 | `VICTORYROAD2F_SUPER_NERD1` | Fixe, ouest | `TEXT_VICTORYROAD2F_SUPER_NERD1` | `VictoryRoad2FSuperNerd1Text` |
| 19, 8 | `VICTORYROAD2F_COOLTRAINER_M` | Fixe, sud | `TEXT_VICTORYROAD2F_COOLTRAINER_M` | `VictoryRoad2FCooltrainerMText` |
| 4, 2 | `VICTORYROAD2F_SUPER_NERD2` | Fixe, sud | `TEXT_VICTORYROAD2F_SUPER_NERD2` | `VictoryRoad2FSuperNerd2Text` |
| 26, 3 | `VICTORYROAD2F_SUPER_NERD3` | Fixe, ouest | `TEXT_VICTORYROAD2F_SUPER_NERD3` | `VictoryRoad2FSuperNerd3Text` |
| 11, 5 | `VICTORYROAD2F_MOLTRES` · visible au départ (`TOGGLE_MOLTRES`) · `MOLTRES` niv. 50 | Fixe, nord | `TEXT_VICTORYROAD2F_MOLTRES` | `VictoryRoad2FMoltresText` |
| 27, 5 | `VICTORYROAD2F_TM_SUBMISSION` · visible au départ (`TOGGLE_VICTORY_ROAD_2F_ITEM_1`) · objet `TM_SUBMISSION` | Fixe, sans direction imposée | `TEXT_VICTORYROAD2F_TM_SUBMISSION` | `PickUpItemText` |
| 18, 9 | `VICTORYROAD2F_FULL_HEAL` · visible au départ (`TOGGLE_VICTORY_ROAD_2F_ITEM_2`) · objet `FULL_HEAL` | Fixe, sans direction imposée | `TEXT_VICTORYROAD2F_FULL_HEAL` | `PickUpItemText` |
| 9, 11 | `VICTORYROAD2F_TM_MEGA_KICK` · visible au départ (`TOGGLE_VICTORY_ROAD_2F_ITEM_3`) · objet `TM_MEGA_KICK` | Fixe, sans direction imposée | `TEXT_VICTORYROAD2F_TM_MEGA_KICK` | `PickUpItemText` |
| 11, 0 | `VICTORYROAD2F_GUARD_SPEC` · visible au départ (`TOGGLE_VICTORY_ROAD_2F_ITEM_4`) · objet `GUARD_SPEC` | Fixe, sans direction imposée | `TEXT_VICTORYROAD2F_GUARD_SPEC` | `PickUpItemText` |
| 4, 14 | `VICTORYROAD2F_BOULDER1` | Fixe, rocher mobile | `TEXT_VICTORYROAD2F_BOULDER1` | `BoulderText` |
| 5, 5 | `VICTORYROAD2F_BOULDER2` | Fixe, rocher mobile | `TEXT_VICTORYROAD2F_BOULDER2` | `BoulderText` |
| 23, 16 | `VICTORYROAD2F_BOULDER3` · visible au départ (`TOGGLE_VICTORY_ROAD_2F_BOULDER`) | Fixe, rocher mobile | `TEXT_VICTORYROAD2F_BOULDER3` | `BoulderText` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `VICTORYROAD2F_HIKER` | `OPP_BLACKBELT` 9 | Machoke 43, Machop 43, Machoke 43 |
| `VICTORYROAD2F_SUPER_NERD1` | `OPP_JUGGLER` 2 | Drowzee 41, Hypno 41, Kadabra 41, Kadabra 41 |
| `VICTORYROAD2F_COOLTRAINER_M` | `OPP_TAMER` 5 | Persian 44, Golduck 44 |
| `VICTORYROAD2F_SUPER_NERD2` | `OPP_POKEMANIAC` 6 | Charmeleon 40, Lapras 40, Lickitung 40 |
| `VICTORYROAD2F_SUPER_NERD3` | `OPP_JUGGLER` 5 | Mr Mime 48 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `VICTORYROAD2F_HIKER` | 4 | `EVENT_BEAT_VICTORY_ROAD_2_TRAINER_0` | [`VictoryRoad2FHikerBattleText`](VictoryRoad2F.md#victoryroad2fhikerbattletext) | [`VictoryRoad2FHikerEndBattleText`](VictoryRoad2F.md#victoryroad2fhikerendbattletext) | [`VictoryRoad2FHikerAfterBattleText`](VictoryRoad2F.md#victoryroad2fhikerafterbattletext) |
| `VICTORYROAD2F_SUPER_NERD1` | 3 | `EVENT_BEAT_VICTORY_ROAD_2_TRAINER_1` | [`VictoryRoad2FSuperNerd1BattleText`](VictoryRoad2F.md#victoryroad2fsupernerd1battletext) | [`VictoryRoad2FSuperNerd1EndBattleText`](VictoryRoad2F.md#victoryroad2fsupernerd1endbattletext) | [`VictoryRoad2FSuperNerd1AfterBattleText`](VictoryRoad2F.md#victoryroad2fsupernerd1afterbattletext) |
| `VICTORYROAD2F_COOLTRAINER_M` | 3 | `EVENT_BEAT_VICTORY_ROAD_2_TRAINER_2` | [`VictoryRoad2FCooltrainerMBattleText`](VictoryRoad2F.md#victoryroad2fcooltrainermbattletext) | [`VictoryRoad2FCooltrainerMEndBattleText`](VictoryRoad2F.md#victoryroad2fcooltrainermendbattletext) | [`VictoryRoad2FCooltrainerMAfterBattleText`](VictoryRoad2F.md#victoryroad2fcooltrainermafterbattletext) |
| `VICTORYROAD2F_SUPER_NERD2` | 1 | `EVENT_BEAT_VICTORY_ROAD_2_TRAINER_3` | [`VictoryRoad2FSuperNerd2BattleText`](VictoryRoad2F.md#victoryroad2fsupernerd2battletext) | [`VictoryRoad2FSuperNerd2EndBattleText`](VictoryRoad2F.md#victoryroad2fsupernerd2endbattletext) | [`VictoryRoad2FSuperNerd2AfterBattleText`](VictoryRoad2F.md#victoryroad2fsupernerd2afterbattletext) |
| `VICTORYROAD2F_SUPER_NERD3` | 3 | `EVENT_BEAT_VICTORY_ROAD_2_TRAINER_4` | [`VictoryRoad2FSuperNerd3BattleText`](VictoryRoad2F.md#victoryroad2fsupernerd3battletext) | [`VictoryRoad2FSuperNerd3EndBattleText`](VictoryRoad2F.md#victoryroad2fsupernerd3endbattletext) | [`VictoryRoad2FSuperNerd3AfterBattleText`](VictoryRoad2F.md#victoryroad2fsupernerd3afterbattletext) |
| `VICTORYROAD2F_MOLTRES` | 0 | `EVENT_BEAT_MOLTRES` | [`VictoryRoad2FMoltresBattleText`](VictoryRoad2F.md#victoryroad2fmoltresbattletext) | [`VictoryRoad2FMoltresBattleText`](VictoryRoad2F.md#victoryroad2fmoltresbattletext) | [`VictoryRoad2FMoltresBattleText`](VictoryRoad2F.md#victoryroad2fmoltresbattletext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 5, 2 | `HiddenItems` | `ULTRA_BALL` |
| 26, 7 | `HiddenItems` | `FULL_RESTORE` |

## Conditions et déroulement

### `scripts/VictoryRoad2F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `VictoryRoad2FResetBoulderEventScript` | 19 | Effacer `EVENT_VICTORY_ROAD_1_BOULDER_ON_SWITCH` |
| `VictoryRoad2FCheckBoulderEventScript` | 22–28 | Tester `EVENT_VICTORY_ROAD_2_BOULDER_ON_SWITCH1` → inactif au départ : `.not_on_switch` · Vers `VictoryRoad2FReplaceTileBlockScript` |
| `VictoryRoad2FCheckBoulderEventScript.not_on_switch` | 30–33 | Tester `EVENT_VICTORY_ROAD_2_BOULDER_ON_SWITCH2` → inactif au départ : retour |
| `VictoryRoad2FReplaceTileBlockScript` | 35–37 | Modifier le décor |
| `VictoryRoad2FDefaultScript` | 46–56 | Voir `.SwitchCoords` · Tester le rocher · Comparer `wCoordIndex` à `$2` → égal : `.second_switch` · Tester `EVENT_VICTORY_ROAD_2_BOULDER_ON_SWITCH1` · Activer `EVENT_VICTORY_ROAD_2_BOULDER_ON_SWITCH1` · Vers `.set_script_flag` |
| `VictoryRoad2FDefaultScript.second_switch` | 58–60 | Tester `EVENT_VICTORY_ROAD_2_BOULDER_ON_SWITCH2` · Activer `EVENT_VICTORY_ROAD_2_BOULDER_ON_SWITCH2` |
| `VictoryRoad2FDefaultScript.SwitchCoords` | 67–69 | Cases (1, 16), (9, 16) |
| `VictoryRoad2TrainerHeader0` | 90 | `EVENT_BEAT_VICTORY_ROAD_2_TRAINER_0` · portée 4 · ouverture, fin, après combat → [`_VictoryRoad2FHikerBattleText`](VictoryRoad2F.md#victoryroad2fhikerbattletext) / [`_VictoryRoad2FHikerEndBattleText`](VictoryRoad2F.md#victoryroad2fhikerendbattletext) / [`_VictoryRoad2FHikerAfterBattleText`](VictoryRoad2F.md#victoryroad2fhikerafterbattletext) |
| `VictoryRoad2TrainerHeader1` | 92 | `EVENT_BEAT_VICTORY_ROAD_2_TRAINER_1` · portée 3 · ouverture, fin, après combat → [`_VictoryRoad2FSuperNerd1BattleText`](VictoryRoad2F.md#victoryroad2fsupernerd1battletext) / [`_VictoryRoad2FSuperNerd1EndBattleText`](VictoryRoad2F.md#victoryroad2fsupernerd1endbattletext) / [`_VictoryRoad2FSuperNerd1AfterBattleText`](VictoryRoad2F.md#victoryroad2fsupernerd1afterbattletext) |
| `VictoryRoad2TrainerHeader2` | 94 | `EVENT_BEAT_VICTORY_ROAD_2_TRAINER_2` · portée 3 · ouverture, fin, après combat → [`_VictoryRoad2FCooltrainerMBattleText`](VictoryRoad2F.md#victoryroad2fcooltrainermbattletext) / [`_VictoryRoad2FCooltrainerMEndBattleText`](VictoryRoad2F.md#victoryroad2fcooltrainermendbattletext) / [`_VictoryRoad2FCooltrainerMAfterBattleText`](VictoryRoad2F.md#victoryroad2fcooltrainermafterbattletext) |
| `VictoryRoad2TrainerHeader3` | 96 | `EVENT_BEAT_VICTORY_ROAD_2_TRAINER_3` · portée 1 · ouverture, fin, après combat → [`_VictoryRoad2FSuperNerd2BattleText`](VictoryRoad2F.md#victoryroad2fsupernerd2battletext) / [`_VictoryRoad2FSuperNerd2EndBattleText`](VictoryRoad2F.md#victoryroad2fsupernerd2endbattletext) / [`_VictoryRoad2FSuperNerd2AfterBattleText`](VictoryRoad2F.md#victoryroad2fsupernerd2afterbattletext) |
| `VictoryRoad2TrainerHeader4` | 98 | `EVENT_BEAT_VICTORY_ROAD_2_TRAINER_4` · portée 3 · ouverture, fin, après combat → [`_VictoryRoad2FSuperNerd3BattleText`](VictoryRoad2F.md#victoryroad2fsupernerd3battletext) / [`_VictoryRoad2FSuperNerd3EndBattleText`](VictoryRoad2F.md#victoryroad2fsupernerd3endbattletext) / [`_VictoryRoad2FSuperNerd3AfterBattleText`](VictoryRoad2F.md#victoryroad2fsupernerd3afterbattletext) |
| `MoltresTrainerHeader` | 100–101 | `EVENT_BEAT_MOLTRES` · portée 0 · ouverture, fin, après combat → [`_VictoryRoad2FMoltresBattleText`](VictoryRoad2F.md#victoryroad2fmoltresbattletext) / [`_VictoryRoad2FMoltresBattleText`](VictoryRoad2F.md#victoryroad2fmoltresbattletext) / [`_VictoryRoad2FMoltresBattleText`](VictoryRoad2F.md#victoryroad2fmoltresbattletext) |

## Dialogues anglais

### VictoryRoad2FMoltresBattleText

`_VictoryRoad2FMoltresBattleText` · [text/VictoryRoad2F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad2F.asm#L1) · `VictoryRoad2FMoltresBattleText`

~~~text
Gyaoo!
~~~

### VictoryRoad2FHikerBattleText

`_VictoryRoad2FHikerBattleText` · [text/VictoryRoad2F.asm:5](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad2F.asm#L5) · `VictoryRoad2FHikerBattleText`

~~~text
VICTORY ROAD is
the final test
for trainers!
~~~

### VictoryRoad2FHikerEndBattleText

`_VictoryRoad2FHikerEndBattleText` · [text/VictoryRoad2F.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad2F.asm#L11) · `VictoryRoad2FHikerEndBattleText`

~~~text
Aiyah!
~~~

### VictoryRoad2FHikerAfterBattleText

`_VictoryRoad2FHikerAfterBattleText` · [text/VictoryRoad2F.asm:15](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad2F.asm#L15) · `VictoryRoad2FHikerAfterBattleText`

~~~text
If you get stuck,
try moving some
boulders around!
~~~

### VictoryRoad2FSuperNerd1BattleText

`_VictoryRoad2FSuperNerd1BattleText` · [text/VictoryRoad2F.asm:21](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad2F.asm#L21) · `VictoryRoad2FSuperNerd1BattleText`

~~~text
Ah, so you wish
to challenge the
ELITE FOUR?
~~~

### VictoryRoad2FSuperNerd1EndBattleText

`_VictoryRoad2FSuperNerd1EndBattleText` · [text/VictoryRoad2F.asm:27](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad2F.asm#L27) · `VictoryRoad2FSuperNerd1EndBattleText`

~~~text
You
got me!
~~~

### VictoryRoad2FSuperNerd1AfterBattleText

`_VictoryRoad2FSuperNerd1AfterBattleText` · [text/VictoryRoad2F.asm:32](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad2F.asm#L32) · `VictoryRoad2FSuperNerd1AfterBattleText`

~~~text
<RIVAL> also came
through here!
~~~

### VictoryRoad2FCooltrainerMBattleText

`_VictoryRoad2FCooltrainerMBattleText` · [text/VictoryRoad2F.asm:37](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad2F.asm#L37) · `VictoryRoad2FCooltrainerMBattleText`

~~~text
Come on!
I'll whip you!
~~~

### VictoryRoad2FCooltrainerMEndBattleText

`_VictoryRoad2FCooltrainerMEndBattleText` · [text/VictoryRoad2F.asm:42](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad2F.asm#L42) · `VictoryRoad2FCooltrainerMEndBattleText`

~~~text
I got
whipped!
~~~

### VictoryRoad2FCooltrainerMAfterBattleText

`_VictoryRoad2FCooltrainerMAfterBattleText` · [text/VictoryRoad2F.asm:47](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad2F.asm#L47) · `VictoryRoad2FCooltrainerMAfterBattleText`

~~~text
You earned the
right to be on
VICTORY ROAD!
~~~

### VictoryRoad2FSuperNerd2BattleText

`_VictoryRoad2FSuperNerd2BattleText` · [text/VictoryRoad2F.asm:53](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad2F.asm#L53) · `VictoryRoad2FSuperNerd2BattleText`

~~~text
If you can get
through here, you
can go meet the
ELITE FOUR!
~~~

### VictoryRoad2FSuperNerd2EndBattleText

`_VictoryRoad2FSuperNerd2EndBattleText` · [text/VictoryRoad2F.asm:60](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad2F.asm#L60) · `VictoryRoad2FSuperNerd2EndBattleText`

~~~text
No!
Unbelievable!
~~~

### VictoryRoad2FSuperNerd2AfterBattleText

`_VictoryRoad2FSuperNerd2AfterBattleText` · [text/VictoryRoad2F.asm:65](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad2F.asm#L65) · `VictoryRoad2FSuperNerd2AfterBattleText`

~~~text
I can beat you
when it comes to
knowledge about
POKéMON!
~~~

### VictoryRoad2FSuperNerd3BattleText

`_VictoryRoad2FSuperNerd3BattleText` · [text/VictoryRoad2F.asm:72](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad2F.asm#L72) · `VictoryRoad2FSuperNerd3BattleText`

~~~text
Is VICTORY ROAD
too tough?
~~~

### VictoryRoad2FSuperNerd3EndBattleText

`_VictoryRoad2FSuperNerd3EndBattleText` · [text/VictoryRoad2F.asm:77](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad2F.asm#L77) · `VictoryRoad2FSuperNerd3EndBattleText`

~~~text
Well
done!
~~~

### VictoryRoad2FSuperNerd3AfterBattleText

`_VictoryRoad2FSuperNerd3AfterBattleText` · [text/VictoryRoad2F.asm:82](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad2F.asm#L82) · `VictoryRoad2FSuperNerd3AfterBattleText`

~~~text
Many trainers give
up the challenge
here.
~~~

## Accès et passages

Sources · `data/maps/objects/VictoryRoad2F.asm` et `data/maps/headers/VictoryRoad2F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 0, 8 | [VictoryRoad1F](VictoryRoad1F.md) | 3 |
| 2 | 29, 7 | Retour dynamique (`LAST_MAP`) | 4 |
| 3 | 29, 8 | Retour dynamique (`LAST_MAP`) | 4 |
| 4 | 23, 7 | [VictoryRoad3F](VictoryRoad3F.md) | 1 |
| 5 | 25, 14 | [VictoryRoad3F](VictoryRoad3F.md) | 3 |
| 6 | 27, 7 | [VictoryRoad3F](VictoryRoad3F.md) | 2 |
| 7 | 1, 1 | [VictoryRoad3F](VictoryRoad3F.md) | 4 |

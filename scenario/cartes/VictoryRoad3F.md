# VictoryRoad3F

[Retour à Jadielle et Route Victoire](../route-victoire.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext) · [`_BoulderText`](text_1.md#bouldertext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 28, 5 | `VICTORYROAD3F_COOLTRAINER_M1` | Fixe, ouest | `TEXT_VICTORYROAD3F_COOLTRAINER_M1` | `VictoryRoad3FCooltrainerM1Text` |
| 7, 13 | `VICTORYROAD3F_COOLTRAINER_F1` | Fixe, est | `TEXT_VICTORYROAD3F_COOLTRAINER_F1` | `VictoryRoad3FCooltrainerF1Text` |
| 6, 14 | `VICTORYROAD3F_COOLTRAINER_M2` | Fixe, ouest | `TEXT_VICTORYROAD3F_COOLTRAINER_M2` | `VictoryRoad3FCooltrainerM2Text` |
| 13, 3 | `VICTORYROAD3F_COOLTRAINER_F2` | Fixe, est | `TEXT_VICTORYROAD3F_COOLTRAINER_F2` | `VictoryRoad3FCooltrainerF2Text` |
| 26, 5 | `VICTORYROAD3F_MAX_REVIVE` · visible au départ (`TOGGLE_VICTORY_ROAD_3F_ITEM_1`) · objet `MAX_REVIVE` | Fixe, sans direction imposée | `TEXT_VICTORYROAD3F_MAX_REVIVE` | `PickUpItemText` |
| 7, 7 | `VICTORYROAD3F_TM_EXPLOSION` · visible au départ (`TOGGLE_VICTORY_ROAD_3F_ITEM_2`) · objet `TM_EXPLOSION` | Fixe, sans direction imposée | `TEXT_VICTORYROAD3F_TM_EXPLOSION` | `PickUpItemText` |
| 22, 3 | `VICTORYROAD3F_BOULDER1` | Fixe, rocher mobile | `TEXT_VICTORYROAD3F_BOULDER1` | `BoulderText` |
| 13, 12 | `VICTORYROAD3F_BOULDER2` | Fixe, rocher mobile | `TEXT_VICTORYROAD3F_BOULDER2` | `BoulderText` |
| 24, 10 | `VICTORYROAD3F_BOULDER3` | Fixe, rocher mobile | `TEXT_VICTORYROAD3F_BOULDER3` | `BoulderText` |
| 22, 15 | `VICTORYROAD3F_BOULDER4` · visible au départ (`TOGGLE_VICTORY_ROAD_3F_BOULDER`) | Fixe, rocher mobile | `TEXT_VICTORYROAD3F_BOULDER4` | `BoulderText` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `VICTORYROAD3F_COOLTRAINER_M1` | `OPP_COOLTRAINER_M` 2 | Exeggutor 43, Cloyster 43, Arcanine 43 |
| `VICTORYROAD3F_COOLTRAINER_F1` | `OPP_COOLTRAINER_F` 2 | Bellsprout 43, Weepinbell 43, Victreebel 43 |
| `VICTORYROAD3F_COOLTRAINER_M2` | `OPP_COOLTRAINER_M` 3 | Kingler 43, Tentacruel 43, Blastoise 43 |
| `VICTORYROAD3F_COOLTRAINER_F2` | `OPP_COOLTRAINER_F` 3 | Parasect 43, Dewgong 43, Chansey 43 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `VICTORYROAD3F_COOLTRAINER_M1` | 1 | `EVENT_BEAT_VICTORY_ROAD_3_TRAINER_0` | [`VictoryRoad3FCooltrainerM1BattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerm1battletext) | [`VictoryRoad3FCooltrainerM1EndBattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerm1endbattletext) | [`VictoryRoad3FCooltrainerM1AfterBattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerm1afterbattletext) |
| `VICTORYROAD3F_COOLTRAINER_F1` | 4 | `EVENT_BEAT_VICTORY_ROAD_3_TRAINER_1` | [`VictoryRoad3FCooltrainerF1BattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerf1battletext) | [`VictoryRoad3FCooltrainerF1EndBattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerf1endbattletext) | [`VictoryRoad3FCooltrainerF1AfterBattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerf1afterbattletext) |
| `VICTORYROAD3F_COOLTRAINER_M2` | 4 | `EVENT_BEAT_VICTORY_ROAD_3_TRAINER_2` | [`VictoryRoad3FCooltrainerM2BattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerm2battletext) | [`VictoryRoad3FCooltrainerM2EndBattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerm2endbattletext) | [`VictoryRoad3FCooltrainerM2AfterBattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerm2afterbattletext) |
| `VICTORYROAD3F_COOLTRAINER_F2` | 4 | `EVENT_BEAT_VICTORY_ROAD_3_TRAINER_3` | [`VictoryRoad3FCooltrainerF2BattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerf2battletext) | [`VictoryRoad3FCooltrainerF2EndBattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerf2endbattletext) | [`VictoryRoad3FCooltrainerF2AfterBattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerf2afterbattletext) |

## Conditions et déroulement

### `scripts/VictoryRoad3F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `VictoryRoad3F_Script` | 2–9 | Vers `VictoryRoad3FCheckBoulderEventScript` |
| `VictoryRoad3FCheckBoulderEventScript` | 12–21 | Tester `EVENT_VICTORY_ROAD_3_BOULDER_ON_SWITCH1` → inactif au départ : retour · Modifier le décor |
| `VictoryRoad3FDefaultScript` | 30–43 | Tester `BIT_PUSHED_BOULDER` · Effacer `BIT_PUSHED_BOULDER` · Voir `.SwitchOrHoleCoords` · Tester le rocher · Comparer `wCoordIndex` à `$1` → différent : `.handle_hole` · Activer `EVENT_VICTORY_ROAD_3_BOULDER_ON_SWITCH1` |
| `VictoryRoad3FDefaultScript.handle_hole` | 45–52 | Tester puis activer `EVENT_VICTORY_ROAD_3_BOULDER_ON_SWITCH2` → actif au départ : `.check_switch_hole` · Masquer `TOGGLE_VICTORY_ROAD_3F_BOULDER` · Montrer `TOGGLE_VICTORY_ROAD_2F_BOULDER` |
| `VictoryRoad3FDefaultScript.SwitchOrHoleCoords` | 55–57 | Cases (3, 5), (23, 15) |
| `VictoryRoad3FDefaultScript.check_switch_hole` | 60–71 | Voir `.SwitchOrHoleCoords` · Tester le passage · Comparer `wCoordIndex` à `$1` → différent : `.hole` · Effacer `BIT_ON_DUNGEON_WARP` · Effacer `BIT_DUNGEON_WARP` |
| `VictoryRoad3FDefaultScript.hole` | 73–76 | Tester `BIT_ON_DUNGEON_WARP` → inactif : `CheckFightingMapTrainers` |
| `VictoryRoad3TrainerHeader0` | 94 | `EVENT_BEAT_VICTORY_ROAD_3_TRAINER_0` · portée 1 · ouverture, fin, après combat → [`_VictoryRoad3FCooltrainerM1BattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerm1battletext) / [`_VictoryRoad3FCooltrainerM1EndBattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerm1endbattletext) / [`_VictoryRoad3FCooltrainerM1AfterBattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerm1afterbattletext) |
| `VictoryRoad3TrainerHeader1` | 96 | `EVENT_BEAT_VICTORY_ROAD_3_TRAINER_1` · portée 4 · ouverture, fin, après combat → [`_VictoryRoad3FCooltrainerF1BattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerf1battletext) / [`_VictoryRoad3FCooltrainerF1EndBattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerf1endbattletext) / [`_VictoryRoad3FCooltrainerF1AfterBattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerf1afterbattletext) |
| `VictoryRoad3TrainerHeader2` | 98 | `EVENT_BEAT_VICTORY_ROAD_3_TRAINER_2` · portée 4 · ouverture, fin, après combat → [`_VictoryRoad3FCooltrainerM2BattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerm2battletext) / [`_VictoryRoad3FCooltrainerM2EndBattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerm2endbattletext) / [`_VictoryRoad3FCooltrainerM2AfterBattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerm2afterbattletext) |
| `VictoryRoad3TrainerHeader3` | 100–101 | `EVENT_BEAT_VICTORY_ROAD_3_TRAINER_3` · portée 4 · ouverture, fin, après combat → [`_VictoryRoad3FCooltrainerF2BattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerf2battletext) / [`_VictoryRoad3FCooltrainerF2EndBattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerf2endbattletext) / [`_VictoryRoad3FCooltrainerF2AfterBattleText`](VictoryRoad3F.md#victoryroad3fcooltrainerf2afterbattletext) |

## Dialogues anglais

### VictoryRoad3FCooltrainerM1BattleText

`_VictoryRoad3FCooltrainerM1BattleText` · [text/VictoryRoad3F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad3F.asm#L1) · `VictoryRoad3FCooltrainerM1BattleText`

~~~text
I heard rumors of
a child prodigy!
~~~

### VictoryRoad3FCooltrainerM1EndBattleText

`_VictoryRoad3FCooltrainerM1EndBattleText` · [text/VictoryRoad3F.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad3F.asm#L6) · `VictoryRoad3FCooltrainerM1EndBattleText`

~~~text
The
rumors were true!
~~~

### VictoryRoad3FCooltrainerM1AfterBattleText

`_VictoryRoad3FCooltrainerM1AfterBattleText` · [text/VictoryRoad3F.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad3F.asm#L11) · `VictoryRoad3FCooltrainerM1AfterBattleText`

~~~text
You beat GIOVANNI
of TEAM ROCKET?
~~~

### VictoryRoad3FCooltrainerF1BattleText

`_VictoryRoad3FCooltrainerF1BattleText` · [text/VictoryRoad3F.asm:16](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad3F.asm#L16) · `VictoryRoad3FCooltrainerF1BattleText`

~~~text
I'll show you just
how good you are!
~~~

### VictoryRoad3FCooltrainerF1EndBattleText

`_VictoryRoad3FCooltrainerF1EndBattleText` · [text/VictoryRoad3F.asm:21](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad3F.asm#L21) · `VictoryRoad3FCooltrainerF1EndBattleText`

~~~text
I'm
furious!
~~~

### VictoryRoad3FCooltrainerF1AfterBattleText

`_VictoryRoad3FCooltrainerF1AfterBattleText` · [text/VictoryRoad3F.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad3F.asm#L26) · `VictoryRoad3FCooltrainerF1AfterBattleText`

~~~text
You showed me just
how good I was!
~~~

### VictoryRoad3FCooltrainerM2BattleText

`_VictoryRoad3FCooltrainerM2BattleText` · [text/VictoryRoad3F.asm:31](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad3F.asm#L31) · `VictoryRoad3FCooltrainerM2BattleText`

~~~text
Only the chosen
can pass here!
~~~

### VictoryRoad3FCooltrainerM2EndBattleText

`_VictoryRoad3FCooltrainerM2EndBattleText` · [text/VictoryRoad3F.asm:36](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad3F.asm#L36) · `VictoryRoad3FCooltrainerM2EndBattleText`

~~~text
I
don't believe it!
~~~

### VictoryRoad3FCooltrainerM2AfterBattleText

`_VictoryRoad3FCooltrainerM2AfterBattleText` · [text/VictoryRoad3F.asm:41](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad3F.asm#L41) · `VictoryRoad3FCooltrainerM2AfterBattleText`

~~~text
All trainers here
are headed to the
POKéMON LEAGUE!
Be careful!
~~~

### VictoryRoad3FCooltrainerF2BattleText

`_VictoryRoad3FCooltrainerF2BattleText` · [text/VictoryRoad3F.asm:48](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad3F.asm#L48) · `VictoryRoad3FCooltrainerF2BattleText`

~~~text
Trainers live to
seek stronger
opponents!
~~~

### VictoryRoad3FCooltrainerF2EndBattleText

`_VictoryRoad3FCooltrainerF2EndBattleText` · [text/VictoryRoad3F.asm:54](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad3F.asm#L54) · `VictoryRoad3FCooltrainerF2EndBattleText`

~~~text
Oh!
So strong!
~~~

### VictoryRoad3FCooltrainerF2AfterBattleText

`_VictoryRoad3FCooltrainerF2AfterBattleText` · [text/VictoryRoad3F.asm:59](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad3F.asm#L59) · `VictoryRoad3FCooltrainerF2AfterBattleText`

~~~text
By fighting tough
battles, you get
stronger!
~~~

## Accès et passages

Sources · `data/maps/objects/VictoryRoad3F.asm` et `data/maps/headers/VictoryRoad3F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 23, 7 | [VictoryRoad2F](VictoryRoad2F.md) | 4 |
| 2 | 26, 8 | [VictoryRoad2F](VictoryRoad2F.md) | 6 |
| 3 | 27, 15 | [VictoryRoad2F](VictoryRoad2F.md) | 5 |
| 4 | 2, 0 | [VictoryRoad2F](VictoryRoad2F.md) | 7 |

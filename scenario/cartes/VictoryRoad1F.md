# VictoryRoad1F

[Retour à Jadielle et Route Victoire](../route-victoire.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext) · [`_BoulderText`](text_1.md#bouldertext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 7, 5 | `VICTORYROAD1F_COOLTRAINER_F` | Fixe, est | `TEXT_VICTORYROAD1F_COOLTRAINER_F` | `VictoryRoad1FCooltrainerFText` |
| 3, 2 | `VICTORYROAD1F_COOLTRAINER_M` | Fixe, sud | `TEXT_VICTORYROAD1F_COOLTRAINER_M` | `VictoryRoad1FCooltrainerMText` |
| 11, 0 | `VICTORYROAD1F_TM_SKY_ATTACK` · visible au départ (`TOGGLE_VICTORY_ROAD_1F_ITEM_1`) · objet `TM_SKY_ATTACK` | Fixe, sans direction imposée | `TEXT_VICTORYROAD1F_TM_SKY_ATTACK` | `PickUpItemText` |
| 9, 2 | `VICTORYROAD1F_RARE_CANDY` · visible au départ (`TOGGLE_VICTORY_ROAD_1F_ITEM_2`) · objet `RARE_CANDY` | Fixe, sans direction imposée | `TEXT_VICTORYROAD1F_RARE_CANDY` | `PickUpItemText` |
| 5, 15 | `VICTORYROAD1F_BOULDER1` | Fixe, rocher mobile | `TEXT_VICTORYROAD1F_BOULDER1` | `BoulderText` |
| 14, 2 | `VICTORYROAD1F_BOULDER2` | Fixe, rocher mobile | `TEXT_VICTORYROAD1F_BOULDER2` | `BoulderText` |
| 2, 10 | `VICTORYROAD1F_BOULDER3` | Fixe, rocher mobile | `TEXT_VICTORYROAD1F_BOULDER3` | `BoulderText` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `VICTORYROAD1F_COOLTRAINER_F` | `OPP_COOLTRAINER_F` 5 | Persian 44, Ninetales 44 |
| `VICTORYROAD1F_COOLTRAINER_M` | `OPP_COOLTRAINER_M` 5 | Ivysaur 42, Wartortle 42, Charmeleon 42, Charizard 42 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `VICTORYROAD1F_COOLTRAINER_F` | 2 | `EVENT_BEAT_VICTORY_ROAD_1_TRAINER_0` | [`VictoryRoad1FCooltrainerFBattleText`](VictoryRoad1F.md#victoryroad1fcooltrainerfbattletext) | [`VictoryRoad1FCooltrainerFEndBattleText`](VictoryRoad1F.md#victoryroad1fcooltrainerfendbattletext) | [`VictoryRoad1FCooltrainerFAfterBattleText`](VictoryRoad1F.md#victoryroad1fcooltrainerfafterbattletext) |
| `VICTORYROAD1F_COOLTRAINER_M` | 2 | `EVENT_BEAT_VICTORY_ROAD_1_TRAINER_1` | [`VictoryRoad1FCooltrainerMBattleText`](VictoryRoad1F.md#victoryroad1fcooltrainermbattletext) | [`VictoryRoad1FCooltrainerMEndBattleText`](VictoryRoad1F.md#victoryroad1fcooltrainermendbattletext) | [`VictoryRoad1FCooltrainerMAfterBattleText`](VictoryRoad1F.md#victoryroad1fcooltrainermafterbattletext) |

## Conditions et déroulement

### `scripts/VictoryRoad1F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `VictoryRoad1F_Script.next` | 14–19 | Tester `EVENT_VICTORY_ROAD_1_BOULDER_ON_SWITCH` → inactif au départ : retour · Modifier le décor |
| `VictoryRoad1FDefaultScript` | 28–36 | Tester `EVENT_VICTORY_ROAD_1_BOULDER_ON_SWITCH` → actif au départ : `CheckFightingMapTrainers` · Voir `.SwitchCoords` · Tester le rocher · Activer `EVENT_VICTORY_ROAD_1_BOULDER_ON_SWITCH` |
| `VictoryRoad1FDefaultScript.SwitchCoords` | 39–40 | Cases (17, 13) |
| `VictoryRoad1TrainerHeader0` | 55 | `EVENT_BEAT_VICTORY_ROAD_1_TRAINER_0` · portée 2 · ouverture, fin, après combat → [`_VictoryRoad1FCooltrainerFBattleText`](VictoryRoad1F.md#victoryroad1fcooltrainerfbattletext) / [`_VictoryRoad1FCooltrainerFEndBattleText`](VictoryRoad1F.md#victoryroad1fcooltrainerfendbattletext) / [`_VictoryRoad1FCooltrainerFAfterBattleText`](VictoryRoad1F.md#victoryroad1fcooltrainerfafterbattletext) |
| `VictoryRoad1TrainerHeader1` | 57–58 | `EVENT_BEAT_VICTORY_ROAD_1_TRAINER_1` · portée 2 · ouverture, fin, après combat → [`_VictoryRoad1FCooltrainerMBattleText`](VictoryRoad1F.md#victoryroad1fcooltrainermbattletext) / [`_VictoryRoad1FCooltrainerMEndBattleText`](VictoryRoad1F.md#victoryroad1fcooltrainermendbattletext) / [`_VictoryRoad1FCooltrainerMAfterBattleText`](VictoryRoad1F.md#victoryroad1fcooltrainermafterbattletext) |

## Dialogues anglais

### VictoryRoad1FCooltrainerFBattleText

`_VictoryRoad1FCooltrainerFBattleText` · [text/VictoryRoad1F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad1F.asm#L1) · `VictoryRoad1FCooltrainerFBattleText`

~~~text
I wonder if you
are good enough
for me!
~~~

### VictoryRoad1FCooltrainerFEndBattleText

`_VictoryRoad1FCooltrainerFEndBattleText` · [text/VictoryRoad1F.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad1F.asm#L7) · `VictoryRoad1FCooltrainerFEndBattleText`

~~~text
I
lost out!
~~~

### VictoryRoad1FCooltrainerFAfterBattleText

`_VictoryRoad1FCooltrainerFAfterBattleText` · [text/VictoryRoad1F.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad1F.asm#L12) · `VictoryRoad1FCooltrainerFAfterBattleText`

~~~text
I never wanted to
lose to anybody!
~~~

### VictoryRoad1FCooltrainerMBattleText

`_VictoryRoad1FCooltrainerMBattleText` · [text/VictoryRoad1F.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad1F.asm#L17) · `VictoryRoad1FCooltrainerMBattleText`

~~~text
I can see you're
good! Let me see
exactly how good!
~~~

### VictoryRoad1FCooltrainerMEndBattleText

`_VictoryRoad1FCooltrainerMEndBattleText` · [text/VictoryRoad1F.asm:23](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad1F.asm#L23) · `VictoryRoad1FCooltrainerMEndBattleText`

~~~text
I
had a chance...
~~~

### VictoryRoad1FCooltrainerMAfterBattleText

`_VictoryRoad1FCooltrainerMAfterBattleText` · [text/VictoryRoad1F.asm:28](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VictoryRoad1F.asm#L28) · `VictoryRoad1FCooltrainerMAfterBattleText`

~~~text
I concede, you're
better than me!
~~~

## Accès et passages

Sources · `data/maps/objects/VictoryRoad1F.asm` et `data/maps/headers/VictoryRoad1F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 8, 17 | Retour dynamique (`LAST_MAP`) | 3 |
| 2 | 9, 17 | Retour dynamique (`LAST_MAP`) | 3 |
| 3 | 1, 1 | [VictoryRoad2F](VictoryRoad2F.md) | 1 |

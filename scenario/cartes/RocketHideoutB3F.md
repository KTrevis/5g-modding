# RocketHideoutB3F

[Céladopole](../celadopole.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 10, 22 | `ROCKETHIDEOUTB3F_ROCKET1` | Fixe, est | `TEXT_ROCKETHIDEOUTB3F_ROCKET1` | `RocketHideoutB3FRocket1Text` |
| 26, 12 | `ROCKETHIDEOUTB3F_ROCKET2` | Fixe, nord | `TEXT_ROCKETHIDEOUTB3F_ROCKET2` | `RocketHideoutB3FRocket2Text` |
| 26, 17 | `ROCKETHIDEOUTB3F_TM_DOUBLE_EDGE` · visible au départ (`TOGGLE_ROCKET_HIDEOUT_B3F_ITEM_1`) · objet `TM_DOUBLE_EDGE` | Fixe, sans direction imposée | `TEXT_ROCKETHIDEOUTB3F_TM_DOUBLE_EDGE` | `PickUpItemText` |
| 20, 14 | `ROCKETHIDEOUTB3F_RARE_CANDY` · visible au départ (`TOGGLE_ROCKET_HIDEOUT_B3F_ITEM_2`) · objet `RARE_CANDY` | Fixe, sans direction imposée | `TEXT_ROCKETHIDEOUTB3F_RARE_CANDY` | `PickUpItemText` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `ROCKETHIDEOUTB3F_ROCKET1` | `OPP_ROCKET` 14 | Rattata 20, Raticate 20, Drowzee 20 |
| `ROCKETHIDEOUTB3F_ROCKET2` | `OPP_ROCKET` 15 | Machop 21, Machop 21 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `ROCKETHIDEOUTB3F_ROCKET1` | 2 | `EVENT_BEAT_ROCKET_HIDEOUT_3_TRAINER_0` | [`RocketHideoutB3FRocket1BattleText`](RocketHideoutB3F.md#rockethideoutb3frocket1battletext) | [`RocketHideoutB3FRocket1EndBattleText`](RocketHideoutB3F.md#rockethideoutb3frocket1endbattletext) | [`RocketHideoutB3FRocket1AfterBattleText`](RocketHideoutB3F.md#rockethideoutb3frocket1afterbattletext) |
| `ROCKETHIDEOUTB3F_ROCKET2` | 4 | `EVENT_BEAT_ROCKET_HIDEOUT_3_TRAINER_1` | [`RocketHideoutB3FRocket2BattleText`](RocketHideoutB3F.md#rockethideout3battletext) | [`RocketHideoutB3FRocket2EndBattleText`](RocketHideoutB3F.md#rockethideout3endbattletext3) | [`RocketHideoutB3FRocket2AfterBattleText`](RocketHideoutB3F.md#rockethide3afterbattletext3) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 27, 17 | `HiddenItems` | `NUGGET` |

## Conditions et déroulement

### `scripts/RocketHideoutB3F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `RocketHideoutB3FDefaultScript` | 18–35 | Lire `wYCoord` · Lire `wXCoord` · Voir `RocketHideout3ArrowTilePlayerMovement` · Comparer à `$ff` → égal : `CheckFightingMapTrainers` · Activer `BIT_SPINNING` · Marche imposée |
| `RocketHideoutB3FDefaultScript` | 18–35 | Suite → `RocketHideoutB3FPlayerSpinningScript` |
| `RocketHideout3ArrowTilePlayerMovement` | 38–54 | (10, 13) → `RocketHideout3ArrowMovement6` · (10, 19) → `RocketHideout3ArrowMovement1` · (11, 18) → `RocketHideout3ArrowMovement2` · (12, 11) → `RocketHideout3ArrowMovement3` · (12, 17) → `RocketHideout3ArrowMovement4` · (12, 20) → `RocketHideout3ArrowMovement5` |
| `RocketHideout3ArrowTilePlayerMovement` | 38–54 | (13, 16) → `RocketHideout3ArrowMovement6` · (14, 11) → `RocketHideout3ArrowMovement7` · (14, 15) → `RocketHideout3ArrowMovement6` · (14, 17) → `RocketHideout3ArrowMovement8` · (14, 19) → `RocketHideout3ArrowMovement9` · (15, 16) → `RocketHideout3ArrowMovement7` |
| `RocketHideout3ArrowTilePlayerMovement` | 38–54 | (15, 18) → `RocketHideout3ArrowMovement10` · (16, 13) → `RocketHideout3ArrowMovement11` · (17, 12) → `RocketHideout3ArrowMovement10` · (18, 16) → `RocketHideout3ArrowMovement12` |
| `RocketHideout3ArrowMovement1` | 59–62 | Joueur →×4 ↑×4 →×4 |
| `RocketHideout3ArrowMovement2` | 65–67 | Joueur →×4 ↓×4 |
| `RocketHideout3ArrowMovement3` | 70–71 | Joueur ←×2 |
| `RocketHideout3ArrowMovement4` | 74–77 | Joueur →×2 ↑×2 →×4 |
| `RocketHideout3ArrowMovement5` | 80–84 | Joueur ↑×3 →×2 ↑×2 →×4 |
| `RocketHideout3ArrowMovement6` | 87–88 | Joueur →×4 |
| `RocketHideout3ArrowMovement7` | 91–92 | Joueur →×2 |
| `RocketHideout3ArrowMovement8` | 95–97 | Joueur ↑×2 →×4 |
| `RocketHideout3ArrowMovement9` | 100–102 | Joueur ↑×4 →×4 |
| `RocketHideout3ArrowMovement10` | 105–106 | Joueur ↓×4 |
| `RocketHideout3ArrowMovement11` | 109–110 | Joueur ↑×2 |
| `RocketHideout3ArrowMovement12` | 113–114 | Joueur ↑ |
| `RocketHideoutB3FPlayerSpinningScript` | 117–126 | Si non nul → `LoadSpinnerArrowTiles` · Effacer `BIT_SPINNING` · Suite → `RocketHideoutB3FDefaultScript` |
| `RocketHideout3TrainerHeader0` | 138 | `EVENT_BEAT_ROCKET_HIDEOUT_3_TRAINER_0` · portée 2 · ouverture, fin, après combat → [`_RocketHideoutB3FRocket1BattleText`](RocketHideoutB3F.md#rockethideoutb3frocket1battletext) / [`_RocketHideoutB3FRocket1EndBattleText`](RocketHideoutB3F.md#rockethideoutb3frocket1endbattletext) / [`_RocketHideoutB3FRocket1AfterBattleText`](RocketHideoutB3F.md#rockethideoutb3frocket1afterbattletext) |
| `RocketHideout3TrainerHeader1` | 140–141 | `EVENT_BEAT_ROCKET_HIDEOUT_3_TRAINER_1` · portée 4 · ouverture, fin, après combat → [`_RocketHideout3BattleText`](RocketHideoutB3F.md#rockethideout3battletext) / [`_RocketHideout3EndBattleText3`](RocketHideoutB3F.md#rockethideout3endbattletext3) / [`_RocketHide3AfterBattleText3`](RocketHideoutB3F.md#rockethide3afterbattletext3) |

## Dialogues anglais

### RocketHideoutB3FRocket1BattleText

`_RocketHideoutB3FRocket1BattleText` · [text/RocketHideoutB3F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB3F.asm#L1) · `RocketHideoutB3FRocket1BattleText`

~~~text
Stop meddling in
TEAM ROCKET's
affairs!
~~~

### RocketHideoutB3FRocket1EndBattleText

`_RocketHideoutB3FRocket1EndBattleText` · [text/RocketHideoutB3F.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB3F.asm#L7) · `RocketHideoutB3FRocket1EndBattleText`

~~~text
Oof!
Taken down!
~~~

### RocketHideoutB3FRocket1AfterBattleText

`_RocketHideoutB3FRocket1AfterBattleText` · [text/RocketHideoutB3F.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB3F.asm#L12) · `RocketHideoutB3FRocket1AfterBattleText`

~~~text
SILPH SCOPE?
The machine the
BOSS stole. It's
here somewhere.
~~~

### RocketHideout3BattleText

`_RocketHideout3BattleText` · [text/RocketHideoutB3F.asm:19](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB3F.asm#L19) · `RocketHideoutB3FRocket2BattleText`

~~~text
We got word from
upstairs that you
were coming!
~~~

### RocketHideout3EndBattleText3

`_RocketHideout3EndBattleText3` · [text/RocketHideoutB3F.asm:25](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB3F.asm#L25) · `RocketHideoutB3FRocket2EndBattleText`

~~~text
What?
I lost? No!
~~~

### RocketHide3AfterBattleText3

`_RocketHide3AfterBattleText3` · [text/RocketHideoutB3F.asm:30](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB3F.asm#L30) · `RocketHideoutB3FRocket2AfterBattleText`

~~~text
Go ahead and go!
But, you need the
LIFT KEY to run
the elevator!
~~~

## Accès et passages

Sources · `data/maps/objects/RocketHideoutB3F.asm` et `data/maps/headers/RocketHideoutB3F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 25, 6 | [RocketHideoutB2F](RocketHideoutB2F.md) | 2 |
| 2 | 19, 18 | [RocketHideoutB4F](RocketHideoutB4F.md) | 1 |

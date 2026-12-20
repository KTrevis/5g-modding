# RocketHideoutB2F

[Céladopole](../celadopole.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 20, 12 | `ROCKETHIDEOUTB2F_ROCKET` | Fixe, sud | `TEXT_ROCKETHIDEOUTB2F_ROCKET` | `RocketHideoutB2FRocketText` |
| 1, 11 | `ROCKETHIDEOUTB2F_MOON_STONE` · visible au départ (`TOGGLE_ROCKET_HIDEOUT_B2F_ITEM_1`) · objet `MOON_STONE` | Fixe, sans direction imposée | `TEXT_ROCKETHIDEOUTB2F_MOON_STONE` | `PickUpItemText` |
| 16, 8 | `ROCKETHIDEOUTB2F_NUGGET` · visible au départ (`TOGGLE_ROCKET_HIDEOUT_B2F_ITEM_2`) · objet `NUGGET` | Fixe, sans direction imposée | `TEXT_ROCKETHIDEOUTB2F_NUGGET` | `PickUpItemText` |
| 6, 12 | `ROCKETHIDEOUTB2F_TM_HORN_DRILL` · visible au départ (`TOGGLE_ROCKET_HIDEOUT_B2F_ITEM_3`) · objet `TM_HORN_DRILL` | Fixe, sans direction imposée | `TEXT_ROCKETHIDEOUTB2F_TM_HORN_DRILL` | `PickUpItemText` |
| 3, 21 | `ROCKETHIDEOUTB2F_SUPER_POTION` · visible au départ (`TOGGLE_ROCKET_HIDEOUT_B2F_ITEM_4`) · objet `SUPER_POTION` | Fixe, sans direction imposée | `TEXT_ROCKETHIDEOUTB2F_SUPER_POTION` | `PickUpItemText` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `ROCKETHIDEOUTB2F_ROCKET` | `OPP_ROCKET` 13 | Zubat 17, Koffing 17, Grimer 17, Zubat 17, Raticate 17 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `ROCKETHIDEOUTB2F_ROCKET` | 4 | `EVENT_BEAT_ROCKET_HIDEOUT_2_TRAINER_0` | [`RocketHideoutB2FRocketBattleText`](RocketHideoutB2F.md#rockethideoutb2frocketbattletext) | [`RocketHideoutB2FRocketEndBattleText`](RocketHideoutB2F.md#rockethideoutb2frocketendbattletext) | [`RocketHideoutB2FRocketAfterBattleText`](RocketHideoutB2F.md#rockethideoutb2frocketafterbattletext) |

## Conditions et déroulement

### `scripts/RocketHideoutB2F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `RocketHideoutB2FDefaultScript` | 18–35 | Lire `wYCoord` · Lire `wXCoord` · Voir `RocketHideout2ArrowTilePlayerMovement` · Comparer à `$ff` → égal : `CheckFightingMapTrainers` · Activer `BIT_SPINNING` · Marche imposée |
| `RocketHideoutB2FDefaultScript` | 18–35 | Suite → `RocketHideoutB2FPlayerSpinningScript` |
| `RocketHideout2ArrowTilePlayerMovement` | 38–81 | (4, 9) → `RocketHideout2ArrowMovement1` · (4, 11) → `RocketHideout2ArrowMovement2` · (4, 15) → `RocketHideout2ArrowMovement3` · (4, 16) → `RocketHideout2ArrowMovement4` · (4, 19) → `RocketHideout2ArrowMovement1` · (4, 22) → `RocketHideout2ArrowMovement5` |
| `RocketHideout2ArrowTilePlayerMovement` | 38–81 | (5, 14) → `RocketHideout2ArrowMovement6` · (6, 22) → `RocketHideout2ArrowMovement7` · (6, 24) → `RocketHideout2ArrowMovement8` · (8, 9) → `RocketHideout2ArrowMovement9` · (8, 12) → `RocketHideout2ArrowMovement10` · (8, 15) → `RocketHideout2ArrowMovement8` |
| `RocketHideout2ArrowTilePlayerMovement` | 38–81 | (8, 19) → `RocketHideout2ArrowMovement9` · (8, 23) → `RocketHideout2ArrowMovement11` · (9, 14) → `RocketHideout2ArrowMovement12` · (9, 22) → `RocketHideout2ArrowMovement12` · (10, 9) → `RocketHideout2ArrowMovement13` · (10, 10) → `RocketHideout2ArrowMovement14` |
| `RocketHideout2ArrowTilePlayerMovement` | 38–81 | (10, 15) → `RocketHideout2ArrowMovement15` · (10, 17) → `RocketHideout2ArrowMovement16` · (10, 19) → `RocketHideout2ArrowMovement17` · (10, 25) → `RocketHideout2ArrowMovement2` · (11, 14) → `RocketHideout2ArrowMovement18` · (11, 16) → `RocketHideout2ArrowMovement19` |
| `RocketHideout2ArrowTilePlayerMovement` | 38–81 | (11, 18) → `RocketHideout2ArrowMovement12` · (12, 9) → `RocketHideout2ArrowMovement20` · (12, 11) → `RocketHideout2ArrowMovement21` · (12, 13) → `RocketHideout2ArrowMovement22` · (12, 17) → `RocketHideout2ArrowMovement23` · (13, 10) → `RocketHideout2ArrowMovement24` |
| `RocketHideout2ArrowTilePlayerMovement` | 38–81 | (13, 12) → `RocketHideout2ArrowMovement25` · (13, 16) → `RocketHideout2ArrowMovement26` · (13, 18) → `RocketHideout2ArrowMovement27` · (13, 19) → `RocketHideout2ArrowMovement28` · (13, 22) → `RocketHideout2ArrowMovement29` · (13, 23) → `RocketHideout2ArrowMovement30` |
| `RocketHideout2ArrowTilePlayerMovement` | 38–81 | (14, 17) → `RocketHideout2ArrowMovement31` · (15, 16) → `RocketHideout2ArrowMovement12` · (16, 14) → `RocketHideout2ArrowMovement32` · (16, 16) → `RocketHideout2ArrowMovement33` · (16, 18) → `RocketHideout2ArrowMovement34` · (17, 10) → `RocketHideout2ArrowMovement35` |
| `RocketHideout2ArrowTilePlayerMovement` | 38–81 | (17, 11) → `RocketHideout2ArrowMovement36` |
| `RocketHideout2ArrowMovement1` | 86–87 | Joueur ←×2 |
| `RocketHideout2ArrowMovement2` | 90–91 | Joueur →×4 |
| `RocketHideout2ArrowMovement3` | 94–96 | Joueur →×4 ↑×4 |
| `RocketHideout2ArrowMovement4` | 99–102 | Joueur ↑ →×4 ↑×4 |
| `RocketHideout2ArrowMovement5` | 105–107 | Joueur ↑×3 ←×2 |
| `RocketHideout2ArrowMovement6` | 110–112 | Joueur →×4 ↓×2 |
| `RocketHideout2ArrowMovement7` | 115–116 | Joueur ↑×2 |
| `RocketHideout2ArrowMovement8` | 119–120 | Joueur ↑×4 |
| `RocketHideout2ArrowMovement9` | 123–124 | Joueur ←×6 |
| `RocketHideout2ArrowMovement10` | 127–128 | Joueur ↑ |
| `RocketHideout2ArrowMovement11` | 131–133 | Joueur ↑×4 ←×6 |
| `RocketHideout2ArrowMovement12` | 136–137 | Joueur ↓×2 |
| `RocketHideout2ArrowMovement13` | 140–141 | Joueur ←×8 |
| `RocketHideout2ArrowMovement14` | 144–146 | Joueur ↑ ←×8 |
| `RocketHideout2ArrowMovement15` | 149–151 | Joueur ↑×6 ←×8 |
| `RocketHideout2ArrowMovement16` | 154–156 | Joueur →×4 ↑×2 |
| `RocketHideout2ArrowMovement17` | 159–162 | Joueur ↑×2 →×4 ↑×2 |
| `RocketHideout2ArrowMovement18` | 165–168 | Joueur ↓×2 →×4 ↓×2 |
| `RocketHideout2ArrowMovement19` | 171–173 | Joueur →×4 ↓×2 |
| `RocketHideout2ArrowMovement20` | 176–177 | Joueur ←×10 |
| `RocketHideout2ArrowMovement21` | 180–182 | Joueur ↑×2 ←×10 |
| `RocketHideout2ArrowMovement22` | 185–187 | Joueur ↑×4 ←×10 |
| `RocketHideout2ArrowMovement23` | 190–192 | Joueur →×2 ↑×2 |
| `RocketHideout2ArrowMovement24` | 195–197 | Joueur ↓×2 → |
| `RocketHideout2ArrowMovement25` | 200–201 | Joueur → |
| `RocketHideout2ArrowMovement26` | 204–206 | Joueur →×2 ↓×2 |
| `RocketHideout2ArrowMovement27` | 209–211 | Joueur ←×2 ↓×2 |
| `RocketHideout2ArrowMovement28` | 214–218 | Joueur ←×3 ↑×2 →×4 ↑×2 |
| `RocketHideout2ArrowMovement29` | 221–223 | Joueur ←×4 ↓×2 |
| `RocketHideout2ArrowMovement30` | 226–229 | Joueur ←×5 ↑×4 ←×6 |
| `RocketHideout2ArrowMovement31` | 232–233 | Joueur ↑×2 |
| `RocketHideout2ArrowMovement32` | 236–237 | Joueur ↑ |
| `RocketHideout2ArrowMovement33` | 240–241 | Joueur ↑×3 |
| `RocketHideout2ArrowMovement34` | 244–245 | Joueur ↑×5 |
| `RocketHideout2ArrowMovement35` | 248–251 | Joueur ←×4 ↓×2 → |
| `RocketHideout2ArrowMovement36` | 254–257 | Joueur ←×5 ↑×2 ←×10 |
| `RocketHideoutB2FPlayerSpinningScript` | 260–271 | Si non nul → `LoadSpinnerArrowTiles` · Effacer `BIT_SPINNING` · Suite → `RocketHideoutB2FDefaultScript` |
| `RocketHideout2TrainerHeader0` | 284–285 | `EVENT_BEAT_ROCKET_HIDEOUT_2_TRAINER_0` · portée 4 · ouverture, fin, après combat → [`_RocketHideoutB2FRocketBattleText`](RocketHideoutB2F.md#rockethideoutb2frocketbattletext) / [`_RocketHideoutB2FRocketEndBattleText`](RocketHideoutB2F.md#rockethideoutb2frocketendbattletext) / [`_RocketHideoutB2FRocketAfterBattleText`](RocketHideoutB2F.md#rockethideoutb2frocketafterbattletext) |

## Dialogues anglais

### RocketHideoutB2FRocketBattleText

`_RocketHideoutB2FRocketBattleText` · [text/RocketHideoutB2F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB2F.asm#L1) · `RocketHideoutB2FRocketBattleText`

~~~text
BOSS said you can
see GHOSTs with
the SILPH SCOPE!
~~~

### RocketHideoutB2FRocketEndBattleText

`_RocketHideoutB2FRocketEndBattleText` · [text/RocketHideoutB2F.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB2F.asm#L7) · `RocketHideoutB2FRocketEndBattleText`

~~~text
I
surrender!
~~~

### RocketHideoutB2FRocketAfterBattleText

`_RocketHideoutB2FRocketAfterBattleText` · [text/RocketHideoutB2F.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RocketHideoutB2F.asm#L12) · `RocketHideoutB2FRocketAfterBattleText`

~~~text
The TEAM ROCKET
HQ has 4 basement
floors. Can you
reach the BOSS?
~~~

## Accès et passages

Sources · `data/maps/objects/RocketHideoutB2F.asm` et `data/maps/headers/RocketHideoutB2F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 27, 8 | [RocketHideoutB1F](RocketHideoutB1F.md) | 1 |
| 2 | 21, 8 | [RocketHideoutB3F](RocketHideoutB3F.md) | 1 |
| 3 | 24, 19 | [RocketHideoutElevator](RocketHideoutElevator.md) | 1 |
| 4 | 21, 22 | [RocketHideoutB1F](RocketHideoutB1F.md) | 4 |
| 5 | 25, 19 | [RocketHideoutElevator](RocketHideoutElevator.md) | 2 |

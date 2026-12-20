# PokemonTower7F

[Lavanville](../lavanville.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 9, 11 | `POKEMONTOWER7F_ROCKET1` · visible au départ (`TOGGLE_POKEMON_TOWER_7F_ROCKET_1`) | Fixe, est | `TEXT_POKEMONTOWER7F_ROCKET1` | `PokemonTower7FRocket1Text` |
| 12, 9 | `POKEMONTOWER7F_ROCKET2` · visible au départ (`TOGGLE_POKEMON_TOWER_7F_ROCKET_2`) | Fixe, ouest | `TEXT_POKEMONTOWER7F_ROCKET2` | `PokemonTower7FRocket2Text` |
| 9, 7 | `POKEMONTOWER7F_ROCKET3` · visible au départ (`TOGGLE_POKEMON_TOWER_7F_ROCKET_3`) | Fixe, est | `TEXT_POKEMONTOWER7F_ROCKET3` | `PokemonTower7FRocket3Text` |
| 10, 3 | `POKEMONTOWER7F_MR_FUJI` · visible au départ (`TOGGLE_POKEMON_TOWER_7F_MR_FUJI`) | Fixe, sud | `TEXT_POKEMONTOWER7F_MR_FUJI` | [`PokemonTower7FMrFujiText`](PokemonTower7F.md#pokemontower7fmrfujirescuetext) |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `POKEMONTOWER7F_ROCKET1` | `OPP_ROCKET` 19 | Zubat 25, Zubat 25, Golbat 25 |
| `POKEMONTOWER7F_ROCKET2` | `OPP_ROCKET` 20 | Koffing 26, Drowzee 26 |
| `POKEMONTOWER7F_ROCKET3` | `OPP_ROCKET` 21 | Zubat 23, Rattata 23, Raticate 23, Zubat 23 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `POKEMONTOWER7F_ROCKET1` | 3 | `EVENT_BEAT_POKEMONTOWER_7_TRAINER_0` | [`PokemonTower7FRocket1BattleText`](PokemonTower7F.md#pokemontower7frocket1battletext) | [`PokemonTower7FRocket1EndBattleText`](PokemonTower7F.md#pokemontower7frocket1endbattletext) | [`PokemonTower7FRocket1AfterBattleText`](PokemonTower7F.md#pokemontower7frocket1afterbattletext) |
| `POKEMONTOWER7F_ROCKET2` | 3 | `EVENT_BEAT_POKEMONTOWER_7_TRAINER_1` | [`PokemonTower7FRocket2BattleText`](PokemonTower7F.md#pokemontower7frocket2battletext) | [`PokemonTower7FRocket2EndBattleText`](PokemonTower7F.md#pokemontower7frocket2endbattletext) | [`PokemonTower7FRocket2AfterBattleText`](PokemonTower7F.md#pokemontower7frocket2afterbattletext) |
| `POKEMONTOWER7F_ROCKET3` | 3 | `EVENT_BEAT_POKEMONTOWER_7_TRAINER_2` | [`PokemonTower7FRocket3BattleText`](PokemonTower7F.md#pokemontower7frocket3battletext) | [`PokemonTower7FRocket3EndBattleText`](PokemonTower7F.md#pokemontower7frocket3endbattletext) | [`PokemonTower7FRocket3AfterBattleText`](PokemonTower7F.md#pokemontower7frocket3afterbattletext) |

## Conditions et déroulement

### `scripts/PokemonTower7F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `PokemonTower7FEndBattleScript` | 26–41 | Effacer `BIT_SEEN_BY_TRAINER` · Comparer `wIsInBattle` à `LOST_BATTLE` → égal : `PokemonTower7FSetDefaultScript` · Vers `PokemonTower7FRocketLeaveMovementScript` · Suite → `PokemonTower7FHideNPCScript` |
| `PokemonTower7FHideNPCScript.toggleableObjectsListLoop` | 51–65 | Suite → `CheckFightingMapTrainers` |
| `PokemonTower7FWarpToMrFujiHouseScript` | 68–86 | Masquer `TOGGLE_POKEMON_TOWER_7F_MR_FUJI` · Orientation `SPRITE_FACING_UP` · Activer `BIT_WARP_FROM_CUR_SCRIPT` · Suite → `CheckFightingMapTrainers` |
| `PokemonTower7FRocketLeaveMovementScript` | 89–99 | Lire `wYCoord` · Lire `wXCoord` |
| `PokemonTower7FRocketLeaveMovementScript.loop` | 101–112 | Déplacer le PNJ |
| `PokemonTower7FNPCCoordMovementTable` | 121–132 | (9, 12) → `PokemonTower7FRocket1ExitRightDownMovement` · (10, 11) → `PokemonTower7FRocket1ExitDownRightMovement` · (11, 11) → `PokemonTower7FRocketExitDownMovement` · (12, 11) → `PokemonTower7FRocketExitDownMovement` · (12, 10) → `PokemonTower7FRocket2ExitLeftDownMovement` · (11, 9) → `PokemonTower7FRocket2ExitDownLeftMovement` |
| `PokemonTower7FNPCCoordMovementTable` | 121–132 | (10, 9) → `PokemonTower7FRocketExitDownMovement` · (9, 9) → `PokemonTower7FRocketExitDownMovement` · (9, 8) → `PokemonTower7FRocket3ExitRightDownMovement` · (10, 7) → `PokemonTower7FRocketExitDownMovement` · (11, 7) → `PokemonTower7FRocketExitDownMovement` · (12, 7) → `PokemonTower7FRocketExitDownMovement` |
| `PokemonTower7FRocket1ExitRightDownMovement` | 135–142 | PNJ → ↓×5 ← |
| `PokemonTower7FRocket1ExitDownRightMovement` | 145–151 | PNJ ↓ → ↓×4 |
| `PokemonTower7FRocketExitDownMovement` | 154–159 | PNJ ↓×5 |
| `PokemonTower7FRocket2ExitLeftDownMovement` | 162–169 | PNJ ← ↓×6 |
| `PokemonTower7FRocket2ExitDownLeftMovement` | 172–178 | PNJ ↓×3 ← ↓×2 |
| `PokemonTower7FRocket3ExitRightDownMovement` | 181–188 | PNJ → ↓×6 |
| `PokemonTower7TrainerHeader0` | 200 | `EVENT_BEAT_POKEMONTOWER_7_TRAINER_0` · portée 3 · ouverture, fin, après combat → [`_PokemonTower7FRocket1BattleText`](PokemonTower7F.md#pokemontower7frocket1battletext) / [`_PokemonTower7FRocket1EndBattleText`](PokemonTower7F.md#pokemontower7frocket1endbattletext) / [`_PokemonTower7FRocket1AfterBattleText`](PokemonTower7F.md#pokemontower7frocket1afterbattletext) |
| `PokemonTower7TrainerHeader1` | 202 | `EVENT_BEAT_POKEMONTOWER_7_TRAINER_1` · portée 3 · ouverture, fin, après combat → [`_PokemonTower7FRocket2BattleText`](PokemonTower7F.md#pokemontower7frocket2battletext) / [`_PokemonTower7FRocket2EndBattleText`](PokemonTower7F.md#pokemontower7frocket2endbattletext) / [`_PokemonTower7FRocket2AfterBattleText`](PokemonTower7F.md#pokemontower7frocket2afterbattletext) |
| `PokemonTower7TrainerHeader2` | 204–205 | `EVENT_BEAT_POKEMONTOWER_7_TRAINER_2` · portée 3 · ouverture, fin, après combat → [`_PokemonTower7FRocket3BattleText`](PokemonTower7F.md#pokemontower7frocket3battletext) / [`_PokemonTower7FRocket3EndBattleText`](PokemonTower7F.md#pokemontower7frocket3endbattletext) / [`_PokemonTower7FRocket3AfterBattleText`](PokemonTower7F.md#pokemontower7frocket3afterbattletext) |
| [`PokemonTower7FMrFujiText`](PokemonTower7F.md#pokemontower7fmrfujirescuetext) | 226–243 | Texte [`_PokemonTower7FMrFujiRescueText`](PokemonTower7F.md#pokemontower7fmrfujirescuetext) · Activer `EVENT_RESCUED_MR_FUJI` · Activer `EVENT_RESCUED_MR_FUJI_2` · Montrer `TOGGLE_MR_FUJIS_HOUSE_MR_FUJI` · Masquer `TOGGLE_SAFFRON_CITY_E` · Montrer `TOGGLE_SAFFRON_CITY_F` |
| [`PokemonTower7FMrFujiText`](PokemonTower7F.md#pokemontower7fmrfujirescuetext) | 226–243 | Suite → `PokemonTower7FWarpToMrFujiHouseScript` |

## Dialogues anglais

### PokemonTower7FMrFujiRescueText

`_PokemonTower7FMrFujiRescueText` · [text/PokemonTower7F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower7F.asm#L1) · `PokemonTower7FMrFujiText.RescueText`

~~~text
MR.FUJI: Heh? You
came to save me?

Thank you. But, I
came here of my
own free will.

I came to calm
the soul of
CUBONE's mother.

I think MAROWAK's
spirit has gone
to the afterlife.

I must thank you
for your kind
concern!

Follow me to my
home, POKéMON
HOUSE at the foot
of this tower.
~~~

### PokemonTower7FRocket1BattleText

`_PokemonTower7FRocket1BattleText` · [text/PokemonTower7F.asm:27](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower7F.asm#L27) · `PokemonTower7FRocket1BattleText`

~~~text
What do you want?
Why are you here?
~~~

### PokemonTower7FRocket1EndBattleText

`_PokemonTower7FRocket1EndBattleText` · [text/PokemonTower7F.asm:32](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower7F.asm#L32) · `PokemonTower7FRocket1EndBattleText`

~~~text
I give up!
~~~

### PokemonTower7FRocket1AfterBattleText

`_PokemonTower7FRocket1AfterBattleText` · [text/PokemonTower7F.asm:36](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower7F.asm#L36) · `PokemonTower7FRocket1AfterBattleText`

~~~text
I'm not going to
forget this!
~~~

### PokemonTower7FRocket2BattleText

`_PokemonTower7FRocket2BattleText` · [text/PokemonTower7F.asm:41](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower7F.asm#L41) · `PokemonTower7FRocket2BattleText`

~~~text
This old guy came
and complained
about us harming
useless POKéMON!

We're talking it
over as adults!
~~~

### PokemonTower7FRocket2EndBattleText

`_PokemonTower7FRocket2EndBattleText` · [text/PokemonTower7F.asm:51](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower7F.asm#L51) · `PokemonTower7FRocket2EndBattleText`

~~~text
Please!
No more!
~~~

### PokemonTower7FRocket2AfterBattleText

`_PokemonTower7FRocket2AfterBattleText` · [text/PokemonTower7F.asm:56](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower7F.asm#L56) · `PokemonTower7FRocket2AfterBattleText`

~~~text
POKéMON are only
good for making
money!

Stay out of our
business!
~~~

### PokemonTower7FRocket3BattleText

`_PokemonTower7FRocket3BattleText` · [text/PokemonTower7F.asm:65](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower7F.asm#L65) · `PokemonTower7FRocket3BattleText`

~~~text
You're not saving
anyone, kid!
~~~

### PokemonTower7FRocket3EndBattleText

`_PokemonTower7FRocket3EndBattleText` · [text/PokemonTower7F.asm:70](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower7F.asm#L70) · `PokemonTower7FRocket3EndBattleText`

~~~text
Don't
fight us ROCKETs!
~~~

### PokemonTower7FRocket3AfterBattleText

`_PokemonTower7FRocket3AfterBattleText` · [text/PokemonTower7F.asm:75](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PokemonTower7F.asm#L75) · `PokemonTower7FRocket3AfterBattleText`

~~~text
You're not getting
away with this!
~~~

## Accès et passages

Sources · `data/maps/objects/PokemonTower7F.asm` et `data/maps/headers/PokemonTower7F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 9, 16 | [PokemonTower6F](PokemonTower6F.md) | 2 |

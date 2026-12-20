# ViridianGym

[Retour à Jadielle et Route Victoire](../route-victoire.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 2, 1 | `VIRIDIANGYM_GIOVANNI` · visible au départ (`TOGGLE_VIRIDIAN_GYM_GIOVANNI`) | Fixe, sud | `TEXT_VIRIDIANGYM_GIOVANNI` | [`ViridianGymGiovanniText`](ViridianGym.md#viridiangymgiovanniprebattletext) |
| 12, 7 | `VIRIDIANGYM_COOLTRAINER_M1` | Fixe, sud | `TEXT_VIRIDIANGYM_COOLTRAINER_M1` | `ViridianGymCooltrainerM1Text` |
| 11, 11 | `VIRIDIANGYM_HIKER1` | Fixe, nord | `TEXT_VIRIDIANGYM_HIKER1` | `ViridianGymHiker1Text` |
| 10, 7 | `VIRIDIANGYM_ROCKER1` | Fixe, sud | `TEXT_VIRIDIANGYM_ROCKER1` | `ViridianGymRocker1Text` |
| 3, 7 | `VIRIDIANGYM_HIKER2` | Fixe, ouest | `TEXT_VIRIDIANGYM_HIKER2` | `ViridianGymHiker2Text` |
| 13, 5 | `VIRIDIANGYM_COOLTRAINER_M2` | Fixe, est | `TEXT_VIRIDIANGYM_COOLTRAINER_M2` | `ViridianGymCooltrainerM2Text` |
| 10, 1 | `VIRIDIANGYM_HIKER3` | Fixe, sud | `TEXT_VIRIDIANGYM_HIKER3` | `ViridianGymHiker3Text` |
| 2, 16 | `VIRIDIANGYM_ROCKER2` | Fixe, est | `TEXT_VIRIDIANGYM_ROCKER2` | `ViridianGymRocker2Text` |
| 6, 5 | `VIRIDIANGYM_COOLTRAINER_M3` | Fixe, sud | `TEXT_VIRIDIANGYM_COOLTRAINER_M3` | `ViridianGymCooltrainerM3Text` |
| 16, 15 | `VIRIDIANGYM_GYM_GUIDE` | Fixe, sud | `TEXT_VIRIDIANGYM_GYM_GUIDE` | `ViridianGymGymGuideText` |
| 16, 9 | `VIRIDIANGYM_REVIVE` · visible au départ (`TOGGLE_VIRIDIAN_GYM_ITEM`) · objet `REVIVE` | Fixe, sans direction imposée | `TEXT_VIRIDIANGYM_REVIVE` | `PickUpItemText` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `VIRIDIANGYM_GIOVANNI` | `OPP_GIOVANNI` 3 | Rhyhorn 45, Dugtrio 42, Nidoqueen 44, Nidoking 45, Rhydon 50 |
| `VIRIDIANGYM_COOLTRAINER_M1` | `OPP_COOLTRAINER_M` 9 | Sandslash 39, Dugtrio 39 |
| `VIRIDIANGYM_HIKER1` | `OPP_BLACKBELT` 6 | Machop 40, Machoke 40 |
| `VIRIDIANGYM_ROCKER1` | `OPP_TAMER` 3 | Rhyhorn 43 |
| `VIRIDIANGYM_HIKER2` | `OPP_BLACKBELT` 7 | Machoke 43 |
| `VIRIDIANGYM_COOLTRAINER_M2` | `OPP_COOLTRAINER_M` 10 | Rhyhorn 43 |
| `VIRIDIANGYM_HIKER3` | `OPP_BLACKBELT` 8 | Machoke 38, Machop 38, Machoke 38 |
| `VIRIDIANGYM_ROCKER2` | `OPP_TAMER` 4 | Arbok 39, Tauros 39 |
| `VIRIDIANGYM_COOLTRAINER_M3` | `OPP_COOLTRAINER_M` 1 | Nidorino 39, Nidoking 39 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `VIRIDIANGYM_COOLTRAINER_M1` | 4 | `EVENT_BEAT_VIRIDIAN_GYM_TRAINER_0` | [`ViridianGymCooltrainerM1BattleText`](ViridianGym.md#viridiangymcooltrainerm1battletext) | [`ViridianGymCooltrainerM1EndBattleText`](ViridianGym.md#viridiangymcooltrainerm1endbattletext) | [`ViridianGymCooltrainerM1AfterBattleText`](ViridianGym.md#viridiangymcooltrainerm1afterbattletext) |
| `VIRIDIANGYM_HIKER1` | 4 | `EVENT_BEAT_VIRIDIAN_GYM_TRAINER_1` | [`ViridianGymHiker1BattleText`](ViridianGym.md#viridiangymhiker1battletext) | [`ViridianGymHiker1EndBattleText`](ViridianGym.md#viridiangymhiker1endbattletext) | [`ViridianGymHiker1AfterBattleText`](ViridianGym.md#viridiangymhiker1afterbattletext) |
| `VIRIDIANGYM_ROCKER1` | 4 | `EVENT_BEAT_VIRIDIAN_GYM_TRAINER_2` | [`ViridianGymRocker1BattleText`](ViridianGym.md#viridiangymrocker1battletext) | [`ViridianGymRocker1EndBattleText`](ViridianGym.md#viridiangymrocker1endbattletext) | [`ViridianGymRocker1AfterBattleText`](ViridianGym.md#viridiangymrocker1afterbattletext) |
| `VIRIDIANGYM_HIKER2` | 2 | `EVENT_BEAT_VIRIDIAN_GYM_TRAINER_3` | [`ViridianGymHiker2BattleText`](ViridianGym.md#viridiangymhiker2battletext) | [`ViridianGymHiker2EndBattleText`](ViridianGym.md#viridiangymhiker2endbattletext) | [`ViridianGymHiker2AfterBattleText`](ViridianGym.md#viridiangymhiker2afterbattletext) |
| `VIRIDIANGYM_COOLTRAINER_M2` | 3 | `EVENT_BEAT_VIRIDIAN_GYM_TRAINER_4` | [`ViridianGymCooltrainerM2BattleText`](ViridianGym.md#viridiangymcooltrainerm2battletext) | [`ViridianGymCooltrainerM2EndBattleText`](ViridianGym.md#viridiangymcooltrainerm2endbattletext) | [`ViridianGymCooltrainerM2AfterBattleText`](ViridianGym.md#viridiangymcooltrainerm2afterbattletext) |
| `VIRIDIANGYM_HIKER3` | 4 | `EVENT_BEAT_VIRIDIAN_GYM_TRAINER_5` | [`ViridianGymHiker3BattleText`](ViridianGym.md#viridiangymhiker3battletext) | [`ViridianGymHiker3EndBattleText`](ViridianGym.md#viridiangymhiker3endbattletext) | [`ViridianGymHiker3AfterBattleText`](ViridianGym.md#viridiangymhiker3afterbattletext) |
| `VIRIDIANGYM_ROCKER2` | 3 | `EVENT_BEAT_VIRIDIAN_GYM_TRAINER_6` | [`ViridianGymRocker2BattleText`](ViridianGym.md#viridiangymrocker2battletext) | [`ViridianGymRocker2EndBattleText`](ViridianGym.md#viridiangymrocker2endbattletext) | [`ViridianGymRocker2AfterBattleText`](ViridianGym.md#viridiangymrocker2afterbattletext) |
| `VIRIDIANGYM_COOLTRAINER_M3` | 4 | `EVENT_BEAT_VIRIDIAN_GYM_TRAINER_7` | [`ViridianGymCooltrainerM3BattleText`](ViridianGym.md#viridiangymcooltrainerm3battletext) | [`ViridianGymCooltrainerM3EndBattleText`](ViridianGym.md#viridiangymcooltrainerm3endbattletext) | [`ViridianGymCooltrainerM3AfterBattleText`](ViridianGym.md#viridiangymcooltrainerm3afterbattletext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 15, 15 | `GymStatues` | `SPRITE_FACING_UP` |
| 18, 15 | `GymStatues` | `SPRITE_FACING_UP` |

## Conditions et déroulement

### `scripts/ViridianGym.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `ViridianGymDefaultScript` | 35–52 | Lire `wYCoord` · Lire `wXCoord` · Voir `ViridianGymArrowTilePlayerMovement` · Comparer à `$ff` → égal : `CheckFightingMapTrainers` · Marche imposée · Activer `BIT_SPINNING` |
| `ViridianGymDefaultScript` | 35–52 | Suite → `ViridianGymPlayerSpinningScript` |
| `ViridianGymArrowTilePlayerMovement` | 55–67 | (19, 11) → `ViridianGymArrowMovement1` · (19, 1) → `ViridianGymArrowMovement2` · (18, 2) → `ViridianGymArrowMovement3` · (11, 2) → `ViridianGymArrowMovement4` · (16, 10) → `ViridianGymArrowMovement5` · (4, 6) → `ViridianGymArrowMovement6` |
| `ViridianGymArrowTilePlayerMovement` | 55–67 | (5, 13) → `ViridianGymArrowMovement7` · (4, 14) → `ViridianGymArrowMovement8` · (0, 15) → `ViridianGymArrowMovement9` · (1, 15) → `ViridianGymArrowMovement10` · (13, 16) → `ViridianGymArrowMovement11` · (13, 17) → `ViridianGymArrowMovement12` |
| `ViridianGymArrowMovement1` | 70–71 | Joueur ↑×9 |
| `ViridianGymArrowMovement2` | 74–75 | Joueur ←×8 |
| `ViridianGymArrowMovement3` | 78–79 | Joueur ↓×9 |
| `ViridianGymArrowMovement4` | 82–83 | Joueur →×6 |
| `ViridianGymArrowMovement5` | 86–87 | Joueur ↓×2 |
| `ViridianGymArrowMovement6` | 90–91 | Joueur ↓×7 |
| `ViridianGymArrowMovement7` | 94–95 | Joueur →×8 |
| `ViridianGymArrowMovement8` | 98–99 | Joueur →×9 |
| `ViridianGymArrowMovement9` | 102–103 | Joueur ↑×8 |
| `ViridianGymArrowMovement10` | 106–107 | Joueur ↑×6 |
| `ViridianGymArrowMovement11` | 110–111 | Joueur ←×6 |
| `ViridianGymArrowMovement12` | 114–115 | Joueur ←×12 |
| `ViridianGymPlayerSpinningScript` | 118–127 | Si non nul → `.ViridianGymLoadSpinnerArrow` · Effacer `BIT_SPINNING` · Suite → `ViridianGymDefaultScript` |
| `ViridianGymGiovanniPostBattle` | 132–136 | Comparer `wIsInBattle` à `LOST_BATTLE` → égal : `ViridianGymResetScripts` |
| `ViridianGymReceiveTM27` | 139–150 | Texte [`_ViridianGymGiovanniEarthBadgeInfoText`](ViridianGym.md#viridiangymgiovanniearthbadgeinfotext) · Activer `EVENT_BEAT_VIRIDIAN_GYM_GIOVANNI` · Proposer `TM_FISSURE` × 1 → échec : `.bag_full` · Texte [`_ViridianGymGiovanniReceivedTM27Text`](ViridianGym.md#viridiangymgiovannireceivedtm27text) · Activer `EVENT_GOT_TM27` · Vers `.gym_victory` |
| `ViridianGymReceiveTM27.bag_full` | 152–154 | Texte [`_ViridianGymGiovanniTM27NoRoomText`](ViridianGym.md#viridiangymgiovannitm27noroomtext) |
| `ViridianGymReceiveTM27.gym_victory` | 156–168 | Activer `BIT_EARTHBADGE` · Activer `EVENT_BEAT_VIRIDIAN_GYM_TRAINER_0` à `EVENT_BEAT_VIRIDIAN_GYM_TRAINER_7` · Montrer `TOGGLE_ROUTE_22_RIVAL_2` · Activer `EVENT_2ND_ROUTE22_RIVAL_BATTLE`, `EVENT_ROUTE22_RIVAL_WANTS_BATTLE` |
| `ViridianGymTrainerHeader0` | 190 | `EVENT_BEAT_VIRIDIAN_GYM_TRAINER_0` · portée 4 · ouverture, fin, après combat → [`_ViridianGymCooltrainerM1BattleText`](ViridianGym.md#viridiangymcooltrainerm1battletext) / [`_ViridianGymCooltrainerM1EndBattleText`](ViridianGym.md#viridiangymcooltrainerm1endbattletext) / [`_ViridianGymCooltrainerM1AfterBattleText`](ViridianGym.md#viridiangymcooltrainerm1afterbattletext) |
| `ViridianGymTrainerHeader1` | 192 | `EVENT_BEAT_VIRIDIAN_GYM_TRAINER_1` · portée 4 · ouverture, fin, après combat → [`_ViridianGymHiker1BattleText`](ViridianGym.md#viridiangymhiker1battletext) / [`_ViridianGymHiker1EndBattleText`](ViridianGym.md#viridiangymhiker1endbattletext) / [`_ViridianGymHiker1AfterBattleText`](ViridianGym.md#viridiangymhiker1afterbattletext) |
| `ViridianGymTrainerHeader2` | 194 | `EVENT_BEAT_VIRIDIAN_GYM_TRAINER_2` · portée 4 · ouverture, fin, après combat → [`_ViridianGymRocker1BattleText`](ViridianGym.md#viridiangymrocker1battletext) / [`_ViridianGymRocker1EndBattleText`](ViridianGym.md#viridiangymrocker1endbattletext) / [`_ViridianGymRocker1AfterBattleText`](ViridianGym.md#viridiangymrocker1afterbattletext) |
| `ViridianGymTrainerHeader3` | 196 | `EVENT_BEAT_VIRIDIAN_GYM_TRAINER_3` · portée 2 · ouverture, fin, après combat → [`_ViridianGymHiker2BattleText`](ViridianGym.md#viridiangymhiker2battletext) / [`_ViridianGymHiker2EndBattleText`](ViridianGym.md#viridiangymhiker2endbattletext) / [`_ViridianGymHiker2AfterBattleText`](ViridianGym.md#viridiangymhiker2afterbattletext) |
| `ViridianGymTrainerHeader4` | 198 | `EVENT_BEAT_VIRIDIAN_GYM_TRAINER_4` · portée 3 · ouverture, fin, après combat → [`_ViridianGymCooltrainerM2BattleText`](ViridianGym.md#viridiangymcooltrainerm2battletext) / [`_ViridianGymCooltrainerM2EndBattleText`](ViridianGym.md#viridiangymcooltrainerm2endbattletext) / [`_ViridianGymCooltrainerM2AfterBattleText`](ViridianGym.md#viridiangymcooltrainerm2afterbattletext) |
| `ViridianGymTrainerHeader5` | 200 | `EVENT_BEAT_VIRIDIAN_GYM_TRAINER_5` · portée 4 · ouverture, fin, après combat → [`_ViridianGymHiker3BattleText`](ViridianGym.md#viridiangymhiker3battletext) / [`_ViridianGymHiker3EndBattleText`](ViridianGym.md#viridiangymhiker3endbattletext) / [`_ViridianGymHiker3AfterBattleText`](ViridianGym.md#viridiangymhiker3afterbattletext) |
| `ViridianGymTrainerHeader6` | 202 | `EVENT_BEAT_VIRIDIAN_GYM_TRAINER_6` · portée 3 · ouverture, fin, après combat → [`_ViridianGymRocker2BattleText`](ViridianGym.md#viridiangymrocker2battletext) / [`_ViridianGymRocker2EndBattleText`](ViridianGym.md#viridiangymrocker2endbattletext) / [`_ViridianGymRocker2AfterBattleText`](ViridianGym.md#viridiangymrocker2afterbattletext) |
| `ViridianGymTrainerHeader7` | 204–205 | `EVENT_BEAT_VIRIDIAN_GYM_TRAINER_7` · portée 4 · ouverture, fin, après combat → [`_ViridianGymCooltrainerM3BattleText`](ViridianGym.md#viridiangymcooltrainerm3battletext) / [`_ViridianGymCooltrainerM3EndBattleText`](ViridianGym.md#viridiangymcooltrainerm3endbattletext) / [`_ViridianGymCooltrainerM3AfterBattleText`](ViridianGym.md#viridiangymcooltrainerm3afterbattletext) |
| [`ViridianGymGiovanniText`](ViridianGym.md#viridiangymgiovanniprebattletext) | 208–215 | Tester `EVENT_BEAT_VIRIDIAN_GYM_GIOVANNI` → inactif au départ : `.beforeBeat` · Tester `EVENT_GOT_TM27` → actif au départ : `.afterBeat` |
| `ViridianGymGiovanniText.afterBeat` | 217–228 | Texte [`_ViridianGymGiovanniPostBattleAdviceText`](ViridianGym.md#viridiangymgiovannipostbattleadvicetext) · Masquer `TOGGLE_VIRIDIAN_GYM_GIOVANNI` |
| `ViridianGymGiovanniText.beforeBeat` | 230–245 | Texte [`_ViridianGymGiovanniPreBattleText`](ViridianGym.md#viridiangymgiovanniprebattletext) · Texte [`_ViridianGymGiovanniReceivedEarthBadgeText`](ViridianGym.md#viridiangymgiovannireceivedearthbadgetext) · Engager le combat · Suite → `ViridianGymGiovanniPostBattle` |
| `ViridianGymGymGuideText` | 424–429 | Tester `EVENT_BEAT_VIRIDIAN_GYM_GIOVANNI` → actif au départ : `.afterBeat` · Texte [`_ViridianGymGuidePreBattleText`](ViridianGym.md#viridiangymguideprebattletext) |
| `ViridianGymGymGuideText.afterBeat` | 431–432 | Texte [`_ViridianGymGuidePostBattleText`](ViridianGym.md#viridiangymguidepostbattletext) |

## Dialogues anglais

### ViridianGymGiovanniPreBattleText

`_ViridianGymGiovanniPreBattleText` · [text/ViridianGym.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianGym.asm#L1) · `ViridianGymGiovanniText.PreBattleText`

~~~text
Fwahahaha! This is
my hideout!

I planned to
resurrect TEAM
ROCKET here!

But, you have
caught me again!
So be it! This
time, I'm not
holding back!

Once more, you
shall face
GIOVANNI, the
greatest trainer!
~~~

### ViridianGymGiovanniReceivedEarthBadgeText

`_ViridianGymGiovanniReceivedEarthBadgeText` · [text/ViridianGym.asm:21](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianGym.asm#L21) · `ViridianGymGiovanniText.ReceivedEarthBadgeText`

~~~text
Ha!
That was a truly
intense fight!
You have won!
As proof, here is
the EARTHBADGE!
~~~

### ViridianGymGiovanniPostBattleAdviceText

`_ViridianGymGiovanniPostBattleAdviceText` · [text/ViridianGym.asm:30](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianGym.asm#L30) · `ViridianGymGiovanniText.PostBattleAdviceText`

~~~text
Having lost, I
cannot face my
underlings!
TEAM ROCKET is
finished forever!

I will dedicate my
life to the study
of POKéMON!

Let us meet again
some day!
Farewell!
~~~

### ViridianGymGiovanniEarthBadgeInfoText

`_ViridianGymGiovanniEarthBadgeInfoText` · [text/ViridianGym.asm:46](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianGym.asm#L46) · `ViridianGymGiovanniEarthBadgeInfoText`

~~~text
The EARTHBADGE
makes POKéMON of
any level obey!

It is evidence of
your mastery as a
POKéMON trainer!

With it, you can
enter the POKéMON
LEAGUE!

It is my gift for
your POKéMON
LEAGUE challenge!
~~~

### ViridianGymGiovanniReceivedTM27Text

`_ViridianGymGiovanniReceivedTM27Text` · [text/ViridianGym.asm:64](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianGym.asm#L64) · `ViridianGymGiovanniReceivedTM27Text`

~~~text
<PLAYER> received
TM27!
~~~

### ViridianGymGiovanniTM27ExplanationText

`_ViridianGymGiovanniTM27ExplanationText` · [text/ViridianGym.asm:69](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianGym.asm#L69) · `ViridianGymGiovanniTM27ExplanationText`

~~~text
TM27 is FISSURE!
It will take out
POKéMON with just
one hit!

I made it when I
ran the GYM here,
too long ago...
~~~

### ViridianGymGiovanniTM27NoRoomText

`_ViridianGymGiovanniTM27NoRoomText` · [text/ViridianGym.asm:82](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianGym.asm#L82) · `ViridianGymGiovanniTM27NoRoomText`

~~~text
You do not have
space for this!
~~~

### ViridianGymCooltrainerM1BattleText

`_ViridianGymCooltrainerM1BattleText` · [text/ViridianGym.asm:87](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianGym.asm#L87) · `ViridianGymCooltrainerM1BattleText`

~~~text
Heh! You must be
running out of
steam by now!
~~~

### ViridianGymCooltrainerM1EndBattleText

`_ViridianGymCooltrainerM1EndBattleText` · [text/ViridianGym.asm:93](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianGym.asm#L93) · `ViridianGymCooltrainerM1EndBattleText`

~~~text
I
ran out of gas!
~~~

### ViridianGymCooltrainerM1AfterBattleText

`_ViridianGymCooltrainerM1AfterBattleText` · [text/ViridianGym.asm:98](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianGym.asm#L98) · `ViridianGymCooltrainerM1AfterBattleText`

~~~text
You need power to
keep up with our
GYM LEADER!
~~~

### ViridianGymHiker1BattleText

`_ViridianGymHiker1BattleText` · [text/ViridianGym.asm:104](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianGym.asm#L104) · `ViridianGymHiker1BattleText`

~~~text
Rrrroar! I'm
working myself
into a rage!
~~~

### ViridianGymHiker1EndBattleText

`_ViridianGymHiker1EndBattleText` · [text/ViridianGym.asm:110](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianGym.asm#L110) · `ViridianGymHiker1EndBattleText`

~~~text
Wargh!
~~~

### ViridianGymHiker1AfterBattleText

`_ViridianGymHiker1AfterBattleText` · [text/ViridianGym.asm:114](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianGym.asm#L114) · `ViridianGymHiker1AfterBattleText`

~~~text
I'm still not
worthy!
~~~

### ViridianGymRocker1BattleText

`_ViridianGymRocker1BattleText` · [text/ViridianGym.asm:119](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianGym.asm#L119) · `ViridianGymRocker1BattleText`

~~~text
POKéMON and I, we
make wonderful
music together!
~~~

### ViridianGymRocker1EndBattleText

`_ViridianGymRocker1EndBattleText` · [text/ViridianGym.asm:125](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianGym.asm#L125) · `ViridianGymRocker1EndBattleText`

~~~text
You are in
perfect harmony!
~~~

### ViridianGymRocker1AfterBattleText

`_ViridianGymRocker1AfterBattleText` · [text/ViridianGym.asm:130](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianGym.asm#L130) · `ViridianGymRocker1AfterBattleText`

~~~text
Do you know the
identity of our
GYM LEADER?
~~~

### ViridianGymHiker2BattleText

`_ViridianGymHiker2BattleText` · [text/ViridianGym.asm:136](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianGym.asm#L136) · `ViridianGymHiker2BattleText`

~~~text
Karate is the
ultimate form of
martial arts!
~~~

### ViridianGymHiker2EndBattleText

`_ViridianGymHiker2EndBattleText` · [text/ViridianGym.asm:142](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianGym.asm#L142) · `ViridianGymHiker2EndBattleText`

~~~text
Atcho!
~~~

### ViridianGymHiker2AfterBattleText

`_ViridianGymHiker2AfterBattleText` · [text/ViridianGym.asm:146](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianGym.asm#L146) · `ViridianGymHiker2AfterBattleText`

~~~text
If my POKéMON
were as good at
Karate as I...
~~~

### ViridianGymCooltrainerM2BattleText

`_ViridianGymCooltrainerM2BattleText` · [text/ViridianGym.asm:152](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianGym.asm#L152) · `ViridianGymCooltrainerM2BattleText`

~~~text
The truly talented
win with style!
~~~

### ViridianGymCooltrainerM2EndBattleText

`_ViridianGymCooltrainerM2EndBattleText` · [text/ViridianGym.asm:157](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianGym.asm#L157) · `ViridianGymCooltrainerM2EndBattleText`

~~~text
I
lost my grip!
~~~

### ViridianGymCooltrainerM2AfterBattleText

`_ViridianGymCooltrainerM2AfterBattleText` · [text/ViridianGym.asm:162](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianGym.asm#L162) · `ViridianGymCooltrainerM2AfterBattleText`

~~~text
The LEADER will
scold me!
~~~

### ViridianGymHiker3BattleText

`_ViridianGymHiker3BattleText` · [text/ViridianGym.asm:167](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianGym.asm#L167) · `ViridianGymHiker3BattleText`

~~~text
I'm the KARATE
KING! Your fate
rests with me!
~~~

### ViridianGymHiker3EndBattleText

`_ViridianGymHiker3EndBattleText` · [text/ViridianGym.asm:173](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianGym.asm#L173) · `ViridianGymHiker3EndBattleText`

~~~text
Ayah!
~~~

### ViridianGymHiker3AfterBattleText

`_ViridianGymHiker3AfterBattleText` · [text/ViridianGym.asm:177](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianGym.asm#L177) · `ViridianGymHiker3AfterBattleText`

~~~text
POKéMON LEAGUE?
You? Don't get
cocky!
~~~

### ViridianGymRocker2BattleText

`_ViridianGymRocker2BattleText` · [text/ViridianGym.asm:183](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianGym.asm#L183) · `ViridianGymRocker2BattleText`

~~~text
Your POKéMON will
cower at the
crack of my whip!
~~~

### ViridianGymRocker2EndBattleText

`_ViridianGymRocker2EndBattleText` · [text/ViridianGym.asm:189](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianGym.asm#L189) · `ViridianGymRocker2EndBattleText`

~~~text
Yowch!
Whiplash!
~~~

### ViridianGymRocker2AfterBattleText

`_ViridianGymRocker2AfterBattleText` · [text/ViridianGym.asm:194](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianGym.asm#L194) · `ViridianGymRocker2AfterBattleText`

~~~text
Wait! I was just
careless!
~~~

### ViridianGymCooltrainerM3BattleText

`_ViridianGymCooltrainerM3BattleText` · [text/ViridianGym.asm:199](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianGym.asm#L199) · `ViridianGymCooltrainerM3BattleText`

~~~text
VIRIDIAN GYM was
closed for a long
time, but now our
LEADER is back!
~~~

### ViridianGymCooltrainerM3EndBattleText

`_ViridianGymCooltrainerM3EndBattleText` · [text/ViridianGym.asm:206](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianGym.asm#L206) · `ViridianGymCooltrainerM3EndBattleText`

~~~text
I
was beaten?
~~~

### ViridianGymCooltrainerM3AfterBattleText

`_ViridianGymCooltrainerM3AfterBattleText` · [text/ViridianGym.asm:211](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianGym.asm#L211) · `ViridianGymCooltrainerM3AfterBattleText`

~~~text
You can go onto
POKéMON LEAGUE
only by defeating
our GYM LEADER!
~~~

### ViridianGymGuidePreBattleText

`_ViridianGymGuidePreBattleText` · [text/ViridianGym.asm:218](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianGym.asm#L218) · `ViridianGymGuidePreBattleText`

~~~text
Yo! Champ in
making!

Even I don't know
VIRIDIAN LEADER's
identity!

This will be the
toughest of all
the GYM LEADERs!

I heard that the
trainers here
like ground-type
POKéMON!
~~~

### ViridianGymGuidePostBattleText

`_ViridianGymGuidePostBattleText` · [text/ViridianGym.asm:236](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianGym.asm#L236) · `ViridianGymGuidePostBattleText`

~~~text
Blow me away!
GIOVANNI was the
GYM LEADER here?
~~~

## Accès et passages

Sources · `data/maps/objects/ViridianGym.asm` et `data/maps/headers/ViridianGym.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 16, 17 | Retour dynamique (`LAST_MAP`) | 5 |
| 2 | 17, 17 | Retour dynamique (`LAST_MAP`) | 5 |

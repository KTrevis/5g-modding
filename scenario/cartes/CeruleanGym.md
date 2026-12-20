# CeruleanGym

[Azuria](../azuria.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 4, 2 | `CERULEANGYM_MISTY` | Fixe, sud | `TEXT_CERULEANGYM_MISTY` | [`CeruleanGymMistyText`](CeruleanGym.md#ceruleangymmistyprebattletext) |
| 2, 3 | `CERULEANGYM_COOLTRAINER_F` | Fixe, est | `TEXT_CERULEANGYM_COOLTRAINER_F` | `CeruleanGymCooltrainerFText` |
| 8, 7 | `CERULEANGYM_SWIMMER` | Fixe, ouest | `TEXT_CERULEANGYM_SWIMMER` | `CeruleanGymSwimmerText` |
| 7, 10 | `CERULEANGYM_GYM_GUIDE` | Fixe, sud | `TEXT_CERULEANGYM_GYM_GUIDE` | [`CeruleanGymGymGuideText`](CeruleanGym.md#ceruleangymgymguidechampinmakingtext) |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `CERULEANGYM_MISTY` | `OPP_MISTY` 1 | Staryu 18, Starmie 21 |
| `CERULEANGYM_COOLTRAINER_F` | `OPP_JR_TRAINER_F` 1 | Goldeen 19 |
| `CERULEANGYM_SWIMMER` | `OPP_SWIMMER` 1 | Horsea 16, Shellder 16 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `CERULEANGYM_COOLTRAINER_F` | 3 | `EVENT_BEAT_CERULEAN_GYM_TRAINER_0` | [`CeruleanGymBattleText1`](CeruleanGym.md#ceruleangymbattletext1) | [`CeruleanGymEndBattleText1`](CeruleanGym.md#ceruleangymendbattletext1) | [`CeruleanGymAfterBattleText1`](CeruleanGym.md#ceruleangymafterbattletext1) |
| `CERULEANGYM_SWIMMER` | 3 | `EVENT_BEAT_CERULEAN_GYM_TRAINER_1` | [`CeruleanGymBattleText2`](CeruleanGym.md#ceruleangymbattletext2) | [`CeruleanGymEndBattleText2`](CeruleanGym.md#ceruleangymendbattletext2) | [`CeruleanGymAfterBattleText2`](CeruleanGym.md#ceruleangymafterbattletext2) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 3, 11 | `GymStatues` | `SPRITE_FACING_UP` |
| 6, 11 | `GymStatues` | `SPRITE_FACING_UP` |

## Conditions et déroulement

### `scripts/CeruleanGym.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `CeruleanGymMistyPostBattleScript` | 40–44 | Comparer `wIsInBattle` à `LOST_BATTLE` → égal : `CeruleanGymResetScripts` |
| `CeruleanGymReceiveTM11` | 47–58 | Texte [`_CeruleanGymMistyCascadeBadgeInfoText`](CeruleanGym.md#ceruleangymmistycascadebadgeinfotext) · Activer `EVENT_BEAT_MISTY` · Proposer `TM_BUBBLEBEAM` × 1 → échec : `.BagFull` · Texte [`_CeruleanGymMistyReceivedTM11Text`](CeruleanGym.md#ceruleangymmistyreceivedtm11text) · Activer `EVENT_GOT_TM11` · Vers `.gymVictory` |
| `CeruleanGymReceiveTM11.BagFull` | 60–62 | Texte [`_CeruleanGymMistyTM11NoRoomText`](CeruleanGym.md#ceruleangymmistytm11noroomtext) |
| `CeruleanGymReceiveTM11.gymVictory` | 64–72 | Activer `BIT_CASCADEBADGE` · Activer `EVENT_BEAT_CERULEAN_GYM_TRAINER_0`, `EVENT_BEAT_CERULEAN_GYM_TRAINER_1` |
| `CeruleanGymTrainerHeader0` | 87 | `EVENT_BEAT_CERULEAN_GYM_TRAINER_0` · portée 3 · ouverture, fin, après combat → [`_CeruleanGymBattleText1`](CeruleanGym.md#ceruleangymbattletext1) / [`_CeruleanGymEndBattleText1`](CeruleanGym.md#ceruleangymendbattletext1) / [`_CeruleanGymAfterBattleText1`](CeruleanGym.md#ceruleangymafterbattletext1) |
| `CeruleanGymTrainerHeader1` | 89–90 | `EVENT_BEAT_CERULEAN_GYM_TRAINER_1` · portée 3 · ouverture, fin, après combat → [`_CeruleanGymBattleText2`](CeruleanGym.md#ceruleangymbattletext2) / [`_CeruleanGymEndBattleText2`](CeruleanGym.md#ceruleangymendbattletext2) / [`_CeruleanGymAfterBattleText2`](CeruleanGym.md#ceruleangymafterbattletext2) |
| [`CeruleanGymMistyText`](CeruleanGym.md#ceruleangymmistyprebattletext) | 93–100 | Tester `EVENT_BEAT_MISTY` → inactif au départ : `.beforeBeat` · Tester `EVENT_GOT_TM11` → actif au départ : `.afterBeat` |
| `CeruleanGymMistyText.afterBeat` | 102–104 | Texte [`_CeruleanGymMistyTM11ExplanationText`](CeruleanGym.md#ceruleangymmistytm11explanationtext) |
| `CeruleanGymMistyText.beforeBeat` | 106–123 | Texte [`_CeruleanGymMistyPreBattleText`](CeruleanGym.md#ceruleangymmistyprebattletext) · Texte [`_CeruleanGymMistyReceivedCascadeBadgeText`](CeruleanGym.md#ceruleangymmistyreceivedcascadebadgetext) · Engager le combat · Suite → `CeruleanGymMistyPostBattleScript` |
| [`CeruleanGymGymGuideText`](CeruleanGym.md#ceruleangymgymguidechampinmakingtext) | 191–196 | Tester `EVENT_BEAT_MISTY` → actif au départ : `.afterBeat` · Texte [`_CeruleanGymGymGuideChampInMakingText`](CeruleanGym.md#ceruleangymgymguidechampinmakingtext) |
| `CeruleanGymGymGuideText.afterBeat` | 198–199 | Texte [`_CeruleanGymGymGuideBeatMistyText`](CeruleanGym.md#ceruleangymgymguidebeatmistytext) |

## Dialogues anglais

### CeruleanGymMistyPreBattleText

`_CeruleanGymMistyPreBattleText` · [text/CeruleanGym.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanGym.asm#L1) · `CeruleanGymMistyText.PreBattleText`

~~~text
Hi, you're a new
face!

Trainers who want
to turn pro have
to have a policy
about POKéMON!

What is your
approach when you
catch POKéMON?

My policy is an
all-out offensive
with water-type
POKéMON!
~~~

### CeruleanGymMistyTM11ExplanationText

`_CeruleanGymMistyTM11ExplanationText` · [text/CeruleanGym.asm:20](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanGym.asm#L20) · `CeruleanGymMistyText.TM11ExplanationText`

~~~text
TM11 teaches
BUBBLEBEAM!

Use it on an
aquatic POKéMON!
~~~

### CeruleanGymMistyCascadeBadgeInfoText

`_CeruleanGymMistyCascadeBadgeInfoText` · [text/CeruleanGym.asm:28](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanGym.asm#L28) · `CeruleanGymMistyCascadeBadgeInfoText`

~~~text
The CASCADEBADGE
makes all POKéMON
up to L30 obey!

That includes
even outsiders!

There's more, you
can now use CUT
any time!

You can CUT down
small bushes to
open new paths!

You can also have
my favorite TM!
~~~

### CeruleanGymMistyReceivedTM11Text

`_CeruleanGymMistyReceivedTM11Text` · [text/CeruleanGym.asm:48](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanGym.asm#L48) · `CeruleanGymMistyReceivedTM11Text`

~~~text
<PLAYER> received
TM11!
~~~

### CeruleanGymMistyTM11NoRoomText

`_CeruleanGymMistyTM11NoRoomText` · [text/CeruleanGym.asm:53](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanGym.asm#L53) · `CeruleanGymMistyTM11NoRoomText`

~~~text
You better make
room for this!
~~~

### CeruleanGymMistyReceivedCascadeBadgeText

`_CeruleanGymMistyReceivedCascadeBadgeText` · [text/CeruleanGym.asm:58](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanGym.asm#L58) · `CeruleanGymMistyReceivedCascadeBadgeText`

~~~text
Wow!
You're too much!

All right!

You can have the
CASCADEBADGE to
show you beat me!
~~~

### CeruleanGymBattleText1

`_CeruleanGymBattleText1` · [text/CeruleanGym.asm:69](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanGym.asm#L69) · `CeruleanGymBattleText1`

~~~text
I'm more than good
enough for you!

MISTY can wait!
~~~

### CeruleanGymEndBattleText1

`_CeruleanGymEndBattleText1` · [text/CeruleanGym.asm:76](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanGym.asm#L76) · `CeruleanGymEndBattleText1`

~~~text
You
overwhelmed me!
~~~

### CeruleanGymAfterBattleText1

`_CeruleanGymAfterBattleText1` · [text/CeruleanGym.asm:81](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanGym.asm#L81) · `CeruleanGymAfterBattleText1`

~~~text
You have to face
other trainers to
find out how good
you really are.
~~~

### CeruleanGymBattleText2

`_CeruleanGymBattleText2` · [text/CeruleanGym.asm:88](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanGym.asm#L88) · `CeruleanGymBattleText2`

~~~text
Splash!

I'm first up!
Let's do it!
~~~

### CeruleanGymEndBattleText2

`_CeruleanGymEndBattleText2` · [text/CeruleanGym.asm:95](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanGym.asm#L95) · `CeruleanGymEndBattleText2`

~~~text
That
can't be!
~~~

### CeruleanGymAfterBattleText2

`_CeruleanGymAfterBattleText2` · [text/CeruleanGym.asm:100](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanGym.asm#L100) · `CeruleanGymAfterBattleText2`

~~~text
MISTY is going to
keep improving!

She won't lose to
someone like you!
~~~

### CeruleanGymGymGuideChampInMakingText

`_CeruleanGymGymGuideChampInMakingText` · [text/CeruleanGym.asm:108](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanGym.asm#L108) · `CeruleanGymGymGuideText.ChampInMakingText`

~~~text
Yo! Champ in
making!

Here's my advice!

The LEADER, MISTY,
is a pro who uses
water POKéMON!

You can drain all
their water with
plant POKéMON!

Or, zap them with
electricity!
~~~

### CeruleanGymGymGuideBeatMistyText

`_CeruleanGymGymGuideBeatMistyText` · [text/CeruleanGym.asm:126](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanGym.asm#L126) · `CeruleanGymGymGuideText.BeatMistyText`

~~~text
You beat MISTY!
What'd I tell ya?

You and me kid,
we make a pretty
darn good team!
~~~

## Accès et passages

Sources · `data/maps/objects/CeruleanGym.asm` et `data/maps/headers/CeruleanGym.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 4, 13 | Retour dynamique (`LAST_MAP`) | 4 |
| 2 | 5, 13 | Retour dynamique (`LAST_MAP`) | 4 |

# PewterGym

[Route 2, Forêt de Jade et Argenta](../argenta.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [YES / NO](choix.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 4, 1 | `PEWTERGYM_BROCK` | Fixe, sud | `TEXT_PEWTERGYM_BROCK` | [`PewterGymBrockText`](PewterGym.md#pewtergymbrockprebattletext) |
| 3, 6 | `PEWTERGYM_COOLTRAINER_M` | Fixe, est | `TEXT_PEWTERGYM_COOLTRAINER_M` | `PewterGymCooltrainerMText` |
| 7, 10 | `PEWTERGYM_GYM_GUIDE` | Fixe, sud | `TEXT_PEWTERGYM_GYM_GUIDE` | `PewterGymGuideText` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `PEWTERGYM_BROCK` | `OPP_BROCK` 1 | Geodude 12, Onix 14 |
| `PEWTERGYM_COOLTRAINER_M` | `OPP_JR_TRAINER_M` 1 | Diglett 11, Sandshrew 11 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `PEWTERGYM_COOLTRAINER_M` | 5 | `EVENT_BEAT_PEWTER_GYM_TRAINER_0` | [`PewterGymCooltrainerMBattleText`](PewterGym.md#pewtergymcooltrainermbattletext) | [`PewterGymCooltrainerMEndBattleText`](PewterGym.md#pewtergymcooltrainermendbattletext) | [`PewterGymCooltrainerMAfterBattleText`](PewterGym.md#pewtergymcooltrainermafterbattletext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 3, 10 | `GymStatues` | `SPRITE_FACING_UP` |
| 6, 10 | `GymStatues` | `SPRITE_FACING_UP` |

## Conditions et déroulement

### `scripts/PewterGym.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `PewterGymBrockPostBattle` | 40–44 | Comparer `wIsInBattle` à `LOST_BATTLE` → égal : `PewterGymResetScripts` |
| `PewterGymScriptReceiveTM34` | 47–58 | Texte [`_PewterGymBrockWaitTakeThisText`](PewterGym.md#pewtergymbrockwaittakethistext) · Activer `EVENT_BEAT_BROCK` · Proposer `TM_BIDE` × 1 → échec : `.BagFull` · Texte [`_PewterGymReceivedTM34Text`](PewterGym.md#pewtergymreceivedtm34text) + [`_TM34ExplanationText`](PewterGym.md#tm34explanationtext) · Activer `EVENT_GOT_TM34` · Vers `.gymVictory` |
| `PewterGymScriptReceiveTM34.BagFull` | 60–62 | Texte [`_PewterGymTM34NoRoomText`](PewterGym.md#pewtergymtm34noroomtext) |
| `PewterGymScriptReceiveTM34.gymVictory` | 64–81 | Activer `BIT_BOULDERBADGE` · Masquer `TOGGLE_GYM_GUY` · Masquer `TOGGLE_ROUTE_22_RIVAL_1` · Effacer `EVENT_1ST_ROUTE22_RIVAL_BATTLE`, `EVENT_ROUTE22_RIVAL_WANTS_BATTLE` · Activer `EVENT_BEAT_PEWTER_GYM_TRAINER_0` |
| `PewterGymTrainerHeader0` | 95–96 | `EVENT_BEAT_PEWTER_GYM_TRAINER_0` · portée 5 · ouverture, fin, après combat → [`_PewterGymCooltrainerMBattleText`](PewterGym.md#pewtergymcooltrainermbattletext) / [`_PewterGymCooltrainerMEndBattleText`](PewterGym.md#pewtergymcooltrainermendbattletext) / [`_PewterGymCooltrainerMAfterBattleText`](PewterGym.md#pewtergymcooltrainermafterbattletext) |
| [`PewterGymBrockText`](PewterGym.md#pewtergymbrockprebattletext) | 99–106 | Tester `EVENT_BEAT_BROCK` → inactif au départ : `.beforeBeat` · Tester `EVENT_GOT_TM34` → actif au départ : `.afterBeat` |
| `PewterGymBrockText.afterBeat` | 108–110 | Texte [`_PewterGymBrockPostBattleAdviceText`](PewterGym.md#pewtergymbrockpostbattleadvicetext) |
| `PewterGymBrockText.beforeBeat` | 112–130 | Texte [`_PewterGymBrockPreBattleText`](PewterGym.md#pewtergymbrockprebattletext) · Texte [`_PewterGymBrockReceivedBoulderBadgeText`](PewterGym.md#pewtergymbrockreceivedboulderbadgetext) + [`_PewterGymBrockBoulderBadgeInfoText`](PewterGym.md#pewtergymbrockboulderbadgeinfotext) · Engager le combat · Suite → `PewterGymBrockPostBattle` |
| `PewterGymGuideText` | 181–193 | Tester `BIT_BOULDERBADGE` → actif : `.afterBeat` · Texte [`_PewterGymGuidePreAdviceText`](PewterGym.md#pewtergymguidepreadvicetext) · Choix oui/non · Lire `wCurrentMenuItem` · Si non nul → `.PewterGymGuideBeginAdviceText` · Texte [`_PewterGymGuideBeginAdviceText`](PewterGym.md#pewtergymguidebeginadvicetext) |
| `PewterGymGuideText` | 181–193 | Vers `.PewterGymGuideAdviceText` |
| `PewterGymGuideText.PewterGymGuideBeginAdviceText` | 195–196 | Texte [`_PewterGymGuideFreeServiceText`](PewterGym.md#pewtergymguidefreeservicetext) |
| `PewterGymGuideText.PewterGymGuideAdviceText` | 198–200 | Texte [`_PewterGymGuideAdviceText`](PewterGym.md#pewtergymguideadvicetext) |
| `PewterGymGuideText.afterBeat` | 202–203 | Texte [`_PewterGymGuidePostBattleText`](PewterGym.md#pewtergymguidepostbattletext) |

## Dialogues anglais

### PewterGymBrockPreBattleText

`_PewterGymBrockPreBattleText` · [text/PewterGym.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterGym.asm#L1) · `PewterGymBrockText.PreBattleText`

~~~text
I'm BROCK!
I'm PEWTER's GYM
LEADER!

I believe in rock
hard defense and
determination!

That's why my
POKéMON are all
the rock-type!

Do you still want
to challenge me?
Fine then! Show
me your best!
~~~

### PewterGymBrockPostBattleAdviceText

`_PewterGymBrockPostBattleAdviceText` · [text/PewterGym_2.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterGym_2.asm#L1) · `PewterGymBrockText.PostBattleAdviceText`

~~~text
There are all
kinds of trainers
in the world!

You appear to be
very gifted as a
POKéMON trainer!

Go to the GYM in
CERULEAN and test
your abilities!
~~~

### PewterGymBrockWaitTakeThisText

`_PewterGymBrockWaitTakeThisText` · [text/PewterGym_2.asm:15](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterGym_2.asm#L15) · `PewterGymBrockWaitTakeThisText`

~~~text
Wait! Take this
with you!
~~~

### PewterGymReceivedTM34Text

`_PewterGymReceivedTM34Text` · [text/PewterGym_2.asm:20](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterGym_2.asm#L20) · `PewterGymReceivedTM34Text`

~~~text
<PLAYER> received
TM34!
~~~

### TM34ExplanationText

`_TM34ExplanationText` · [text/PewterGym_2.asm:25](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterGym_2.asm#L25) · `PewterGymReceivedTM34Text`

~~~text
A TM contains a
technique that
can be taught to
POKéMON!

A TM is good only
once! So when you
use one to teach
a new technique,
pick the POKéMON
carefully!

TM34 contains
BIDE!

Your POKéMON will
absorb damage in
battle then pay
it back double!
~~~

### PewterGymTM34NoRoomText

`_PewterGymTM34NoRoomText` · [text/PewterGym_2.asm:49](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterGym_2.asm#L49) · `PewterGymTM34NoRoomText`

~~~text
You don't have
room for this!
~~~

### PewterGymBrockReceivedBoulderBadgeText

`_PewterGymBrockReceivedBoulderBadgeText` · [text/PewterGym_2.asm:54](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterGym_2.asm#L54) · `PewterGymBrockReceivedBoulderBadgeText`

~~~text
I took
you for granted.

As proof of your
victory, here's
the BOULDERBADGE!

<PLAYER> received
the BOULDERBADGE!
~~~

### PewterGymBrockBoulderBadgeInfoText

`_PewterGymBrockBoulderBadgeInfoText` · [text/PewterGym_2.asm:66](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterGym_2.asm#L66) · `PewterGymBrockReceivedBoulderBadgeText`

~~~text
That's an official
POKéMON LEAGUE
BADGE!

Its bearer's
POKéMON become
more powerful!

The technique
FLASH can now be
used any time!
~~~

### PewterGymCooltrainerMBattleText

`_PewterGymCooltrainerMBattleText` · [text/PewterGym_2.asm:82](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterGym_2.asm#L82) · `PewterGymCooltrainerMBattleText`

~~~text
Stop right there,
kid!

You're still light
years from facing
BROCK!
~~~

### PewterGymCooltrainerMEndBattleText

`_PewterGymCooltrainerMEndBattleText` · [text/PewterGym_2.asm:91](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterGym_2.asm#L91) · `PewterGymCooltrainerMEndBattleText`

~~~text
Darn!

Light years isn't
time! It measures
distance!
~~~

### PewterGymCooltrainerMAfterBattleText

`_PewterGymCooltrainerMAfterBattleText` · [text/PewterGym_2.asm:99](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterGym_2.asm#L99) · `PewterGymCooltrainerMAfterBattleText`

~~~text
You're pretty hot,
but not as hot
as BROCK!
~~~

### PewterGymGuidePreAdviceText

`_PewterGymGuidePreAdviceText` · [text/PewterGym_2.asm:105](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterGym_2.asm#L105) · `PewterGymGuidePreAdviceText`

~~~text
Hiya! I can tell
you have what it
takes to become a
POKéMON champ!

I'm no trainer,
but I can tell
you how to win!

Let me take you
to the top!
~~~

### PewterGymGuideBeginAdviceText

`_PewterGymGuideBeginAdviceText` · [text/PewterGym_2.asm:119](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterGym_2.asm#L119) · `PewterGymGuideBeginAdviceText`

~~~text
All right! Let's
get happening!
~~~

### PewterGymGuideAdviceText

`_PewterGymGuideAdviceText` · [text/PewterGym_2.asm:124](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterGym_2.asm#L124) · `PewterGymGuideAdviceText`

~~~text
The 1st POKéMON
out in a match is
at the top of the
POKéMON LIST!

By changing the
order of POKéMON,
matches could be
made easier!
~~~

### PewterGymGuideFreeServiceText

`_PewterGymGuideFreeServiceText` · [text/PewterGym_2.asm:136](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterGym_2.asm#L136) · `PewterGymGuideFreeServiceText`

~~~text
It's a free
service! Let's
get happening!
~~~

### PewterGymGuidePostBattleText

`_PewterGymGuidePostBattleText` · [text/PewterGym_2.asm:142](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterGym_2.asm#L142) · `PewterGymGuidePostBattleText`

~~~text
Just as I thought!
You're POKéMON
champ material!
~~~

## Accès et passages

Sources · `data/maps/objects/PewterGym.asm` et `data/maps/headers/PewterGym.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 4, 13 | Retour dynamique (`LAST_MAP`) | 3 |
| 2 | 5, 13 | Retour dynamique (`LAST_MAP`) | 3 |

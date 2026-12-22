# PewterGym

[Route 2, Viridian Forest and Pewter City](../pewter.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [YES / NO](choices.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 4, 1 | `PEWTERGYM_BROCK` | Stationary, facing south | `TEXT_PEWTERGYM_BROCK` | [`PewterGymBrockText`](PewterGym.md#pewtergymbrockprebattletext) |
| 3, 6 | `PEWTERGYM_COOLTRAINER_M` | Stationary, facing east | `TEXT_PEWTERGYM_COOLTRAINER_M` | `PewterGymCooltrainerMText` |
| 7, 10 | `PEWTERGYM_GYM_GUIDE` | Stationary, facing south | `TEXT_PEWTERGYM_GYM_GUIDE` | `PewterGymGuideText` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `PEWTERGYM_BROCK` | `OPP_BROCK` 1 | Geodude 12, Onix 14 |
| `PEWTERGYM_COOLTRAINER_M` | `OPP_JR_TRAINER_M` 1 | Diglett 11, Sandshrew 11 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `PEWTERGYM_COOLTRAINER_M` | 5 | `EVENT_BEAT_PEWTER_GYM_TRAINER_0` | [`PewterGymCooltrainerMBattleText`](PewterGym.md#pewtergymcooltrainermbattletext) | [`PewterGymCooltrainerMEndBattleText`](PewterGym.md#pewtergymcooltrainermendbattletext) | [`PewterGymCooltrainerMAfterBattleText`](PewterGym.md#pewtergymcooltrainermafterbattletext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 3, 10 | `GymStatues` | `SPRITE_FACING_UP` |
| 6, 10 | `GymStatues` | `SPRITE_FACING_UP` |

## Conditions and sequence

### `scripts/PewterGym.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `PewterGymBrockPostBattle` | 40–44 | Compare `wIsInBattle` to `LOST_BATTLE` → equal: `PewterGymResetScripts` |
| `PewterGymScriptReceiveTM34` | 47–58 | Text [`_PewterGymBrockWaitTakeThisText`](PewterGym.md#pewtergymbrockwaittakethistext) · Set `EVENT_BEAT_BROCK` · Offer `TM_BIDE` × 1 → failure: `.BagFull` · Text [`_PewterGymReceivedTM34Text`](PewterGym.md#pewtergymreceivedtm34text) + [`_TM34ExplanationText`](PewterGym.md#tm34explanationtext) · Set `EVENT_GOT_TM34` · To `.gymVictory` |
| `PewterGymScriptReceiveTM34.BagFull` | 60–62 | Text [`_PewterGymTM34NoRoomText`](PewterGym.md#pewtergymtm34noroomtext) |
| `PewterGymScriptReceiveTM34.gymVictory` | 64–81 | Set `BIT_BOULDERBADGE` · Hide `TOGGLE_GYM_GUY` · Hide `TOGGLE_ROUTE_22_RIVAL_1` · Clear `EVENT_1ST_ROUTE22_RIVAL_BATTLE`, `EVENT_ROUTE22_RIVAL_WANTS_BATTLE` · Set `EVENT_BEAT_PEWTER_GYM_TRAINER_0` |
| `PewterGymTrainerHeader0` | 95–96 | `EVENT_BEAT_PEWTER_GYM_TRAINER_0` · range 5 · opening, defeat, after battle → [`_PewterGymCooltrainerMBattleText`](PewterGym.md#pewtergymcooltrainermbattletext) / [`_PewterGymCooltrainerMEndBattleText`](PewterGym.md#pewtergymcooltrainermendbattletext) / [`_PewterGymCooltrainerMAfterBattleText`](PewterGym.md#pewtergymcooltrainermafterbattletext) |
| [`PewterGymBrockText`](PewterGym.md#pewtergymbrockprebattletext) | 99–106 | Check `EVENT_BEAT_BROCK` → initially clear: `.beforeBeat` · Check `EVENT_GOT_TM34` → initially set: `.afterBeat` |
| `PewterGymBrockText.afterBeat` | 108–110 | Text [`_PewterGymBrockPostBattleAdviceText`](PewterGym.md#pewtergymbrockpostbattleadvicetext) |
| `PewterGymBrockText.beforeBeat` | 112–130 | Text [`_PewterGymBrockPreBattleText`](PewterGym.md#pewtergymbrockprebattletext) · Text [`_PewterGymBrockReceivedBoulderBadgeText`](PewterGym.md#pewtergymbrockreceivedboulderbadgetext) + [`_PewterGymBrockBoulderBadgeInfoText`](PewterGym.md#pewtergymbrockboulderbadgeinfotext) · Engage in the fight · Next → `PewterGymBrockPostBattle` |
| `PewterGymGuideText` | 181–193 | Check `BIT_BOULDERBADGE` → active: `.afterBeat` · Text [`_PewterGymGuidePreAdviceText`](PewterGym.md#pewtergymguidepreadvicetext) · Choice yes/no · Read `wCurrentMenuItem` · If not zero → `.PewterGymGuideBeginAdviceText` · Text [`_PewterGymGuideBeginAdviceText`](PewterGym.md#pewtergymguidebeginadvicetext) |
| `PewterGymGuideText` | 181–193 | To `.PewterGymGuideAdviceText` |
| `PewterGymGuideText.PewterGymGuideBeginAdviceText` | 195–196 | Text [`_PewterGymGuideFreeServiceText`](PewterGym.md#pewtergymguidefreeservicetext) |
| `PewterGymGuideText.PewterGymGuideAdviceText` | 198–200 | Text [`_PewterGymGuideAdviceText`](PewterGym.md#pewtergymguideadvicetext) |
| `PewterGymGuideText.afterBeat` | 202–203 | Text [`_PewterGymGuidePostBattleText`](PewterGym.md#pewtergymguidepostbattletext) |

## English dialogue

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

## Exits and connections

Sources · `data/maps/objects/PewterGym.asm` and `data/maps/headers/PewterGym.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 4, 13 | Dynamic return (`LAST_MAP`) | 3 |
| 2 | 5, 13 | Dynamic return (`LAST_MAP`) | 3 |

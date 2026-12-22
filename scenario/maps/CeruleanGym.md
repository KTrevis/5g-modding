# CeruleanGym

[Cerulean City](../cerulean.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 4, 2 | `CERULEANGYM_MISTY` | Stationary, facing south | `TEXT_CERULEANGYM_MISTY` | [`CeruleanGymMistyText`](CeruleanGym.md#ceruleangymmistyprebattletext) |
| 2, 3 | `CERULEANGYM_COOLTRAINER_F` | Stationary, facing east | `TEXT_CERULEANGYM_COOLTRAINER_F` | `CeruleanGymCooltrainerFText` |
| 8, 7 | `CERULEANGYM_SWIMMER` | Stationary, facing west | `TEXT_CERULEANGYM_SWIMMER` | `CeruleanGymSwimmerText` |
| 7, 10 | `CERULEANGYM_GYM_GUIDE` | Stationary, facing south | `TEXT_CERULEANGYM_GYM_GUIDE` | [`CeruleanGymGymGuideText`](CeruleanGym.md#ceruleangymgymguidechampinmakingtext) |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `CERULEANGYM_MISTY` | `OPP_MISTY` 1 | Staryu 18, Starmie 21 |
| `CERULEANGYM_COOLTRAINER_F` | `OPP_JR_TRAINER_F` 1 | Goldeen 19 |
| `CERULEANGYM_SWIMMER` | `OPP_SWIMMER` 1 | Horsea 16, Shellder 16 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `CERULEANGYM_COOLTRAINER_F` | 3 | `EVENT_BEAT_CERULEAN_GYM_TRAINER_0` | [`CeruleanGymBattleText1`](CeruleanGym.md#ceruleangymbattletext1) | [`CeruleanGymEndBattleText1`](CeruleanGym.md#ceruleangymendbattletext1) | [`CeruleanGymAfterBattleText1`](CeruleanGym.md#ceruleangymafterbattletext1) |
| `CERULEANGYM_SWIMMER` | 3 | `EVENT_BEAT_CERULEAN_GYM_TRAINER_1` | [`CeruleanGymBattleText2`](CeruleanGym.md#ceruleangymbattletext2) | [`CeruleanGymEndBattleText2`](CeruleanGym.md#ceruleangymendbattletext2) | [`CeruleanGymAfterBattleText2`](CeruleanGym.md#ceruleangymafterbattletext2) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 3, 11 | `GymStatues` | `SPRITE_FACING_UP` |
| 6, 11 | `GymStatues` | `SPRITE_FACING_UP` |

## Conditions and sequence

### `scripts/CeruleanGym.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `CeruleanGymMistyPostBattleScript` | 40–44 | Compare `wIsInBattle` to `LOST_BATTLE` → equal: `CeruleanGymResetScripts` |
| `CeruleanGymReceiveTM11` | 47–58 | Text [`_CeruleanGymMistyCascadeBadgeInfoText`](CeruleanGym.md#ceruleangymmistycascadebadgeinfotext) · Set `EVENT_BEAT_MISTY` · Offer `TM_BUBBLEBEAM` × 1 → failure: `.BagFull` · Text [`_CeruleanGymMistyReceivedTM11Text`](CeruleanGym.md#ceruleangymmistyreceivedtm11text) · Set `EVENT_GOT_TM11` · To `.gymVictory` |
| `CeruleanGymReceiveTM11.BagFull` | 60–62 | Text [`_CeruleanGymMistyTM11NoRoomText`](CeruleanGym.md#ceruleangymmistytm11noroomtext) |
| `CeruleanGymReceiveTM11.gymVictory` | 64–72 | Set `BIT_CASCADEBADGE` · Set `EVENT_BEAT_CERULEAN_GYM_TRAINER_0`, `EVENT_BEAT_CERULEAN_GYM_TRAINER_1` |
| `CeruleanGymTrainerHeader0` | 87 | `EVENT_BEAT_CERULEAN_GYM_TRAINER_0` · range 3 · opening, defeat, after battle → [`_CeruleanGymBattleText1`](CeruleanGym.md#ceruleangymbattletext1) / [`_CeruleanGymEndBattleText1`](CeruleanGym.md#ceruleangymendbattletext1) / [`_CeruleanGymAfterBattleText1`](CeruleanGym.md#ceruleangymafterbattletext1) |
| `CeruleanGymTrainerHeader1` | 89–90 | `EVENT_BEAT_CERULEAN_GYM_TRAINER_1` · range 3 · opening, defeat, after battle → [`_CeruleanGymBattleText2`](CeruleanGym.md#ceruleangymbattletext2) / [`_CeruleanGymEndBattleText2`](CeruleanGym.md#ceruleangymendbattletext2) / [`_CeruleanGymAfterBattleText2`](CeruleanGym.md#ceruleangymafterbattletext2) |
| [`CeruleanGymMistyText`](CeruleanGym.md#ceruleangymmistyprebattletext) | 93–100 | Check `EVENT_BEAT_MISTY` → initially clear: `.beforeBeat` · Check `EVENT_GOT_TM11` → initially set: `.afterBeat` |
| `CeruleanGymMistyText.afterBeat` | 102–104 | Text [`_CeruleanGymMistyTM11ExplanationText`](CeruleanGym.md#ceruleangymmistytm11explanationtext) |
| `CeruleanGymMistyText.beforeBeat` | 106–123 | Text [`_CeruleanGymMistyPreBattleText`](CeruleanGym.md#ceruleangymmistyprebattletext) · Text [`_CeruleanGymMistyReceivedCascadeBadgeText`](CeruleanGym.md#ceruleangymmistyreceivedcascadebadgetext) · Engage in the fight · Next → `CeruleanGymMistyPostBattleScript` |
| [`CeruleanGymGymGuideText`](CeruleanGym.md#ceruleangymgymguidechampinmakingtext) | 191–196 | Check `EVENT_BEAT_MISTY` → initially set: `.afterBeat` · Text [`_CeruleanGymGymGuideChampInMakingText`](CeruleanGym.md#ceruleangymgymguidechampinmakingtext) |
| `CeruleanGymGymGuideText.afterBeat` | 198–199 | Text [`_CeruleanGymGymGuideBeatMistyText`](CeruleanGym.md#ceruleangymgymguidebeatmistytext) |

## English dialogue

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

## Exits and connections

Sources · `data/maps/objects/CeruleanGym.asm` and `data/maps/headers/CeruleanGym.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 4, 13 | Dynamic return (`LAST_MAP`) | 4 |
| 2 | 5, 13 | Dynamic return (`LAST_MAP`) | 4 |

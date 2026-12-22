# VermilionGym

[Vermilion City](../vermilion.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 5, 1 | `VERMILIONGYM_LT_SURGE` | Stationary, facing south | `TEXT_VERMILIONGYM_LT_SURGE` | [`VermilionGymLTSurgeText`](VermilionGym.md#vermiliongymltsurgeprebattletext) |
| 9, 6 | `VERMILIONGYM_GENTLEMAN` | Stationary, facing west | `TEXT_VERMILIONGYM_GENTLEMAN` | `VermilionGymGentlemanText` |
| 3, 8 | `VERMILIONGYM_SUPER_NERD` | Stationary, facing west | `TEXT_VERMILIONGYM_SUPER_NERD` | `VermilionGymSuperNerdText` |
| 0, 10 | `VERMILIONGYM_SAILOR` | Stationary, facing east | `TEXT_VERMILIONGYM_SAILOR` | `VermilionGymSailorText` |
| 4, 14 | `VERMILIONGYM_GYM_GUIDE` | Stationary, facing south | `TEXT_VERMILIONGYM_GYM_GUIDE` | [`VermilionGymGymGuideText`](VermilionGym.md#vermiliongymgymguidechampinmakingtext) |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `VERMILIONGYM_LT_SURGE` | `OPP_LT_SURGE` 1 | Voltorb 21, Pikachu 18, Raichu 24 |
| `VERMILIONGYM_GENTLEMAN` | `OPP_GENTLEMAN` 3 | Pikachu 23 |
| `VERMILIONGYM_SUPER_NERD` | `OPP_ROCKER` 1 | Voltorb 20, Magnemite 20, Voltorb 20 |
| `VERMILIONGYM_SAILOR` | `OPP_SAILOR` 8 | Pikachu 21, Pikachu 21 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `VERMILIONGYM_GENTLEMAN` | 3 | `EVENT_BEAT_VERMILION_GYM_TRAINER_0` | [`VermilionGymGentlemanBattleText`](VermilionGym.md#vermiliongymgentlemanbattletext) | [`VermilionGymGentlemanEndBattleText`](VermilionGym.md#vermiliongymgentlemanendbattletext) | [`VermilionGymGentlemanAfterBattleText`](VermilionGym.md#vermiliongymgentlemanafterbattletext) |
| `VERMILIONGYM_SUPER_NERD` | 2 | `EVENT_BEAT_VERMILION_GYM_TRAINER_1` | [`VermilionGymSuperNerdBattleText`](VermilionGym.md#vermiliongymsupernerdbattletext) | [`VermilionGymSuperNerdEndBattleText`](VermilionGym.md#vermiliongymsupernerdendbattletext) | [`VermilionGymSuperNerdAfterBattleText`](VermilionGym.md#vermiliongymsupernerdafterbattletext) |
| `VERMILIONGYM_SAILOR` | 3 | `EVENT_BEAT_VERMILION_GYM_TRAINER_2` | [`VermilionGymSailorBattleText`](VermilionGym.md#vermiliongymsailorbattletext) | [`VermilionGymSailorEndBattleText`](VermilionGym.md#vermiliongymsailorendbattletext) | [`VermilionGymSailorAfterBattleText`](VermilionGym.md#vermiliongymsailorafterbattletext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 3, 14 | `GymStatues` | `SPRITE_FACING_UP` |
| 6, 14 | `GymStatues` | `SPRITE_FACING_UP` |
| 6, 1 | `PrintTrashText` | `SPRITE_FACING_DOWN` |
| 1, 7 | `GymTrashScript` | `0` |
| 1, 9 | `GymTrashScript` | `1` |
| 1, 11 | `GymTrashScript` | `2` |
| 3, 7 | `GymTrashScript` | `3` |
| 3, 9 | `GymTrashScript` | `4` |
| 3, 11 | `GymTrashScript` | `5` |
| 5, 7 | `GymTrashScript` | `6` |
| 5, 9 | `GymTrashScript` | `7` |
| 5, 11 | `GymTrashScript` | `8` |
| 7, 7 | `GymTrashScript` | `9` |
| 7, 9 | `GymTrashScript` | `10` |
| 7, 11 | `GymTrashScript` | `11` |
| 9, 7 | `GymTrashScript` | `12` |
| 9, 9 | `GymTrashScript` | `13` |
| 9, 11 | `GymTrashScript` | `14` |

## Conditions and sequence

### `scripts/VermilionGym.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `VermilionGymSetDoorTile` | 31–34 | Check `EVENT_2ND_LOCK_OPENED` → initially set: `.doorsOpen` · To `.replaceTile` |
| `VermilionGymSetDoorTile.replaceTile` | 40–42 | Edit decor |
| `VermilionGymLTSurgeAfterBattleScript` | 59–63 | Compare `wIsInBattle` to `LOST_BATTLE` → equal: `VermilionGymResetScripts` |
| `VermilionGymLTSurgeReceiveTM24Script` | 66–77 | Text [`_VermilionGymLTSurgeThunderBadgeInfoText`](VermilionGym.md#vermiliongymltsurgethunderbadgeinfotext) · Set `EVENT_BEAT_LT_SURGE` · Offer `TM_THUNDERBOLT` × 1 → failure: `.bag_full` · Text [`_VermilionGymLTSurgeReceivedTM24Text`](VermilionGym.md#vermiliongymltsurgereceivedtm24text) + [`_TM24ExplanationText`](VermilionGym.md#tm24explanationtext) · Set `EVENT_GOT_TM24` · To `.gym_victory` |
| `VermilionGymLTSurgeReceiveTM24Script.bag_full` | 79–81 | Text [`_VermilionGymLTSurgeTM24NoRoomText`](VermilionGym.md#vermiliongymltsurgetm24noroomtext) |
| `VermilionGymLTSurgeReceiveTM24Script.gym_victory` | 83–91 | Set `BIT_THUNDERBADGE` · Set `EVENT_BEAT_VERMILION_GYM_TRAINER_0` to `EVENT_BEAT_VERMILION_GYM_TRAINER_2` |
| `VermilionGymTrainerHeader0` | 107 | `EVENT_BEAT_VERMILION_GYM_TRAINER_0` · range 3 · opening, defeat, after battle → [`_VermilionGymGentlemanBattleText`](VermilionGym.md#vermiliongymgentlemanbattletext) / [`_VermilionGymGentlemanEndBattleText`](VermilionGym.md#vermiliongymgentlemanendbattletext) / [`_VermilionGymGentlemanAfterBattleText`](VermilionGym.md#vermiliongymgentlemanafterbattletext) |
| `VermilionGymTrainerHeader1` | 109 | `EVENT_BEAT_VERMILION_GYM_TRAINER_1` · range 2 · opening, defeat, after battle → [`_VermilionGymSuperNerdBattleText`](VermilionGym.md#vermiliongymsupernerdbattletext) / [`_VermilionGymSuperNerdEndBattleText`](VermilionGym.md#vermiliongymsupernerdendbattletext) / [`_VermilionGymSuperNerdAfterBattleText`](VermilionGym.md#vermiliongymsupernerdafterbattletext) |
| `VermilionGymTrainerHeader2` | 111–112 | `EVENT_BEAT_VERMILION_GYM_TRAINER_2` · range 3 · opening, defeat, after battle → [`_VermilionGymSailorBattleText`](VermilionGym.md#vermiliongymsailorbattletext) / [`_VermilionGymSailorEndBattleText`](VermilionGym.md#vermiliongymsailorendbattletext) / [`_VermilionGymSailorAfterBattleText`](VermilionGym.md#vermiliongymsailorafterbattletext) |
| [`VermilionGymLTSurgeText`](VermilionGym.md#vermiliongymltsurgeprebattletext) | 115–122 | Check `EVENT_BEAT_LT_SURGE` → initially clear: `.before_beat` · Check `EVENT_GOT_TM24` → initially set: `.got_tm24_already` |
| `VermilionGymLTSurgeText.got_tm24_already` | 124–126 | Text [`_VermilionGymLTSurgePostBattleAdviceText`](VermilionGym.md#vermiliongymltsurgepostbattleadvicetext) |
| `VermilionGymLTSurgeText.before_beat` | 128–146 | Text [`_VermilionGymLTSurgePreBattleText`](VermilionGym.md#vermiliongymltsurgeprebattletext) · Text [`_VermilionGymLTSurgeReceivedThunderBadgeText`](VermilionGym.md#vermiliongymltsurgereceivedthunderbadgetext) · Engage in the fight · Next → `VermilionGymLTSurgeAfterBattleScript` |
| [`VermilionGymGymGuideText`](VermilionGym.md#vermiliongymgymguidechampinmakingtext) | 231–237 | Check `BIT_THUNDERBADGE` → active: `.got_thunderbadge` · Text [`_VermilionGymGymGuideChampInMakingText`](VermilionGym.md#vermiliongymgymguidechampinmakingtext) |
| `VermilionGymGymGuideText.got_thunderbadge` | 239–240 | Text [`_VermilionGymGymGuideBeatLTSurgeText`](VermilionGym.md#vermiliongymgymguidebeatltsurgetext) |

## English dialogue

### VermilionGymLTSurgePreBattleText

`_VermilionGymLTSurgePreBattleText` · [text/VermilionGym.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionGym.asm#L1) · `VermilionGymLTSurgeText.PreBattleText`

~~~text
Hey, kid! What do
you think you're
doing here?

You won't live
long in combat!
That's for sure!

I tell you kid,
electric POKéMON
saved me during
the war!

They zapped my
enemies into
paralysis!

The same as I'll
do to you!
~~~

### VermilionGymLTSurgePostBattleAdviceText

`_VermilionGymLTSurgePostBattleAdviceText` · [text/VermilionGym_2.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionGym_2.asm#L1) · `VermilionGymLTSurgeText.PostBattleAdviceText`

~~~text
A little word of
advice, kid!

Electricity is
sure powerful!

But, it's useless
against ground-
type POKéMON!
~~~

### VermilionGymLTSurgeThunderBadgeInfoText

`_VermilionGymLTSurgeThunderBadgeInfoText` · [text/VermilionGym_2.asm:13](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionGym_2.asm#L13) · `VermilionGymLTSurgeThunderBadgeInfoText`

~~~text
The THUNDERBADGE
cranks up your
POKéMON's SPEED!

It also lets your
POKéMON FLY any
time, kid!

You're special,
kid! Take this!
~~~

### VermilionGymLTSurgeReceivedTM24Text

`_VermilionGymLTSurgeReceivedTM24Text` · [text/VermilionGym_2.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionGym_2.asm#L26) · `VermilionGymLTSurgeReceivedTM24Text`

~~~text
<PLAYER> received
<wStringBuffer>!
~~~

### TM24ExplanationText

`_TM24ExplanationText` · [text/VermilionGym_2.asm:33](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionGym_2.asm#L33) · `VermilionGymLTSurgeReceivedTM24Text`

~~~text
TM24 contains
THUNDERBOLT!

Teach it to an
electric POKéMON!
~~~

### VermilionGymLTSurgeTM24NoRoomText

`_VermilionGymLTSurgeTM24NoRoomText` · [text/VermilionGym_2.asm:43](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionGym_2.asm#L43) · `VermilionGymLTSurgeTM24NoRoomText`

~~~text
Yo kid, make room
in your pack!
~~~

### VermilionGymLTSurgeReceivedThunderBadgeText

`_VermilionGymLTSurgeReceivedThunderBadgeText` · [text/VermilionGym_2.asm:48](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionGym_2.asm#L48) · `VermilionGymLTSurgeReceivedThunderBadgeText`

~~~text
Whoa!

You're the real
deal, kid!

Fine then, take
the THUNDERBADGE!
~~~

### VermilionGymGentlemanBattleText

`_VermilionGymGentlemanBattleText` · [text/VermilionGym_2.asm:58](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionGym_2.asm#L58) · `VermilionGymGentlemanBattleText`

~~~text
When I was in the
Army, LT.SURGE
was my strict CO!
~~~

### VermilionGymGentlemanEndBattleText

`_VermilionGymGentlemanEndBattleText` · [text/VermilionGym_2.asm:64](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionGym_2.asm#L64) · `VermilionGymGentlemanEndBattleText`

~~~text
Stop!
You're very good!
~~~

### VermilionGymGentlemanAfterBattleText

`_VermilionGymGentlemanAfterBattleText` · [text/VermilionGym_2.asm:69](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionGym_2.asm#L69) · `VermilionGymGentlemanAfterBattleText`

~~~text
The door won't
open?

LT.SURGE always
was cautious!
~~~

### VermilionGymSuperNerdBattleText

`_VermilionGymSuperNerdBattleText` · [text/VermilionGym_2.asm:77](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionGym_2.asm#L77) · `VermilionGymSuperNerdBattleText`

~~~text
I'm a lightweight,
but I'm good with
electricity!
~~~

### VermilionGymSuperNerdEndBattleText

`_VermilionGymSuperNerdEndBattleText` · [text/VermilionGym_2.asm:83](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionGym_2.asm#L83) · `VermilionGymSuperNerdEndBattleText`

~~~text
Fried!
~~~

### VermilionGymSuperNerdAfterBattleText

`_VermilionGymSuperNerdAfterBattleText` · [text/VermilionGym_2.asm:87](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionGym_2.asm#L87) · `VermilionGymSuperNerdAfterBattleText`

~~~text
OK, I'll talk!

LT.SURGE said he
hid door switches
inside something!
~~~

### VermilionGymSailorBattleText

`_VermilionGymSailorBattleText` · [text/VermilionGym_2.asm:95](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionGym_2.asm#L95) · `VermilionGymSailorBattleText`

~~~text
This is no place
for kids!
~~~

### VermilionGymSailorEndBattleText

`_VermilionGymSailorEndBattleText` · [text/VermilionGym_2.asm:100](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionGym_2.asm#L100) · `VermilionGymSailorEndBattleText`

~~~text
Wow!
Surprised me!
~~~

### VermilionGymSailorAfterBattleText

`_VermilionGymSailorAfterBattleText` · [text/VermilionGym_2.asm:105](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionGym_2.asm#L105) · `VermilionGymSailorAfterBattleText`

~~~text
LT.SURGE set up
double locks!
Here's a hint!

When you open the
1st lock, the 2nd
lock is right
next to it!
~~~

### VermilionGymGymGuideChampInMakingText

`_VermilionGymGymGuideChampInMakingText` · [text/VermilionGym_2.asm:116](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionGym_2.asm#L116) · `VermilionGymGymGuideText.ChampInMakingText`

~~~text
Yo! Champ in
making!

LT.SURGE has a
nickname. People
refer to him as
the Lightning
American!

He's an expert on
electric POKéMON!

Birds and water
POKéMON are at
risk! Beware of
paralysis too!

LT.SURGE is very
cautious!

You'll have to
break a code to
get to him!
~~~

### VermilionGymGymGuideBeatLTSurgeText

`_VermilionGymGymGuideBeatLTSurgeText` · [text/VermilionGym_2.asm:142](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionGym_2.asm#L142) · `VermilionGymGymGuideText.BeatLTSurgeText`

~~~text
Whew! That match
was electric!
~~~

## Exits and connections

Sources · `data/maps/objects/VermilionGym.asm` and `data/maps/headers/VermilionGym.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 4, 17 | Dynamic return (`LAST_MAP`) | 4 |
| 2 | 5, 17 | Dynamic return (`LAST_MAP`) | 4 |

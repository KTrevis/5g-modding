# FuchsiaGym

[Fuchsia City](../fuchsia.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 4, 10 | `FUCHSIAGYM_KOGA` | Stationary, facing south | `TEXT_FUCHSIAGYM_KOGA` | [`FuchsiaGymKogaText`](FuchsiaGym.md#fuchsiagymkogabeforebattletext) |
| 8, 13 | `FUCHSIAGYM_ROCKER1` | Stationary, facing south | `TEXT_FUCHSIAGYM_ROCKER1` | `FuchsiaGymRocker1Text` |
| 7, 8 | `FUCHSIAGYM_ROCKER2` | Stationary, facing east | `TEXT_FUCHSIAGYM_ROCKER2` | `FuchsiaGymRocker2Text` |
| 1, 12 | `FUCHSIAGYM_ROCKER3` | Stationary, facing south | `TEXT_FUCHSIAGYM_ROCKER3` | `FuchsiaGymRocker3Text` |
| 3, 5 | `FUCHSIAGYM_ROCKER4` | Stationary, facing north | `TEXT_FUCHSIAGYM_ROCKER4` | `FuchsiaGymRocker4Text` |
| 8, 2 | `FUCHSIAGYM_ROCKER5` | Stationary, facing south | `TEXT_FUCHSIAGYM_ROCKER5` | `FuchsiaGymRocker5Text` |
| 2, 7 | `FUCHSIAGYM_ROCKER6` | Stationary, facing west | `TEXT_FUCHSIAGYM_ROCKER6` | `FuchsiaGymRocker6Text` |
| 7, 15 | `FUCHSIAGYM_GYM_GUIDE` | Stationary, facing south | `TEXT_FUCHSIAGYM_GYM_GUIDE` | [`FuchsiaGymGymGuideText`](FuchsiaGym.md#fuchsiagymgymguidechampinmakingtext) |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `FUCHSIAGYM_KOGA` | `OPP_KOGA` 1 | Koffing 37, Muk 39, Koffing 37, Weezing 43 |
| `FUCHSIAGYM_ROCKER1` | `OPP_JUGGLER` 7 | Hypno 38 |
| `FUCHSIAGYM_ROCKER2` | `OPP_JUGGLER` 3 | Drowzee 31, Drowzee 31, Kadabra 31, Drowzee 31 |
| `FUCHSIAGYM_ROCKER3` | `OPP_JUGGLER` 8 | Drowzee 34, Kadabra 34 |
| `FUCHSIAGYM_ROCKER4` | `OPP_TAMER` 1 | Sandslash 34, Arbok 34 |
| `FUCHSIAGYM_ROCKER5` | `OPP_TAMER` 2 | Arbok 33, Sandslash 33, Arbok 33 |
| `FUCHSIAGYM_ROCKER6` | `OPP_JUGGLER` 4 | Drowzee 34, Hypno 34 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `FUCHSIAGYM_ROCKER1` | 2 | `EVENT_BEAT_FUCHSIA_GYM_TRAINER_0` | [`FuchsiaGymRocker1BattleText`](FuchsiaGym.md#fuchsiagymrocker1battletext) | [`FuchsiaGymRocker1EndBattleText`](FuchsiaGym.md#fuchsiagymrocker1endbattletext) | [`FuchsiaGymRocker1AfterBattleText`](FuchsiaGym.md#fuchsiagymrocker1afterbattletext) |
| `FUCHSIAGYM_ROCKER2` | 2 | `EVENT_BEAT_FUCHSIA_GYM_TRAINER_1` | [`FuchsiaGymRocker2BattleText`](FuchsiaGym.md#fuchsiagymrocker2battletext) | [`FuchsiaGymRocker2EndBattleText`](FuchsiaGym.md#fuchsiagymrocker2endbattletext) | [`FuchsiaGymRocker2AfterBattleText`](FuchsiaGym.md#fuchsiagymrocker2afterbattletext) |
| `FUCHSIAGYM_ROCKER3` | 4 | `EVENT_BEAT_FUCHSIA_GYM_TRAINER_2` | [`FuchsiaGymRocker3BattleText`](FuchsiaGym.md#fuchsiagymrocker3battletext) | [`FuchsiaGymRocker3EndBattleText`](FuchsiaGym.md#fuchsiagymrocker3endbattletext) | [`FuchsiaGymRocker3AfterBattleText`](FuchsiaGym.md#fuchsiagymrocker3afterbattletext) |
| `FUCHSIAGYM_ROCKER4` | 2 | `EVENT_BEAT_FUCHSIA_GYM_TRAINER_3` | [`FuchsiaGymRocker4BattleText`](FuchsiaGym.md#fuchsiagymrocker4battletext) | [`FuchsiaGymRocker4EndBattleText`](FuchsiaGym.md#fuchsiagymrocker4endbattletext) | [`FuchsiaGymRocker4AfterBattleText`](FuchsiaGym.md#fuchsiagymrocker4afterbattletext) |
| `FUCHSIAGYM_ROCKER5` | 2 | `EVENT_BEAT_FUCHSIA_GYM_TRAINER_4` | [`FuchsiaGymRocker5BattleText`](FuchsiaGym.md#fuchsiagymrocker5battletext) | [`FuchsiaGymRocker5EndBattleText`](FuchsiaGym.md#fuchsiagymrocker5endbattletext) | [`FuchsiaGymRocker5AfterBattleText`](FuchsiaGym.md#fuchsiagymrocker5afterbattletext) |
| `FUCHSIAGYM_ROCKER6` | 2 | `EVENT_BEAT_FUCHSIA_GYM_TRAINER_5` | [`FuchsiaGymRocker6BattleText`](FuchsiaGym.md#fuchsiagymrocker6battletext) | [`FuchsiaGymRocker6EndBattleText`](FuchsiaGym.md#fuchsiagymrocker6endbattletext) | [`FuchsiaGymRocker6AfterBattleText`](FuchsiaGym.md#fuchsiagymrocker6afterbattletext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 3, 15 | `GymStatues` | `SPRITE_FACING_UP` |
| 6, 15 | `GymStatues` | `SPRITE_FACING_UP` |

## Conditions and sequence

### `scripts/FuchsiaGym.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `FuchsiaGymKogaPostBattleScript` | 42–46 | Compare `wIsInBattle` to `LOST_BATTLE` → equal: `FuchsiaGymResetScripts` |
| `FuchsiaGymReceiveTM06` | 49–60 | Text [`_FuchsiaGymKogaSoulBadgeInfoText`](FuchsiaGym.md#fuchsiagymkogasoulbadgeinfotext) · Set `EVENT_BEAT_KOGA` · Offer `TM_TOXIC` × 1 → failure: `.BagFull` · Text [`_FuchsiaGymKogaReceivedTM06Text`](FuchsiaGym.md#fuchsiagymkogareceivedtm06text) + [`_FuchsiaGymKogaTM06ExplanationText`](FuchsiaGym.md#fuchsiagymkogatm06explanationtext) · Set `EVENT_GOT_TM06` · To `.gymVictory` |
| `FuchsiaGymReceiveTM06.BagFull` | 62–64 | Text [`_FuchsiaGymKogaTM06NoRoomText`](FuchsiaGym.md#fuchsiagymkogatm06noroomtext) |
| `FuchsiaGymReceiveTM06.gymVictory` | 66–74 | Set `BIT_SOULBADGE` · Set `EVENT_BEAT_FUCHSIA_GYM_TRAINER_0` to `EVENT_BEAT_FUCHSIA_GYM_TRAINER_5` |
| `FuchsiaGymTrainerHeader0` | 93 | `EVENT_BEAT_FUCHSIA_GYM_TRAINER_0` · range 2 · opening, defeat, after battle → [`_FuchsiaGymRocker1BattleText`](FuchsiaGym.md#fuchsiagymrocker1battletext) / [`_FuchsiaGymRocker1EndBattleText`](FuchsiaGym.md#fuchsiagymrocker1endbattletext) / [`_FuchsiaGymRocker1AfterBattleText`](FuchsiaGym.md#fuchsiagymrocker1afterbattletext) |
| `FuchsiaGymTrainerHeader1` | 95 | `EVENT_BEAT_FUCHSIA_GYM_TRAINER_1` · range 2 · opening, defeat, after battle → [`_FuchsiaGymRocker2BattleText`](FuchsiaGym.md#fuchsiagymrocker2battletext) / [`_FuchsiaGymRocker2EndBattleText`](FuchsiaGym.md#fuchsiagymrocker2endbattletext) / [`_FuchsiaGymRocker2AfterBattleText`](FuchsiaGym.md#fuchsiagymrocker2afterbattletext) |
| `FuchsiaGymTrainerHeader2` | 97 | `EVENT_BEAT_FUCHSIA_GYM_TRAINER_2` · range 4 · opening, defeat, after battle → [`_FuchsiaGymRocker3BattleText`](FuchsiaGym.md#fuchsiagymrocker3battletext) / [`_FuchsiaGymRocker3EndBattleText`](FuchsiaGym.md#fuchsiagymrocker3endbattletext) / [`_FuchsiaGymRocker3AfterBattleText`](FuchsiaGym.md#fuchsiagymrocker3afterbattletext) |
| `FuchsiaGymTrainerHeader3` | 99 | `EVENT_BEAT_FUCHSIA_GYM_TRAINER_3` · range 2 · opening, defeat, after battle → [`_FuchsiaGymRocker4BattleText`](FuchsiaGym.md#fuchsiagymrocker4battletext) / [`_FuchsiaGymRocker4EndBattleText`](FuchsiaGym.md#fuchsiagymrocker4endbattletext) / [`_FuchsiaGymRocker4AfterBattleText`](FuchsiaGym.md#fuchsiagymrocker4afterbattletext) |
| `FuchsiaGymTrainerHeader4` | 101 | `EVENT_BEAT_FUCHSIA_GYM_TRAINER_4` · range 2 · opening, defeat, after battle → [`_FuchsiaGymRocker5BattleText`](FuchsiaGym.md#fuchsiagymrocker5battletext) / [`_FuchsiaGymRocker5EndBattleText`](FuchsiaGym.md#fuchsiagymrocker5endbattletext) / [`_FuchsiaGymRocker5AfterBattleText`](FuchsiaGym.md#fuchsiagymrocker5afterbattletext) |
| `FuchsiaGymTrainerHeader5` | 103–104 | `EVENT_BEAT_FUCHSIA_GYM_TRAINER_5` · range 2 · opening, defeat, after battle → [`_FuchsiaGymRocker6BattleText`](FuchsiaGym.md#fuchsiagymrocker6battletext) / [`_FuchsiaGymRocker6EndBattleText`](FuchsiaGym.md#fuchsiagymrocker6endbattletext) / [`_FuchsiaGymRocker6AfterBattleText`](FuchsiaGym.md#fuchsiagymrocker6afterbattletext) |
| [`FuchsiaGymKogaText`](FuchsiaGym.md#fuchsiagymkogabeforebattletext) | 107–114 | Check `EVENT_BEAT_KOGA` → initially clear: `.beforeBeat` · Check `EVENT_GOT_TM06` → initially set: `.afterBeat` |
| `FuchsiaGymKogaText.afterBeat` | 116–118 | Text [`_FuchsiaGymKogaPostBattleAdviceText`](FuchsiaGym.md#fuchsiagymkogapostbattleadvicetext) |
| `FuchsiaGymKogaText.beforeBeat` | 120–137 | Text [`_FuchsiaGymKogaBeforeBattleText`](FuchsiaGym.md#fuchsiagymkogabeforebattletext) · Text [`_FuchsiaGymKogaReceivedSoulBadgeText`](FuchsiaGym.md#fuchsiagymkogareceivedsoulbadgetext) · Engage in the fight · Next → `FuchsiaGymKogaPostBattleScript` |
| [`FuchsiaGymGymGuideText`](FuchsiaGym.md#fuchsiagymgymguidechampinmakingtext) | 276–280 | Check `EVENT_BEAT_KOGA` · Text [`_FuchsiaGymGymGuideBeatKogaText`](FuchsiaGym.md#fuchsiagymgymguidebeatkogatext) · Text [`_FuchsiaGymGymGuideChampInMakingText`](FuchsiaGym.md#fuchsiagymgymguidechampinmakingtext) |

## English dialogue

### FuchsiaGymKogaBeforeBattleText

`_FuchsiaGymKogaBeforeBattleText` · [text/FuchsiaGym.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaGym.asm#L1) · `FuchsiaGymKogaText.BeforeBattleText`

~~~text
KOGA: Fwahahaha!

A mere child like
you dares to
challenge me?

Very well, I
shall show you
true terror as a
ninja master!

You shall feel
the despair of
poison and sleep
techniques!
~~~

### FuchsiaGymKogaReceivedSoulBadgeText

`_FuchsiaGymKogaReceivedSoulBadgeText` · [text/FuchsiaGym.asm:19](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaGym.asm#L19) · `FuchsiaGymKogaText.ReceivedSoulBadgeText`

~~~text
Humph!
You have proven
your worth!

Here! Take the
SOULBADGE!
~~~

### FuchsiaGymKogaPostBattleAdviceText

`_FuchsiaGymKogaPostBattleAdviceText` · [text/FuchsiaGym_2.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaGym_2.asm#L1) · `FuchsiaGymKogaText.PostBattleAdviceText`

~~~text
When afflicted by
TOXIC, POKéMON
suffer more and
more as battle
progresses!

It will surely
terrorize foes!
~~~

### FuchsiaGymKogaSoulBadgeInfoText

`_FuchsiaGymKogaSoulBadgeInfoText` · [text/FuchsiaGym_2.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaGym_2.asm#L12) · `FuchsiaGymKogaSoulBadgeInfoText`

~~~text
Now that you have
the SOULBADGE,
the DEFENSE of
your POKéMON
increases!

It also lets you
SURF outside of
battle!

Ah! Take this
too!
~~~

### FuchsiaGymKogaReceivedTM06Text

`_FuchsiaGymKogaReceivedTM06Text` · [text/FuchsiaGym_2.asm:27](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaGym_2.asm#L27) · `FuchsiaGymKogaReceivedTM06Text`

~~~text
<PLAYER> received
<wStringBuffer>!
~~~

### FuchsiaGymKogaTM06ExplanationText

`_FuchsiaGymKogaTM06ExplanationText` · [text/FuchsiaGym_2.asm:34](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaGym_2.asm#L34) · `FuchsiaGymKogaReceivedTM06Text`

~~~text
TM06 contains
TOXIC!

It is a secret
technique over
400 years old!
~~~

### FuchsiaGymKogaTM06NoRoomText

`_FuchsiaGymKogaTM06NoRoomText` · [text/FuchsiaGym_2.asm:45](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaGym_2.asm#L45) · `FuchsiaGymKogaTM06NoRoomText`

~~~text
Make space for
this, child!
~~~

### FuchsiaGymRocker1BattleText

`_FuchsiaGymRocker1BattleText` · [text/FuchsiaGym_2.asm:50](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaGym_2.asm#L50) · `FuchsiaGymRocker1BattleText`

~~~text
Strength isn't
the key for
POKéMON!

It's strategy!

I'll show you how
strategy can beat
brute strength!
~~~

### FuchsiaGymRocker1EndBattleText

`_FuchsiaGymRocker1EndBattleText` · [text/FuchsiaGym_2.asm:62](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaGym_2.asm#L62) · `FuchsiaGymRocker1EndBattleText`

~~~text
What?
Extraordinary!
~~~

### FuchsiaGymRocker1AfterBattleText

`_FuchsiaGymRocker1AfterBattleText` · [text/FuchsiaGym_2.asm:67](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaGym_2.asm#L67) · `FuchsiaGymRocker1AfterBattleText`

~~~text
So, you mix brawn
with brains?
Good strategy!
~~~

### FuchsiaGymRocker2BattleText

`_FuchsiaGymRocker2BattleText` · [text/FuchsiaGym_2.asm:73](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaGym_2.asm#L73) · `FuchsiaGymRocker2BattleText`

~~~text
I wanted to become
a ninja, so I
joined this GYM!
~~~

### FuchsiaGymRocker2EndBattleText

`_FuchsiaGymRocker2EndBattleText` · [text/FuchsiaGym_2.asm:79](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaGym_2.asm#L79) · `FuchsiaGymRocker2EndBattleText`

~~~text
I'm done
for!
~~~

### FuchsiaGymRocker2AfterBattleText

`_FuchsiaGymRocker2AfterBattleText` · [text/FuchsiaGym_2.asm:84](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaGym_2.asm#L84) · `FuchsiaGymRocker2AfterBattleText`

~~~text
I will keep on
training under
KOGA, my ninja
master!
~~~

### FuchsiaGymRocker3BattleText

`_FuchsiaGymRocker3BattleText` · [text/FuchsiaGym_2.asm:91](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaGym_2.asm#L91) · `FuchsiaGymRocker3BattleText`

~~~text
Let's see you
beat my special
techniques!
~~~

### FuchsiaGymRocker3EndBattleText

`_FuchsiaGymRocker3EndBattleText` · [text/FuchsiaGym_2.asm:97](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaGym_2.asm#L97) · `FuchsiaGymRocker3EndBattleText`

~~~text
You
had me fooled!
~~~

### FuchsiaGymRocker3AfterBattleText

`_FuchsiaGymRocker3AfterBattleText` · [text/FuchsiaGym_2.asm:102](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaGym_2.asm#L102) · `FuchsiaGymRocker3AfterBattleText`

~~~text
I like poison and
sleep techniques,
as they linger
after battle!
~~~

### FuchsiaGymRocker4BattleText

`_FuchsiaGymRocker4BattleText` · [text/FuchsiaGym_2.asm:109](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaGym_2.asm#L109) · `FuchsiaGymRocker4BattleText`

~~~text
Stop right there!

Our invisible
walls have you
frustrated?
~~~

### FuchsiaGymRocker4EndBattleText

`_FuchsiaGymRocker4EndBattleText` · [text/FuchsiaGym_2.asm:117](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaGym_2.asm#L117) · `FuchsiaGymRocker4EndBattleText`

~~~text
Whoa!
He's got it!
~~~

### FuchsiaGymRocker4AfterBattleText

`_FuchsiaGymRocker4AfterBattleText` · [text/FuchsiaGym_2.asm:122](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaGym_2.asm#L122) · `FuchsiaGymRocker4AfterBattleText`

~~~text
You impressed me!
Here's a hint!

Look very closely
for gaps in the
invisible walls!
~~~

### FuchsiaGymRocker5BattleText

`_FuchsiaGymRocker5BattleText` · [text/FuchsiaGym_2.asm:131](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaGym_2.asm#L131) · `FuchsiaGymRocker5BattleText`

~~~text
I also study the
way of the ninja
with master KOGA!

Ninja have a long
history of using
animals!
~~~

### FuchsiaGymRocker5EndBattleText

`_FuchsiaGymRocker5EndBattleText` · [text/FuchsiaGym_2.asm:141](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaGym_2.asm#L141) · `FuchsiaGymRocker5EndBattleText`

~~~text
Awoo!
~~~

### FuchsiaGymRocker5AfterBattleText

`_FuchsiaGymRocker5AfterBattleText` · [text/FuchsiaGym_2.asm:145](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaGym_2.asm#L145) · `FuchsiaGymRocker5AfterBattleText`

~~~text
I still have much
to learn!
~~~

### FuchsiaGymRocker6BattleText

`_FuchsiaGymRocker6BattleText` · [text/FuchsiaGym_2.asm:150](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaGym_2.asm#L150) · `FuchsiaGymRocker6BattleText`

~~~text
Master KOGA comes
from a long line
of ninjas!

What did you
descend from?
~~~

### FuchsiaGymRocker6EndBattleText

`_FuchsiaGymRocker6EndBattleText` · [text/FuchsiaGym_2.asm:159](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaGym_2.asm#L159) · `FuchsiaGymRocker6EndBattleText`

~~~text
Dropped
my balls!
~~~

### FuchsiaGymRocker6AfterBattleText

`_FuchsiaGymRocker6AfterBattleText` · [text/FuchsiaGym_2.asm:164](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaGym_2.asm#L164) · `FuchsiaGymRocker6AfterBattleText`

~~~text
Where there is
light, there is
shadow!

Light and shadow!
Which do you
choose?
~~~

### FuchsiaGymGymGuideChampInMakingText

`_FuchsiaGymGymGuideChampInMakingText` · [text/FuchsiaGym_2.asm:174](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaGym_2.asm#L174) · `FuchsiaGymGymGuideText.ChampInMakingText`

~~~text
Yo! Champ in
making!

FUCHSIA GYM is
riddled with
invisible walls!

KOGA might appear
close, but he's
blocked off!

You have to find
gaps in the walls
to reach him!
~~~

### FuchsiaGymGymGuideBeatKogaText

`_FuchsiaGymGymGuideBeatKogaText` · [text/FuchsiaGym_2.asm:191](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaGym_2.asm#L191) · `FuchsiaGymGymGuideText.BeatKogaText`

~~~text
It's amazing how
ninja can terrify
even now!
~~~

## Exits and connections

Sources · `data/maps/objects/FuchsiaGym.asm` and `data/maps/headers/FuchsiaGym.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 4, 17 | Dynamic return (`LAST_MAP`) | 6 |
| 2 | 5, 17 | Dynamic return (`LAST_MAP`) | 6 |

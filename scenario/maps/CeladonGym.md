# CeladonGym

[Celadon City](../celadon.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 4, 3 | `CELADONGYM_ERIKA` | Stationary, facing south | `TEXT_CELADONGYM_ERIKA` | [`CeladonGymErikaText`](CeladonGym.md#celadongymerikaprebattletext) |
| 2, 11 | `CELADONGYM_COOLTRAINER_F1` | Stationary, facing east | `TEXT_CELADONGYM_COOLTRAINER_F1` | `CeladonGymCooltrainerF1Text` |
| 7, 10 | `CELADONGYM_BEAUTY1` | Stationary, facing west | `TEXT_CELADONGYM_BEAUTY1` | `CeladonGymBeauty1Text` |
| 9, 5 | `CELADONGYM_COOLTRAINER_F2` | Stationary, facing south | `TEXT_CELADONGYM_COOLTRAINER_F2` | `CeladonGymCooltrainerF2Text` |
| 1, 5 | `CELADONGYM_BEAUTY2` | Stationary, facing south | `TEXT_CELADONGYM_BEAUTY2` | `CeladonGymBeauty2Text` |
| 6, 3 | `CELADONGYM_COOLTRAINER_F3` | Stationary, facing south | `TEXT_CELADONGYM_COOLTRAINER_F3` | `CeladonGymCooltrainerF3Text` |
| 3, 3 | `CELADONGYM_BEAUTY3` | Stationary, facing south | `TEXT_CELADONGYM_BEAUTY3` | `CeladonGymBeauty3Text` |
| 5, 3 | `CELADONGYM_COOLTRAINER_F4` | Stationary, facing south | `TEXT_CELADONGYM_COOLTRAINER_F4` | `CeladonGymCooltrainerF4Text` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `CELADONGYM_ERIKA` | `OPP_ERIKA` 1 | Victreebel 29, Tangela 24, Vileplume 29 |
| `CELADONGYM_COOLTRAINER_F1` | `OPP_LASS` 17 | Bellsprout 23, Weepinbell 23 |
| `CELADONGYM_BEAUTY1` | `OPP_BEAUTY` 1 | Oddish 21, Bellsprout 21, Oddish 21, Bellsprout 21 |
| `CELADONGYM_COOLTRAINER_F2` | `OPP_JR_TRAINER_F` 11 | Bulbasaur 24, Ivysaur 24 |
| `CELADONGYM_BEAUTY2` | `OPP_BEAUTY` 2 | Bellsprout 24, Bellsprout 24 |
| `CELADONGYM_COOLTRAINER_F3` | `OPP_LASS` 18 | Oddish 23, Gloom 23 |
| `CELADONGYM_BEAUTY3` | `OPP_BEAUTY` 3 | Exeggcute 26 |
| `CELADONGYM_COOLTRAINER_F4` | `OPP_COOLTRAINER_F` 1 | Weepinbell 24, Gloom 24, Ivysaur 24 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `CELADONGYM_COOLTRAINER_F1` | 2 | `EVENT_BEAT_CELADON_GYM_TRAINER_0` | [`CeladonGymBattleText2`](CeladonGym.md#celadongymbattletext2) | [`CeladonGymEndBattleText2`](CeladonGym.md#celadongymendbattletext2) | [`CeladonGymAfterBattleText2`](CeladonGym.md#celadongymafterbattletext2) |
| `CELADONGYM_BEAUTY1` | 2 | `EVENT_BEAT_CELADON_GYM_TRAINER_1` | [`CeladonGymBattleText3`](CeladonGym.md#celadongymbattletext3) | [`CeladonGymEndBattleText3`](CeladonGym.md#celadongymendbattletext3) | [`CeladonGymAfterBattleText3`](CeladonGym.md#celadongymafterbattletext3) |
| `CELADONGYM_COOLTRAINER_F2` | 4 | `EVENT_BEAT_CELADON_GYM_TRAINER_2` | [`CeladonGymBattleText4`](CeladonGym.md#celadongymbattletext4) | [`CeladonGymEndBattleText4`](CeladonGym.md#celadongymendbattletext4) | [`CeladonGymAfterBattleText4`](CeladonGym.md#celadongymafterbattletext4) |
| `CELADONGYM_BEAUTY2` | 4 | `EVENT_BEAT_CELADON_GYM_TRAINER_3` | [`CeladonGymBattleText5`](CeladonGym.md#celadongymbattletext5) | [`CeladonGymEndBattleText5`](CeladonGym.md#celadongymendbattletext5) | [`CeladonGymAfterBattleText5`](CeladonGym.md#celadongymafterbattletext5) |
| `CELADONGYM_COOLTRAINER_F3` | 2 | `EVENT_BEAT_CELADON_GYM_TRAINER_4` | [`CeladonGymBattleText6`](CeladonGym.md#celadongymbattletext6) | [`CeladonGymEndBattleText6`](CeladonGym.md#celadongymendbattletext6) | [`CeladonGymAfterBattleText6`](CeladonGym.md#celadongymafterbattletext6) |
| `CELADONGYM_BEAUTY3` | 2 | `EVENT_BEAT_CELADON_GYM_TRAINER_5` | [`CeladonGymBattleText7`](CeladonGym.md#celadongymbattletext7) | [`CeladonGymEndBattleText7`](CeladonGym.md#celadongymendbattletext7) | [`CeladonGymAfterBattleText7`](CeladonGym.md#celadongymafterbattletext7) |
| `CELADONGYM_COOLTRAINER_F4` | 3 | `EVENT_BEAT_CELADON_GYM_TRAINER_6` | [`CeladonGymBattleText8`](CeladonGym.md#celadongymbattletext8) | [`CeladonGymEndBattleText8`](CeladonGym.md#celadongymendbattletext8) | [`CeladonGymAfterBattleText8`](CeladonGym.md#celadongymafterbattletext8) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 3, 15 | `GymStatues` | `SPRITE_FACING_UP` |
| 6, 15 | `GymStatues` | `SPRITE_FACING_UP` |

## Conditions and sequence

### `scripts/CeladonGym.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `CeladonGymErikaPostBattleScript` | 40–44 | Compare `wIsInBattle` to `LOST_BATTLE` → equal: `CeladonGymResetScripts` |
| `CeladonGymReceiveTM21` | 47–58 | Text [`_CeladonGymRainbowBadgeInfoText`](CeladonGym.md#celadongymrainbowbadgeinfotext) · Set `EVENT_BEAT_ERIKA` · Offer `TM_MEGA_DRAIN` × 1 → failure: `.BagFull` · Text [`_CeladonGymReceivedTM21Text`](CeladonGym.md#celadongymreceivedtm21text) + [`_TM21ExplanationText`](CeladonGym.md#tm21explanationtext) · Set `EVENT_GOT_TM21` · To `.gymVictory` |
| `CeladonGymReceiveTM21.BagFull` | 60–62 | Text [`_CeladonGymTM21NoRoomText`](CeladonGym.md#celadongymtm21noroomtext) |
| `CeladonGymReceiveTM21.gymVictory` | 64–72 | Set `BIT_RAINBOWBADGE` · Set `EVENT_BEAT_CELADON_GYM_TRAINER_0` to `EVENT_BEAT_CELADON_GYM_TRAINER_6` |
| `CeladonGymTrainerHeader0` | 91 | `EVENT_BEAT_CELADON_GYM_TRAINER_0` · range 2 · opening, defeat, after battle → [`_CeladonGymBattleText2`](CeladonGym.md#celadongymbattletext2) / [`_CeladonGymEndBattleText2`](CeladonGym.md#celadongymendbattletext2) / [`_CeladonGymAfterBattleText2`](CeladonGym.md#celadongymafterbattletext2) |
| `CeladonGymTrainerHeader1` | 93 | `EVENT_BEAT_CELADON_GYM_TRAINER_1` · range 2 · opening, defeat, after battle → [`_CeladonGymBattleText3`](CeladonGym.md#celadongymbattletext3) / [`_CeladonGymEndBattleText3`](CeladonGym.md#celadongymendbattletext3) / [`_CeladonGymAfterBattleText3`](CeladonGym.md#celadongymafterbattletext3) |
| `CeladonGymTrainerHeader2` | 95 | `EVENT_BEAT_CELADON_GYM_TRAINER_2` · range 4 · opening, defeat, after battle → [`_CeladonGymBattleText4`](CeladonGym.md#celadongymbattletext4) / [`_CeladonGymEndBattleText4`](CeladonGym.md#celadongymendbattletext4) / [`_CeladonGymAfterBattleText4`](CeladonGym.md#celadongymafterbattletext4) |
| `CeladonGymTrainerHeader3` | 97 | `EVENT_BEAT_CELADON_GYM_TRAINER_3` · range 4 · opening, defeat, after battle → [`_CeladonGymBattleText5`](CeladonGym.md#celadongymbattletext5) / [`_CeladonGymEndBattleText5`](CeladonGym.md#celadongymendbattletext5) / [`_CeladonGymAfterBattleText5`](CeladonGym.md#celadongymafterbattletext5) |
| `CeladonGymTrainerHeader4` | 99 | `EVENT_BEAT_CELADON_GYM_TRAINER_4` · range 2 · opening, defeat, after battle → [`_CeladonGymBattleText6`](CeladonGym.md#celadongymbattletext6) / [`_CeladonGymEndBattleText6`](CeladonGym.md#celadongymendbattletext6) / [`_CeladonGymAfterBattleText6`](CeladonGym.md#celadongymafterbattletext6) |
| `CeladonGymTrainerHeader5` | 101 | `EVENT_BEAT_CELADON_GYM_TRAINER_5` · range 2 · opening, defeat, after battle → [`_CeladonGymBattleText7`](CeladonGym.md#celadongymbattletext7) / [`_CeladonGymEndBattleText7`](CeladonGym.md#celadongymendbattletext7) / [`_CeladonGymAfterBattleText7`](CeladonGym.md#celadongymafterbattletext7) |
| `CeladonGymTrainerHeader6` | 103–104 | `EVENT_BEAT_CELADON_GYM_TRAINER_6` · range 3 · opening, defeat, after battle → [`_CeladonGymBattleText8`](CeladonGym.md#celadongymbattletext8) / [`_CeladonGymEndBattleText8`](CeladonGym.md#celadongymendbattletext8) / [`_CeladonGymAfterBattleText8`](CeladonGym.md#celadongymafterbattletext8) |
| [`CeladonGymErikaText`](CeladonGym.md#celadongymerikaprebattletext) | 107–114 | Check `EVENT_BEAT_ERIKA` → initially clear: `.beforeBeat` · Check `EVENT_GOT_TM21` → initially set: `.afterBeat` |
| `CeladonGymErikaText.afterBeat` | 116–118 | Text [`_CeladonGymErikaPostBattleAdviceText`](CeladonGym.md#celadongymerikapostbattleadvicetext) |
| `CeladonGymErikaText.beforeBeat` | 120–136 | Text [`_CeladonGymErikaPreBattleText`](CeladonGym.md#celadongymerikaprebattletext) · Text [`_CeladonGymErikaReceivedRainbowBadgeText`](CeladonGym.md#celadongymerikareceivedrainbowbadgetext) · Engage in the fight · Next → `CeladonGymErikaPostBattleScript` |

## English dialogue

### CeladonGymErikaPreBattleText

`_CeladonGymErikaPreBattleText` · [text/CeladonGym.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L1) · `CeladonGymErikaText.PreBattleText`

~~~text
Hello. Lovely
weather isn't it?
It's so pleasant.

...Oh dear...
I must have dozed
off. Welcome.

My name is ERIKA.
I am the LEADER
of CELADON GYM.

I teach the art of
flower arranging.
My POKéMON are of
the grass-type.

Oh, I'm sorry, I
had no idea that
you wished to
challenge me.

Very well, but I
shall not lose.
~~~

### CeladonGymErikaReceivedRainbowBadgeText

`_CeladonGymErikaReceivedRainbowBadgeText` · [text/CeladonGym.asm:28](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L28) · `CeladonGymErikaText.ReceivedRainbowBadgeText`

~~~text
Oh!
I concede defeat.

You are remarkably
strong.

I must confer you
the RAINBOWBADGE.
~~~

### CeladonGymErikaPostBattleAdviceText

`_CeladonGymErikaPostBattleAdviceText` · [text/CeladonGym.asm:39](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L39) · `CeladonGymErikaText.PostBattleAdviceText`

~~~text
You are cataloging
POKéMON? I must
say I'm impressed.

I would never
collect POKéMON
if they were
unattractive.
~~~

### CeladonGymRainbowBadgeInfoText

`_CeladonGymRainbowBadgeInfoText` · [text/CeladonGym.asm:50](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L50) · `CeladonGymRainbowBadgeInfoText`

~~~text
The RAINBOWBADGE
will make POKéMON
up to L50 obey.

It also allows
POKéMON to use
STRENGTH in and
out of battle.

Please also take
this with you.
~~~

### CeladonGymReceivedTM21Text

`_CeladonGymReceivedTM21Text` · [text/CeladonGym.asm:64](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L64) · `CeladonGymReceivedTM21Text`

~~~text
<PLAYER> received
<wStringBuffer>!
~~~

### TM21ExplanationText

`_TM21ExplanationText` · [text/CeladonGym.asm:71](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L71) · `CeladonGymReceivedTM21Text`

~~~text
TM21 contains
MEGA DRAIN.

Half the damage
it inflicts is
drained to heal
your POKéMON!
~~~

### CeladonGymTM21NoRoomText

`_CeladonGymTM21NoRoomText` · [text/CeladonGym.asm:83](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L83) · `CeladonGymTM21NoRoomText`

~~~text
You should make
room for this.
~~~

### CeladonGymBattleText2

`_CeladonGymBattleText2` · [text/CeladonGym.asm:88](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L88) · `CeladonGymBattleText2`

~~~text
Hey!

You are not
allowed in here!
~~~

### CeladonGymEndBattleText2

`_CeladonGymEndBattleText2` · [text/CeladonGym.asm:95](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L95) · `CeladonGymEndBattleText2`

~~~text
You're
too rough!
~~~

### CeladonGymAfterBattleText2

`_CeladonGymAfterBattleText2` · [text/CeladonGym.asm:100](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L100) · `CeladonGymAfterBattleText2`

~~~text
Bleaah!
I hope ERIKA
wipes you out!
~~~

### CeladonGymBattleText3

`_CeladonGymBattleText3` · [text/CeladonGym.asm:106](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L106) · `CeladonGymBattleText3`

~~~text
I was getting
bored.
~~~

### CeladonGymEndBattleText3

`_CeladonGymEndBattleText3` · [text/CeladonGym.asm:111](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L111) · `CeladonGymEndBattleText3`

~~~text
My
makeup!
~~~

### CeladonGymAfterBattleText3

`_CeladonGymAfterBattleText3` · [text/CeladonGym.asm:116](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L116) · `CeladonGymAfterBattleText3`

~~~text
Grass-type POKéMON
are tough against
the water-type!

They also have an
edge on rock and
ground POKéMON!
~~~

### CeladonGymBattleText4

`_CeladonGymBattleText4` · [text/CeladonGym.asm:126](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L126) · `CeladonGymBattleText4`

~~~text
Aren't you the
peeping Tom?
~~~

### CeladonGymEndBattleText4

`_CeladonGymEndBattleText4` · [text/CeladonGym.asm:131](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L131) · `CeladonGymEndBattleText4`

~~~text
I'm
in shock!
~~~

### CeladonGymAfterBattleText4

`_CeladonGymAfterBattleText4` · [text/CeladonGym.asm:136](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L136) · `CeladonGymAfterBattleText4`

~~~text
Oh, you weren't
peeping? We get a
lot of gawkers!
~~~

### CeladonGymBattleText5

`_CeladonGymBattleText5` · [text/CeladonGym.asm:142](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L142) · `CeladonGymBattleText5`

~~~text
Look at my grass
POKéMON!

They're so easy
to raise!
~~~

### CeladonGymEndBattleText5

`_CeladonGymEndBattleText5` · [text/CeladonGym.asm:150](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L150) · `CeladonGymEndBattleText5`

~~~text
No!
~~~

### CeladonGymAfterBattleText5

`_CeladonGymAfterBattleText5` · [text/CeladonGym.asm:154](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L154) · `CeladonGymAfterBattleText5`

~~~text
We only use grass-
type POKéMON at
our GYM!

We also use them
for making flower
arrangements!
~~~

### CeladonGymBattleText6

`_CeladonGymBattleText6` · [text/CeladonGym.asm:164](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L164) · `CeladonGymBattleText6`

~~~text
Don't bring any
bugs or fire
POKéMON in here!
~~~

### CeladonGymEndBattleText6

`_CeladonGymEndBattleText6` · [text/CeladonGym.asm:170](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L170) · `CeladonGymEndBattleText6`

~~~text
Oh!
You!
~~~

### CeladonGymAfterBattleText6

`_CeladonGymAfterBattleText6` · [text/CeladonGym.asm:175](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L175) · `CeladonGymAfterBattleText6`

~~~text
Our LEADER, ERIKA,
might be quiet,
but she's also
very skilled!
~~~

### CeladonGymBattleText7

`_CeladonGymBattleText7` · [text/CeladonGym.asm:182](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L182) · `CeladonGymBattleText7`

~~~text
Pleased to meet
you. My hobby is
POKéMON training.
~~~

### CeladonGymEndBattleText7

`_CeladonGymEndBattleText7` · [text/CeladonGym.asm:188](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L188) · `CeladonGymEndBattleText7`

~~~text
Oh!
Splendid!
~~~

### CeladonGymAfterBattleText7

`_CeladonGymAfterBattleText7` · [text/CeladonGym.asm:193](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L193) · `CeladonGymAfterBattleText7`

~~~text
I have a blind
date coming up.
I have to learn
to be polite.
~~~

### CeladonGymBattleText8

`_CeladonGymBattleText8` · [text/CeladonGym.asm:200](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L200) · `CeladonGymBattleText8`

~~~text
Welcome to
CELADON GYM!

You better not
underestimate
girl power!
~~~

### CeladonGymEndBattleText8

`_CeladonGymEndBattleText8` · [text/CeladonGym.asm:209](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L209) · `CeladonGymEndBattleText8`

~~~text
Oh!
Beaten!
~~~

### CeladonGymAfterBattleText8

`_CeladonGymAfterBattleText8` · [text/CeladonGym.asm:214](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonGym.asm#L214) · `CeladonGymAfterBattleText8`

~~~text
I didn't bring my
best POKéMON!

Wait 'til next
time!
~~~

## Exits and connections

Sources · `data/maps/objects/CeladonGym.asm` and `data/maps/headers/CeladonGym.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 4, 17 | Dynamic return (`LAST_MAP`) | 7 |
| 2 | 5, 17 | Dynamic return (`LAST_MAP`) | 7 |

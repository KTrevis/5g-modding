# SaffronGym

[Saffron City](../saffron.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 9, 8 | `SAFFRONGYM_SABRINA` | Stationary, facing south | `TEXT_SAFFRONGYM_SABRINA` | [`SaffronGymSabrinaText`](SaffronGym.md#saffrongymsabrinatext) |
| 10, 1 | `SAFFRONGYM_CHANNELER1` | Stationary, facing south | `TEXT_SAFFRONGYM_CHANNELER1` | `SaffronGymChanneler1Text` |
| 17, 1 | `SAFFRONGYM_YOUNGSTER1` | Stationary, facing south | `TEXT_SAFFRONGYM_YOUNGSTER1` | `SaffronGymYoungster1Text` |
| 3, 7 | `SAFFRONGYM_CHANNELER2` | Stationary, facing south | `TEXT_SAFFRONGYM_CHANNELER2` | `SaffronGymChanneler2Text` |
| 17, 7 | `SAFFRONGYM_YOUNGSTER2` | Stationary, facing south | `TEXT_SAFFRONGYM_YOUNGSTER2` | `SaffronGymYoungster2Text` |
| 3, 13 | `SAFFRONGYM_CHANNELER3` | Stationary, facing south | `TEXT_SAFFRONGYM_CHANNELER3` | `SaffronGymChanneler3Text` |
| 17, 13 | `SAFFRONGYM_YOUNGSTER3` | Stationary, facing south | `TEXT_SAFFRONGYM_YOUNGSTER3` | `SaffronGymYoungster3Text` |
| 3, 1 | `SAFFRONGYM_YOUNGSTER4` | Stationary, facing south | `TEXT_SAFFRONGYM_YOUNGSTER4` | `SaffronGymYoungster4Text` |
| 10, 15 | `SAFFRONGYM_GYM_GUIDE` | Stationary, facing south | `TEXT_SAFFRONGYM_GYM_GUIDE` | [`SaffronGymGymGuideText`](SaffronGym.md#saffrongymguidechampinmakingtext) |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `SAFFRONGYM_SABRINA` | `OPP_SABRINA` 1 | Kadabra 38, Mr Mime 37, Venomoth 38, Alakazam 43 |
| `SAFFRONGYM_CHANNELER1` | `OPP_CHANNELER` 22 | Gastly 34, Haunter 34 |
| `SAFFRONGYM_YOUNGSTER1` | `OPP_PSYCHIC_TR` 1 | Kadabra 31, Slowpoke 31, Mr Mime 31, Kadabra 31 |
| `SAFFRONGYM_CHANNELER2` | `OPP_CHANNELER` 23 | Haunter 38 |
| `SAFFRONGYM_YOUNGSTER2` | `OPP_PSYCHIC_TR` 2 | Mr Mime 34, Kadabra 34 |
| `SAFFRONGYM_CHANNELER3` | `OPP_CHANNELER` 24 | Gastly 33, Gastly 33, Haunter 33 |
| `SAFFRONGYM_YOUNGSTER3` | `OPP_PSYCHIC_TR` 3 | Slowpoke 33, Slowpoke 33, Slowbro 33 |
| `SAFFRONGYM_YOUNGSTER4` | `OPP_PSYCHIC_TR` 4 | Slowbro 38 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `SAFFRONGYM_CHANNELER1` | 3 | `EVENT_BEAT_SAFFRON_GYM_TRAINER_0` | [`SaffronGymChanneler1BattleText`](SaffronGym.md#saffrongymchanneler1battletext) | [`SaffronGymChanneler1EndBattleText`](SaffronGym.md#saffrongymchanneler1endbattletext) | [`SaffronGymChanneler1AfterBattleText`](SaffronGym.md#saffrongymchanneler1afterbattletext) |
| `SAFFRONGYM_YOUNGSTER1` | 3 | `EVENT_BEAT_SAFFRON_GYM_TRAINER_1` | [`SaffronGymYoungster1BattleText`](SaffronGym.md#saffrongymyoungster1battletext) | [`SaffronGymYoungster1EndBattleText`](SaffronGym.md#saffrongymyoungster1endbattletext) | [`SaffronGymYoungster1AfterBattleText`](SaffronGym.md#saffrongymyoungster1afterbattletext) |
| `SAFFRONGYM_CHANNELER2` | 3 | `EVENT_BEAT_SAFFRON_GYM_TRAINER_2` | [`SaffronGymChanneler2BattleText`](SaffronGym.md#saffrongymchanneler2battletext) | [`SaffronGymChanneler2EndBattleText`](SaffronGym.md#saffrongymchanneler2endbattletext) | [`SaffronGymChanneler2AfterBattleText`](SaffronGym.md#saffrongymchanneler2afterbattletext) |
| `SAFFRONGYM_YOUNGSTER2` | 3 | `EVENT_BEAT_SAFFRON_GYM_TRAINER_3` | [`SaffronGymYoungster2BattleText`](SaffronGym.md#saffrongymyoungster2battletext) | [`SaffronGymYoungster2EndBattleText`](SaffronGym.md#saffrongymyoungster2endbattletext) | [`SaffronGymYoungster2AfterBattleText`](SaffronGym.md#saffrongymyoungster2afterbattletext) |
| `SAFFRONGYM_CHANNELER3` | 3 | `EVENT_BEAT_SAFFRON_GYM_TRAINER_4` | [`SaffronGymChanneler3BattleText`](SaffronGym.md#saffrongymchanneler3battletext) | [`SaffronGymChanneler3EndBattleText`](SaffronGym.md#saffrongymchanneler3endbattletext) | [`SaffronGymChanneler3AfterBattleText`](SaffronGym.md#saffrongymchanneler3afterbattletext) |
| `SAFFRONGYM_YOUNGSTER3` | 3 | `EVENT_BEAT_SAFFRON_GYM_TRAINER_5` | [`SaffronGymYoungster3BattleText`](SaffronGym.md#saffrongymyoungster3battletext) | [`SaffronGymYoungster3EndBattleText`](SaffronGym.md#saffrongymyoungster3endbattletext) | [`SaffronGymYoungster3AfterBattleText`](SaffronGym.md#saffrongymyoungster3afterbattletext) |
| `SAFFRONGYM_YOUNGSTER4` | 3 | `EVENT_BEAT_SAFFRON_GYM_TRAINER_6` | [`SaffronGymYoungster4BattleText`](SaffronGym.md#saffrongymyoungster4battletext) | [`SaffronGymYoungster4EndBattleText`](SaffronGym.md#saffrongymyoungster4endbattletext) | [`SaffronGymYoungster4AfterBattleText`](SaffronGym.md#saffrongymyoungster4afterbattletext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 9, 15 | `GymStatues` | `SPRITE_FACING_UP` |

## Conditions and sequence

### `scripts/SaffronGym.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `SaffronGymSabrinaPostBattle` | 40–44 | Compare `wIsInBattle` to `LOST_BATTLE` → equal: `SaffronGymResetScripts` |
| `SaffronGymSabrinaReceiveTM46Script` | 47–58 | Text [`_SaffronGymSabrinaMarshBadgeInfoText`](SaffronGym.md#saffrongymsabrinamarshbadgeinfotext) · Set `EVENT_BEAT_SABRINA` · Offer `TM_PSYWAVE` × 1 → failure: `.BagFull` · Text [`_SaffronGymSabrinaReceivedTM46Text`](SaffronGym.md#saffrongymsabrinareceivedtm46text) + [`_TM46ExplanationText`](SaffronGym.md#tm46explanationtext) · Set `EVENT_GOT_TM46` · To `.gymVictory` |
| `SaffronGymSabrinaReceiveTM46Script.BagFull` | 60–62 | Text [`_SaffronGymSabrinaTM46NoRoomText`](SaffronGym.md#saffrongymsabrinatm46noroomtext) |
| `SaffronGymSabrinaReceiveTM46Script.gymVictory` | 64–72 | Set `BIT_MARSHBADGE` · Set `EVENT_BEAT_SAFFRON_GYM_TRAINER_0` to `EVENT_BEAT_SAFFRON_GYM_TRAINER_6` |
| `SaffronGymTrainerHeader0` | 92 | `EVENT_BEAT_SAFFRON_GYM_TRAINER_0` · range 3 · opening, defeat, after battle → [`_SaffronGymChanneler1BattleText`](SaffronGym.md#saffrongymchanneler1battletext) / [`_SaffronGymChanneler1EndBattleText`](SaffronGym.md#saffrongymchanneler1endbattletext) / [`_SaffronGymChanneler1AfterBattleText`](SaffronGym.md#saffrongymchanneler1afterbattletext) |
| `SaffronGymTrainerHeader1` | 94 | `EVENT_BEAT_SAFFRON_GYM_TRAINER_1` · range 3 · opening, defeat, after battle → [`_SaffronGymYoungster1BattleText`](SaffronGym.md#saffrongymyoungster1battletext) / [`_SaffronGymYoungster1EndBattleText`](SaffronGym.md#saffrongymyoungster1endbattletext) / [`_SaffronGymYoungster1AfterBattleText`](SaffronGym.md#saffrongymyoungster1afterbattletext) |
| `SaffronGymTrainerHeader2` | 96 | `EVENT_BEAT_SAFFRON_GYM_TRAINER_2` · range 3 · opening, defeat, after battle → [`_SaffronGymChanneler2BattleText`](SaffronGym.md#saffrongymchanneler2battletext) / [`_SaffronGymChanneler2EndBattleText`](SaffronGym.md#saffrongymchanneler2endbattletext) / [`_SaffronGymChanneler2AfterBattleText`](SaffronGym.md#saffrongymchanneler2afterbattletext) |
| `SaffronGymTrainerHeader3` | 98 | `EVENT_BEAT_SAFFRON_GYM_TRAINER_3` · range 3 · opening, defeat, after battle → [`_SaffronGymYoungster2BattleText`](SaffronGym.md#saffrongymyoungster2battletext) / [`_SaffronGymYoungster2EndBattleText`](SaffronGym.md#saffrongymyoungster2endbattletext) / [`_SaffronGymYoungster2AfterBattleText`](SaffronGym.md#saffrongymyoungster2afterbattletext) |
| `SaffronGymTrainerHeader4` | 100 | `EVENT_BEAT_SAFFRON_GYM_TRAINER_4` · range 3 · opening, defeat, after battle → [`_SaffronGymChanneler3BattleText`](SaffronGym.md#saffrongymchanneler3battletext) / [`_SaffronGymChanneler3EndBattleText`](SaffronGym.md#saffrongymchanneler3endbattletext) / [`_SaffronGymChanneler3AfterBattleText`](SaffronGym.md#saffrongymchanneler3afterbattletext) |
| `SaffronGymTrainerHeader5` | 102 | `EVENT_BEAT_SAFFRON_GYM_TRAINER_5` · range 3 · opening, defeat, after battle → [`_SaffronGymYoungster3BattleText`](SaffronGym.md#saffrongymyoungster3battletext) / [`_SaffronGymYoungster3EndBattleText`](SaffronGym.md#saffrongymyoungster3endbattletext) / [`_SaffronGymYoungster3AfterBattleText`](SaffronGym.md#saffrongymyoungster3afterbattletext) |
| `SaffronGymTrainerHeader6` | 104–105 | `EVENT_BEAT_SAFFRON_GYM_TRAINER_6` · range 3 · opening, defeat, after battle → [`_SaffronGymYoungster4BattleText`](SaffronGym.md#saffrongymyoungster4battletext) / [`_SaffronGymYoungster4EndBattleText`](SaffronGym.md#saffrongymyoungster4endbattletext) / [`_SaffronGymYoungster4AfterBattleText`](SaffronGym.md#saffrongymyoungster4afterbattletext) |
| [`SaffronGymSabrinaText`](SaffronGym.md#saffrongymsabrinatext) | 108–115 | Check `EVENT_BEAT_SABRINA` → initially clear: `.beforeBeat` · Check `EVENT_GOT_TM46` → initially set: `.afterBeat` |
| `SaffronGymSabrinaText.afterBeat` | 117–119 | Text [`_SaffronGymSabrinaPostBattleAdviceText`](SaffronGym.md#saffrongymsabrinapostbattleadvicetext) |
| `SaffronGymSabrinaText.beforeBeat` | 121–136 | Text [`_SaffronGymSabrinaText`](SaffronGym.md#saffrongymsabrinatext) · Text [`_SaffronGymSabrinaReceivedMarshBadgeText`](SaffronGym.md#saffrongymsabrinareceivedmarshbadgetext) · Engage in the fight · Next → `SaffronGymSabrinaPostBattle` |
| [`SaffronGymGymGuideText`](SaffronGym.md#saffrongymguidechampinmakingtext) | 211–216 | Check `EVENT_BEAT_SABRINA` → initially set: `.afterBeat` · Text [`_SaffronGymGuideChampInMakingText`](SaffronGym.md#saffrongymguidechampinmakingtext) |
| `SaffronGymGymGuideText.afterBeat` | 218–219 | Text [`_SaffronGymGuideBeatSabrinaText`](SaffronGym.md#saffrongymguidebeatsabrinatext) |

## English dialogue

### SaffronGymSabrinaText

`_SaffronGymSabrinaText` · [text/SaffronGym.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronGym.asm#L1) · `SaffronGymSabrinaText.Text`

~~~text
I had a vision of
your arrival!

I have had psychic
powers since I
was a child.

I first learned
to bend spoons
with my mind.

I dislike fight-
ing, but if you
wish, I will show
you my powers!
~~~

### SaffronGymSabrinaReceivedMarshBadgeText

`_SaffronGymSabrinaReceivedMarshBadgeText` · [text/SaffronGym.asm:19](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronGym.asm#L19) · `SaffronGymSabrinaText.ReceivedMarshBadgeText`

~~~text
I'm
shocked!
But, a loss is a
loss.

I admit I didn't
work hard enough
to win!

You earned the
MARSHBADGE!
~~~

### SaffronGymSabrinaPostBattleAdviceText

`_SaffronGymSabrinaPostBattleAdviceText` · [text/SaffronGym.asm:33](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronGym.asm#L33) · `SaffronGymSabrinaText.PostBattleAdviceText`

~~~text
Everyone has
psychic power!
People just don't
realize it!
~~~

### SaffronGymSabrinaMarshBadgeInfoText

`_SaffronGymSabrinaMarshBadgeInfoText` · [text/SaffronGym.asm:40](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronGym.asm#L40) · `SaffronGymSabrinaMarshBadgeInfoText`

~~~text
The MARSHBADGE
makes POKéMON up
to L70 obey you!

Stronger POKéMON
will become wild,
ignoring your
orders in battle!

Just don't raise
your POKéMON too
much!

Wait, please take
this TM with you!
~~~

### SaffronGymSabrinaReceivedTM46Text

`_SaffronGymSabrinaReceivedTM46Text` · [text/SaffronGym.asm:58](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronGym.asm#L58) · `SaffronGymSabrinaReceivedTM46Text`

~~~text
<PLAYER> received
TM46!
~~~

### TM46ExplanationText

`_TM46ExplanationText` · [text/SaffronGym.asm:63](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronGym.asm#L63) · `SaffronGymSabrinaReceivedTM46Text`

~~~text
TM46 is PSYWAVE!
It uses powerful
psychic waves to
inflict damage!
~~~

### SaffronGymSabrinaTM46NoRoomText

`_SaffronGymSabrinaTM46NoRoomText` · [text/SaffronGym.asm:72](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronGym.asm#L72) · `SaffronGymSabrinaTM46NoRoomText`

~~~text
Your pack is full
of other items!
~~~

### SaffronGymGuideChampInMakingText

`_SaffronGymGuideChampInMakingText` · [text/SaffronGym.asm:77](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronGym.asm#L77) · `SaffronGymGymGuideText.ChampInMakingText`

~~~text
Yo! Champ in
making!

SABRINA's POKéMON
use psychic power
instead of force!

Fighting POKéMON
are weak against
psychic POKéMON!

They get creamed
before they can
even aim a punch!
~~~

### SaffronGymGuideBeatSabrinaText

`_SaffronGymGuideBeatSabrinaText` · [text/SaffronGym.asm:94](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronGym.asm#L94) · `SaffronGymGymGuideText.BeatSabrinaText`

~~~text
Psychic power,
huh?

If I had that,
I'd make a bundle
at the slots!
~~~

### SaffronGymChanneler1BattleText

`_SaffronGymChanneler1BattleText` · [text/SaffronGym.asm:103](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronGym.asm#L103) · `SaffronGymChanneler1BattleText`

~~~text
SABRINA is younger
than I, but I
respect her!
~~~

### SaffronGymChanneler1EndBattleText

`_SaffronGymChanneler1EndBattleText` · [text/SaffronGym.asm:109](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronGym.asm#L109) · `SaffronGymChanneler1EndBattleText`

~~~text
Not
good enough!
~~~

### SaffronGymChanneler1AfterBattleText

`_SaffronGymChanneler1AfterBattleText` · [text/SaffronGym.asm:114](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronGym.asm#L114) · `SaffronGymChanneler1AfterBattleText`

~~~text
In a battle of
equals, the one
with the stronger
will wins!

If you wish
to beat SABRINA,
focus on winning!
~~~

### SaffronGymYoungster1BattleText

`_SaffronGymYoungster1BattleText` · [text/SaffronGym.asm:125](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronGym.asm#L125) · `SaffronGymYoungster1BattleText`

~~~text
Does our unseen
power scare you?
~~~

### SaffronGymYoungster1EndBattleText

`_SaffronGymYoungster1EndBattleText` · [text/SaffronGym.asm:130](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronGym.asm#L130) · `SaffronGymYoungster1EndBattleText`

~~~text
I never
foresaw this!
~~~

### SaffronGymYoungster1AfterBattleText

`_SaffronGymYoungster1AfterBattleText` · [text/SaffronGym.asm:135](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronGym.asm#L135) · `SaffronGymYoungster1AfterBattleText`

~~~text
Psychic POKéMON
fear only ghosts
and bugs!
~~~

### SaffronGymChanneler2BattleText

`_SaffronGymChanneler2BattleText` · [text/SaffronGym.asm:141](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronGym.asm#L141) · `SaffronGymChanneler2BattleText`

~~~text
POKéMON take on
the appearance of
their trainers.

Your POKéMON must
be tough, then!
~~~

### SaffronGymChanneler2EndBattleText

`_SaffronGymChanneler2EndBattleText` · [text/SaffronGym.asm:150](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronGym.asm#L150) · `SaffronGymChanneler2EndBattleText`

~~~text
I knew
it!
~~~

### SaffronGymChanneler2AfterBattleText

`_SaffronGymChanneler2AfterBattleText` · [text/SaffronGym.asm:155](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronGym.asm#L155) · `SaffronGymChanneler2AfterBattleText`

~~~text
I must teach
better techniques
to my POKéMON!
~~~

### SaffronGymYoungster2BattleText

`_SaffronGymYoungster2BattleText` · [text/SaffronGym.asm:161](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronGym.asm#L161) · `SaffronGymYoungster2BattleText`

~~~text
You know that
power alone isn't
enough!
~~~

### SaffronGymYoungster2EndBattleText

`_SaffronGymYoungster2EndBattleText` · [text/SaffronGym.asm:167](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronGym.asm#L167) · `SaffronGymYoungster2EndBattleText`

~~~text
I don't
believe this!
~~~

### SaffronGymYoungster2AfterBattleText

`_SaffronGymYoungster2AfterBattleText` · [text/SaffronGym.asm:172](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronGym.asm#L172) · `SaffronGymYoungster2AfterBattleText`

~~~text
SABRINA just wiped
out the KARATE
MASTER next door!
~~~

### SaffronGymChanneler3BattleText

`_SaffronGymChanneler3BattleText` · [text/SaffronGym.asm:178](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronGym.asm#L178) · `SaffronGymChanneler3BattleText`

~~~text
You and I, our
POKéMON shall
fight!
~~~

### SaffronGymChanneler3EndBattleText

`_SaffronGymChanneler3EndBattleText` · [text/SaffronGym.asm:184](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronGym.asm#L184) · `SaffronGymChanneler3EndBattleText`

~~~text
I lost
after all!
~~~

### SaffronGymChanneler3AfterBattleText

`_SaffronGymChanneler3AfterBattleText` · [text/SaffronGym.asm:189](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronGym.asm#L189) · `SaffronGymChanneler3AfterBattleText`

~~~text
I knew that this
was going to take
place.
~~~

### SaffronGymYoungster3BattleText

`_SaffronGymYoungster3BattleText` · [text/SaffronGym.asm:195](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronGym.asm#L195) · `SaffronGymYoungster3BattleText`

~~~text
SABRINA is young,
but she's also
our LEADER!

You won't reach
her easily!
~~~

### SaffronGymYoungster3EndBattleText

`_SaffronGymYoungster3EndBattleText` · [text/SaffronGym.asm:204](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronGym.asm#L204) · `SaffronGymYoungster3EndBattleText`

~~~text
I lost
my concentration!
~~~

### SaffronGymYoungster3AfterBattleText

`_SaffronGymYoungster3AfterBattleText` · [text/SaffronGym.asm:209](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronGym.asm#L209) · `SaffronGymYoungster3AfterBattleText`

~~~text
There used to be
2 POKéMON GYMs in
SAFFRON.

The FIGHTING DOJO
next door lost
its GYM status
when we went and
creamed them!
~~~

### SaffronGymYoungster4BattleText

`_SaffronGymYoungster4BattleText` · [text/SaffronGym.asm:221](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronGym.asm#L221) · `SaffronGymYoungster4BattleText`

~~~text
SAFFRON POKéMON
GYM is famous for
its psychics!

You want to see
SABRINA!
I can tell!
~~~

### SaffronGymYoungster4EndBattleText

`_SaffronGymYoungster4EndBattleText` · [text/SaffronGym.asm:231](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronGym.asm#L231) · `SaffronGymYoungster4EndBattleText`

~~~text
Arrrgh!
~~~

### SaffronGymYoungster4AfterBattleText

`_SaffronGymYoungster4AfterBattleText` · [text/SaffronGym.asm:235](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronGym.asm#L235) · `SaffronGymYoungster4AfterBattleText`

~~~text
That's right! I
used telepathy to
read your mind!
~~~

## Exits and connections

Sources · `data/maps/objects/SaffronGym.asm` and `data/maps/headers/SaffronGym.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 8, 17 | Dynamic return (`LAST_MAP`) | 3 |
| 2 | 9, 17 | Dynamic return (`LAST_MAP`) | 3 |
| 3 | 1, 3 | [SaffronGym](SaffronGym.md) | 23 |
| 4 | 5, 3 | [SaffronGym](SaffronGym.md) | 16 |
| 5 | 1, 5 | [SaffronGym](SaffronGym.md) | 19 |
| 6 | 5, 5 | [SaffronGym](SaffronGym.md) | 9 |
| 7 | 1, 9 | [SaffronGym](SaffronGym.md) | 28 |
| 8 | 5, 9 | [SaffronGym](SaffronGym.md) | 17 |
| 9 | 1, 11 | [SaffronGym](SaffronGym.md) | 6 |
| 10 | 5, 11 | [SaffronGym](SaffronGym.md) | 14 |
| 11 | 1, 15 | [SaffronGym](SaffronGym.md) | 24 |
| 12 | 5, 15 | [SaffronGym](SaffronGym.md) | 31 |
| 13 | 1, 17 | [SaffronGym](SaffronGym.md) | 18 |
| 14 | 5, 17 | [SaffronGym](SaffronGym.md) | 10 |
| 15 | 9, 3 | [SaffronGym](SaffronGym.md) | 27 |
| 16 | 11, 3 | [SaffronGym](SaffronGym.md) | 4 |
| 17 | 9, 5 | [SaffronGym](SaffronGym.md) | 8 |
| 18 | 11, 5 | [SaffronGym](SaffronGym.md) | 13 |
| 19 | 11, 11 | [SaffronGym](SaffronGym.md) | 5 |
| 20 | 11, 15 | [SaffronGym](SaffronGym.md) | 32 |
| 21 | 15, 3 | [SaffronGym](SaffronGym.md) | 25 |
| 22 | 19, 3 | [SaffronGym](SaffronGym.md) | 29 |
| 23 | 15, 5 | [SaffronGym](SaffronGym.md) | 3 |
| 24 | 19, 5 | [SaffronGym](SaffronGym.md) | 11 |
| 25 | 15, 9 | [SaffronGym](SaffronGym.md) | 21 |
| 26 | 19, 9 | [SaffronGym](SaffronGym.md) | 30 |
| 27 | 15, 11 | [SaffronGym](SaffronGym.md) | 15 |
| 28 | 19, 11 | [SaffronGym](SaffronGym.md) | 7 |
| 29 | 15, 15 | [SaffronGym](SaffronGym.md) | 22 |
| 30 | 19, 15 | [SaffronGym](SaffronGym.md) | 26 |
| 31 | 15, 17 | [SaffronGym](SaffronGym.md) | 12 |
| 32 | 19, 17 | [SaffronGym](SaffronGym.md) | 20 |

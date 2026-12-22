# ViridianCity

[Viridian City](../viridian.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [YES / NO](choices.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 17, 17 | Scenery | — | `TEXT_VIRIDIANCITY_SIGN` | [`ViridianCitySignText`](ViridianCity.md#viridiancitysigntext) |
| 19, 1 | Scenery | — | `TEXT_VIRIDIANCITY_TRAINER_TIPS1` | [`ViridianCityTrainerTips1Text`](ViridianCity.md#viridiancitytrainertips1text) |
| 21, 29 | Scenery | — | `TEXT_VIRIDIANCITY_TRAINER_TIPS2` | [`ViridianCityTrainerTips2Text`](ViridianCity.md#viridiancitytrainertips2text) |
| 30, 19 | Scenery | — | `TEXT_VIRIDIANCITY_MART_SIGN` | `MartSignText` |
| 24, 25 | Scenery | — | `TEXT_VIRIDIANCITY_POKECENTER_SIGN` | `PokeCenterSignText` |
| 27, 7 | Scenery | — | `TEXT_VIRIDIANCITY_GYM_SIGN` | [`ViridianCityGymSignText`](ViridianCity.md#viridiancitygymsigntext) |
| 13, 20 | `VIRIDIANCITY_YOUNGSTER1` | Walk, all directions | `TEXT_VIRIDIANCITY_YOUNGSTER1` | [`ViridianCityYoungster1Text`](ViridianCity.md#viridiancityyoungster1text) |
| 30, 8 | `VIRIDIANCITY_GAMBLER1` | Stationary, any direction | `TEXT_VIRIDIANCITY_GAMBLER1` | [`ViridianCityGambler1Text`](ViridianCity.md#viridiancitygambler1gymalwaysclosedtext) |
| 30, 25 | `VIRIDIANCITY_YOUNGSTER2` | Walk, all directions | `TEXT_VIRIDIANCITY_YOUNGSTER2` | [`ViridianCityYoungster2Text`](ViridianCity.md#viridiancityyoungster2youwanttoknowabouttext) |
| 17, 9 | `VIRIDIANCITY_GIRL` | Stationary, facing east | `TEXT_VIRIDIANCITY_GIRL` | [`ViridianCityGirlText`](ViridianCity.md#viridiancitygirlhasnthadhiscoffeeyettext) |
| 18, 9 | `VIRIDIANCITY_OLD_MAN_SLEEPY` · initially visible (`TOGGLE_LYING_OLD_MAN`) | Stationary, any direction | `TEXT_VIRIDIANCITY_OLD_MAN_SLEEPY` | [`ViridianCityOldManSleepyText`](ViridianCity.md#viridiancityoldmansleepyprivatepropertytext) |
| 6, 23 | `VIRIDIANCITY_FISHER` | Stationary, facing south | `TEXT_VIRIDIANCITY_FISHER` | [`ViridianCityFisherText`](ViridianCity.md#viridiancityfisheryoucanhavethistext) |
| 17, 5 | `VIRIDIANCITY_OLD_MAN` · initially hidden (`TOGGLE_OLD_MAN`) | Walks east–west | `TEXT_VIRIDIANCITY_OLD_MAN` | [`ViridianCityOldManText`](ViridianCity.md#viridiancityoldmanhadmycoffeenowtext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 14, 4 | `HiddenItems` | `POTION` |

## Conditions and sequence

### `scripts/ViridianCity.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `ViridianCityDefaultScript` | 15–16 | To `ViridianCityCheckGymOpenScript` · To `ViridianCityCheckGotPokedexScript` |
| `ViridianCityCheckGymOpenScript` | 19–25 | Check `EVENT_VIRIDIAN_GYM_OPEN` → active at the start: return · Compare `wObtainedBadges` to `~(1 << BIT_EARTHBADGE)` → different: `.gym_closed` · Set `EVENT_VIRIDIAN_GYM_OPEN` |
| `ViridianCityCheckGymOpenScript.gym_closed` | 27–41 | Compare `wYCoord` to `8` → different: back · Compare `wXCoord` to `32` → different: back · Text [`_ViridianCityGymLockedText`](ViridianCity.md#viridiancitygymlockedtext) · To `ViridianCityMovePlayerDownScript` · Next → `ViridianCityPlayerMovingDownScript` |
| `ViridianCityCheckGotPokedexScript` | 44–60 | Check `EVENT_GOT_POKEDEX` → active at the start: return · Compare `wYCoord` to `9` → different: back · Compare `wXCoord` to `19` → different: back · Text [`ViridianCityOldManSleepyText`](ViridianCity.md#viridiancityoldmansleepyprivatepropertytext) · To `ViridianCityMovePlayerDownScript` · Next → `ViridianCityPlayerMovingDownScript` |
| `ViridianCityOldManStartCatchTrainingScript` | 63–83 | Next → `ViridianCityOldManEndCatchTrainingScript` |
| `ViridianCityOldManEndCatchTrainingScript` | 86–106 | Text [`_ViridianCityOldManYouNeedToWeakenTheTargetText`](ViridianCity.md#viridiancityoldmanyouneedtoweakenthetargettext) · Next → `ViridianCityDefaultScript` |
| `ViridianCityPlayerMovingDownScript` | 109–115 | Next → `ViridianCityDefaultScript` |
| `ViridianCityMovePlayerDownScript` | 118–126 | Impaired procedure · Directorate `PAD_DOWN` |
| [`ViridianCityGambler1Text`](ViridianCity.md#viridiancitygambler1gymalwaysclosedtext) | 151–158 | Text [`_ViridianCityGambler1GymLeaderReturnedText`](ViridianCity.md#viridiancitygambler1gymleaderreturnedtext) · Check `EVENT_BEAT_VIRIDIAN_GYM_GIOVANNI` → initially set: `.print_text` · Text [`_ViridianCityGambler1GymAlwaysClosedText`](ViridianCity.md#viridiancitygambler1gymalwaysclosedtext) |
| [`ViridianCityYoungster2Text`](ViridianCity.md#viridiancityyoungster2youwanttoknowabouttext) | 172–181 | Text [`_ViridianCityYoungster2YouWantToKnowAboutText`](ViridianCity.md#viridiancityyoungster2youwanttoknowabouttext) · Choice yes/no · Read `wCurrentMenuItem` · If not zero → `.no` · Text [`ViridianCityYoungster2CaterpieAndWeedleDescriptionText`](ViridianCity.md#viridiancityyoungster2caterpieandweedledescriptiontext) |
| `ViridianCityYoungster2Text.no` | 183–184 | Text [`ViridianCityYoungster2OkThenText`](ViridianCity.md#viridiancityyoungster2okthentext) |
| [`ViridianCityGirlText`](ViridianCity.md#viridiancitygirlhasnthadhiscoffeeyettext) | 201–206 | Check `EVENT_GOT_POKEDEX` → initially set: `.got_pokedex` · Text [`_ViridianCityGirlHasntHadHisCoffeeYetText`](ViridianCity.md#viridiancitygirlhasnthadhiscoffeeyettext) |
| `ViridianCityGirlText.got_pokedex` | 208–209 | Text [`_ViridianCityGirlWhenIGoShopText`](ViridianCity.md#viridiancitygirlwhenigoshoptext) |
| [`ViridianCityOldManSleepyText`](ViridianCity.md#viridiancityoldmansleepyprivatepropertytext) | 222–228 | Text [`_ViridianCityOldManSleepyPrivatePropertyText`](ViridianCity.md#viridiancityoldmansleepyprivatepropertytext) · To `ViridianCityMovePlayerDownScript` · Next → `ViridianCityPlayerMovingDownScript` |
| [`ViridianCityFisherText`](ViridianCity.md#viridiancityfisheryoucanhavethistext) | 235–246 | Check `EVENT_GOT_TM42` → initially set: `.got_item` · Text [`ViridianCityFisherYouCanHaveThisText`](ViridianCity.md#viridiancityfisheryoucanhavethistext) · Offer `TM_DREAM_EATER` × 1 → failure: `.bag_full` · Text [`_ViridianCityFisherReceivedTM42Text`](ViridianCity.md#viridiancityfisherreceivedtm42text) · Set `EVENT_GOT_TM42` |
| `ViridianCityFisherText.bag_full` | 248–250 | Text [`_ViridianCityFisherTM42NoRoomText`](ViridianCity.md#viridiancityfishertm42noroomtext) |
| `ViridianCityFisherText.got_item` | 252–253 | Text [`_ViridianCityFisherTM42ExplanationText`](ViridianCity.md#viridiancityfishertm42explanationtext) |
| [`ViridianCityOldManText`](ViridianCity.md#viridiancityoldmanhadmycoffeenowtext) | 275–288 | Text [`_ViridianCityOldManHadMyCoffeeNowText`](ViridianCity.md#viridiancityoldmanhadmycoffeenowtext) · Choice yes/no · Read `wCurrentMenuItem` · If zero → `.refused` · Text [`_ViridianCityOldManKnowHowToCatchPokemonText`](ViridianCity.md#viridiancityoldmanknowhowtocatchpokemontext) · Next → `ViridianCityOldManStartCatchTrainingScript` |
| `ViridianCityOldManText.refused` | 290–291 | Text [`_ViridianCityOldManTimeIsMoneyText`](ViridianCity.md#viridiancityoldmantimeismoneytext) |

## English dialogue

### ViridianCityYoungster1Text

`_ViridianCityYoungster1Text` · [text/ViridianCity.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianCity.asm#L1) · `ViridianCityYoungster1Text`

~~~text
Those POKé BALLs
at your waist!
You have POKéMON!

It's great that
you can carry and
use POKéMON any
time, anywhere!
~~~

### ViridianCityGambler1GymAlwaysClosedText

`_ViridianCityGambler1GymAlwaysClosedText` · [text/ViridianCity.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianCity.asm#L12) · `ViridianCityGambler1Text.GymAlwaysClosedText`

~~~text
This POKéMON GYM
is always closed.

I wonder who the
LEADER is?
~~~

### ViridianCityGambler1GymLeaderReturnedText

`_ViridianCityGambler1GymLeaderReturnedText` · [text/ViridianCity.asm:20](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianCity.asm#L20) · `ViridianCityGambler1Text.GymLeaderReturnedText`

~~~text
VIRIDIAN GYM's
LEADER returned!
~~~

### ViridianCityYoungster2YouWantToKnowAboutText

`_ViridianCityYoungster2YouWantToKnowAboutText` · [text/ViridianCity.asm:25](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianCity.asm#L25) · `ViridianCityYoungster2Text.YouWantToKnowAboutText`

~~~text
You want to know
about the 2 kinds
of caterpillar
POKéMON?
~~~

### ViridianCityYoungster2OkThenText

`ViridianCityYoungster2OkThenText` · [text/ViridianCity.asm:32](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianCity.asm#L32) · `ViridianCityYoungster2Text.OkThenText`

~~~text
Oh, OK then!
~~~

### ViridianCityYoungster2CaterpieAndWeedleDescriptionText

`ViridianCityYoungster2CaterpieAndWeedleDescriptionText` · [text/ViridianCity.asm:36](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianCity.asm#L36) · `ViridianCityYoungster2Text.CaterpieAndWeedleDescriptionText`

~~~text
CATERPIE has no
poison, but
WEEDLE does.

Watch out for its
POISON STING!
~~~

### ViridianCityGirlHasntHadHisCoffeeYetText

`_ViridianCityGirlHasntHadHisCoffeeYetText` · [text/ViridianCity.asm:45](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianCity.asm#L45) · `ViridianCityGirlText.HasntHadHisCoffeeYetText`

~~~text
Oh Grandpa! Don't
be so mean!
He hasn't had his
coffee yet.
~~~

### ViridianCityGirlWhenIGoShopText

`_ViridianCityGirlWhenIGoShopText` · [text/ViridianCity.asm:52](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianCity.asm#L52) · `ViridianCityGirlText.WhenIGoShopText`

~~~text
When I go shop in
PEWTER CITY, I
have to take the
winding trail in
VIRIDIAN FOREST.
~~~

### ViridianCityOldManSleepyPrivatePropertyText

`_ViridianCityOldManSleepyPrivatePropertyText` · [text/ViridianCity.asm:60](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianCity.asm#L60) · `ViridianCityOldManSleepyText.PrivatePropertyText`

~~~text
You can't go
through here!

This is private
property!
~~~

### ViridianCityFisherYouCanHaveThisText

`ViridianCityFisherYouCanHaveThisText` · [text/ViridianCity.asm:68](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianCity.asm#L68) · `ViridianCityFisherText.YouCanHaveThisText`

~~~text
Yawn!
I must have dozed
off in the sun.

I had this dream
about a DROWZEE
eating my dream.
What's this?
Where did this TM
come from?

This is spooky!
Here, you can
have this TM.
~~~

### ViridianCityFisherReceivedTM42Text

`_ViridianCityFisherReceivedTM42Text` · [text/ViridianCity.asm:85](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianCity.asm#L85) · `ViridianCityFisherText.ReceivedTM42Text`

~~~text
<PLAYER> received
TM42!
~~~

### ViridianCityFisherTM42ExplanationText

`_ViridianCityFisherTM42ExplanationText` · [text/ViridianCity.asm:90](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianCity.asm#L90) · `ViridianCityFisherText.TM42ExplanationText`

~~~text
TM42 contains
DREAM EATER...
...Snore...
~~~

### ViridianCityFisherTM42NoRoomText

`_ViridianCityFisherTM42NoRoomText` · [text/ViridianCity.asm:96](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianCity.asm#L96) · `ViridianCityFisherText.TM42NoRoomText`

~~~text
You have too much
stuff already.
~~~

### ViridianCityOldManHadMyCoffeeNowText

`_ViridianCityOldManHadMyCoffeeNowText` · [text/ViridianCity.asm:101](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianCity.asm#L101) · `ViridianCityOldManText.HadMyCoffeeNowText`

~~~text
Ahh, I've had my
coffee now and I
feel great!

Sure you can go
through!

Are you in a
hurry?
~~~

### ViridianCityOldManKnowHowToCatchPokemonText

`_ViridianCityOldManKnowHowToCatchPokemonText` · [text/ViridianCity.asm:113](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianCity.asm#L113) · `ViridianCityOldManText.KnowHowToCatchPokemonText`

~~~text
I see you're using
a POKéDEX.

When you catch a
POKéMON, POKéDEX
is automatically
updated.

What? Don't you
know how to catch
POKéMON?

I'll show you
how to then.
~~~

### ViridianCityOldManTimeIsMoneyText

`_ViridianCityOldManTimeIsMoneyText` · [text/ViridianCity.asm:130](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianCity.asm#L130) · `ViridianCityOldManText.TimeIsMoneyText`

~~~text
Time is money...
Go along then.
~~~

### ViridianCityOldManYouNeedToWeakenTheTargetText

`_ViridianCityOldManYouNeedToWeakenTheTargetText` · [text/ViridianCity.asm:135](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianCity.asm#L135) · `ViridianCityOldManYouNeedToWeakenTheTargetText`

~~~text
First, you need
to weaken the
target POKéMON.
~~~

### ViridianCitySignText

`_ViridianCitySignText` · [text/ViridianCity.asm:141](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianCity.asm#L141) · `ViridianCitySignText`

~~~text
VIRIDIAN CITY
The Eternally
Green Paradise
~~~

### ViridianCityTrainerTips1Text

`_ViridianCityTrainerTips1Text` · [text/ViridianCity.asm:147](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianCity.asm#L147) · `ViridianCityTrainerTips1Text`

~~~text
TRAINER TIPS

Catch POKéMON
and expand your
collection!

The more you have,
the easier it is
to fight!
~~~

### ViridianCityTrainerTips2Text

`_ViridianCityTrainerTips2Text` · [text/ViridianCity.asm:159](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianCity.asm#L159) · `ViridianCityTrainerTips2Text`

~~~text
TRAINER TIPS

The battle moves
of POKéMON are
limited by their
POWER POINTs, PP.

To replenish PP,
rest your tired
POKéMON at a
POKéMON CENTER!
~~~

### ViridianCityGymSignText

`_ViridianCityGymSignText` · [text/ViridianCity.asm:173](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianCity.asm#L173) · `ViridianCityGymSignText`

~~~text
VIRIDIAN CITY
POKéMON GYM
~~~

### ViridianCityGymLockedText

`_ViridianCityGymLockedText` · [text/ViridianCity.asm:178](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianCity.asm#L178) · `ViridianCityGymLockedText`

~~~text
The GYM's doors
are locked...
~~~

## Exits and connections

Sources · `data/maps/objects/ViridianCity.asm` and `data/maps/headers/ViridianCity.asm`

North → [Route2](Route2.md) · South → [Route1](Route1.md) · West → [Route22](Route22.md)

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 23, 25 | [ViridianPokecenter](ViridianPokecenter.md) | 1 |
| 2 | 29, 19 | [ViridianMart](ViridianMart.md) | 1 |
| 3 | 21, 15 | [ViridianSchoolHouse](ViridianSchoolHouse.md) | 1 |
| 4 | 21, 9 | [ViridianNicknameHouse](ViridianNicknameHouse.md) | 1 |
| 5 | 32, 7 | [ViridianGym](ViridianGym.md) | 1 |

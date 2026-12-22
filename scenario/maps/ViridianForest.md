# ViridianForest

[Route 2, Viridian Forest and Pewter City](../pewter.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 24, 40 | Scenery | — | `TEXT_VIRIDIANFOREST_TRAINER_TIPS1` | [`ViridianForestTrainerTips1Text`](ViridianForest.md#viridianforesttrainertips1text) |
| 16, 32 | Scenery | — | `TEXT_VIRIDIANFOREST_USE_ANTIDOTE_SIGN` | [`ViridianForestUseAntidoteSignText`](ViridianForest.md#viridianforestuseantidotesigntext) |
| 26, 17 | Scenery | — | `TEXT_VIRIDIANFOREST_TRAINER_TIPS2` | [`ViridianForestTrainerTips2Text`](ViridianForest.md#viridianforesttrainertips2text) |
| 4, 24 | Scenery | — | `TEXT_VIRIDIANFOREST_TRAINER_TIPS3` | [`ViridianForestTrainerTips3Text`](ViridianForest.md#viridianforesttrainertips3text) |
| 18, 45 | Scenery | — | `TEXT_VIRIDIANFOREST_TRAINER_TIPS4` | [`ViridianForestTrainerTips4Text`](ViridianForest.md#viridianforesttrainertips4text) |
| 2, 1 | Scenery | — | `TEXT_VIRIDIANFOREST_LEAVING_SIGN` | [`ViridianForestLeavingSignText`](ViridianForest.md#viridianforestleavingsigntext) |
| 16, 43 | `VIRIDIANFOREST_YOUNGSTER1` | Stationary, any direction | `TEXT_VIRIDIANFOREST_YOUNGSTER1` | [`ViridianForestYoungster1Text`](ViridianForest.md#viridianforestyoungster1text) |
| 30, 33 | `VIRIDIANFOREST_YOUNGSTER2` | Stationary, facing west | `TEXT_VIRIDIANFOREST_YOUNGSTER2` | `ViridianForestYoungster2Text` |
| 30, 19 | `VIRIDIANFOREST_YOUNGSTER3` | Stationary, facing west | `TEXT_VIRIDIANFOREST_YOUNGSTER3` | `ViridianForestYoungster3Text` |
| 2, 18 | `VIRIDIANFOREST_YOUNGSTER4` | Stationary, facing west | `TEXT_VIRIDIANFOREST_YOUNGSTER4` | `ViridianForestYoungster4Text` |
| 25, 11 | `VIRIDIANFOREST_ANTIDOTE` · initially visible (`TOGGLE_VIRIDIAN_FOREST_ITEM_1`) · item `ANTIDOTE` | Stationary, any direction | `TEXT_VIRIDIANFOREST_ANTIDOTE` | `PickUpItemText` |
| 12, 29 | `VIRIDIANFOREST_POTION` · initially visible (`TOGGLE_VIRIDIAN_FOREST_ITEM_2`) · item `POTION` | Stationary, any direction | `TEXT_VIRIDIANFOREST_POTION` | `PickUpItemText` |
| 1, 31 | `VIRIDIANFOREST_POKE_BALL` · initially visible (`TOGGLE_VIRIDIAN_FOREST_ITEM_3`) · item `POKE_BALL` | Stationary, any direction | `TEXT_VIRIDIANFOREST_POKE_BALL` | `PickUpItemText` |
| 27, 40 | `VIRIDIANFOREST_YOUNGSTER5` | Stationary, any direction | `TEXT_VIRIDIANFOREST_YOUNGSTER5` | [`ViridianForestYoungster5Text`](ViridianForest.md#viridianforestyoungster5text) |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `VIRIDIANFOREST_YOUNGSTER2` | `OPP_BUG_CATCHER` 1 | Weedle 6, Caterpie 6 |
| `VIRIDIANFOREST_YOUNGSTER3` | `OPP_BUG_CATCHER` 2 | Weedle 7, Kakuna 7, Weedle 7 |
| `VIRIDIANFOREST_YOUNGSTER4` | `OPP_BUG_CATCHER` 3 | Weedle 9 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `VIRIDIANFOREST_YOUNGSTER2` | 4 | `EVENT_BEAT_VIRIDIAN_FOREST_TRAINER_0` | [`ViridianForestYoungster2BattleText`](ViridianForest.md#viridianforestyoungster2battletext) | [`ViridianForestYoungster2EndBattleText`](ViridianForest.md#viridianforestyoungster2endbattletext) | [`ViridianForestYoungster2AfterBattleText`](ViridianForest.md#viridianforestyoungster2afterbattletext) |
| `VIRIDIANFOREST_YOUNGSTER3` | 4 | `EVENT_BEAT_VIRIDIAN_FOREST_TRAINER_1` | [`ViridianForestYoungster3BattleText`](ViridianForest.md#viridianforestyoungster3battletext) | [`ViridianForestYoungster3EndBattleText`](ViridianForest.md#viridianforestyoungster3endbattletext) | [`ViridianForestYoungster3AfterBattleText`](ViridianForest.md#viridianforestyoungster3afterbattletext) |
| `VIRIDIANFOREST_YOUNGSTER4` | 1 | `EVENT_BEAT_VIRIDIAN_FOREST_TRAINER_2` | [`ViridianForestYoungster4BattleText`](ViridianForest.md#viridianforestyoungster4battletext) | [`ViridianForestYoungster4EndBattleText`](ViridianForest.md#viridianforestyoungster4endbattletext) | [`ViridianForestYoungster4AfterBattleText`](ViridianForest.md#viridianforestyoungster4afterbattletext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 1, 18 | `HiddenItems` | `POTION` |
| 16, 42 | `HiddenItems` | `ANTIDOTE` |

## Conditions and sequence

### `scripts/ViridianForest.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `ViridianForestTrainerHeader0` | 36 | `EVENT_BEAT_VIRIDIAN_FOREST_TRAINER_0` · range 4 · opening, defeat, after battle → [`_ViridianForestYoungster2BattleText`](ViridianForest.md#viridianforestyoungster2battletext) / [`_ViridianForestYoungster2EndBattleText`](ViridianForest.md#viridianforestyoungster2endbattletext) / [`_ViridianForestYoungster2AfterBattleText`](ViridianForest.md#viridianforestyoungster2afterbattletext) |
| `ViridianForestTrainerHeader1` | 38 | `EVENT_BEAT_VIRIDIAN_FOREST_TRAINER_1` · range 4 · opening, defeat, after battle → [`_ViridianForestYoungster3BattleText`](ViridianForest.md#viridianforestyoungster3battletext) / [`_ViridianForestYoungster3EndBattleText`](ViridianForest.md#viridianforestyoungster3endbattletext) / [`_ViridianForestYoungster3AfterBattleText`](ViridianForest.md#viridianforestyoungster3afterbattletext) |
| `ViridianForestTrainerHeader2` | 40–41 | `EVENT_BEAT_VIRIDIAN_FOREST_TRAINER_2` · range 1 · opening, defeat, after battle → [`_ViridianForestYoungster4BattleText`](ViridianForest.md#viridianforestyoungster4battletext) / [`_ViridianForestYoungster4EndBattleText`](ViridianForest.md#viridianforestyoungster4endbattletext) / [`_ViridianForestYoungster4AfterBattleText`](ViridianForest.md#viridianforestyoungster4afterbattletext) |

## English dialogue

### ViridianForestYoungster1Text

`_ViridianForestYoungster1Text` · [text/ViridianForest.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianForest.asm#L1) · `ViridianForestYoungster1Text`

~~~text
I came here with
some friends!

They're out for
POKéMON fights!
~~~

### ViridianForestYoungster2BattleText

`_ViridianForestYoungster2BattleText` · [text/ViridianForest.asm:9](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianForest.asm#L9) · `ViridianForestYoungster2BattleText`

~~~text
Hey! You have
POKéMON! Come on!
Let's battle'em!
~~~

### ViridianForestYoungster2EndBattleText

`_ViridianForestYoungster2EndBattleText` · [text/ViridianForest.asm:15](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianForest.asm#L15) · `ViridianForestYoungster2EndBattleText`

~~~text
No!
CATERPIE can't
cut it!
~~~

### ViridianForestYoungster2AfterBattleText

`_ViridianForestYoungster2AfterBattleText` · [text/ViridianForest.asm:21](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianForest.asm#L21) · `ViridianForestYoungster2AfterBattleText`

~~~text
Ssh! You'll scare
the bugs away!
~~~

### ViridianForestYoungster3BattleText

`_ViridianForestYoungster3BattleText` · [text/ViridianForest.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianForest.asm#L26) · `ViridianForestYoungster3BattleText`

~~~text
Yo! You can't jam
out if you're a
POKéMON trainer!
~~~

### ViridianForestYoungster3EndBattleText

`_ViridianForestYoungster3EndBattleText` · [text/ViridianForest.asm:32](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianForest.asm#L32) · `ViridianForestYoungster3EndBattleText`

~~~text
Huh?
I ran out of
POKéMON!
~~~

### ViridianForestYoungster3AfterBattleText

`_ViridianForestYoungster3AfterBattleText` · [text/ViridianForest.asm:38](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianForest.asm#L38) · `ViridianForestYoungster3AfterBattleText`

~~~text
Darn! I'm going
to catch some
stronger ones!
~~~

### ViridianForestYoungster4BattleText

`_ViridianForestYoungster4BattleText` · [text/ViridianForest.asm:44](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianForest.asm#L44) · `ViridianForestYoungster4BattleText`

~~~text
Hey, wait up!
What's the hurry?
~~~

### ViridianForestYoungster4EndBattleText

`_ViridianForestYoungster4EndBattleText` · [text/ViridianForest.asm:49](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianForest.asm#L49) · `ViridianForestYoungster4EndBattleText`

~~~text
I
give! You're good
at this!
~~~

### ViridianForestYoungster4AfterBattleText

`_ViridianForestYoungster4AfterBattleText` · [text/ViridianForest.asm:55](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianForest.asm#L55) · `ViridianForestYoungster4AfterBattleText`

~~~text
Sometimes, you
can find stuff on
the ground!

I'm looking for
the stuff I
dropped!
~~~

### ViridianForestYoungster5Text

`_ViridianForestYoungster5Text` · [text/ViridianForest.asm:65](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianForest.asm#L65) · `ViridianForestYoungster5Text`

~~~text
I ran out of POKé
BALLs to catch
POKéMON with!

You should carry
extras!
~~~

### ViridianForestTrainerTips1Text

`_ViridianForestTrainerTips1Text` · [text/ViridianForest.asm:74](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianForest.asm#L74) · `ViridianForestTrainerTips1Text`

~~~text
TRAINER TIPS

If you want to
avoid battles,
stay away from
grassy areas!
~~~

### ViridianForestUseAntidoteSignText

`_ViridianForestUseAntidoteSignText` · [text/ViridianForest.asm:83](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianForest.asm#L83) · `ViridianForestUseAntidoteSignText`

~~~text
For poison, use
ANTIDOTE! Get it
at POKéMON MARTs!
~~~

### ViridianForestTrainerTips2Text

`_ViridianForestTrainerTips2Text` · [text/ViridianForest.asm:89](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianForest.asm#L89) · `ViridianForestTrainerTips2Text`

~~~text
TRAINER TIPS

Contact PROF.OAK
via PC to get
your POKéDEX
evaluated!
~~~

### ViridianForestTrainerTips3Text

`_ViridianForestTrainerTips3Text` · [text/ViridianForest.asm:98](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianForest.asm#L98) · `ViridianForestTrainerTips3Text`

~~~text
TRAINER TIPS

No stealing of
POKéMON from
other trainers!
Catch only wild
POKéMON!
~~~

### ViridianForestTrainerTips4Text

`_ViridianForestTrainerTips4Text` · [text/ViridianForest.asm:108](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianForest.asm#L108) · `ViridianForestTrainerTips4Text`

~~~text
TRAINER TIPS

Weaken POKéMON
before attempting
capture!

When healthy,
they may escape!
~~~

### ViridianForestLeavingSignText

`_ViridianForestLeavingSignText` · [text/ViridianForest.asm:119](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianForest.asm#L119) · `ViridianForestLeavingSignText`

~~~text
LEAVING
VIRIDIAN FOREST
PEWTER CITY AHEAD
~~~

## Exits and connections

Sources · `data/maps/objects/ViridianForest.asm` and `data/maps/headers/ViridianForest.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 1, 0 | [ViridianForestNorthGate](ViridianForestNorthGate.md) | 3 |
| 2 | 2, 0 | [ViridianForestNorthGate](ViridianForestNorthGate.md) | 4 |
| 3 | 15, 47 | [ViridianForestSouthGate](ViridianForestSouthGate.md) | 2 |
| 4 | 16, 47 | [ViridianForestSouthGate](ViridianForestSouthGate.md) | 2 |
| 5 | 17, 47 | [ViridianForestSouthGate](ViridianForestSouthGate.md) | 2 |
| 6 | 18, 47 | [ViridianForestSouthGate](ViridianForestSouthGate.md) | 2 |

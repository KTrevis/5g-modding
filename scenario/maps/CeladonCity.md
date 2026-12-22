# CeladonCity

[Celadon City](../celadon.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 27, 15 | Scenery | — | `TEXT_CELADONCITY_TRAINER_TIPS1` | [`CeladonCityTrainerTips1Text`](CeladonCity.md#celadoncitytrainertips1text) |
| 19, 15 | Scenery | — | `TEXT_CELADONCITY_SIGN` | [`CeladonCitySignText`](CeladonCity.md#celadoncitysigntext) |
| 42, 9 | Scenery | — | `TEXT_CELADONCITY_POKECENTER_SIGN` | `PokeCenterSignText` |
| 13, 29 | Scenery | — | `TEXT_CELADONCITY_GYM_SIGN` | [`CeladonCityGymSignText`](CeladonCity.md#celadoncitygymsigntext) |
| 21, 9 | Scenery | — | `TEXT_CELADONCITY_MANSION_SIGN` | [`CeladonCityMansionSignText`](CeladonCity.md#celadoncitymansionsigntext) |
| 12, 13 | Scenery | — | `TEXT_CELADONCITY_DEPTSTORE_SIGN` | [`CeladonCityDeptStoreSignText`](CeladonCity.md#celadoncitydeptstoresigntext) |
| 39, 21 | Scenery | — | `TEXT_CELADONCITY_TRAINER_TIPS2` | [`CeladonCityTrainerTips2Text`](CeladonCity.md#celadoncitytrainertips2text) |
| 33, 21 | Scenery | — | `TEXT_CELADONCITY_PRIZEEXCHANGE_SIGN` | [`CeladonCityPrizeExchangeSignText`](CeladonCity.md#celadoncityprizeexchangesigntext) |
| 27, 21 | Scenery | — | `TEXT_CELADONCITY_GAMECORNER_SIGN` | [`CeladonCityGameCornerSignText`](CeladonCity.md#celadoncitygamecornersigntext) |
| 8, 17 | `CELADONCITY_LITTLE_GIRL` | Walk, all directions | `TEXT_CELADONCITY_LITTLE_GIRL` | [`CeladonCityLittleGirlText`](CeladonCity.md#celadoncitylittlegirltext) |
| 11, 28 | `CELADONCITY_GRAMPS1` | Stationary, facing north | `TEXT_CELADONCITY_GRAMPS1` | [`CeladonCityGramps1Text`](CeladonCity.md#celadoncitygramps1text) |
| 14, 19 | `CELADONCITY_GIRL` | Walks north–south | `TEXT_CELADONCITY_GIRL` | [`CeladonCityGirlText`](CeladonCity.md#celadoncitygirltext) |
| 25, 22 | `CELADONCITY_GRAMPS2` | Stationary, facing south | `TEXT_CELADONCITY_GRAMPS2` | [`CeladonCityGramps2Text`](CeladonCity.md#celadoncitygramps2text) |
| 22, 16 | `CELADONCITY_GRAMPS3` | Stationary, facing south | `TEXT_CELADONCITY_GRAMPS3` | [`CeladonCityGramps3Text`](CeladonCity.md#celadoncitygramps3text) |
| 32, 12 | `CELADONCITY_FISHER` | Stationary, facing west | `TEXT_CELADONCITY_FISHER` | [`CeladonCityFisherText`](CeladonCity.md#celadoncityfishertext) |
| 30, 12 | `CELADONCITY_POLIWRATH` | Stationary, facing east | `TEXT_CELADONCITY_POLIWRATH` | [`CeladonCityPoliwrathText`](CeladonCity.md#celadoncitypoliwrathtext) |
| 32, 29 | `CELADONCITY_ROCKET1` | Walks east–west | `TEXT_CELADONCITY_ROCKET1` | [`CeladonCityRocket1Text`](CeladonCity.md#celadoncityrocket1text) |
| 42, 14 | `CELADONCITY_ROCKET2` | Walks east–west | `TEXT_CELADONCITY_ROCKET2` | [`CeladonCityRocket2Text`](CeladonCity.md#celadoncityrocket2text) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 48, 15 | `HiddenItems` | `PP_UP` |

## Conditions and sequence

### `scripts/CeladonCity.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `CeladonCity_Script` | 2–5 | Clear `EVENT_1B8`, `EVENT_1BF` · Clear `EVENT_67F` |
| [`CeladonCityGramps3Text`](CeladonCity.md#celadoncitygramps3text) | 45–55 | Check `EVENT_GOT_TM41` → initially set: `.gotTM41` · Text [`_CeladonCityGramps3Text`](CeladonCity.md#celadoncitygramps3text) · Offer `TM_SOFTBOILED` × 1 → success: `.Success` · Text [`_CeladonCityGramps3TM41NoRoomText`](CeladonCity.md#celadoncitygramps3tm41noroomtext) |
| `CeladonCityGramps3Text.Success` | 57–60 | Text [`_CeladonCityGramps3ReceivedTM41Text`](CeladonCity.md#celadoncitygramps3receivedtm41text) · Set `EVENT_GOT_TM41` |
| `CeladonCityGramps3Text.gotTM41` | 62–63 | Text [`_CeladonCityGramps3TM41ExplanationText`](CeladonCity.md#celadoncitygramps3tm41explanationtext) |

## English dialogue

### CeladonCityLittleGirlText

`_CeladonCityLittleGirlText` · [text/CeladonCity.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonCity.asm#L1) · `CeladonCityLittleGirlText`

~~~text
I got my KOFFING
in CINNABAR!

It's nice, but it
breathes poison
when it's angry!
~~~

### CeladonCityGramps1Text

`_CeladonCityGramps1Text` · [text/CeladonCity.asm:10](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonCity.asm#L10) · `CeladonCityGramps1Text`

~~~text
Heheh! This GYM
is great! It's
full of women!
~~~

### CeladonCityGirlText

`_CeladonCityGirlText` · [text/CeladonCity.asm:16](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonCity.asm#L16) · `CeladonCityGirlText`

~~~text
The GAME CORNER
is bad for our
city's image!
~~~

### CeladonCityGramps2Text

`_CeladonCityGramps2Text` · [text/CeladonCity.asm:22](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonCity.asm#L22) · `CeladonCityGramps2Text`

~~~text
Moan! I blew it
all at the slots!

I knew I should
have cashed in my
coins for prizes!
~~~

### CeladonCityGramps3Text

`_CeladonCityGramps3Text` · [text/CeladonCity.asm:31](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonCity.asm#L31) · `CeladonCityGramps3Text.Text`

~~~text
Hello, there!

I've seen you,
but I never had a
chance to talk!

Here's a gift for
dropping by!
~~~

### CeladonCityGramps3ReceivedTM41Text

`_CeladonCityGramps3ReceivedTM41Text` · [text/CeladonCity.asm:42](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonCity.asm#L42) · `CeladonCityGramps3Text.ReceivedTM41Text`

~~~text
<PLAYER> received
<wStringBuffer>!
~~~

### CeladonCityGramps3TM41ExplanationText

`_CeladonCityGramps3TM41ExplanationText` · [text/CeladonCity.asm:49](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonCity.asm#L49) · `CeladonCityGramps3Text.TM41ExplanationText`

~~~text
TM41 teaches
SOFTBOILED!

Only one POKéMON
can use it!

That POKéMON is
CHANSEY!
~~~

### CeladonCityGramps3TM41NoRoomText

`_CeladonCityGramps3TM41NoRoomText` · [text/CeladonCity.asm:60](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonCity.asm#L60) · `CeladonCityGramps3Text.TM41NoRoomText`

~~~text
Oh, your pack is
full of items!
~~~

### CeladonCityFisherText

`_CeladonCityFisherText` · [text/CeladonCity.asm:65](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonCity.asm#L65) · `CeladonCityFisherText`

~~~text
This is my trusted
pal, POLIWRATH!

It evolved from
POLIWHIRL when I
used WATER STONE!
~~~

### CeladonCityPoliwrathText

`_CeladonCityPoliwrathText` · [text/CeladonCity.asm:74](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonCity.asm#L74) · `CeladonCityPoliwrathText`

~~~text
POLIWRATH: Ribi
ribit!
~~~

### CeladonCityRocket1Text

`_CeladonCityRocket1Text` · [text/CeladonCity.asm:79](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonCity.asm#L79) · `CeladonCityRocket1Text`

~~~text
What are you
staring at?
~~~

### CeladonCityRocket2Text

`_CeladonCityRocket2Text` · [text/CeladonCity.asm:84](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonCity.asm#L84) · `CeladonCityRocket2Text`

~~~text
Keep out of TEAM
ROCKET's way!
~~~

### CeladonCityTrainerTips1Text

`_CeladonCityTrainerTips1Text` · [text/CeladonCity.asm:89](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonCity.asm#L89) · `CeladonCityTrainerTips1Text`

~~~text
TRAINER TIPS

X ACCURACY boosts
the accuracy of
techniques!

DIRE HIT jacks up
the likelihood of
critical hits!

Get your items at
CELADON DEPT.
STORE!
~~~

### CeladonCitySignText

`_CeladonCitySignText` · [text/CeladonCity.asm:105](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonCity.asm#L105) · `CeladonCitySignText`

~~~text
CELADON CITY
The City of
Rainbow Dreams
~~~

### CeladonCityGymSignText

`_CeladonCityGymSignText` · [text/CeladonCity.asm:111](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonCity.asm#L111) · `CeladonCityGymSignText`

~~~text
CELADON CITY
POKéMON GYM
LEADER: ERIKA

The Nature Loving
Princess!
~~~

### CeladonCityMansionSignText

`_CeladonCityMansionSignText` · [text/CeladonCity.asm:120](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonCity.asm#L120) · `CeladonCityMansionSignText`

~~~text
CELADON MANSION
~~~

### CeladonCityDeptStoreSignText

`_CeladonCityDeptStoreSignText` · [text/CeladonCity.asm:124](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonCity.asm#L124) · `CeladonCityDeptStoreSignText`

~~~text
Find what you
need at CELADON
DEPT. STORE!
~~~

### CeladonCityTrainerTips2Text

`_CeladonCityTrainerTips2Text` · [text/CeladonCity.asm:130](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonCity.asm#L130) · `CeladonCityTrainerTips2Text`

~~~text
TRAINER TIPS

GUARD SPEC.
protects POKéMON
against SPECIAL
attacks such as
fire and water!

Get your items at
CELADON DEPT.
STORE!
~~~

### CeladonCityPrizeExchangeSignText

`_CeladonCityPrizeExchangeSignText` · [text/CeladonCity.asm:144](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonCity.asm#L144) · `CeladonCityPrizeExchangeSignText`

~~~text
Coins exchanged
for prizes!
PRIZE EXCHANGE
~~~

### CeladonCityGameCornerSignText

`_CeladonCityGameCornerSignText` · [text/CeladonCity.asm:150](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonCity.asm#L150) · `CeladonCityGameCornerSignText`

~~~text
ROCKET GAME CORNER
The playground
for grown-ups!
~~~

## Exits and connections

Sources · `data/maps/objects/CeladonCity.asm` and `data/maps/headers/CeladonCity.asm`

West → [Route16](Route16.md) · East → [Route7](Route7.md)

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 8, 13 | [CeladonMart1F](CeladonMart1F.md) | 1 |
| 2 | 10, 13 | [CeladonMart1F](CeladonMart1F.md) | 3 |
| 3 | 24, 9 | [CeladonMansion1F](CeladonMansion1F.md) | 1 |
| 4 | 24, 3 | [CeladonMansion1F](CeladonMansion1F.md) | 3 |
| 5 | 25, 3 | [CeladonMansion1F](CeladonMansion1F.md) | 3 |
| 6 | 41, 9 | [CeladonPokecenter](CeladonPokecenter.md) | 1 |
| 7 | 12, 27 | [CeladonGym](CeladonGym.md) | 1 |
| 8 | 28, 19 | [GameCorner](GameCorner.md) | 1 |
| 9 | 39, 19 | [CeladonMart5F](CeladonMart5F.md) | 1 |
| 10 | 33, 19 | [GameCornerPrizeRoom](GameCornerPrizeRoom.md) | 1 |
| 11 | 31, 27 | [CeladonDiner](CeladonDiner.md) | 1 |
| 12 | 35, 27 | [CeladonChiefHouse](CeladonChiefHouse.md) | 1 |
| 13 | 43, 27 | [CeladonHotel](CeladonHotel.md) | 1 |

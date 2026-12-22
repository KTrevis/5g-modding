# PewterCity

[Route 2, Viridian Forest and Pewter City](../pewter.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [YES / NO](choices.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 19, 29 | Scenery | — | `TEXT_PEWTERCITY_TRAINER_TIPS` | [`PewterCityTrainerTipsText`](PewterCity.md#pewtercitytrainertipstext) |
| 33, 19 | Scenery | — | `TEXT_PEWTERCITY_POLICE_NOTICE_SIGN` | [`PewterCityPoliceNoticeSignText`](PewterCity.md#pewtercitypolicenoticesigntext) |
| 24, 17 | Scenery | — | `TEXT_PEWTERCITY_MART_SIGN` | `MartSignText` |
| 14, 25 | Scenery | — | `TEXT_PEWTERCITY_POKECENTER_SIGN` | `PokeCenterSignText` |
| 15, 9 | Scenery | — | `TEXT_PEWTERCITY_MUSEUM_SIGN` | [`PewterCityMuseumSignText`](PewterCity.md#pewtercitymuseumsigntext) |
| 11, 17 | Scenery | — | `TEXT_PEWTERCITY_GYM_SIGN` | [`PewterCityGymSignText`](PewterCity.md#pewtercitygymsigntext) |
| 25, 23 | Scenery | — | `TEXT_PEWTERCITY_SIGN` | [`PewterCitySignText`](PewterCity.md#pewtercitysigntext) |
| 8, 15 | `PEWTERCITY_COOLTRAINER_F` | Stationary, any direction | `TEXT_PEWTERCITY_COOLTRAINER_F` | [`PewterCityCooltrainerFText`](PewterCity.md#pewtercitycooltrainerftext) |
| 17, 25 | `PEWTERCITY_COOLTRAINER_M` | Stationary, any direction | `TEXT_PEWTERCITY_COOLTRAINER_M` | [`PewterCityCooltrainerMText`](PewterCity.md#pewtercitycooltrainermtext) |
| 27, 17 | `PEWTERCITY_SUPER_NERD1` · initially visible (`TOGGLE_MUSEUM_GUY`) | Stationary, any direction | `TEXT_PEWTERCITY_SUPER_NERD1` | [`PewterCitySuperNerd1Text`](PewterCity.md#pewtercitysupernerd1didyoucheckoutmuseumtext) |
| 26, 25 | `PEWTERCITY_SUPER_NERD2` | Walks east–west | `TEXT_PEWTERCITY_SUPER_NERD2` | [`PewterCitySuperNerd2Text`](PewterCity.md#pewtercitysupernerd2doyouknowwhatimdoingtext) |
| 35, 16 | `PEWTERCITY_YOUNGSTER` · initially visible (`TOGGLE_GYM_GUY`) | Stationary, facing south | `TEXT_PEWTERCITY_YOUNGSTER` | [`PewterCityYoungsterText`](PewterCity.md#pewtercityyoungsteryoureatrainerfollowmetext) |

## Conditions and sequence

### `scripts/PewterCity.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `PewterCityDefaultScript` | 18–22 | Clear `EVENT_BOUGHT_MUSEUM_TICKET` · To `PewterCityCheckPlayerLeavingEastScript` |
| `PewterCityCheckPlayerLeavingEastScript` | 25–38 | Check `EVENT_BEAT_BROCK` → active at the start: return · See `PewterCityPlayerLeavingEastCoords` · Test Position → off zone: back · Text [`PewterCityYoungsterText`](PewterCity.md#pewtercityyoungsteryoureatrainerfollowmetext) |
| `PewterCityPlayerLeavingEastCoords` | 41–45 | Boxes (35, 17), (36, 17),(37, 18), (37, 19) |
| `PewterCitySuperNerd1ShowsPlayerMuseumScript` | 48–82 | Facing `SPRITE_FACING_UP` · Set `BIT_NO_SPRITE_UPDATES` · Text [`_PewterCitySuperNerd1ItsRightHereText`](PewterCity.md#pewtercitysupernerd1itsrightheretext) · Move NPC · Next → `PewterCityHideSuperNerd1Script` |
| `MovementData_PewterMuseumGuyExit` | 85–89 | PNJ ↓×4 |
| `PewterCityHideSuperNerd1Script` | 92–100 | Hide `TOGGLE_MUSEUM_GUY` · Next → `PewterCityResetSuperNerd1Script` |
| `PewterCityResetSuperNerd1Script` | 103–113 | Show `TOGGLE_MUSEUM_GUY` · Next → `PewterCityDefaultScript` |
| `PewterCityYoungsterShowsPlayerGymScript` | 116–150 | Facing `SPRITE_FACING_LEFT` · Set `BIT_NO_SPRITE_UPDATES` · Text [`_PewterCityYoungsterGoTakeOnBrockText`](PewterCity.md#pewtercityyoungstergotakeonbrocktext) · Move NPC · Next → `PewterCityHideYoungsterScript` |
| `MovementData_PewterGymGuyExit` | 153–158 | PNJ →×5 |
| `PewterCityHideYoungsterScript` | 161–169 | Hide `TOGGLE_GYM_GUY` · Next → `PewterCityResetYoungsterScript` |
| `PewterCityResetYoungsterScript` | 172–182 | Show `TOGGLE_GYM_GUY` · Next → `PewterCityDefaultScript` |
| [`PewterCitySuperNerd1Text`](PewterCity.md#pewtercitysupernerd1didyoucheckoutmuseumtext) | 210–219 | Text [`_PewterCitySuperNerd1DidYouCheckOutMuseumText`](PewterCity.md#pewtercitysupernerd1didyoucheckoutmuseumtext) · Choice yes/no · Read `wCurrentMenuItem` · If not zero → `.playerDidNotGoIntoMuseum` · Text [`_PewterCitySuperNerd1WerentThoseFossilsAmazingText`](PewterCity.md#pewtercitysupernerd1werentthosefossilsamazingtext) |
| `PewterCitySuperNerd1Text.playerDidNotGoIntoMuseum` | 221–235 | Text [`_PewterCitySuperNerd1YouHaveToGoText`](PewterCity.md#pewtercitysupernerd1youhavetogotext) · Next → `PewterCitySuperNerd1ShowsPlayerMuseumScript` |
| [`PewterCitySuperNerd2Text`](PewterCity.md#pewtercitysupernerd2doyouknowwhatimdoingtext) | 256–265 | Text [`_PewterCitySuperNerd2DoYouKnowWhatImDoingText`](PewterCity.md#pewtercitysupernerd2doyouknowwhatimdoingtext) · Choice yes/no · Compare `wCurrentMenuItem` to `$0` → different: `.playerDoesNotKnow` · Text [`_PewterCitySuperNerd2ThatsRightText`](PewterCity.md#pewtercitysupernerd2thatsrighttext) |
| `PewterCitySuperNerd2Text.playerDoesNotKnow` | 267–268 | Text [`_PewterCitySuperNerd2ImSprayingRepelText`](PewterCity.md#pewtercitysupernerd2imsprayingrepeltext) |
| [`PewterCityYoungsterText`](PewterCity.md#pewtercityyoungsteryoureatrainerfollowmetext) | 285–300 | Text [`_PewterCityYoungsterYoureATrainerFollowMeText`](PewterCity.md#pewtercityyoungsteryoureatrainerfollowmetext) · Next → `PewterCityYoungsterShowsPlayerGymScript` |

## English dialogue

### PewterCityCooltrainerFText

`_PewterCityCooltrainerFText` · [text/PewterCity.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterCity.asm#L1) · `PewterCityCooltrainerFText`

~~~text
It's rumored that
CLEFAIRYs came
from the moon!

They appeared
after MOON STONE
fell on MT.MOON.
~~~

### PewterCityCooltrainerMText

`_PewterCityCooltrainerMText` · [text/PewterCity.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterCity.asm#L11) · `PewterCityCooltrainerMText`

~~~text
There aren't many
serious POKéMON
trainers here!

They're all like
BUG CATCHERs,
but PEWTER GYM's
BROCK is totally
into it!
~~~

### PewterCitySuperNerd1DidYouCheckOutMuseumText

`_PewterCitySuperNerd1DidYouCheckOutMuseumText` · [text/PewterCity.asm:23](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterCity.asm#L23) · `PewterCitySuperNerd1Text.DidYouCheckOutMuseumText`

~~~text
Did you check out
the MUSEUM?
~~~

### PewterCitySuperNerd1WerentThoseFossilsAmazingText

`_PewterCitySuperNerd1WerentThoseFossilsAmazingText` · [text/PewterCity.asm:28](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterCity.asm#L28) · `PewterCitySuperNerd1Text.WerentThoseFossilsAmazingText`

~~~text
Weren't those
fossils from MT.
MOON amazing?
~~~

### PewterCitySuperNerd1YouHaveToGoText

`_PewterCitySuperNerd1YouHaveToGoText` · [text/PewterCity.asm:34](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterCity.asm#L34) · `PewterCitySuperNerd1Text.YouHaveToGoText`

~~~text
Really?
You absolutely
have to go!
~~~

### PewterCitySuperNerd1ItsRightHereText

`_PewterCitySuperNerd1ItsRightHereText` · [text/PewterCity.asm:40](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterCity.asm#L40) · `PewterCitySuperNerd1ItsRightHereText`

~~~text
It's right here!
You have to pay
to get in, but
it's worth it!
See you around!
~~~

### PewterCitySuperNerd2DoYouKnowWhatImDoingText

`_PewterCitySuperNerd2DoYouKnowWhatImDoingText` · [text/PewterCity.asm:48](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterCity.asm#L48) · `PewterCitySuperNerd2Text.DoYouKnowWhatImDoingText`

~~~text
Psssst!
Do you know what
I'm doing?
~~~

### PewterCitySuperNerd2ThatsRightText

`_PewterCitySuperNerd2ThatsRightText` · [text/PewterCity.asm:54](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterCity.asm#L54) · `PewterCitySuperNerd2Text.ThatsRightText`

~~~text
That's right!
It's hard work!
~~~

### PewterCitySuperNerd2ImSprayingRepelText

`_PewterCitySuperNerd2ImSprayingRepelText` · [text/PewterCity.asm:59](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterCity.asm#L59) · `PewterCitySuperNerd2Text.ImSprayingRepelText`

~~~text
I'm spraying REPEL
to keep POKéMON
out of my garden!
~~~

### PewterCityYoungsterYoureATrainerFollowMeText

`_PewterCityYoungsterYoureATrainerFollowMeText` · [text/PewterCity.asm:65](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterCity.asm#L65) · `PewterCityYoungsterText.YoureATrainerFollowMeText`

~~~text
You're a trainer
right? BROCK's
looking for new
challengers!
Follow me!
~~~

### PewterCityYoungsterGoTakeOnBrockText

`_PewterCityYoungsterGoTakeOnBrockText` · [text/PewterCity.asm:73](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterCity.asm#L73) · `PewterCityYoungsterGoTakeOnBrockText`

~~~text
If you have the
right stuff, go
take on BROCK!
~~~

### PewterCityTrainerTipsText

`_PewterCityTrainerTipsText` · [text/PewterCity.asm:79](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterCity.asm#L79) · `PewterCityTrainerTipsText`

~~~text
TRAINER TIPS

Any POKéMON that
takes part in
battle, however
short, earns EXP!
~~~

### PewterCityPoliceNoticeSignText

`_PewterCityPoliceNoticeSignText` · [text/PewterCity.asm:88](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterCity.asm#L88) · `PewterCityPoliceNoticeSignText`

~~~text
NOTICE!

Thieves have been
stealing POKéMON
fossils at MT.
MOON! Please call
PEWTER POLICE
with any info!
~~~

### PewterCityMuseumSignText

`_PewterCityMuseumSignText` · [text/PewterCity.asm:99](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterCity.asm#L99) · `PewterCityMuseumSignText`

~~~text
PEWTER MUSEUM
OF SCIENCE
~~~

### PewterCityGymSignText

`_PewterCityGymSignText` · [text/PewterCity.asm:104](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterCity.asm#L104) · `PewterCityGymSignText`

~~~text
PEWTER CITY
POKéMON GYM
LEADER: BROCK

The Rock Solid
POKéMON Trainer!
~~~

### PewterCitySignText

`_PewterCitySignText` · [text/PewterCity.asm:113](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterCity.asm#L113) · `PewterCitySignText`

~~~text
PEWTER CITY
A Stone Gray
City
~~~

## Exits and connections

Sources · `data/maps/objects/PewterCity.asm` and `data/maps/headers/PewterCity.asm`

South → [Route2](Route2.md) · East → [Route3](Route3.md)

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 14, 7 | [Museum1F](Museum1F.md) | 1 |
| 2 | 19, 5 | [Museum1F](Museum1F.md) | 3 |
| 3 | 16, 17 | [PewterGym](PewterGym.md) | 1 |
| 4 | 29, 13 | [PewterNidoranHouse](PewterNidoranHouse.md) | 1 |
| 5 | 23, 17 | [PewterMart](PewterMart.md) | 1 |
| 6 | 7, 29 | [PewterSpeechHouse](PewterSpeechHouse.md) | 1 |
| 7 | 13, 25 | [PewterPokecenter](PewterPokecenter.md) | 1 |

# PewterCity

[Route 2, Forêt de Jade et Argenta](../argenta.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [YES / NO](choix.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 19, 29 | Décor | — | `TEXT_PEWTERCITY_TRAINER_TIPS` | [`PewterCityTrainerTipsText`](PewterCity.md#pewtercitytrainertipstext) |
| 33, 19 | Décor | — | `TEXT_PEWTERCITY_POLICE_NOTICE_SIGN` | [`PewterCityPoliceNoticeSignText`](PewterCity.md#pewtercitypolicenoticesigntext) |
| 24, 17 | Décor | — | `TEXT_PEWTERCITY_MART_SIGN` | `MartSignText` |
| 14, 25 | Décor | — | `TEXT_PEWTERCITY_POKECENTER_SIGN` | `PokeCenterSignText` |
| 15, 9 | Décor | — | `TEXT_PEWTERCITY_MUSEUM_SIGN` | [`PewterCityMuseumSignText`](PewterCity.md#pewtercitymuseumsigntext) |
| 11, 17 | Décor | — | `TEXT_PEWTERCITY_GYM_SIGN` | [`PewterCityGymSignText`](PewterCity.md#pewtercitygymsigntext) |
| 25, 23 | Décor | — | `TEXT_PEWTERCITY_SIGN` | [`PewterCitySignText`](PewterCity.md#pewtercitysigntext) |
| 8, 15 | `PEWTERCITY_COOLTRAINER_F` | Fixe, sans direction imposée | `TEXT_PEWTERCITY_COOLTRAINER_F` | [`PewterCityCooltrainerFText`](PewterCity.md#pewtercitycooltrainerftext) |
| 17, 25 | `PEWTERCITY_COOLTRAINER_M` | Fixe, sans direction imposée | `TEXT_PEWTERCITY_COOLTRAINER_M` | [`PewterCityCooltrainerMText`](PewterCity.md#pewtercitycooltrainermtext) |
| 27, 17 | `PEWTERCITY_SUPER_NERD1` · visible au départ (`TOGGLE_MUSEUM_GUY`) | Fixe, sans direction imposée | `TEXT_PEWTERCITY_SUPER_NERD1` | [`PewterCitySuperNerd1Text`](PewterCity.md#pewtercitysupernerd1didyoucheckoutmuseumtext) |
| 26, 25 | `PEWTERCITY_SUPER_NERD2` | Marche, axe est–ouest | `TEXT_PEWTERCITY_SUPER_NERD2` | [`PewterCitySuperNerd2Text`](PewterCity.md#pewtercitysupernerd2doyouknowwhatimdoingtext) |
| 35, 16 | `PEWTERCITY_YOUNGSTER` · visible au départ (`TOGGLE_GYM_GUY`) | Fixe, sud | `TEXT_PEWTERCITY_YOUNGSTER` | [`PewterCityYoungsterText`](PewterCity.md#pewtercityyoungsteryoureatrainerfollowmetext) |

## Conditions et déroulement

### `scripts/PewterCity.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `PewterCityDefaultScript` | 18–22 | Effacer `EVENT_BOUGHT_MUSEUM_TICKET` · Vers `PewterCityCheckPlayerLeavingEastScript` |
| `PewterCityCheckPlayerLeavingEastScript` | 25–38 | Tester `EVENT_BEAT_BROCK` → actif au départ : retour · Voir `PewterCityPlayerLeavingEastCoords` · Tester la position → hors zone : retour · Texte [`PewterCityYoungsterText`](PewterCity.md#pewtercityyoungsteryoureatrainerfollowmetext) |
| `PewterCityPlayerLeavingEastCoords` | 41–45 | Cases (35, 17), (36, 17), (37, 18), (37, 19) |
| `PewterCitySuperNerd1ShowsPlayerMuseumScript` | 48–82 | Orientation `SPRITE_FACING_UP` · Activer `BIT_NO_SPRITE_UPDATES` · Texte [`_PewterCitySuperNerd1ItsRightHereText`](PewterCity.md#pewtercitysupernerd1itsrightheretext) · Déplacer le PNJ · Suite → `PewterCityHideSuperNerd1Script` |
| `MovementData_PewterMuseumGuyExit` | 85–89 | PNJ ↓×4 |
| `PewterCityHideSuperNerd1Script` | 92–100 | Masquer `TOGGLE_MUSEUM_GUY` · Suite → `PewterCityResetSuperNerd1Script` |
| `PewterCityResetSuperNerd1Script` | 103–113 | Montrer `TOGGLE_MUSEUM_GUY` · Suite → `PewterCityDefaultScript` |
| `PewterCityYoungsterShowsPlayerGymScript` | 116–150 | Orientation `SPRITE_FACING_LEFT` · Activer `BIT_NO_SPRITE_UPDATES` · Texte [`_PewterCityYoungsterGoTakeOnBrockText`](PewterCity.md#pewtercityyoungstergotakeonbrocktext) · Déplacer le PNJ · Suite → `PewterCityHideYoungsterScript` |
| `MovementData_PewterGymGuyExit` | 153–158 | PNJ →×5 |
| `PewterCityHideYoungsterScript` | 161–169 | Masquer `TOGGLE_GYM_GUY` · Suite → `PewterCityResetYoungsterScript` |
| `PewterCityResetYoungsterScript` | 172–182 | Montrer `TOGGLE_GYM_GUY` · Suite → `PewterCityDefaultScript` |
| [`PewterCitySuperNerd1Text`](PewterCity.md#pewtercitysupernerd1didyoucheckoutmuseumtext) | 210–219 | Texte [`_PewterCitySuperNerd1DidYouCheckOutMuseumText`](PewterCity.md#pewtercitysupernerd1didyoucheckoutmuseumtext) · Choix oui/non · Lire `wCurrentMenuItem` · Si non nul → `.playerDidNotGoIntoMuseum` · Texte [`_PewterCitySuperNerd1WerentThoseFossilsAmazingText`](PewterCity.md#pewtercitysupernerd1werentthosefossilsamazingtext) |
| `PewterCitySuperNerd1Text.playerDidNotGoIntoMuseum` | 221–235 | Texte [`_PewterCitySuperNerd1YouHaveToGoText`](PewterCity.md#pewtercitysupernerd1youhavetogotext) · Suite → `PewterCitySuperNerd1ShowsPlayerMuseumScript` |
| [`PewterCitySuperNerd2Text`](PewterCity.md#pewtercitysupernerd2doyouknowwhatimdoingtext) | 256–265 | Texte [`_PewterCitySuperNerd2DoYouKnowWhatImDoingText`](PewterCity.md#pewtercitysupernerd2doyouknowwhatimdoingtext) · Choix oui/non · Comparer `wCurrentMenuItem` à `$0` → différent : `.playerDoesNotKnow` · Texte [`_PewterCitySuperNerd2ThatsRightText`](PewterCity.md#pewtercitysupernerd2thatsrighttext) |
| `PewterCitySuperNerd2Text.playerDoesNotKnow` | 267–268 | Texte [`_PewterCitySuperNerd2ImSprayingRepelText`](PewterCity.md#pewtercitysupernerd2imsprayingrepeltext) |
| [`PewterCityYoungsterText`](PewterCity.md#pewtercityyoungsteryoureatrainerfollowmetext) | 285–300 | Texte [`_PewterCityYoungsterYoureATrainerFollowMeText`](PewterCity.md#pewtercityyoungsteryoureatrainerfollowmetext) · Suite → `PewterCityYoungsterShowsPlayerGymScript` |

## Dialogues anglais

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

## Accès et passages

Sources · `data/maps/objects/PewterCity.asm` et `data/maps/headers/PewterCity.asm`

Sud → [Route2](Route2.md) · Est → [Route3](Route3.md)

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 14, 7 | [Museum1F](Museum1F.md) | 1 |
| 2 | 19, 5 | [Museum1F](Museum1F.md) | 3 |
| 3 | 16, 17 | [PewterGym](PewterGym.md) | 1 |
| 4 | 29, 13 | [PewterNidoranHouse](PewterNidoranHouse.md) | 1 |
| 5 | 23, 17 | [PewterMart](PewterMart.md) | 1 |
| 6 | 7, 29 | [PewterSpeechHouse](PewterSpeechHouse.md) | 1 |
| 7 | 13, 25 | [PewterPokecenter](PewterPokecenter.md) | 1 |

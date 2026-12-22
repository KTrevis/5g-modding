# GameCorner

[Celadon City](../celadon.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [YES / NO](choices.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 9, 4 | Scenery | — | `TEXT_GAMECORNER_POSTER` | [`GameCornerPosterText`](GameCorner.md#gamecornerposterswitchbehindpostertext) |
| 2, 6 | `GAMECORNER_BEAUTY1` | Stationary, facing south | `TEXT_GAMECORNER_BEAUTY1` | [`GameCornerBeauty1Text`](GameCorner.md#gamecornerbeauty1text) |
| 5, 6 | `GAMECORNER_CLERK1` | Stationary, facing south | `TEXT_GAMECORNER_CLERK1` | [`GameCornerClerk1Text`](GameCorner.md#gamecornerclerk1doyouneedsomegamecoinstext) |
| 2, 10 | `GAMECORNER_MIDDLE_AGED_MAN1` | Stationary, facing west | `TEXT_GAMECORNER_MIDDLE_AGED_MAN1` | [`GameCornerMiddleAgedMan1Text`](GameCorner.md#gamecornermiddleagedman1text) |
| 2, 13 | `GAMECORNER_BEAUTY2` | Stationary, facing west | `TEXT_GAMECORNER_BEAUTY2` | [`GameCornerBeauty2Text`](GameCorner.md#gamecornerbeauty2text) |
| 5, 11 | `GAMECORNER_FISHING_GURU` | Stationary, facing east | `TEXT_GAMECORNER_FISHING_GURU` | [`GameCornerFishingGuruText`](GameCorner.md#gamecornerfishingguruwanttoplaytext) |
| 8, 11 | `GAMECORNER_MIDDLE_AGED_WOMAN` | Stationary, facing west | `TEXT_GAMECORNER_MIDDLE_AGED_WOMAN` | [`GameCornerMiddleAgedWomanText`](GameCorner.md#gamecornermiddleagedwomantext) |
| 8, 14 | `GAMECORNER_GYM_GUIDE` | Stationary, facing west | `TEXT_GAMECORNER_GYM_GUIDE` | `GameCornerGymGuideText` |
| 11, 15 | `GAMECORNER_GAMBLER` | Stationary, facing east | `TEXT_GAMECORNER_GAMBLER` | [`GameCornerGamblerText`](GameCorner.md#gamecornergamblertext) |
| 14, 11 | `GAMECORNER_CLERK2` | Stationary, facing west | `TEXT_GAMECORNER_CLERK2` | [`GameCornerClerk2Text`](GameCorner.md#gamecornerclerk2wantsomecoinstext) |
| 17, 13 | `GAMECORNER_GENTLEMAN` | Stationary, facing east | `TEXT_GAMECORNER_GENTLEMAN` | [`GameCornerGentlemanText`](GameCorner.md#gamecornergentlemanthrowingmeofftext) |
| 9, 5 | `GAMECORNER_ROCKET` · initially visible (`TOGGLE_GAME_CORNER_ROCKET`) | Stationary, facing north | `TEXT_GAMECORNER_ROCKET` | [`GameCornerRocketText`](GameCorner.md#gamecornerrocketimguardingthispostertext) |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `GAMECORNER_ROCKET` | `OPP_ROCKET` 7 | Raticate 20, Zubat 20 |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 18, 15 | `StartSlotMachine` | `ANY_FACING` |
| 18, 14 | `StartSlotMachine` | `ANY_FACING` |
| 18, 13 | `StartSlotMachine` | `ANY_FACING` |
| 18, 12 | `StartSlotMachine` | `ANY_FACING` |
| 18, 11 | `StartSlotMachine` | `ANY_FACING` |
| 18, 10 | `StartSlotMachine` | `SLOTS_SOMEONESKEYS` |
| 13, 10 | `StartSlotMachine` | `ANY_FACING` |
| 13, 11 | `StartSlotMachine` | `ANY_FACING` |
| 13, 12 | `StartSlotMachine` | `SLOTS_OUTTOLUNCH` |
| 13, 13 | `StartSlotMachine` | `ANY_FACING` |
| 13, 14 | `StartSlotMachine` | `ANY_FACING` |
| 13, 15 | `StartSlotMachine` | `ANY_FACING` |
| 12, 15 | `StartSlotMachine` | `ANY_FACING` |
| 12, 14 | `StartSlotMachine` | `ANY_FACING` |
| 12, 13 | `StartSlotMachine` | `ANY_FACING` |
| 12, 12 | `StartSlotMachine` | `ANY_FACING` |
| 12, 11 | `StartSlotMachine` | `ANY_FACING` |
| 12, 10 | `StartSlotMachine` | `ANY_FACING` |
| 7, 10 | `StartSlotMachine` | `ANY_FACING` |
| 7, 11 | `StartSlotMachine` | `ANY_FACING` |
| 7, 12 | `StartSlotMachine` | `ANY_FACING` |
| 7, 13 | `StartSlotMachine` | `ANY_FACING` |
| 7, 14 | `StartSlotMachine` | `ANY_FACING` |
| 7, 15 | `StartSlotMachine` | `ANY_FACING` |
| 6, 15 | `StartSlotMachine` | `ANY_FACING` |
| 6, 14 | `StartSlotMachine` | `ANY_FACING` |
| 6, 13 | `StartSlotMachine` | `ANY_FACING` |
| 6, 12 | `StartSlotMachine` | `SLOTS_OUTOFORDER` |
| 6, 11 | `StartSlotMachine` | `ANY_FACING` |
| 6, 10 | `StartSlotMachine` | `ANY_FACING` |
| 1, 10 | `StartSlotMachine` | `ANY_FACING` |
| 1, 11 | `StartSlotMachine` | `ANY_FACING` |
| 1, 12 | `StartSlotMachine` | `ANY_FACING` |
| 1, 13 | `StartSlotMachine` | `ANY_FACING` |
| 1, 14 | `StartSlotMachine` | `ANY_FACING` |
| 1, 15 | `StartSlotMachine` | `ANY_FACING` |
| 0, 8 | `HiddenCoins` | `COIN + 10` |
| 1, 16 | `HiddenCoins` | `COIN + 10` |
| 3, 11 | `HiddenCoins` | `COIN + 20` |
| 3, 14 | `HiddenCoins` | `COIN + 10` |
| 4, 12 | `HiddenCoins` | `COIN + 10` |
| 9, 12 | `HiddenCoins` | `COIN + 20` |
| 9, 15 | `HiddenCoins` | `COIN + 10` |
| 16, 14 | `HiddenCoins` | `COIN + 10` |
| 10, 16 | `HiddenCoins` | `COIN + 10` |
| 11, 7 | `HiddenCoins` | `COIN + 40` |
| 15, 8 | `HiddenCoins` | `COIN + 100` |
| 12, 15 | `HiddenCoins` | `COIN + 10` |

## Conditions and sequence

### `scripts/GameCorner.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `GameCornerSelectLuckySlotMachine` | 10–18 | Compare `hRandomAdd` to `$7` → Not less than 50 % of the ex-works price `.not_max` |
| `GameCornerSetRocketHideoutDoorTile` | 27–36 | Check `EVENT_FOUND_ROCKET_HIDEOUT` → active at the start: return · Edit decor |
| `GameCornerRocketBattleScript` | 55–71 | Compare `wIsInBattle` to `LOST_BATTLE` → equal: `GameCornerReenterMapAfterPlayerLoss` · Text [`_GameCornerRocketAfterBattleText`](GameCorner.md#gamecornerrocketafterbattletext) · Compare `wYCoord` to `6` → different: `.not_direct_movement` · To `.got_rocket_movement` |
| `GameCornerRocketBattleScript.not_direct_movement` | 73–76 | Compare `wXCoord` to `8` → different: `.got_rocket_movement` |
| `GameCornerRocketBattleScript.got_rocket_movement` | 78–83 | Move NPC · Next → `GameCornerRocketExitScript` |
| `GameCornerMovement_Rocket_WalkAroundPlayer` | 86–94 | PNJ ↓ →×2 ↑ →×4 |
| `GameCornerMovement_Rocket_WalkDirect` | 97–102 | PNJ →×5 |
| `GameCornerRocketExitScript` | 105–118 | Hide `TOGGLE_GAME_CORNER_ROCKET` · Next → `GameCornerDefaultScript` |
| [`GameCornerClerk1Text`](GameCorner.md#gamecornerclerk1doyouneedsomegamecoinstext) | 141–167 | Text [`_GameCornerClerk1DoYouNeedSomeGameCoinsText`](GameCorner.md#gamecornerclerk1doyouneedsomegamecoinstext) · Choice yes/no · Read `wCurrentMenuItem` · If not zero → `.declined` · Check the Bag `COIN_CASE` → absent: `.no_coin_case` · Check balance |
| [`GameCornerClerk1Text`](GameCorner.md#gamecornerclerk1doyouneedsomegamecoinstext) | 141–167 | Text [`_GameCornerClerk1CantAffordTheCoinsText`](GameCorner.md#gamecornerclerk1cantaffordthecoinstext) · To `.print_ret` |
| `GameCornerClerk1Text.buy_coins` | 170–192 | Text [`_GameCornerClerk1ThanksHereAre50CoinsText`](GameCorner.md#gamecornerclerk1thankshereare50coinstext) · To `.print_ret` |
| `GameCornerClerk1Text.declined` | 194–195 | Text [`_GameCornerClerk1PleaseComePlaySometimeText`](GameCorner.md#gamecornerclerk1pleasecomeplaysometimetext) · To `.print_ret` |
| `GameCornerClerk1Text.coin_case_full` | 197–198 | Text [`_GameCornerClerk1CoinCaseIsFullText`](GameCorner.md#gamecornerclerk1coincaseisfulltext) · To `.print_ret` |
| `GameCornerClerk1Text.no_coin_case` | 200 | Text [`_GameCornerClerk1DontHaveCoinCaseText`](GameCorner.md#gamecornerclerk1donthavecoincasetext) |
| [`GameCornerFishingGuruText`](GameCorner.md#gamecornerfishingguruwanttoplaytext) | 238–261 | Check `EVENT_GOT_10_COINS` → initially set: `.alreadyGotNpcCoins` · Text [`_GameCornerFishingGuruWantToPlayText`](GameCorner.md#gamecornerfishingguruwanttoplaytext) · Check the Bag `COIN_CASE` → absent: `.dontHaveCoinCase` · Set `EVENT_GOT_10_COINS` · Text [`_GameCornerFishingGuruReceived10CoinsText`](GameCorner.md#gamecornerfishinggurureceived10coinstext) · To `.print_ret` |
| `GameCornerFishingGuruText.alreadyGotNpcCoins` | 263–264 | Text [`_GameCornerFishingGuruWinsComeAndGoText`](GameCorner.md#gamecornerfishingguruwinscomeandgotext) · To `.print_ret` |
| `GameCornerFishingGuruText.coinCaseFull` | 266–267 | Text [`_GameCornerFishingGuruDontNeedMyCoinsText`](GameCorner.md#gamecornerfishinggurudontneedmycoinstext) · To `.print_ret` |
| `GameCornerFishingGuruText.dontHaveCoinCase` | 269 | Text [`_GameCornerOopsForgotCoinCaseText`](GameCorner.md#gamecorneroopsforgotcoincasetext) |
| `GameCornerGymGuideText` | 296–300 | Check `EVENT_BEAT_ERIKA` · Text [`_GameCornerGymGuideChampInMakingText`](GameCorner.md#gamecornergymguidechampinmakingtext) · Text [`_GameCornerGymGuideTheyOfferRarePokemonText`](GameCorner.md#gamecornergymguidetheyofferrarepokemontext) |
| [`GameCornerClerk2Text`](GameCorner.md#gamecornerclerk2wantsomecoinstext) | 318–339 | Check `EVENT_GOT_20_COINS_2` → initially set: `.alreadyGotNpcCoins` · Text [`_GameCornerClerk2WantSomeCoinsText`](GameCorner.md#gamecornerclerk2wantsomecoinstext) · Check the Bag `COIN_CASE` → absent: `.dontHaveCoinCase` · Set `EVENT_GOT_20_COINS_2` · Text [`_GameCornerClerk2Received20CoinsText`](GameCorner.md#gamecornerclerk2received20coinstext) · To `.print_ret` |
| `GameCornerClerk2Text.alreadyGotNpcCoins` | 341–342 | Text [`_GameCornerClerk2INeedMoreCoinsText`](GameCorner.md#gamecornerclerk2ineedmorecoinstext) · To `.print_ret` |
| `GameCornerClerk2Text.coinCaseFull` | 344–345 | Text [`_GameCornerClerk2YouHaveLotsOfCoinsText`](GameCorner.md#gamecornerclerk2youhavelotsofcoinstext) · To `.print_ret` |
| `GameCornerClerk2Text.dontHaveCoinCase` | 347 | Text [`_GameCornerOopsForgotCoinCaseText`](GameCorner.md#gamecorneroopsforgotcoincasetext) |
| [`GameCornerGentlemanText`](GameCorner.md#gamecornergentlemanthrowingmeofftext) | 370–391 | Check `EVENT_GOT_20_COINS` → initially set: `.alreadyGotNpcCoins` · Text [`_GameCornerGentlemanThrowingMeOffText`](GameCorner.md#gamecornergentlemanthrowingmeofftext) · Check the Bag `COIN_CASE` → absent: `.dontHaveCoinCase` · Set `EVENT_GOT_20_COINS` · Text [`_GameCornerGentlemanReceived20CoinsText`](GameCorner.md#gamecornergentlemanreceived20coinstext) · To `.print_ret` |
| `GameCornerGentlemanText.alreadyGotNpcCoins` | 393–394 | Text [`_GameCornerGentlemanCloselyWatchTheReelsText`](GameCorner.md#gamecornergentlemancloselywatchthereelstext) · To `.print_ret` |
| `GameCornerGentlemanText.coinCaseFull` | 396–397 | Text [`_GameCornerGentlemanYouGotYourOwnCoinsText`](GameCorner.md#gamecornergentlemanyougotyourowncoinstext) · To `.print_ret` |
| `GameCornerGentlemanText.dontHaveCoinCase` | 399 | Text [`_GameCornerOopsForgotCoinCaseText`](GameCorner.md#gamecorneroopsforgotcoincasetext) |
| [`GameCornerRocketText`](GameCorner.md#gamecornerrocketimguardingthispostertext) | 422–441 | Text [`_GameCornerRocketImGuardingThisPosterText`](GameCorner.md#gamecornerrocketimguardingthispostertext) · Text [`_GameCornerRocketBattleEndText`](GameCorner.md#gamecornerrocketbattleendtext) · Engage in the fight · Next → `GameCornerRocketBattleScript` |
| [`GameCornerPosterText`](GameCorner.md#gamecornerposterswitchbehindpostertext) | 456–470 | Text [`_GameCornerPosterSwitchBehindPosterText`](GameCorner.md#gamecornerposterswitchbehindpostertext) · Set `EVENT_FOUND_ROCKET_HIDEOUT` · Edit decor |
| `GameCornerDrawCoinBox` | 485–518 | Set `BIT_NO_TEXT_DELAY` · Clear `BIT_NO_TEXT_DELAY` |

## English dialogue

### GameCornerBeauty1Text

`_GameCornerBeauty1Text` · [text/GameCorner.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/GameCorner.asm#L1) · `GameCornerBeauty1Text`

~~~text
Welcome!

You can exchange
your coins for
fabulous prizes
next door.
~~~

### GameCornerClerk1DoYouNeedSomeGameCoinsText

`_GameCornerClerk1DoYouNeedSomeGameCoinsText` · [text/GameCorner.asm:10](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/GameCorner.asm#L10) · `GameCornerClerk1Text.DoYouNeedSomeGameCoins`

~~~text
Welcome to ROCKET
GAME CORNER!

Do you need some
game coins?

It's ¥1000 for 50
coins. Would you
like some?
~~~

### GameCornerClerk1ThanksHereAre50CoinsText

`_GameCornerClerk1ThanksHereAre50CoinsText` · [text/GameCorner.asm:22](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/GameCorner.asm#L22) · `GameCornerClerk1Text.ThanksHereAre50Coins`

~~~text
Thanks! Here are
your 50 coins!
~~~

### GameCornerClerk1PleaseComePlaySometimeText

`_GameCornerClerk1PleaseComePlaySometimeText` · [text/GameCorner.asm:27](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/GameCorner.asm#L27) · `GameCornerClerk1Text.PleaseComePlaySometime`

~~~text
No? Please come
play sometime!
~~~

### GameCornerClerk1CantAffordTheCoinsText

`_GameCornerClerk1CantAffordTheCoinsText` · [text/GameCorner.asm:32](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/GameCorner.asm#L32) · `GameCornerClerk1Text.CantAffordTheCoins`

~~~text
You can't afford
the coins!
~~~

### GameCornerClerk1CoinCaseIsFullText

`_GameCornerClerk1CoinCaseIsFullText` · [text/GameCorner.asm:37](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/GameCorner.asm#L37) · `GameCornerClerk1Text.CoinCaseIsFull`

~~~text
Oops! Your COIN
CASE is full.
~~~

### GameCornerClerk1DontHaveCoinCaseText

`_GameCornerClerk1DontHaveCoinCaseText` · [text/GameCorner.asm:42](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/GameCorner.asm#L42) · `GameCornerClerk1Text.DontHaveCoinCase`

~~~text
You don't have a
COIN CASE!
~~~

### GameCornerMiddleAgedMan1Text

`_GameCornerMiddleAgedMan1Text` · [text/GameCorner.asm:47](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/GameCorner.asm#L47) · `GameCornerMiddleAgedMan1Text`

~~~text
Keep this quiet.

It's rumored that
this place is run
by TEAM ROCKET.
~~~

### GameCornerBeauty2Text

`_GameCornerBeauty2Text` · [text/GameCorner.asm:55](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/GameCorner.asm#L55) · `GameCornerBeauty2Text`

~~~text
I think these
machines have
different odds.
~~~

### GameCornerFishingGuruWantToPlayText

`_GameCornerFishingGuruWantToPlayText` · [text/GameCorner.asm:61](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/GameCorner.asm#L61) · `GameCornerFishingGuruText.WantToPlayText`

~~~text
Kid, do you want
to play?
~~~

### GameCornerFishingGuruReceived10CoinsText

`_GameCornerFishingGuruReceived10CoinsText` · [text/GameCorner.asm:66](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/GameCorner.asm#L66) · `GameCornerFishingGuruText.Received10CoinsText`

~~~text
<PLAYER> received
10 coins!
~~~

### GameCornerFishingGuruDontNeedMyCoinsText

`_GameCornerFishingGuruDontNeedMyCoinsText` · [text/GameCorner.asm:71](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/GameCorner.asm#L71) · `GameCornerFishingGuruText.DontNeedMyCoinsText`

~~~text
You don't need my
coins!
~~~

### GameCornerFishingGuruWinsComeAndGoText

`_GameCornerFishingGuruWinsComeAndGoText` · [text/GameCorner.asm:76](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/GameCorner.asm#L76) · `GameCornerFishingGuruText.WinsComeAndGoText`

~~~text
Wins seem to come
and go.
~~~

### GameCornerMiddleAgedWomanText

`_GameCornerMiddleAgedWomanText` · [text/GameCorner.asm:81](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/GameCorner.asm#L81) · `GameCornerMiddleAgedWomanText`

~~~text
I'm having a
wonderful time!
~~~

### GameCornerGymGuideChampInMakingText

`_GameCornerGymGuideChampInMakingText` · [text/GameCorner.asm:86](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/GameCorner.asm#L86) · `GameCornerGymGuideChampInMakingText`

~~~text
Hey!

You have better
things to do,
champ in making!

CELADON GYM's
LEADER is ERIKA!
She uses grass-
type POKéMON!

She might appear
docile, but don't
be fooled!
~~~

### GameCornerGymGuideTheyOfferRarePokemonText

`_GameCornerGymGuideTheyOfferRarePokemonText` · [text/GameCorner.asm:103](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/GameCorner.asm#L103) · `GameCornerGymGuideTheyOfferRarePokemonText`

~~~text
They offer rare
POKéMON that can
be exchanged for
your coins.

But, I just can't
seem to win!
~~~

### GameCornerGamblerText

`_GameCornerGamblerText` · [text/GameCorner.asm:113](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/GameCorner.asm#L113) · `GameCornerGamblerText`

~~~text
Games are scary!
It's so easy to
get hooked!
~~~

### GameCornerClerk2WantSomeCoinsText

`_GameCornerClerk2WantSomeCoinsText` · [text/GameCorner.asm:119](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/GameCorner.asm#L119) · `GameCornerClerk2Text.WantSomeCoinsText`

~~~text
What's up? Want
some coins?
~~~

### GameCornerClerk2Received20CoinsText

`_GameCornerClerk2Received20CoinsText` · [text/GameCorner.asm:124](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/GameCorner.asm#L124) · `GameCornerClerk2Text.Received20CoinsText`

~~~text
<PLAYER> received
20 coins!
~~~

### GameCornerClerk2YouHaveLotsOfCoinsText

`_GameCornerClerk2YouHaveLotsOfCoinsText` · [text/GameCorner.asm:129](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/GameCorner.asm#L129) · `GameCornerClerk2Text.YouHaveLotsOfCoinsText`

~~~text
You have lots of
coins!
~~~

### GameCornerClerk2INeedMoreCoinsText

`_GameCornerClerk2INeedMoreCoinsText` · [text/GameCorner.asm:134](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/GameCorner.asm#L134) · `GameCornerClerk2Text.INeedMoreCoinsText`

~~~text
Darn! I need more
coins for the
POKéMON I want!
~~~

### GameCornerGentlemanThrowingMeOffText

`_GameCornerGentlemanThrowingMeOffText` · [text/GameCorner.asm:140](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/GameCorner.asm#L140) · `GameCornerGentlemanText.ThrowingMeOffText`

~~~text
Hey, what? You're
throwing me off!
Here are some
coins, shoo!
~~~

### GameCornerGentlemanReceived20CoinsText

`_GameCornerGentlemanReceived20CoinsText` · [text/GameCorner.asm:147](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/GameCorner.asm#L147) · `GameCornerGentlemanText.Received20CoinsText`

~~~text
<PLAYER> received
20 coins!
~~~

### GameCornerGentlemanYouGotYourOwnCoinsText

`_GameCornerGentlemanYouGotYourOwnCoinsText` · [text/GameCorner.asm:152](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/GameCorner.asm#L152) · `GameCornerGentlemanText.YouGotYourOwnCoinsText`

~~~text
You've got your
own coins!
~~~

### GameCornerGentlemanCloselyWatchTheReelsText

`_GameCornerGentlemanCloselyWatchTheReelsText` · [text/GameCorner.asm:157](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/GameCorner.asm#L157) · `GameCornerGentlemanText.CloselyWatchTheReelsText`

~~~text
The trick is to
watch the reels
closely!
~~~

### GameCornerRocketImGuardingThisPosterText

`_GameCornerRocketImGuardingThisPosterText` · [text/GameCorner.asm:163](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/GameCorner.asm#L163) · `GameCornerRocketText.ImGuardingThisPosterText`

~~~text
I'm guarding this
poster!
Go away, or else!
~~~

### GameCornerRocketBattleEndText

`_GameCornerRocketBattleEndText` · [text/GameCorner.asm:169](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/GameCorner.asm#L169) · `GameCornerRocketText.BattleEndText`

~~~text
Dang!
~~~

### GameCornerRocketAfterBattleText

`_GameCornerRocketAfterBattleText` · [text/GameCorner.asm:173](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/GameCorner.asm#L173) · `GameCornerRocketAfterBattleText`

~~~text
Our hideout might
be discovered! I
better tell BOSS!
~~~

### GameCornerPosterSwitchBehindPosterText

`_GameCornerPosterSwitchBehindPosterText` · [text/GameCorner.asm:179](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/GameCorner.asm#L179) · `GameCornerPosterText.SwitchBehindPosterText`

~~~text
Hey!

A switch behind
the poster!?
Let's push it!
~~~

### GameCornerOopsForgotCoinCaseText

`_GameCornerOopsForgotCoinCaseText` · [text/GameCorner.asm:187](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/GameCorner.asm#L187) · `GameCornerOopsForgotCoinCaseText`

~~~text
Oops! Forgot the
COIN CASE!
~~~

## Exits and connections

Sources · `data/maps/objects/GameCorner.asm` and `data/maps/headers/GameCorner.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 15, 17 | Dynamic return (`LAST_MAP`) | 8 |
| 2 | 16, 17 | Dynamic return (`LAST_MAP`) | 8 |
| 3 | 17, 4 | [RocketHideoutB1F](RocketHideoutB1F.md) | 2 |

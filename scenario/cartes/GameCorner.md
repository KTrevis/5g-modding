# GameCorner

[Céladopole](../celadopole.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [YES / NO](choix.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 9, 4 | Décor | — | `TEXT_GAMECORNER_POSTER` | [`GameCornerPosterText`](GameCorner.md#gamecornerposterswitchbehindpostertext) |
| 2, 6 | `GAMECORNER_BEAUTY1` | Fixe, sud | `TEXT_GAMECORNER_BEAUTY1` | [`GameCornerBeauty1Text`](GameCorner.md#gamecornerbeauty1text) |
| 5, 6 | `GAMECORNER_CLERK1` | Fixe, sud | `TEXT_GAMECORNER_CLERK1` | [`GameCornerClerk1Text`](GameCorner.md#gamecornerclerk1doyouneedsomegamecoinstext) |
| 2, 10 | `GAMECORNER_MIDDLE_AGED_MAN1` | Fixe, ouest | `TEXT_GAMECORNER_MIDDLE_AGED_MAN1` | [`GameCornerMiddleAgedMan1Text`](GameCorner.md#gamecornermiddleagedman1text) |
| 2, 13 | `GAMECORNER_BEAUTY2` | Fixe, ouest | `TEXT_GAMECORNER_BEAUTY2` | [`GameCornerBeauty2Text`](GameCorner.md#gamecornerbeauty2text) |
| 5, 11 | `GAMECORNER_FISHING_GURU` | Fixe, est | `TEXT_GAMECORNER_FISHING_GURU` | [`GameCornerFishingGuruText`](GameCorner.md#gamecornerfishingguruwanttoplaytext) |
| 8, 11 | `GAMECORNER_MIDDLE_AGED_WOMAN` | Fixe, ouest | `TEXT_GAMECORNER_MIDDLE_AGED_WOMAN` | [`GameCornerMiddleAgedWomanText`](GameCorner.md#gamecornermiddleagedwomantext) |
| 8, 14 | `GAMECORNER_GYM_GUIDE` | Fixe, ouest | `TEXT_GAMECORNER_GYM_GUIDE` | `GameCornerGymGuideText` |
| 11, 15 | `GAMECORNER_GAMBLER` | Fixe, est | `TEXT_GAMECORNER_GAMBLER` | [`GameCornerGamblerText`](GameCorner.md#gamecornergamblertext) |
| 14, 11 | `GAMECORNER_CLERK2` | Fixe, ouest | `TEXT_GAMECORNER_CLERK2` | [`GameCornerClerk2Text`](GameCorner.md#gamecornerclerk2wantsomecoinstext) |
| 17, 13 | `GAMECORNER_GENTLEMAN` | Fixe, est | `TEXT_GAMECORNER_GENTLEMAN` | [`GameCornerGentlemanText`](GameCorner.md#gamecornergentlemanthrowingmeofftext) |
| 9, 5 | `GAMECORNER_ROCKET` · visible au départ (`TOGGLE_GAME_CORNER_ROCKET`) | Fixe, nord | `TEXT_GAMECORNER_ROCKET` | [`GameCornerRocketText`](GameCorner.md#gamecornerrocketimguardingthispostertext) |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `GAMECORNER_ROCKET` | `OPP_ROCKET` 7 | Raticate 20, Zubat 20 |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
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

## Conditions et déroulement

### `scripts/GameCorner.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `GameCornerSelectLuckySlotMachine` | 10–18 | Comparer `hRandomAdd` à `$7` → supérieur ou égal : `.not_max` |
| `GameCornerSetRocketHideoutDoorTile` | 27–36 | Tester `EVENT_FOUND_ROCKET_HIDEOUT` → actif au départ : retour · Modifier le décor |
| `GameCornerRocketBattleScript` | 55–71 | Comparer `wIsInBattle` à `LOST_BATTLE` → égal : `GameCornerReenterMapAfterPlayerLoss` · Texte [`_GameCornerRocketAfterBattleText`](GameCorner.md#gamecornerrocketafterbattletext) · Comparer `wYCoord` à `6` → différent : `.not_direct_movement` · Vers `.got_rocket_movement` |
| `GameCornerRocketBattleScript.not_direct_movement` | 73–76 | Comparer `wXCoord` à `8` → différent : `.got_rocket_movement` |
| `GameCornerRocketBattleScript.got_rocket_movement` | 78–83 | Déplacer le PNJ · Suite → `GameCornerRocketExitScript` |
| `GameCornerMovement_Rocket_WalkAroundPlayer` | 86–94 | PNJ ↓ →×2 ↑ →×4 |
| `GameCornerMovement_Rocket_WalkDirect` | 97–102 | PNJ →×5 |
| `GameCornerRocketExitScript` | 105–118 | Masquer `TOGGLE_GAME_CORNER_ROCKET` · Suite → `GameCornerDefaultScript` |
| [`GameCornerClerk1Text`](GameCorner.md#gamecornerclerk1doyouneedsomegamecoinstext) | 141–167 | Texte [`_GameCornerClerk1DoYouNeedSomeGameCoinsText`](GameCorner.md#gamecornerclerk1doyouneedsomegamecoinstext) · Choix oui/non · Lire `wCurrentMenuItem` · Si non nul → `.declined` · Vérifier le sac `COIN_CASE` → absent : `.no_coin_case` · Vérifier le solde |
| [`GameCornerClerk1Text`](GameCorner.md#gamecornerclerk1doyouneedsomegamecoinstext) | 141–167 | Texte [`_GameCornerClerk1CantAffordTheCoinsText`](GameCorner.md#gamecornerclerk1cantaffordthecoinstext) · Vers `.print_ret` |
| `GameCornerClerk1Text.buy_coins` | 170–192 | Texte [`_GameCornerClerk1ThanksHereAre50CoinsText`](GameCorner.md#gamecornerclerk1thankshereare50coinstext) · Vers `.print_ret` |
| `GameCornerClerk1Text.declined` | 194–195 | Texte [`_GameCornerClerk1PleaseComePlaySometimeText`](GameCorner.md#gamecornerclerk1pleasecomeplaysometimetext) · Vers `.print_ret` |
| `GameCornerClerk1Text.coin_case_full` | 197–198 | Texte [`_GameCornerClerk1CoinCaseIsFullText`](GameCorner.md#gamecornerclerk1coincaseisfulltext) · Vers `.print_ret` |
| `GameCornerClerk1Text.no_coin_case` | 200 | Texte [`_GameCornerClerk1DontHaveCoinCaseText`](GameCorner.md#gamecornerclerk1donthavecoincasetext) |
| [`GameCornerFishingGuruText`](GameCorner.md#gamecornerfishingguruwanttoplaytext) | 238–261 | Tester `EVENT_GOT_10_COINS` → actif au départ : `.alreadyGotNpcCoins` · Texte [`_GameCornerFishingGuruWantToPlayText`](GameCorner.md#gamecornerfishingguruwanttoplaytext) · Vérifier le sac `COIN_CASE` → absent : `.dontHaveCoinCase` · Activer `EVENT_GOT_10_COINS` · Texte [`_GameCornerFishingGuruReceived10CoinsText`](GameCorner.md#gamecornerfishinggurureceived10coinstext) · Vers `.print_ret` |
| `GameCornerFishingGuruText.alreadyGotNpcCoins` | 263–264 | Texte [`_GameCornerFishingGuruWinsComeAndGoText`](GameCorner.md#gamecornerfishingguruwinscomeandgotext) · Vers `.print_ret` |
| `GameCornerFishingGuruText.coinCaseFull` | 266–267 | Texte [`_GameCornerFishingGuruDontNeedMyCoinsText`](GameCorner.md#gamecornerfishinggurudontneedmycoinstext) · Vers `.print_ret` |
| `GameCornerFishingGuruText.dontHaveCoinCase` | 269 | Texte [`_GameCornerOopsForgotCoinCaseText`](GameCorner.md#gamecorneroopsforgotcoincasetext) |
| `GameCornerGymGuideText` | 296–300 | Tester `EVENT_BEAT_ERIKA` · Texte [`_GameCornerGymGuideChampInMakingText`](GameCorner.md#gamecornergymguidechampinmakingtext) · Texte [`_GameCornerGymGuideTheyOfferRarePokemonText`](GameCorner.md#gamecornergymguidetheyofferrarepokemontext) |
| [`GameCornerClerk2Text`](GameCorner.md#gamecornerclerk2wantsomecoinstext) | 318–339 | Tester `EVENT_GOT_20_COINS_2` → actif au départ : `.alreadyGotNpcCoins` · Texte [`_GameCornerClerk2WantSomeCoinsText`](GameCorner.md#gamecornerclerk2wantsomecoinstext) · Vérifier le sac `COIN_CASE` → absent : `.dontHaveCoinCase` · Activer `EVENT_GOT_20_COINS_2` · Texte [`_GameCornerClerk2Received20CoinsText`](GameCorner.md#gamecornerclerk2received20coinstext) · Vers `.print_ret` |
| `GameCornerClerk2Text.alreadyGotNpcCoins` | 341–342 | Texte [`_GameCornerClerk2INeedMoreCoinsText`](GameCorner.md#gamecornerclerk2ineedmorecoinstext) · Vers `.print_ret` |
| `GameCornerClerk2Text.coinCaseFull` | 344–345 | Texte [`_GameCornerClerk2YouHaveLotsOfCoinsText`](GameCorner.md#gamecornerclerk2youhavelotsofcoinstext) · Vers `.print_ret` |
| `GameCornerClerk2Text.dontHaveCoinCase` | 347 | Texte [`_GameCornerOopsForgotCoinCaseText`](GameCorner.md#gamecorneroopsforgotcoincasetext) |
| [`GameCornerGentlemanText`](GameCorner.md#gamecornergentlemanthrowingmeofftext) | 370–391 | Tester `EVENT_GOT_20_COINS` → actif au départ : `.alreadyGotNpcCoins` · Texte [`_GameCornerGentlemanThrowingMeOffText`](GameCorner.md#gamecornergentlemanthrowingmeofftext) · Vérifier le sac `COIN_CASE` → absent : `.dontHaveCoinCase` · Activer `EVENT_GOT_20_COINS` · Texte [`_GameCornerGentlemanReceived20CoinsText`](GameCorner.md#gamecornergentlemanreceived20coinstext) · Vers `.print_ret` |
| `GameCornerGentlemanText.alreadyGotNpcCoins` | 393–394 | Texte [`_GameCornerGentlemanCloselyWatchTheReelsText`](GameCorner.md#gamecornergentlemancloselywatchthereelstext) · Vers `.print_ret` |
| `GameCornerGentlemanText.coinCaseFull` | 396–397 | Texte [`_GameCornerGentlemanYouGotYourOwnCoinsText`](GameCorner.md#gamecornergentlemanyougotyourowncoinstext) · Vers `.print_ret` |
| `GameCornerGentlemanText.dontHaveCoinCase` | 399 | Texte [`_GameCornerOopsForgotCoinCaseText`](GameCorner.md#gamecorneroopsforgotcoincasetext) |
| [`GameCornerRocketText`](GameCorner.md#gamecornerrocketimguardingthispostertext) | 422–441 | Texte [`_GameCornerRocketImGuardingThisPosterText`](GameCorner.md#gamecornerrocketimguardingthispostertext) · Texte [`_GameCornerRocketBattleEndText`](GameCorner.md#gamecornerrocketbattleendtext) · Engager le combat · Suite → `GameCornerRocketBattleScript` |
| [`GameCornerPosterText`](GameCorner.md#gamecornerposterswitchbehindpostertext) | 456–470 | Texte [`_GameCornerPosterSwitchBehindPosterText`](GameCorner.md#gamecornerposterswitchbehindpostertext) · Activer `EVENT_FOUND_ROCKET_HIDEOUT` · Modifier le décor |
| `GameCornerDrawCoinBox` | 485–518 | Activer `BIT_NO_TEXT_DELAY` · Effacer `BIT_NO_TEXT_DELAY` |

## Dialogues anglais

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

## Accès et passages

Sources · `data/maps/objects/GameCorner.asm` et `data/maps/headers/GameCorner.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 15, 17 | Retour dynamique (`LAST_MAP`) | 8 |
| 2 | 16, 17 | Retour dynamique (`LAST_MAP`) | 8 |
| 3 | 17, 4 | [RocketHideoutB1F](RocketHideoutB1F.md) | 2 |

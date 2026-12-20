# SafariZoneGate

[Parmanie](../parmanie.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [YES / NO](choix.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 6, 2 | `SAFARIZONEGATE_SAFARI_ZONE_WORKER1` | Fixe, ouest | `TEXT_SAFARIZONEGATE_SAFARI_ZONE_WORKER1` | [`SafariZoneGateSafariZoneWorker1Text`](SafariZoneGate.md#safarizonegatesafarizoneworker1text) |
| 1, 4 | `SAFARIZONEGATE_SAFARI_ZONE_WORKER2` | Fixe, est | `TEXT_SAFARIZONEGATE_SAFARI_ZONE_WORKER2` | [`SafariZoneGateSafariZoneWorker2Text`](SafariZoneGate.md#safarizonegatesafarizoneworker2firsttimeheretext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 10, 1 | `HiddenItems` (inaccessible) | `NUGGET` |

## Conditions et déroulement

### `scripts/SafariZoneGate.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `SafariZoneGateDefaultScript` | 19–36 | Voir `.PlayerNextToSafariZoneWorker1CoordsArray` · Tester la position → hors zone : retour · Texte [`_SafariZoneGateSafariZoneWorker1Text`](SafariZoneGate.md#safarizonegatesafarizoneworker1text) · Orientation `SPRITE_FACING_RIGHT` · Comparer `wCoordIndex` à `1` → égal : `.player_not_next_to_worker` · Suite → `SafariZoneGateWouldYouLikeToJoinScript` |
| `SafariZoneGateDefaultScript.player_not_next_to_worker` | 38–45 | Direction `PAD_RIGHT` · Suite → `SafariZoneGatePlayerMovingRightScript` |
| `SafariZoneGateDefaultScript.PlayerNextToSafariZoneWorker1CoordsArray` | 48–50 | Cases (3, 2), (4, 2) |
| `SafariZoneGatePlayerMovingRightScript` | 53–54 | Vers `SafariZoneGateReturnSimulatedJoypadStateScript` |
| `SafariZoneGateWouldYouLikeToJoinScript` | 56–65 | Texte [`_SafariZoneGateSafariZoneWorker1WouldYouLikeToJoinText`](SafariZoneGate.md#safarizonegatesafarizoneworker1wouldyouliketojointext) |
| `SafariZoneGatePlayerMovingUpScript` | 68–74 | Vers `SafariZoneGateReturnSimulatedJoypadStateScript` · Suite → `SafariZoneGateLeavingSafariScript` |
| `SafariZoneGateLeavingSafariScript` | 77–95 | Orientation `PLAYER_DIR_DOWN` · Tester puis effacer `EVENT_SAFARI_GAME_OVER` → inactif au départ : `.leaving_early` · Effacer `EVENT_IN_SAFARI_ZONE` · Texte [`_SafariZoneGateSafariZoneWorker1GoodHaulComeAgainText`](SafariZoneGate.md#safarizonegatesafarizoneworker1goodhaulcomeagaintext) · Direction `PAD_DOWN` · Suite → `SafariZoneGatePlayerMovingDownScript` |
| `SafariZoneGateLeavingSafariScript` | 77–95 | Vers `.return` |
| `SafariZoneGateLeavingSafariScript.leaving_early` | 97–99 | Texte [`_SafariZoneGateSafariZoneWorker1LeavingEarlyText`](SafariZoneGate.md#safarizonegatesafarizoneworker1leavingearlytext) |
| `SafariZoneGatePlayerMovingDownScript` | 104–110 | Vers `SafariZoneGateReturnSimulatedJoypadStateScript` · Suite → `SafariZoneGateDefaultScript` |
| `SafariZoneGateSetScriptAfterMoveScript` | 113–118 | Vers `SafariZoneGateReturnSimulatedJoypadStateScript` |
| `SafariZoneEntranceAutoWalk` | 121–128 | Marche imposée |
| [`SafariZoneGateSafariZoneWorker1WouldYouLikeToJoinText`](SafariZoneGate.md#safarizonegatesafarizoneworker1wouldyouliketojointext) | 149–168 | Choix oui/non · Lire `wCurrentMenuItem` · Si non nul → `.PleaseComeAgain` · Vérifier le solde · Texte [`_SafariZoneGateSafariZoneWorker1NotEnoughMoneyText`](SafariZoneGate.md#safarizonegatesafarizoneworker1notenoughmoneytext) · Vers `.CantPayWalkDown` |
| `SafariZoneGateSafariZoneWorker1WouldYouLikeToJoinText.success` | 171–199 | Texte [`_SafariZoneGateSafariZoneWorker1ThatllBe500PleaseText`](SafariZoneGate.md#safarizonegatesafarizoneworker1thatllbe500pleasetext) + [`_SafariZoneGateSafariZoneWorker1CallYouOnThePAText`](SafariZoneGate.md#safarizonegatesafarizoneworker1callyouonthepatext) · Direction `PAD_UP` · Activer `EVENT_IN_SAFARI_ZONE` · Effacer `EVENT_SAFARI_GAME_OVER` · Suite → `SafariZoneGatePlayerMovingUpScript` |
| `SafariZoneGateSafariZoneWorker1WouldYouLikeToJoinText.PleaseComeAgain` | 202–203 | Texte [`_SafariZoneGateSafariZoneWorker1PleaseComeAgainText`](SafariZoneGate.md#safarizonegatesafarizoneworker1pleasecomeagaintext) |
| `SafariZoneGateSafariZoneWorker1WouldYouLikeToJoinText.CantPayWalkDown` | 205–209 | Direction `PAD_DOWN` · Suite → `SafariZoneGatePlayerMovingDownScript` |
| [`SafariZoneGateSafariZoneWorker1LeavingEarlyText`](SafariZoneGate.md#safarizonegatesafarizoneworker1leavingearlytext) | 228–244 | Choix oui/non · Lire `wCurrentMenuItem` · Si non nul → `.not_ready_to_leave` · Texte [`_SafariZoneGateSafariZoneWorker1ReturnSafariBallsText`](SafariZoneGate.md#safarizonegatesafarizoneworker1returnsafariballstext) · Direction `PAD_DOWN` · Effacer `EVENT_SAFARI_GAME_OVER`, `EVENT_IN_SAFARI_ZONE` |
| [`SafariZoneGateSafariZoneWorker1LeavingEarlyText`](SafariZoneGate.md#safarizonegatesafarizoneworker1leavingearlytext) | 228–244 | Suite → `SafariZoneGateDefaultScript` · Vers `.set_current_script` |
| `SafariZoneGateSafariZoneWorker1LeavingEarlyText.not_ready_to_leave` | 246–254 | Texte [`_SafariZoneGateSafariZoneWorker1GoodLuckText`](SafariZoneGate.md#safarizonegatesafarizoneworker1goodlucktext) · Orientation `SPRITE_FACING_UP` · Direction `PAD_UP` · Suite → `SafariZoneGateLeavingSafariScript` |
| `SafariZoneGateSafariZoneWorker1LeavingEarlyText.set_current_script` | 256–258 | Suite → `SafariZoneGateSetScriptAfterMoveScript` |
| [`SafariZoneGateSafariZoneWorker2Text`](SafariZoneGate.md#safarizonegatesafarizoneworker2firsttimeheretext) | 273–281 | Texte [`_SafariZoneGateSafariZoneWorker2FirstTimeHereText`](SafariZoneGate.md#safarizonegatesafarizoneworker2firsttimeheretext) · Choix oui/non · Lire `wCurrentMenuItem` · Texte [`_SafariZoneGateSafariZoneWorker2YoureARegularHereText`](SafariZoneGate.md#safarizonegatesafarizoneworker2yourearegularheretext) · Texte [`_SafariZoneGateSafariZoneWorker2SafariZoneExplanationText`](SafariZoneGate.md#safarizonegatesafarizoneworker2safarizoneexplanationtext) |

## Dialogues anglais

### SafariZoneGateSafariZoneWorker1Text

`_SafariZoneGateSafariZoneWorker1Text` · [text/SafariZoneGate.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneGate.asm#L1) · `SafariZoneGateSafariZoneWorker1Text`

~~~text
Welcome to the
SAFARI ZONE!
~~~

### SafariZoneGateSafariZoneWorker1WouldYouLikeToJoinText

`_SafariZoneGateSafariZoneWorker1WouldYouLikeToJoinText` · [text/SafariZoneGate.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneGate.asm#L6) · `SafariZoneGateSafariZoneWorker1WouldYouLikeToJoinText`

~~~text
For just ¥500,
you can catch all
the POKéMON you
want in the park!

Would you like to
join the hunt?
~~~

### SafariZoneGateSafariZoneWorker1ThatllBe500PleaseText

`_SafariZoneGateSafariZoneWorker1ThatllBe500PleaseText` · [text/SafariZoneGate.asm:16](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneGate.asm#L16) · `SafariZoneGateSafariZoneWorker1WouldYouLikeToJoinText.MakePaymentText`

~~~text
That'll be ¥500
please!

We only use a
special POKé BALL
here.

<PLAYER> received
30 SAFARI BALLs!
~~~

### SafariZoneGateSafariZoneWorker1CallYouOnThePAText

`_SafariZoneGateSafariZoneWorker1CallYouOnThePAText` · [text/SafariZoneGate.asm:28](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneGate.asm#L28) · `SafariZoneGateSafariZoneWorker1WouldYouLikeToJoinText.MakePaymentText`

~~~text
We'll call you on
the PA when you
run out of time
or SAFARI BALLs!
~~~

### SafariZoneGateSafariZoneWorker1PleaseComeAgainText

`_SafariZoneGateSafariZoneWorker1PleaseComeAgainText` · [text/SafariZoneGate.asm:37](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneGate.asm#L37) · `SafariZoneGateSafariZoneWorker1WouldYouLikeToJoinText.PleaseComeAgainText`

~~~text
OK! Please come
again!
~~~

### SafariZoneGateSafariZoneWorker1NotEnoughMoneyText

`_SafariZoneGateSafariZoneWorker1NotEnoughMoneyText` · [text/SafariZoneGate.asm:42](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneGate.asm#L42) · `SafariZoneGateSafariZoneWorker1WouldYouLikeToJoinText.NotEnoughMoneyText`

~~~text
Oops! Not enough
money!
~~~

### SafariZoneGateSafariZoneWorker1LeavingEarlyText

`_SafariZoneGateSafariZoneWorker1LeavingEarlyText` · [text/SafariZoneGate.asm:47](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneGate.asm#L47) · `SafariZoneGateSafariZoneWorker1LeavingEarlyText`

~~~text
Leaving early?
~~~

### SafariZoneGateSafariZoneWorker1ReturnSafariBallsText

`_SafariZoneGateSafariZoneWorker1ReturnSafariBallsText` · [text/SafariZoneGate.asm:51](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneGate.asm#L51) · `SafariZoneGateSafariZoneWorker1LeavingEarlyText.ReturnSafariBallsText`

~~~text
Please return any
SAFARI BALLs you
have left.
~~~

### SafariZoneGateSafariZoneWorker1GoodLuckText

`_SafariZoneGateSafariZoneWorker1GoodLuckText` · [text/SafariZoneGate.asm:57](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneGate.asm#L57) · `SafariZoneGateSafariZoneWorker1LeavingEarlyText.GoodLuckText`

~~~text
Good Luck!
~~~

### SafariZoneGateSafariZoneWorker1GoodHaulComeAgainText

`_SafariZoneGateSafariZoneWorker1GoodHaulComeAgainText` · [text/SafariZoneGate.asm:61](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneGate.asm#L61) · `SafariZoneGateSafariZoneWorker1GoodHaulComeAgainText`

~~~text
Did you get a
good haul?
Come again!
~~~

### SafariZoneGateSafariZoneWorker2FirstTimeHereText

`_SafariZoneGateSafariZoneWorker2FirstTimeHereText` · [text/SafariZoneGate.asm:67](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneGate.asm#L67) · `SafariZoneGateSafariZoneWorker2Text.FirstTimeHereText`

~~~text
Hi! Is it your
first time here?
~~~

### SafariZoneGateSafariZoneWorker2SafariZoneExplanationText

`_SafariZoneGateSafariZoneWorker2SafariZoneExplanationText` · [text/SafariZoneGate.asm:72](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneGate.asm#L72) · `SafariZoneGateSafariZoneWorker2Text.SafariZoneExplanationText`

~~~text
SAFARI ZONE has 4
zones in it.

Each zone has
different kinds
of POKéMON. Use
SAFARI BALLs to
catch them!

When you run out
of time or SAFARI
BALLs, it's game
over for you!

Before you go,
open an unused
POKéMON BOX so
there's room for
new POKéMON!
~~~

### SafariZoneGateSafariZoneWorker2YoureARegularHereText

`_SafariZoneGateSafariZoneWorker2YoureARegularHereText` · [text/SafariZoneGate.asm:94](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneGate.asm#L94) · `SafariZoneGateSafariZoneWorker2Text.YoureARegularHereText`

~~~text
Sorry, you're a
regular here!
~~~

## Accès et passages

Sources · `data/maps/objects/SafariZoneGate.asm` et `data/maps/headers/SafariZoneGate.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 5 | Retour dynamique (`LAST_MAP`) | 5 |
| 2 | 4, 5 | Retour dynamique (`LAST_MAP`) | 5 |
| 3 | 3, 0 | [SafariZoneCenter](SafariZoneCenter.md) | 1 |
| 4 | 4, 0 | [SafariZoneCenter](SafariZoneCenter.md) | 2 |

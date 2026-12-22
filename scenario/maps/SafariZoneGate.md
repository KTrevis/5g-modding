# SafariZoneGate

[Fuchsia City](../fuchsia.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [YES / NO](choices.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 6, 2 | `SAFARIZONEGATE_SAFARI_ZONE_WORKER1` | Stationary, facing west | `TEXT_SAFARIZONEGATE_SAFARI_ZONE_WORKER1` | [`SafariZoneGateSafariZoneWorker1Text`](SafariZoneGate.md#safarizonegatesafarizoneworker1text) |
| 1, 4 | `SAFARIZONEGATE_SAFARI_ZONE_WORKER2` | Stationary, facing east | `TEXT_SAFARIZONEGATE_SAFARI_ZONE_WORKER2` | [`SafariZoneGateSafariZoneWorker2Text`](SafariZoneGate.md#safarizonegatesafarizoneworker2firsttimeheretext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 10, 1 | `HiddenItems` (inaccessible) | `NUGGET` |

## Conditions and sequence

### `scripts/SafariZoneGate.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `SafariZoneGateDefaultScript` | 19–36 | See `.PlayerNextToSafariZoneWorker1CoordsArray` · Test Position → off zone: back · Text [`_SafariZoneGateSafariZoneWorker1Text`](SafariZoneGate.md#safarizonegatesafarizoneworker1text) · Facing `SPRITE_FACING_RIGHT` · Compare `wCoordIndex` to `1` → equal: `.player_not_next_to_worker` · Next → `SafariZoneGateWouldYouLikeToJoinScript` |
| `SafariZoneGateDefaultScript.player_not_next_to_worker` | 38–45 | Directorate `PAD_RIGHT` · Next → `SafariZoneGatePlayerMovingRightScript` |
| `SafariZoneGateDefaultScript.PlayerNextToSafariZoneWorker1CoordsArray` | 48–50 | Boxes (3, 2), (4, 2) |
| `SafariZoneGatePlayerMovingRightScript` | 53–54 | To `SafariZoneGateReturnSimulatedJoypadStateScript` |
| `SafariZoneGateWouldYouLikeToJoinScript` | 56–65 | Text [`_SafariZoneGateSafariZoneWorker1WouldYouLikeToJoinText`](SafariZoneGate.md#safarizonegatesafarizoneworker1wouldyouliketojointext) |
| `SafariZoneGatePlayerMovingUpScript` | 68–74 | To `SafariZoneGateReturnSimulatedJoypadStateScript` · Next → `SafariZoneGateLeavingSafariScript` |
| `SafariZoneGateLeavingSafariScript` | 77–95 | Facing `PLAYER_DIR_DOWN` · Test and erase `EVENT_SAFARI_GAME_OVER` → initially clear: `.leaving_early` · Clear `EVENT_IN_SAFARI_ZONE` · Text [`_SafariZoneGateSafariZoneWorker1GoodHaulComeAgainText`](SafariZoneGate.md#safarizonegatesafarizoneworker1goodhaulcomeagaintext) · Directorate `PAD_DOWN` · Next → `SafariZoneGatePlayerMovingDownScript` |
| `SafariZoneGateLeavingSafariScript` | 77–95 | To `.return` |
| `SafariZoneGateLeavingSafariScript.leaving_early` | 97–99 | Text [`_SafariZoneGateSafariZoneWorker1LeavingEarlyText`](SafariZoneGate.md#safarizonegatesafarizoneworker1leavingearlytext) |
| `SafariZoneGatePlayerMovingDownScript` | 104–110 | To `SafariZoneGateReturnSimulatedJoypadStateScript` · Next → `SafariZoneGateDefaultScript` |
| `SafariZoneGateSetScriptAfterMoveScript` | 113–118 | To `SafariZoneGateReturnSimulatedJoypadStateScript` |
| `SafariZoneEntranceAutoWalk` | 121–128 | Impaired procedure |
| [`SafariZoneGateSafariZoneWorker1WouldYouLikeToJoinText`](SafariZoneGate.md#safarizonegatesafarizoneworker1wouldyouliketojointext) | 149–168 | Choice yes/no · Read `wCurrentMenuItem` · If not zero → `.PleaseComeAgain` · Check balance · Text [`_SafariZoneGateSafariZoneWorker1NotEnoughMoneyText`](SafariZoneGate.md#safarizonegatesafarizoneworker1notenoughmoneytext) · To `.CantPayWalkDown` |
| `SafariZoneGateSafariZoneWorker1WouldYouLikeToJoinText.success` | 171–199 | Text [`_SafariZoneGateSafariZoneWorker1ThatllBe500PleaseText`](SafariZoneGate.md#safarizonegatesafarizoneworker1thatllbe500pleasetext) + [`_SafariZoneGateSafariZoneWorker1CallYouOnThePAText`](SafariZoneGate.md#safarizonegatesafarizoneworker1callyouonthepatext) · Directorate `PAD_UP` · Set `EVENT_IN_SAFARI_ZONE` · Clear `EVENT_SAFARI_GAME_OVER` · Next → `SafariZoneGatePlayerMovingUpScript` |
| `SafariZoneGateSafariZoneWorker1WouldYouLikeToJoinText.PleaseComeAgain` | 202–203 | Text [`_SafariZoneGateSafariZoneWorker1PleaseComeAgainText`](SafariZoneGate.md#safarizonegatesafarizoneworker1pleasecomeagaintext) |
| `SafariZoneGateSafariZoneWorker1WouldYouLikeToJoinText.CantPayWalkDown` | 205–209 | Directorate `PAD_DOWN` · Next → `SafariZoneGatePlayerMovingDownScript` |
| [`SafariZoneGateSafariZoneWorker1LeavingEarlyText`](SafariZoneGate.md#safarizonegatesafarizoneworker1leavingearlytext) | 228–244 | Choice yes/no · Read `wCurrentMenuItem` · If not zero → `.not_ready_to_leave` · Text [`_SafariZoneGateSafariZoneWorker1ReturnSafariBallsText`](SafariZoneGate.md#safarizonegatesafarizoneworker1returnsafariballstext) · Directorate `PAD_DOWN` · Clear `EVENT_SAFARI_GAME_OVER`, `EVENT_IN_SAFARI_ZONE` |
| [`SafariZoneGateSafariZoneWorker1LeavingEarlyText`](SafariZoneGate.md#safarizonegatesafarizoneworker1leavingearlytext) | 228–244 | Next → `SafariZoneGateDefaultScript` · To `.set_current_script` |
| `SafariZoneGateSafariZoneWorker1LeavingEarlyText.not_ready_to_leave` | 246–254 | Text [`_SafariZoneGateSafariZoneWorker1GoodLuckText`](SafariZoneGate.md#safarizonegatesafarizoneworker1goodlucktext) · Facing `SPRITE_FACING_UP` · Directorate `PAD_UP` · Next → `SafariZoneGateLeavingSafariScript` |
| `SafariZoneGateSafariZoneWorker1LeavingEarlyText.set_current_script` | 256–258 | Next → `SafariZoneGateSetScriptAfterMoveScript` |
| [`SafariZoneGateSafariZoneWorker2Text`](SafariZoneGate.md#safarizonegatesafarizoneworker2firsttimeheretext) | 273–281 | Text [`_SafariZoneGateSafariZoneWorker2FirstTimeHereText`](SafariZoneGate.md#safarizonegatesafarizoneworker2firsttimeheretext) · Choice yes/no · Read `wCurrentMenuItem` · Text [`_SafariZoneGateSafariZoneWorker2YoureARegularHereText`](SafariZoneGate.md#safarizonegatesafarizoneworker2yourearegularheretext) · Text [`_SafariZoneGateSafariZoneWorker2SafariZoneExplanationText`](SafariZoneGate.md#safarizonegatesafarizoneworker2safarizoneexplanationtext) |

## English dialogue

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

## Exits and connections

Sources · `data/maps/objects/SafariZoneGate.asm` and `data/maps/headers/SafariZoneGate.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 3, 5 | Dynamic return (`LAST_MAP`) | 5 |
| 2 | 4, 5 | Dynamic return (`LAST_MAP`) | 5 |
| 3 | 3, 0 | [SafariZoneCenter](SafariZoneCenter.md) | 1 |
| 4 | 4, 0 | [SafariZoneCenter](SafariZoneCenter.md) | 2 |

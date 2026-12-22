# CeladonDiner

[Celadon City](../celadon.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 8, 5 | `CELADONDINER_COOK` | Walks east–west | `TEXT_CELADONDINER_COOK` | [`CeladonDinerCookText`](CeladonDiner.md#celadondinercooktext) |
| 7, 2 | `CELADONDINER_MIDDLE_AGED_WOMAN` | Stationary, any direction | `TEXT_CELADONDINER_MIDDLE_AGED_WOMAN` | [`CeladonDinerMiddleAgedWomanText`](CeladonDiner.md#celadondinermiddleagedwomantext) |
| 1, 4 | `CELADONDINER_MIDDLE_AGED_MAN` | Stationary, facing south | `TEXT_CELADONDINER_MIDDLE_AGED_MAN` | [`CeladonDinerMiddleAgedManText`](CeladonDiner.md#celadondinermiddleagedmantext) |
| 5, 3 | `CELADONDINER_FISHER` | Stationary, facing east | `TEXT_CELADONDINER_FISHER` | [`CeladonDinerFisherText`](CeladonDiner.md#celadondinerfishertext) |
| 0, 1 | `CELADONDINER_GYM_GUIDE` | Stationary, facing south | `TEXT_CELADONDINER_GYM_GUIDE` | [`CeladonDinerGymGuideText`](CeladonDiner.md#celadondinergymguideimflatoutbustedtext) |

## Conditions and sequence

### `scripts/CeladonDiner.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| [`CeladonDinerGymGuideText`](CeladonDiner.md#celadondinergymguideimflatoutbustedtext) | 30–41 | Check `EVENT_GOT_COIN_CASE` → initially set: `.got_item` · Text [`_CeladonDinerGymGuideImFlatOutBustedText`](CeladonDiner.md#celadondinergymguideimflatoutbustedtext) · Offer `COIN_CASE` × 1 → failure: `.bag_full` · Set `EVENT_GOT_COIN_CASE` · Text [`_CeladonDinerGymGuideReceivedCoinCaseText`](CeladonDiner.md#celadondinergymguidereceivedcoincasetext) |
| `CeladonDinerGymGuideText.bag_full` | 43–45 | Text [`_CeladonDinerGymGuideCoinCaseNoRoomText`](CeladonDiner.md#celadondinergymguidecoincasenoroomtext) |
| `CeladonDinerGymGuideText.got_item` | 47–48 | Text [`_CeladonDinerGymGuideWinItBackText`](CeladonDiner.md#celadondinergymguidewinitbacktext) |

## English dialogue

### CeladonDinerCookText

`_CeladonDinerCookText` · [text/CeladonDiner.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonDiner.asm#L1) · `CeladonDinerCookText`

~~~text
Hi!

We're taking a
break now.
~~~

### CeladonDinerMiddleAgedWomanText

`_CeladonDinerMiddleAgedWomanText` · [text/CeladonDiner.asm:8](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonDiner.asm#L8) · `CeladonDinerMiddleAgedWomanText`

~~~text
My POKéMON are
weak, so I often
have to go to the
DRUG STORE.
~~~

### CeladonDinerMiddleAgedManText

`_CeladonDinerMiddleAgedManText` · [text/CeladonDiner.asm:15](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonDiner.asm#L15) · `CeladonDinerMiddleAgedManText`

~~~text
Psst! There's a
basement under
the GAME CORNER.
~~~

### CeladonDinerFisherText

`_CeladonDinerFisherText` · [text/CeladonDiner.asm:21](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonDiner.asm#L21) · `CeladonDinerFisherText`

~~~text
Munch...

The man at that
table lost it all
at the slots.
~~~

### CeladonDinerGymGuideImFlatOutBustedText

`_CeladonDinerGymGuideImFlatOutBustedText` · [text/CeladonDiner.asm:29](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonDiner.asm#L29) · `CeladonDinerGymGuideText.ImFlatOutBustedText`

~~~text
Go ahead! Laugh!

I'm flat out
busted!

No more slots for
me! I'm going
straight!

Here! I won't be
needing this any-
more!
~~~

### CeladonDinerGymGuideReceivedCoinCaseText

`_CeladonDinerGymGuideReceivedCoinCaseText` · [text/CeladonDiner.asm:44](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonDiner.asm#L44) · `CeladonDinerGymGuideText.ReceivedCoinCaseText`

~~~text
<PLAYER> received
a <wStringBuffer>!
~~~

### CeladonDinerGymGuideCoinCaseNoRoomText

`_CeladonDinerGymGuideCoinCaseNoRoomText` · [text/CeladonDiner.asm:51](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonDiner.asm#L51) · `CeladonDinerGymGuideText.CoinCaseNoRoomText`

~~~text
Make room for
this!
~~~

### CeladonDinerGymGuideWinItBackText

`_CeladonDinerGymGuideWinItBackText` · [text/CeladonDiner.asm:56](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonDiner.asm#L56) · `CeladonDinerGymGuideText.WinItBackText`

~~~text
I always thought
I was going to
win it back...
~~~

## Exits and connections

Sources · `data/maps/objects/CeladonDiner.asm` and `data/maps/headers/CeladonDiner.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 3, 7 | Dynamic return (`LAST_MAP`) | 11 |
| 2 | 4, 7 | Dynamic return (`LAST_MAP`) | 11 |

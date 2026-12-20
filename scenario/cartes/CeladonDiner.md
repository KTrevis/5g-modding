# CeladonDiner

[Céladopole](../celadopole.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 8, 5 | `CELADONDINER_COOK` | Marche, axe est–ouest | `TEXT_CELADONDINER_COOK` | [`CeladonDinerCookText`](CeladonDiner.md#celadondinercooktext) |
| 7, 2 | `CELADONDINER_MIDDLE_AGED_WOMAN` | Fixe, sans direction imposée | `TEXT_CELADONDINER_MIDDLE_AGED_WOMAN` | [`CeladonDinerMiddleAgedWomanText`](CeladonDiner.md#celadondinermiddleagedwomantext) |
| 1, 4 | `CELADONDINER_MIDDLE_AGED_MAN` | Fixe, sud | `TEXT_CELADONDINER_MIDDLE_AGED_MAN` | [`CeladonDinerMiddleAgedManText`](CeladonDiner.md#celadondinermiddleagedmantext) |
| 5, 3 | `CELADONDINER_FISHER` | Fixe, est | `TEXT_CELADONDINER_FISHER` | [`CeladonDinerFisherText`](CeladonDiner.md#celadondinerfishertext) |
| 0, 1 | `CELADONDINER_GYM_GUIDE` | Fixe, sud | `TEXT_CELADONDINER_GYM_GUIDE` | [`CeladonDinerGymGuideText`](CeladonDiner.md#celadondinergymguideimflatoutbustedtext) |

## Conditions et déroulement

### `scripts/CeladonDiner.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| [`CeladonDinerGymGuideText`](CeladonDiner.md#celadondinergymguideimflatoutbustedtext) | 30–41 | Tester `EVENT_GOT_COIN_CASE` → actif au départ : `.got_item` · Texte [`_CeladonDinerGymGuideImFlatOutBustedText`](CeladonDiner.md#celadondinergymguideimflatoutbustedtext) · Proposer `COIN_CASE` × 1 → échec : `.bag_full` · Activer `EVENT_GOT_COIN_CASE` · Texte [`_CeladonDinerGymGuideReceivedCoinCaseText`](CeladonDiner.md#celadondinergymguidereceivedcoincasetext) |
| `CeladonDinerGymGuideText.bag_full` | 43–45 | Texte [`_CeladonDinerGymGuideCoinCaseNoRoomText`](CeladonDiner.md#celadondinergymguidecoincasenoroomtext) |
| `CeladonDinerGymGuideText.got_item` | 47–48 | Texte [`_CeladonDinerGymGuideWinItBackText`](CeladonDiner.md#celadondinergymguidewinitbacktext) |

## Dialogues anglais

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

## Accès et passages

Sources · `data/maps/objects/CeladonDiner.asm` et `data/maps/headers/CeladonDiner.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 7 | Retour dynamique (`LAST_MAP`) | 11 |
| 2 | 4, 7 | Retour dynamique (`LAST_MAP`) | 11 |

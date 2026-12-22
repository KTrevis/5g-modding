# SafariZoneSecretHouse

[Fuchsia City](../fuchsia.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 3, 3 | `SAFARIZONESECRETHOUSE_FISHING_GURU` | Stationary, facing south | `TEXT_SAFARIZONESECRETHOUSE_FISHING_GURU` | [`SafariZoneSecretHouseFishingGuruText`](SafariZoneSecretHouse.md#safarizonesecrethousefishingguruyouhavewontext) |

## Conditions and sequence

### `scripts/SafariZoneSecretHouse.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| [`SafariZoneSecretHouseFishingGuruText`](SafariZoneSecretHouse.md#safarizonesecrethousefishingguruyouhavewontext) | 9–20 | Check `EVENT_GOT_HM03` → initially set: `.got_item` · Text [`_SafariZoneSecretHouseFishingGuruYouHaveWonText`](SafariZoneSecretHouse.md#safarizonesecrethousefishingguruyouhavewontext) · Offer `HM_SURF` × 1 → failure: `.bag_full` · Text [`_SafariZoneSecretHouseFishingGuruReceivedHM03Text`](SafariZoneSecretHouse.md#safarizonesecrethousefishinggurureceivedhm03text) · Set `EVENT_GOT_HM03` |
| `SafariZoneSecretHouseFishingGuruText.bag_full` | 22–24 | Text [`_SafariZoneSecretHouseFishingGuruHM03NoRoomText`](SafariZoneSecretHouse.md#safarizonesecrethousefishingguruhm03noroomtext) |
| `SafariZoneSecretHouseFishingGuruText.got_item` | 26–27 | Text [`_SafariZoneSecretHouseFishingGuruHM03ExplanationText`](SafariZoneSecretHouse.md#safarizonesecrethousefishingguruhm03explanationtext) |

## English dialogue

### SafariZoneSecretHouseFishingGuruYouHaveWonText

`_SafariZoneSecretHouseFishingGuruYouHaveWonText` · [text/SafariZoneSecretHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneSecretHouse.asm#L1) · `SafariZoneSecretHouseFishingGuruText.YouHaveWonText`

~~~text
Ah! Finally!

You're the first
person to reach
the SECRET HOUSE!

I was getting
worried that no
one would win our
campaign prize.

Congratulations!
You have won!
~~~

### SafariZoneSecretHouseFishingGuruReceivedHM03Text

`_SafariZoneSecretHouseFishingGuruReceivedHM03Text` · [text/SafariZoneSecretHouse.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneSecretHouse.asm#L17) · `SafariZoneSecretHouseFishingGuruText.ReceivedHM03Text`

~~~text
<PLAYER> received
<wStringBuffer>!
~~~

### SafariZoneSecretHouseFishingGuruHM03ExplanationText

`_SafariZoneSecretHouseFishingGuruHM03ExplanationText` · [text/SafariZoneSecretHouse.asm:24](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneSecretHouse.asm#L24) · `SafariZoneSecretHouseFishingGuruText.HM03ExplanationText`

~~~text
HM03 is SURF!

POKéMON will be
able to ferry you
across water!

And, this HM isn't
disposable! You
can use it over
and over!

You're super lucky
for winning this
fabulous prize!
~~~

### SafariZoneSecretHouseFishingGuruHM03NoRoomText

`_SafariZoneSecretHouseFishingGuruHM03NoRoomText` · [text/SafariZoneSecretHouse.asm:41](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SafariZoneSecretHouse.asm#L41) · `SafariZoneSecretHouseFishingGuruText.HM03NoRoomText`

~~~text
You don't have
room for this
fabulous prize!
~~~

## Exits and connections

Sources · `data/maps/objects/SafariZoneSecretHouse.asm` and `data/maps/headers/SafariZoneSecretHouse.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 7 | [SafariZoneWest](SafariZoneWeast.md) | 7 |
| 2 | 3, 7 | [SafariZoneWest](SafariZoneWeast.md) | 7 |
